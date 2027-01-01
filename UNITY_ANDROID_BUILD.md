# Unity Android build

This branch now contains a Unity project manifest, a runtime-generated greybox city scene, a birth-to-ninth-grade intro UI, and an Android CI workflow.

## Build in GitHub Actions
1. Add valid Unity license activation data to repository Actions secrets: `UNITY_LICENSE` (and `UNITY_EMAIL` / `UNITY_PASSWORD` if required by the selected GameCI activation flow).
2. Open Actions → Unity Android APK → Run workflow.
3. Download the `PerekupCity-Android-APK` artifact from the completed run.

The Unity workflow cannot activate a licensed Unity Editor without a valid Unity license secret. No APK is claimed until the workflow has completed successfully.

## Current prototype scope
The scene is generated from primitives: ground, roads, buildings, school block, third-person capsule player, follow camera, and intro overlay. It is a greybox prototype, not a finished open-world game. Character art, animations, authored vehicle prefabs, full touch controls, trading UI, NPCs, audio, and expanded city assets remain future work.
