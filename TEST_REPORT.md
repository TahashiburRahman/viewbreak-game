# Viewbreak 2.0 development checkpoint

- Both packaged builds: 64 gameplay regression checks and 56 dispatch checks (all four arenas, relay progression, interceptor and victory) in Linux Godot using their real packaged resources.
- 46 synthetic touch checks at 1280×720 and separately 46 at 1600×720 on source; 46 more on APK-packaged resources. These checks are not native Android touch delivery.
- Android: signed APK, Android 7+ ARM64, target SDK 36, package com.tahashiburrahman.viewbreak, version 2.0.0 / 20000. APK signature and 16 KiB alignment verified. Physical Android install and play are unverified.
- Windows: x64 EXE with the Viewbreak native icon and embedded game pack. Windows runtime is unverified; Wine failed before launching the game.
- Full asset pass and short optional stories still in progress. No merge or public release until approved.
