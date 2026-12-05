# Peak Sprays — staff image gallery

FiveM Project 2026-12-05

Players can only place images from this folder. URL import, clipboard paste, and drag-and-drop are turned off.

## How to add an image

1. Make a PNG with a transparent background. 512x512 or 1024x1024 works well.
   Keep each file under 256 KB. Letters, numbers, dashes, and underscores only
   in the file name (example: `my_tag.png`). No spaces or folders.
2. Drop the PNG into this `gallery` folder, next to `rf_logo.png`, `crown.png`,
   and `star.png`.
3. Optional: give it a nicer in-game name in
   `shared/fp_gallery.lua` under `Config.GalleryLabels`:

       ['my_tag'] = 'My Tag',

   If you skip this, players see the file name.
4. Restart the resource so the new picture shows up in the studio Gallery tab.

Restart line (Live Console, one per line, no leading slash):

```
ensure peak-sprays
```

If players are on, ask first. After a full server restart, this resource also
starts with the other [standalone] resources.

The pictures are loaded from this folder only (`nui://peak-sprays/gallery/...`).
Do not host them on an outside website.

Built-in placeholders: `rf_logo.png` (Rank & File), `crown.png`, `star.png`.
