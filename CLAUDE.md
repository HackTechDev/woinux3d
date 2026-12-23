# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

There is no lint or test setup. The source asset is `woinux2.svg`, a cartoon mascot: a Tux-like penguin crossed with a boar (brown body, snout, tusks, tail).

## Previewing

Do not trust ImageMagick for this SVG: its internal renderer draws the gradients as black (black feet and snout, dark cap on the head), whereas the snout is really gold, the feet brown, and the overlays white highlights. Use librsvg (`librsvg-2.so.2` is installed, though not `rsvg-convert`), Inkscape or a browser.

Blender is at `/home/util01/GRAPH3D/blender-5.2.1-linux-x64/blender` (not on `PATH`).

## 3D model

`woinux2.blend` is a 3D version of the mascot. Collection `Woinux` holds one mesh per body part (French names), parented to the empty `Woinux`; collection `Studio` holds camera, lights and backdrop. The character faces -Y and is about 1.9 units tall. Belly, pupils and eye highlights are open surfaces laid just above the body or eyes, not closed volumes. The mouth is carved into `Corps` with a boolean; the belly has a matching hole (`patch(..., trou=)`), and `Bouche` is the cavity wall (a closed shell in the print build). Except in the print build, the mouth parts carry a `Fermee` shape key (closed mouth), driven in the game by `godot/jeu/bouche.gd`; `scripts/godot.py` exports with `export_apply=False` so shape keys survive (only Armature modifiers remain at export). The hollow print variants keep their inner cavity clear of the mouth through `woinux.BOUCHE`, and `multicolore.py` needs a colour layer for every part name (it fails on an unlisted part).

`woinux2_impression.blend` / `.stl` is the 3D-printing version: a single fused watertight mesh, in millimetres, 100 mm tall, flat underneath, with fine tips thickened. It is a separate build, so changes to `woinux2.blend` do not carry over.

Both are generated: edit `scripts/`, not the `.blend` files, or the next build overwrites the edit. Commands are in the README. `scripts/woinux.py` holds the shared geometry (`construire(imp=True)` gives closed parts and thicker tips for printing), `svg.py` reads the SVG outlines, `modele.py` adds the studio scene, and `solide.py` holds what the printing scripts share (fusing, scaling to mm, checking; they exit with an error if a mesh is not printable). `studio.py` is the shared backdrop, lights and camera; `rig.py` builds the armature, weights and eyelids (each eyelid rotates inside a stretched `Orbite_*` empty, so keep that parent scale). Generation scripts take an output directory after `--`; use it to compare a build with the committed files. Only the brow outlines are read from the SVG at build time; every other shape uses dimensions measured from it and hardcoded in `woinux.py`, so editing the SVG does not change them.

## Godot game

`godot/` is a Godot 4 project (README, section Godot). `scripts/vers_godot.sh` (with `BLENDER` and `GODOT` set) exports Woinux from Blender and converts it into `godot/personnage/`: `woinux_genere.tscn` is regenerated, `woinux.tscn` inherits from it and holds editor edits, and resources edited since the last conversion are kept (hashes in `personnage/generation.cfg`; `--forcer` regenerates everything). Most other scenes come from tools in `godot/outils/`, which overwrite their output when rerun.

## SVG structure

- Authored in Inkscape 0.47. The document is 113.38583 x 106.29921 px, with no `viewBox`, so changing `width`/`height` alone crops or pads the drawing instead of scaling it.
- Everything is in one layer, `layer1`, under a single group, `g4394`, whose matrix scales the artwork by about 0.15. Path coordinates are therefore in a much larger space than the document; most subgroups add their own transforms on top.
- Group and path IDs are Inkscape's auto-generated ones and say nothing about which body part they draw. Identify a part by rendering (e.g. recolor it in a temporary copy).
- 19 paths have Inkscape live path effects: the source geometry is in `inkscape:original-d` and `d` is the computed result. Changing only `d` can be overwritten when Inkscape recomputes the effect, so update both or remove the effect from that path.
