#!/usr/bin/env python3
"""Build the web app as a slim base + one downloadable .pck per level.

Level art is no longer referenced by level scenes (see tools/strip_level_art.py),
so it is not part of the base export. Each level pack contains only:
  - scenes/<level>.tscn and everything it depends on
  - the object .tres files that scene uses, and their textures
  - resources/levels/<level>_level.tres

Output: build/remote-assets/
  build/forgotten-house-base/        <- upload this (or its zip) as the app
  build/remote-assets/<level>.pck    <- upload these, one per level
  build/remote-assets/manifest.json  <- upload, lists levels + hashes
"""
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.path.expanduser("~/Documents/Godot_v4.7.2-stable_linux.x86_64")
OUT = os.path.join(ROOT, "build", "remote-assets")
STAGE = os.path.join(ROOT, "build", ".stage")
# Remote URL prefix is injected from .env at upload time; kept here so the
# manifest is self-describing.
DEFAULT_BASE_URL = "https://theforgottenhouseassets.wajeeha.dev/levels"


def parse_deps(rel_path):
    with open(os.path.join(ROOT, rel_path), encoding="utf-8", errors="replace") as f:
        text = f.read()
    return re.findall(r'\[ext_resource[^\]]*path="res://([^"]+)"', text)


def release_closure(roots):
    """Everything the given resources need at runtime (not editor-only deps)."""
    seen, stack = set(), list(roots)
    while stack:
        p = stack.pop()
        if p in seen:
            continue
        seen.add(p)
        if p.endswith((".tscn", ".tres")):
            stack.extend(parse_deps(p))
    return seen


def level_names():
    base = os.path.join(ROOT, "scenes")
    return sorted(
        f[:-5] for f in os.listdir(base)
        if f.endswith(".tscn") and f[:-5] not in ("splash", "main_menu", "victory_screen")
    )


def build_level_pack(level):
    scene = f"scenes/{level}.tscn"
    level_data = f"resources/levels/{level}_level.tres"
    files = release_closure([scene])
    if os.path.exists(os.path.join(ROOT, level_data)):
        files.add(level_data)
    # Textures are imported; ship the .import alongside so the pack resolves
    # them the same way the editor does when remapping is used.
    keep = sorted(f for f in files if f.endswith((".tscn", ".tres", ".png", ".import")))
    proj = os.path.join(STAGE, level)
    if os.path.isdir(proj):
        shutil.rmtree(proj)
    for rel in keep:
        src = os.path.join(ROOT, rel)
        dst = os.path.join(proj, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
    # Minimal project file: export packs do not need the scenes' UI singletons,
    # only the import settings, so a stripped project.godot is enough.
    with open(os.path.join(ROOT, "project.godot"), encoding="utf-8") as f:
        project = f.read()
    with open(os.path.join(proj, "project.godot"), "w", encoding="utf-8") as f:
        f.write(project)
    # Copy the import metadata (.godot/imported) for the textures we ship so the
    # exported pack references the same compressed .ctex files as the base build.
    imported = os.path.join(ROOT, ".godot", "imported")
    if os.path.isdir(imported):
        dst_imported = os.path.join(proj, ".godot", "imported")
        os.makedirs(dst_imported, exist_ok=True)
        for rel in keep:
            if not rel.endswith(".png"):
                continue
            imp = os.path.join(ROOT, rel + ".import")
            if not os.path.exists(imp):
                continue
            md5 = None
            with open(imp, encoding="utf-8", errors="replace") as f:
                m = re.search(r"path=\"res://(\\.godot/imported/[^\"]+)\"", f.read())
                if m:
                    md5 = m.group(1)
            if md5:
                src_ctex = os.path.join(ROOT, md5)
                if os.path.exists(src_ctex):
                    dst_ctex = os.path.join(proj, md5)
                    os.makedirs(os.path.dirname(dst_ctex), exist_ok=True)
                    shutil.copy2(src_ctex, dst_ctex)
    pck = os.path.join(OUT, f"{level}.pck")
    cmd = [GODOT, "--headless", "--path", proj, "--export-pack", "LevelPack", pck]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if not os.path.exists(pck):
        print(res.stdout[-3000:])
        print(res.stderr[-3000:])
        raise SystemExit(f"pack failed for {level}")
    return pck, keep


def main():
    only = sys.argv[1] if len(sys.argv) > 1 else None
    os.makedirs(OUT, exist_ok=True)
    levels = [only] if only else level_names()
    manifest = {"version": 1, "base_url": DEFAULT_BASE_URL, "levels": {}}
    for level in levels:
        pck, files = build_level_pack(level)
        size = os.path.getsize(pck)
        import hashlib
        with open(pck, "rb") as f:
            digest = hashlib.sha256(f.read()).hexdigest()
        manifest["levels"][level] = {
            "file": f"{level}.pck", "bytes": size, "sha256": digest,
            "assets": len([f for f in files if f.startswith("assets/")]),
        }
        print(f"{level:<16} {size/1048576:8.2f} MB  {len(files)} files")
    mpath = os.path.join(OUT, "manifest.json")
    old = {}
    if os.path.exists(mpath):
        with open(mpath) as f:
            old = json.load(f).get("levels", {})
    old.update(manifest["levels"])
    manifest["levels"] = old
    with open(mpath, "w") as f:
        json.dump(manifest, f, indent=2, sort_keys=True)
    print(f"\nmanifest: {mpath}  ({len(old)} levels)")


if __name__ == "__main__":
    main()
