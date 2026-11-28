# Android Build Guide

## Engine
Godot 4.x, GDScript, 2D, Compatibility renderer. Android is the primary target; project orientation is landscape.

## Build prerequisites
- Godot editor and matching export templates.
- Android SDK command-line tools/platform tools/build tools.
- JDK version supported by the selected Godot version.
- Android export preset in Godot.

## Export steps
1. Open project in Godot.
2. Install matching export templates from Editor > Manage Export Templates.
3. Configure Java SDK and Android SDK paths in Editor Settings.
4. Project > Export > Add Android preset.
5. Set unique package ID (example: `com.sarotech.crimecityenhanced`), version and app icon.
6. Keep permissions minimal; this offline prototype does not require Internet permission.
7. Export debug APK and install on device.
8. Test on Moto G31: controls, touch multitouch, pause/resume, save/load, performance and heat.
9. For release, create a private keystore and configure signing. Never upload keystore credentials to public GitHub.

## Important
No APK is included because Android export has not been run. Source ZIP is not an installable APK.
