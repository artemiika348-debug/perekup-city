# Перекуп: Большой город — Unity prototype

This branch starts the Unity migration. The existing HTML/Capacitor prototype remains on `main`.

## Target
- Engine: Unity (3D, Android target)
- Camera: third-person
- Initial vertical slice: walk around a small city block, approach an NPC/car, interact, open an in-game phone, and navigate to a meeting marker.
- Offline-first: core gameplay and save data must work without a network connection.

## Current source scaffold
- `Assets/Scripts/Player/ThirdPersonController.cs` — basic keyboard-driven CharacterController movement for editor prototyping.
- `Assets/Scripts/Player/ThirdPersonCamera.cs` — third-person follow camera.
- `Assets/Scripts/World/IInteractable.cs` — interaction contract for NPCs, vehicles, doors, and property markers.

## Unity editor setup
1. Create/open a Unity 3D project using a current Unity LTS release.
2. Copy the `Assets/Scripts` folder into the project.
3. Add a Player object with a CharacterController and ThirdPersonController.
4. Add a camera with ThirdPersonCamera and assign the Player as its target.
5. The current controller uses Unity's legacy Input Manager for editor keyboard testing. Android touch controls and the Input System integration are a later task.

## Important
This is a source-code scaffold, not a finished game or a tested APK. Art assets, animations, city environment, vehicle physics, NPC behavior, phone UI, save system, mobile controls, and Android build pipeline still need implementation and testing in Unity.
