# Android

**English** | [日本語](README-ANDROID.ja.md) · [Back to README](README.md)

Android (arm64-v8a, API 28+) for Jazzy and Humble. The Android plugins are always standalone and use Fast DDS.

## Use a release

The Editor runs your scene with the plugins for its own OS, so you need two zips of the same distribution:

1. Unzip the standalone zip for your Editor's OS into `Assets`, e.g. `Ros2ForUnity_jazzy_standalone_ubuntu24.zip`.
2. Unzip `Ros2ForUnity_jazzy_standalone_android.zip` into `Assets` too, overwriting the files that are in both.
3. In `Player Settings` for Android, set:
    - `Scripting Backend`: `IL2CPP`
    - `Target Architectures`: `ARM64`
    - `Minimum API Level`: 28 or later
    - `Internet Access`: `Require`

## Build

On Ubuntu, with everything from [README-UBUNTU.md](README-UBUNTU.md#1-install-the-tools), plus the Android NDK (e.g. Unity Hub → your Editor → `Android Build Support` with `Android SDK & NDK Tools`; the release zips use NDK r27d).

```bash
DISTRO=jazzy   # or humble
git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
cd ~/ros2-for-unity
source /opt/ros/$DISTRO/setup.bash

./pull_repositories_android.sh   # also downloads the ROS 2 sources for Android
./build.sh --standalone          # Linux plugins, for the Editor
./build_android.sh --ndk-path ~/Unity/Hub/Editor/<version>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK
```

The asset (Linux and Android plugins) is in `install/asset/Ros2ForUnity`. Copy it into your project's `Assets` folder.

- The first Android build takes a while: it builds the ROS 2 core from source.
- `--api-level <n>` changes the API level (default 28).
- `build.sh --clean-install` also deletes the Android plugins; run `build_android.sh` again afterwards.

## Notes

- The device must be on the same network as the other ROS 2 machines. Some Wi-Fi networks block multicast, which ROS 2 discovery uses; Android may also need a Wi-Fi multicast lock (`WifiManager.MulticastLock`).
- If another plugin also contains `libc++_shared.so`, keep only one (the newer NDK's).
- Not yet tested on a device.
