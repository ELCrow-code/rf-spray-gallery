# rf-spray-gallery

A staff-picked image gallery add-on for [Peak Sprays](https://github.com/Peak-Studios/peak-sprays) (MIT, by Peak Studios), used on the Rank & File ("The Nest") FiveM server.

Players can spray text tags and freehand art as usual, but image tags can only use pictures that staff dropped into a folder. URL import, clipboard paste and drag-and-drop images are turned off, so nobody can spray something nasty from outside.

**This repo contains only our own files. Peak's code is not included.** Get Peak Sprays from its own repository and add these files on top.

## What's here

| File | What it does |
|---|---|
| `shared/fp_gallery.lua` | Config: gallery on, update check off, text scenes off, player image import off, no allowed remote hosts, max 10 tags per player, nicer labels for gallery files, plus the helpers that clean a file name and build its URL |
| `server/fp_gallery.lua` | Lists the PNGs in `gallery/` (cached), serves the list to the studio, and provides `Peak.Server.ValidateGalleryImage` so the server rejects any image layer that isn't a gallery file |
| `gallery/README.md` | Short staff guide, kept inside the resource |
| `gallery/rf_logo.png`, `crown.png`, `star.png` | Three generated placeholder images (original art) |

## Install

1. Install Peak Sprays (v0.3.0 was used) as normal.
2. Copy `shared/fp_gallery.lua`, `server/fp_gallery.lua` and the `gallery/` folder into the `peak-sprays` resource.
3. Edit Peak's `fxmanifest.lua`: add `shared/fp_gallery.lua` to `shared_scripts` (before `shared/locales.lua`), `server/fp_gallery.lua` to `server_scripts` (before `server/manager.lua`), and `gallery/*.png` plus `gallery/README.md` to `files`.
4. Small hooks in Peak's own files (not copied here, described only):
   - `client/nui.lua`: a `getGallery` NUI callback that asks the server for the gallery list.
   - `server/designs.lua` and `server/manager.lua`: call `Peak.Server.ValidateGalleryImage(layer)` before saving a design or placing a stroke, and refuse with "Only staff gallery images can be used". The player URL import callback returns that same refusal.
   - `server/manager.lua` and `server/custom.lua`: a per-player cap (`Config.MaxPaintingsPerPlayer`) checked before spraying, with a clear message when the cap is reached.
   - `ui/dist`: a Gallery tab in the graffiti studio that lists the images from `getGallery` and lets players pick one. This change was made in Peak's compiled UI bundle, so it isn't reproduced here.
5. `ensure peak-sprays` (restart the resource).

## How staff add images

1. Make a PNG with a transparent background, 512x512 or 1024x1024, under 256 KB. File name uses letters, numbers, dashes and underscores only (for example `my_tag.png`).
2. Drop it into `peak-sprays/gallery/`.
3. Optional: give it a nicer in-game name in `shared/fp_gallery.lua` under `Config.GalleryLabels`: `['my_tag'] = 'My Tag'`.
4. Restart the resource (`ensure peak-sprays`) so the Gallery tab shows it. Ask first if players are on.

Images load from the resource itself (`nui://peak-sprays/gallery/...`), never from an outside website.

## Notes

- Peak Sprays is MIT licensed, Copyright (c) 2026 Peak Studios. This add-on is not affiliated with Peak Studios.
- No GTA/Rockstar files and no secrets.

Built by ElCrow (Dominic Gil) with AI assistance.
