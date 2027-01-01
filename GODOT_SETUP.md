# Перекуп: Большой город — Godot 4

This is the Godot migration branch. The previous Unity prototype is preserved on `unity-open-world-prototype`; the original web prototype remains on `main`.

## Open the project
1. Install Godot 4.3 or a newer compatible Godot 4.x release.
2. Import this repository folder in the Godot Project Manager (select `project.godot`).
3. Open and run `scenes/main.tscn`.

## Current prototype
- Procedurally generated greybox city with roads, buildings and a school.
- Third-person character movement, camera follow and keyboard controls.
- Basic two-finger mobile movement/look input.
- Intro story from birth through kindergarten and school to ninth grade (age 15).

## Android
Install Android export templates from the matching Godot version, Android SDK, and Java 17. In Godot Editor, configure Editor Settings > Export > Android, then add an Android preset in Project > Export. Set package name to `com.perekupcity.game`, orientation to landscape, and export an APK.

## Honest status
This is an early playable source prototype, not a finished game. The city is made from primitive greybox geometry. Vehicles, buying/selling cars, NPCs, school attendance gameplay, save/load, polished mobile UI, sound, animations, assets, and a tested Android APK are not implemented yet.
