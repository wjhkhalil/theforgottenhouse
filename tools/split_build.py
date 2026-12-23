#!/usr/bin/env python3
"""Build a slim app plus one downloadable pack per level.

Why staging: Godot's export filter includes every imported texture in the
project regardless of include/exclude, so filtering a normal export cannot
produce a small per-level pack. Instead each pack is built from a temporary
project containing only the files that level needs, with res:// paths kept
identical to the real project so packs mount over the app transparently.

Output:
  build/forgotten-house-base/   -> the web app (upload contents as the site)
  build/remote-assets/<level>.pck -> one per level (upload next to manifest)
  build/remote-assets/manifest.json

Usage:
  python3 tools/split_build.py --plan
  python3 tools/split_build.py                  # base + every level pack
  python3 tools/split_build.py --levels bedroom --skip-base
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.environ.get("GODOT_BIN", os.path.expanduser("~/Documents/Godot_v4.7.2-stable_linux.x86_64"))
BUILD = os.path.join(ROOT, "build")
OUT = os.path.join(BUILD, "remote-assets")
BASE_DIR = os.path.join(BUILD, "forgotten-house-base")
ANDROID_AAB = os.path.join(BUILD, "TheForgottenHouse.aab")
STAGE_ROOT = os.path.join(BUILD, ".stage")
PRESETS = os.path.join(ROOT, "export_presets.cfg")
PRESETS_BACKUP = os.path.join(BUILD, ".export_presets.orig.cfg")

BOOT_ROOTS = [
    "scenes/splash.tscn", "scenes/main_menu.tscn", "scenes/victory_screen.tscn",
    "scenes/ui/tutorial.tscn", "scenes/ui/pause_menu.tscn", "scenes/ui/hud.tscn",
    "scenes/ui/journal.tscn", "scenes/ui/settings_panel.tscn",
    "scenes/ui/notification.tscn", "scenes/ui/letter_popup.tscn",
    "scenes/ui/download_overlay.tscn",
]
FORCED_BASE = [
    "resources/ui/game_theme.tres", "assets/ui/boot_splash_v3.png",
    "assets/icons/app_icon.png", "assets/backgrounds/main_menu_background_v1.png",
    "assets/icons/launcher_main_192.png",
    "assets/icons/launcher_adaptive_foreground_432.png",
    "assets/icons/launcher_adaptive_background_432.png",
    "assets/icons/launcher_adaptive_monochrome_432.png",
]
NON_LEVEL_SCENES = {"splash", "main_menu", "victory_screen"}
# Never needed inside a pack; the app already has them.
APP_ONLY = ("scripts/", "resources/ui/", "addons/", "level_packs.json", "project.godot")


def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8", errors="replace") as f:
        return f.read()


def ext_paths(rel):
    text = read(rel)
    return re.findall(r'\[ext_resource[^\]]*path="res://([^"]+)"', text)


def closure(roots):
    seen, stack = set(), list(roots)
    while stack:
        p = stack.pop()
        if p in seen:
            continue
        seen.add(p)
        if p.endswith((".tscn", ".tres")):
            stack.extend(ext_paths(p))
    return seen


def level_names():
    return sorted(f[:-5] for f in os.listdir(os.path.join(ROOT, "scenes"))
                  if f.endswith(".tscn") and f[:-5] not in NON_LEVEL_SCENES)


def level_roots(level):
    return [f"scenes/{level}.tscn", f"resources/levels/{level}_level.tres"]


def plan():
    levels = level_names()
    base = closure(BOOT_ROOTS) | set(FORCED_BASE)
    owned = {}
    for lv in levels:
        for p in closure(level_roots(lv)):
            if p in base:
                continue
            if p in owned:
                owned[p] = None        # used by two levels -> belongs in the app
                base.add(p)
            else:
                owned[p] = lv
    base = closure(set(base) | {p for p, o in owned.items() if o is None})
    owned = {p: o for p, o in owned.items() if p not in base}
    return levels, base, owned


def write_uid_cache(proj):
    """Copy the project's UID table so pack resources keep the UIDs the app
    already knows. Without it Godot warns and falls back to text paths."""
    src = os.path.join(ROOT, ".godot", "uid_cache.bin")
    if not os.path.exists(src):
        return
    dst_dir = os.path.join(proj, ".godot")
    os.makedirs(dst_dir, exist_ok=True)
    shutil.copy2(src, os.path.join(dst_dir, "uid_cache.bin"))


def strip_import_uid(dst_import):
    """Drop the uid line from a copied .import file.

    Mounted packs do not register their UIDs, so the texture's imported UID is
    what a referrer fails to find; without it the referrer falls back to path.
    """
    with open(dst_import, encoding="utf-8", errors="replace") as f:
        text = f.read()
    cleaned = re.sub(r'^uid="[^"]*"\n', '', text, flags=re.M)
    if cleaned != text:
        with open(dst_import, "w", encoding="utf-8") as f:
            f.write(cleaned)


def strip_uids(dst, rel):
    """Remove uid:// from ext_resource declarations copied into a pack.

    A mounted pack's UID table is not consulted, so a packed scene/tres that
    names its texture by uid:// warns and falls back to its path anyway.
    Removing the UID makes it reference the path directly and quietly.
    """
    if not rel.endswith((".tscn", ".tres")):
        return
    with open(dst, encoding="utf-8", errors="replace") as f:
        text = f.read()
    # The uid attribute may come before or after path, so skip quoted values
    # rather than stopping at the first bracket.
    cleaned = re.sub(r'\[ext_resource((?:[^\]"]|"[^"]*")*?)\s*uid="[^"]*"',
                     r'[ext_resource\1', text)
    if cleaned != text:
        with open(dst, "w", encoding="utf-8") as f:
            f.write(cleaned)


def stage_level(level, owned):
    """Copy exactly what one level needs into a throwaway project."""
    mine = closure(level_roots(level))
    assets = {p for p in mine if p.startswith("assets/")}
    data = {p for p in mine if p.startswith(("scenes/", "resources/"))}
    proj = os.path.join(STAGE_ROOT, level)
    shutil.rmtree(proj, ignore_errors=True)
    os.makedirs(proj)

    # The app's scripts and project settings, so class_name lookups and
    # autoload references resolve while exporting.
    shutil.copytree(os.path.join(ROOT, "scripts"), os.path.join(proj, "scripts"),
                    ignore=shutil.ignore_patterns("*.uid"))
    shutil.copytree(os.path.join(ROOT, "resources", "ui"),
                    os.path.join(proj, "resources", "ui"))
    shutil.copy2(os.path.join(ROOT, "project.godot"), proj)
    shutil.copy2(os.path.join(ROOT, "level_packs.json"), proj)

    ctex = []
    for rel in sorted(data | assets):
        src = os.path.join(ROOT, rel)
        if not os.path.exists(src):
            continue
        dst = os.path.join(proj, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
        strip_uids(dst, rel)
        if rel.endswith((".png", ".wav")):
            imp = src + ".import"
            if os.path.exists(imp):
                shutil.copy2(imp, dst + ".import")
                strip_import_uid(dst + ".import")
                m = re.search(r'path="res://(\.godot/imported/[^"]+)"',
                              open(imp, encoding="utf-8", errors="replace").read())
                if m and os.path.exists(os.path.join(ROOT, m.group(1))):
                    ctex.append(m.group(1))
    # Reuse the textures the real project already imported instead of
    # re-importing (same settings, same .ctex, same bytes).
    #
    # Known cosmetic issue: a mounted pack does not register its UIDs and this
    # engine build exposes no API to add them, so resources inside a pack that
    # name their texture by uid:// log "invalid UID ... using text path". The
    # path resolves to the same texture, so art loads correctly; only the log
    # line is noise.
    os.makedirs(os.path.join(proj, ".godot", "imported"), exist_ok=True)
    for c in ctex:
        shutil.copy2(os.path.join(ROOT, c), os.path.join(proj, c))
    write_uid_cache(proj)
    with open(os.path.join(proj, "export_presets.cfg"), "w") as f:
        f.write(
            '[preset.0]\nname="LevelPack"\nplatform="Web"\nrunnable=false\n'
            'export_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\n'
            'export_path=""\nscript_export_mode=2\n\n[preset.0.options]\n'
            'variant/extensions_support=false\nvariant/thread_support=false\n'
            'threads/emscripten_pool_size=8\nthreads/godot_pool_size=4\n')
    return proj, len(ctex)


def stage_base():
    """Stage the app on its own: boot scenes and their dependencies only.

    Godot packs .godot/imported/** whatever the exclude filter says, so the only
    reliable way to keep level art out of the app is to not have it on disk
    while exporting.
    """
    proj = os.path.join(STAGE_ROOT, "_base")
    shutil.rmtree(proj, ignore_errors=True)
    os.makedirs(proj)
    for sub in ("scripts", "addons", "resources/ui"):
        shutil.copytree(os.path.join(ROOT, sub), os.path.join(proj, sub),
                        ignore=shutil.ignore_patterns("*.uid"))
    shutil.copy2(os.path.join(ROOT, "project.godot"), proj)
    shutil.copy2(os.path.join(ROOT, "level_packs.json"), proj)
    android = os.path.join(ROOT, "android")
    if os.path.isdir(android):
        shutil.copytree(android, os.path.join(proj, "android"))

    levels, base, owned = plan()
    boot_files = {p for p in base
                  if p.startswith(("scenes/", "assets/", "resources/"))}
    ctex = []
    for rel in sorted(boot_files):
        src = os.path.join(ROOT, rel)
        if not os.path.exists(src):
            continue
        dst = os.path.join(proj, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
        strip_uids(dst, rel)
        if rel.endswith((".png", ".wav")):
            imp = src + ".import"
            if os.path.exists(imp):
                shutil.copy2(imp, dst + ".import")
                strip_import_uid(dst + ".import")
                m = re.search(r'path="res://(\.godot/imported/[^"]+)"',
                              open(imp, encoding="utf-8", errors="replace").read())
                if m and os.path.exists(os.path.join(ROOT, m.group(1))):
                    ctex.append(m.group(1))
    os.makedirs(os.path.join(proj, ".godot", "imported"), exist_ok=True)
    for c in ctex:
        shutil.copy2(os.path.join(ROOT, c), os.path.join(proj, c))
    write_uid_cache(proj)
    print(f"  base stage: {len(boot_files)} files, {len(ctex)} textures")
    return proj


def export_base():
    proj = stage_base()
    with open(os.path.join(proj, "export_presets.cfg"), "w") as f:
        f.write(
            '[preset.0]\nname="Base"\nplatform="Web"\nrunnable=true\n'
            'export_filter="all_resources"\ninclude_filter=""\nexclude_filter=""\n'
            f'export_path="{os.path.join(BASE_DIR, "index.html")}"\n'
            'script_export_mode=2\n\n[preset.0.options]\n'
            'variant/extensions_support=false\nvariant/thread_support=false\n'
            'html/export_icon=true\nhtml/canvas_resize_policy=2\n'
            'progressive_web_app/enabled=true\nthreads/emscripten_pool_size=8\n'
            'threads/godot_pool_size=4\n')
    run([GODOT, "--headless", "--path", proj, "--import"], "import base")
    shutil.rmtree(BASE_DIR, ignore_errors=True)
    os.makedirs(BASE_DIR, exist_ok=True)
    run([GODOT, "--headless", "--path", proj, "--export-release", "Base",
         os.path.join(BASE_DIR, "index.html")], "base export")
    return plan()


def export_android_base():
    """Export a slim release AAB; chapter scenes/art come from R2 packs."""
    proj = stage_base()
    with open(os.path.join(proj, "export_presets.cfg"), "w") as f:
        f.write(
            '[preset.0]\nname="Android"\nplatform="Android"\nrunnable=true\n'
            'custom_features=""\nexport_filter="all_resources"\n'
            'include_filter=""\nexclude_filter=""\n'
            f'export_path="{ANDROID_AAB}"\nscript_export_mode=2\n\n'
            '[preset.0.options]\n'
            'custom_template/debug=""\ncustom_template/release=""\n'
            'gradle_build/use_gradle_build=true\n'
            'gradle_build/export_format=1\n'
            'launcher_icons/main_192x192="res://assets/icons/launcher_main_192.png"\n'
            'launcher_icons/adaptive_foreground_432x432="res://assets/icons/launcher_adaptive_foreground_432.png"\n'
            'launcher_icons/adaptive_background_432x432="res://assets/icons/launcher_adaptive_background_432.png"\n'
            'launcher_icons/adaptive_monochrome_432x432="res://assets/icons/launcher_adaptive_monochrome_432.png"\n'
            'architectures/armeabi-v7a=true\narchitectures/arm64-v8a=true\n'
            'architectures/x86=false\narchitectures/x86_64=false\n'
            'version/code=5\nversion/name="0.1.4"\n'
            'package/unique_name="com.theforgottenhouse.game"\n'
            'package/name="The Forgotten House"\npackage/signed=true\n'
            'package/retain_data_on_uninstall=false\n'
            'screen/immersive_mode=true\n'
            'permissions/internet=true\n')
    run([GODOT, "--headless", "--path", proj, "--import"], "import Android base")
    os.makedirs(BUILD, exist_ok=True)
    run([GODOT, "--headless", "--path", proj, "--export-release", "Android", ANDROID_AAB],
        "Android base export")
    if not os.path.exists(ANDROID_AAB):
        raise SystemExit("Android base AAB was not created")
    return ANDROID_AAB


class preset_file:
    """Godot only reads ./export_presets.cfg. Swap one in for the export and
    restore the project's own file afterwards, even if the export fails."""

    def __init__(self, name, exclude, out_path):
        self.name, self.exclude, self.out = name, exclude, out_path

    def __enter__(self):
        if os.path.exists(PRESETS) and not os.path.exists(PRESETS_BACKUP):
            shutil.copy2(PRESETS, PRESETS_BACKUP)
        with open(PRESETS, "w") as f:
            f.write(
                f'[preset.0]\nname="{self.name}"\nplatform="Web"\nrunnable=true\n'
                f'export_filter="all_resources"\ninclude_filter=""\n'
                f'exclude_filter="{",".join(self.exclude)}"\n'
                f'export_path="{self.out}"\nscript_export_mode=2\n\n'
                '[preset.0.options]\nvariant/extensions_support=false\n'
                'variant/thread_support=false\nhtml/export_icon=true\n'
                'html/canvas_resize_policy=2\nprogressive_web_app/enabled=true\n'
                'threads/emscripten_pool_size=8\nthreads/godot_pool_size=4\n')
        return self

    def __exit__(self, *exc):
        if os.path.exists(PRESETS_BACKUP):
            shutil.move(PRESETS_BACKUP, PRESETS)
        return False


def run(cmd, what):
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        print(res.stdout[-2500:])
        print(res.stderr[-2000:])
        raise SystemExit(f"{what} failed")
    return res


def build_level(level):
    proj, n_tex = stage_level(level, plan()[2])
    run([GODOT, "--headless", "--path", proj, "--import"], f"import {level}")
    pck = os.path.join(OUT, f"{level}.pck")
    run([GODOT, "--headless", "--path", proj, "--export-pack", "LevelPack", pck],
        f"pack {level}")
    return pck, n_tex


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--plan", action="store_true")
    ap.add_argument("--levels", nargs="*")
    ap.add_argument("--skip-base", action="store_true")
    ap.add_argument("--android-base", action="store_true",
                    help="export a slim release AAB that downloads level packs from Cloudflare")
    args = ap.parse_args()

    if args.android_base:
        print(f"Android base AAB: {export_android_base()}")
        return

    levels, base, owned = plan()
    if args.plan:
        print(f"app resources: {len(base)} | level-owned: {len(owned)}")
        for lv in levels:
            files = closure(level_roots(lv))
            tex = [f for f in files if f.endswith(".png")]
            size = sum(os.path.getsize(os.path.join(ROOT, f))
                       for f in files if os.path.exists(os.path.join(ROOT, f)))
            print(f"  {lv:<16} {len(tex):>2} textures  {size/1048576:7.2f} MB source")
        return

    os.makedirs(OUT, exist_ok=True)
    os.makedirs(BASE_DIR, exist_ok=True)
    if not args.skip_base:
        export_base()
        print("• base exported")
    todo = args.levels or levels
    manifest_path = os.path.join(OUT, "manifest.json")
    manifest = {"version": 1, "levels": {}}
    if os.path.exists(manifest_path):
        manifest = json.load(open(manifest_path))
    start = time.time()
    for i, lv in enumerate(todo, 1):
        t0 = time.time()
        pck, n_tex = build_level(lv)
        size = os.path.getsize(pck)
        manifest.setdefault("levels", {})[lv] = {
            "file": f"{lv}.pck", "bytes": size,
            "sha256": hashlib.sha256(open(pck, "rb").read()).hexdigest(),
            "textures": n_tex,
        }
        print(f"  [{i}/{len(todo)}] {lv:<16} {size/1048576:6.2f} MB  "
              f"{n_tex} textures  {time.time()-t0:.0f}s")
    manifest["version"] = 1
    with open(manifest_path, "w") as f:
        json.dump(manifest, f, indent=2, sort_keys=True)
    print(f"manifest: {manifest_path} ({len(manifest['levels'])} levels, "
          f"{time.time()-start:.0f}s total)")


if __name__ == "__main__":
    main()
