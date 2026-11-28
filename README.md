# Crime City Enhanced — Android Source Project

Independent Android-first 2D top-down game foundation using Godot 4.x and GDScript. This is **not** the original Gangstar: Crime City and contains no Gameloft proprietary code or assets.

## Included source
- Main game coordinator and runtime input map
- Player movement, sprint, facing, enter/exit vehicle
- Vehicle arcade handling: throttle, reverse, braking, steering, friction, collision damage response
- Procedural city district with road layout and solid building collision
- Mission waypoint chain and reward signals
- HUD with touch gesture joystick and on-screen buttons
- Versioned JSON save/load
- Camera smoothing and Android landscape project settings

## Open in Godot
1. Install Godot 4.x (use the latest stable 4.x release compatible with your export templates).
2. Open `project.godot`.
3. Run the main scene.
4. Desktop controls: WASD/arrows to move/drive, Shift to sprint, E enter/exit, Space placeholder action, Esc pause.
5. Android: left-side gesture joystick; right-side buttons.

## Current project status
This is a **source-code prototype / vertical-slice foundation**, not a complete game and not a signed APK. No Godot runtime is available in the authoring environment, so the project has not been executed or Android-exported here. The following are not yet implemented: full original campaign, combat/weapon system, police AI, pedestrians, traffic AI, minimap, interiors, final high-resolution art, sprite-sheet animation, sound, complete menus/settings, production collision/navigation and device QA.

## Android export
See `docs/ANDROID_BUILD.md`. Android export requires Godot export templates, Android SDK, compatible JDK and a configured signing key for release. Do not commit keystore or passwords to Git.

## Rights
Use original/commissioned art and properly licensed audio. Do not extract or redistribute proprietary Gameloft code, maps, sprites, dialogue or music without authorization.
