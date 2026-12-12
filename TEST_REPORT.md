# Viewbreak 2.0 Godot review build (Android 20003)

The immutable export source is the same candidate used in the screenshots. Source checks: 64 desktop regression, 56 dispatch, 92 synthetic touch (two sizes), 15 camera, 21 faction-hit checks, 112 navigation paths, and 12 actual synthetic touch-driven relay traversals. Screens show desktop Godot in its phone layout.

The signed ARM64 Android package and x64 Windows EXE with embedded PCK were built from one snapshot. Packaged resource checks cover smoke, dispatch, camera, faction hit, navigation, models, and maps. The APK additionally ran widescreen synthetic touch. APK signature and alignment and EXE resources were checked. These are Linux Godot and structural checks, not an Android or Windows installation or performance result.

Delivery SHA-256:

```
c5b3c0e3b20e3583300a138d6f90fcac5243ec8f9746236ce111124dee14856a  Viewbreak-2.0.0-Android.apk
6e8eed8806d874565d39438b3ca0b621b9b07fdadd87e744a6762f5ff732ff82  Viewbreak-2.0.0-Windows-x64.zip
1f227bdd58ed49fd1cb4a7024ea29ce6210ba98aa316e32bc529d4c0f39a2f74  Viewbreak.exe
```

These are review builds, not public releases.
