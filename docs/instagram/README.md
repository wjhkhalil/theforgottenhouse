# Instagram Reels

One 30-second Reel plan per chapter. Every object, code and quote comes from the game files.

## House One: Ashworth Manor (`house_1/`)

| Part | Chapter | Plan |
|---|---|---|
| 1/8 | The Old Bedroom | [chapter_1_bedroom.md](house_1/chapter_1_bedroom.md) |
| 2/8 | The Basement | [chapter_2_basement.md](house_1/chapter_2_basement.md) |
| 3/8 | The Attic | [chapter_3_attic.md](house_1/chapter_3_attic.md) |
| 4/8 | The Grand Staircase | [chapter_4_staircase.md](house_1/chapter_4_staircase.md) |
| 5/8 | The Washroom | [chapter_5_washroom.md](house_1/chapter_5_washroom.md) |
| 6/8 | The Living Room | [chapter_6_living_room.md](house_1/chapter_6_living_room.md) |
| 7/8 | The Kitchen | [chapter_7_kitchen.md](house_1/chapter_7_kitchen.md) |
| 8/8 | The Study (finale) | [chapter_8_study.md](house_1/chapter_8_study.md) |

## House Two: The Blackwater Boathouse (`house_2/`)

| Part | Chapter | Plan |
|---|---|---|
| 1/10 | The Jetty | [chapter_01_jetty.md](house_2/chapter_01_jetty.md) |
| 2/10 | The Boat Shed | [chapter_02_boat_shed.md](house_2/chapter_02_boat_shed.md) |
| 3/10 | The Loft | [chapter_03_loft.md](house_2/chapter_03_loft.md) |
| 4/10 | The Workshop | [chapter_04_workshop.md](house_2/chapter_04_workshop.md) |
| 5/10 | The Sunken Boat | [chapter_05_sunken_boat.md](house_2/chapter_05_sunken_boat.md) |
| 6/10 | The Ice House | [chapter_06_ice_house.md](house_2/chapter_06_ice_house.md) |
| 7/10 | The Lighthouse Steps | [chapter_07_lighthouse_steps.md](house_2/chapter_07_lighthouse_steps.md) |
| 8/10 | The Lamp Room | [chapter_08_lamp_room.md](house_2/chapter_08_lamp_room.md) |
| 9/10 | The Island Chapel | [chapter_09_island_chapel.md](house_2/chapter_09_island_chapel.md) |
| 10/10 | Dr Vane's Cottage (finale) | [chapter_10_vane_cottage.md](house_2/chapter_10_vane_cottage.md) |

## House Three
Not in the game yet. Add its plans in a `house_3/` folder once its chapters are built.

## Format (all chapters)
- Vertical 9:16, **1080×1920**, 30 fps, MP4.
- Keep text out of the **top 250 px and bottom 400 px** (Instagram's buttons cover them).
- Hook the viewer in the **first 2 seconds**.
- Use the same title card, font and music style across a house so its Reels look like one series.

## Recording
From the project folder (replace `/path/to/godot` with your Godot program):
```bash
/path/to/godot --path . --write-movie ~/Videos/chX.avi --fixed-fps 30 res://scenes/<room>.tscn
```
- Play the room, close the window, and the AVI is saved. The game may run slowly while recording; the video still comes out at full speed.
- Do 2–3 takes. Move the mouse slowly and on purpose.
- Use zoom (+ button or Ctrl + wheel) for close-ups.
- Or record with OBS Studio (`sudo apt install obs-studio`).

## Making it vertical
**CapCut / Instagram editor:** 9:16 project, then either crop-zoom the gameplay to fill the height, or letterbox it over a blurred copy. Add text overlays, spooky ambient music (game sound ~70%, music ~40%) and auto-captions.

**ffmpeg** (`sudo apt install ffmpeg`), letterbox with a blurred background:
```bash
ffmpeg -i chX.avi -filter_complex \
"[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=20[bg]; \
 [0:v]scale=1080:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2" \
-t 30 -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac chX_reel.mp4
```

## Posting
- **Hashtags:** #indiegame #hiddenobject #godotengine #gamedev #mysterygame #indiedev #puzzlegame #madewithgodot #cozymystery
- Post 2–3 per week, in order. Start each caption with "Part X/8" (House One) or "Part X/10" (House Two).
- Post in the evening (7–10 pm) and reply to comments in the first hour.
- The plans reveal the plot step by step. Keep each house's finale (House One Ch 8, House Two Ch 10) a teaser.
- The art is still code-drawn placeholder art: fine for a devlog series, but add real art first for a proper trailer.
