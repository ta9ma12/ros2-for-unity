# ROS2 For Unity - Android

**English** | [日本語](README-ANDROID.ja.md)

How to use the asset in Android apps (`arm64-v8a`), and how to build its Android plugins on Ubuntu. For an overview, see [README.md](README.md).

The Android plugins hold ros2cs and the ROS 2 core libraries, cross-compiled with the Android NDK. They are always standalone: the device needs no ROS 2 installation. The middleware is Fast DDS (`rmw_fastrtps_cpp`).

| ROS 2 | Branch | Android |
|---|---|---|
| Jazzy | `jazzy` | arm64-v8a, API level 28 or later |
| Humble | `humble` | arm64-v8a, API level 28 or later |

## Using a release

The Android zip holds only what Android needs. The Unity Editor runs your scenes with the plugins for its own system, so you need the standalone zip for the system of your Editor too, of the same distribution.

1. From [Releases](https://github.com/ta9ma12/ros2-for-unity/releases), download:
    - `Ros2ForUnity_<distro>_standalone_android.zip`, and
    - the standalone zip of the same distribution for the system of your Unity Editor, for example `Ros2ForUnity_jazzy_standalone_ubuntu24.zip`.
2. Unzip the standalone zip into the `Assets` folder of your project.
3. Unzip the Android zip over it, into the same `Assets` folder. Replace the files that are in both: they are the same.
4. Set up the project as in [Unity project settings](#unity-project-settings).

## Unity project settings

In `Player Settings` for Android:

* `Scripting Backend`: `IL2CPP`
* `Target Architectures`: `ARM64`
* `Minimum API Level`: 28 (the API level of the release zips, or `--api-level` of your build) or later
* `Internet Access`: `Require`

## Building

The Android plugins are built on Ubuntu. Start with the Ubuntu build ([README-UBUNTU.md](README-UBUNTU.md)), whose prerequisites and steps the Android build extends.

### Prerequisites

* Everything the Ubuntu build needs, see [README-UBUNTU.md](README-UBUNTU.md#prerequisites).
* The Android NDK, for example the one of your Unity Editor: install `Android Build Support` with `Android SDK & NDK Tools` for your Editor in Unity Hub; the NDK is then in `<Unity Editor directory>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK`. The release zips are built with NDK r27d (27.3.13750724).

### Steps

1. Clone the branch of your distribution and source ROS 2, as in [README-UBUNTU.md](README-UBUNTU.md#steps).
    ```bash
    DISTRO=jazzy   # or humble
    git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
    source /opt/ros/$DISTRO/setup.bash
    cd ~/ros2-for-unity
    ```
2. (optional) List the repositories of your custom messages in `ros2_for_unity_custom_messages.repos`, see [Messages](README.md#messages).
3. Import the repositories. Next to what `pull_repositories.sh` imports, this also imports the sources of the ROS 2 core for Android into `src/ros2cs/android/src`.
    ```bash
    ./pull_repositories_android.sh
    ```
4. (recommended) Build the standalone Linux plugins. The Unity Editor on Linux runs your scenes on them; without them the asset works only in Android builds.
    ```bash
    ./build.sh --standalone
    ```
5. Build the Android plugins.
    ```bash
    ./build_android.sh --ndk-path <Android NDK>
    ```
    * For example `./build_android.sh --ndk-path ~/Unity/Hub/Editor/6000.0.51f1/Editor/Data/PlaybackEngines/AndroidPlayer/NDK`.
    * `--api-level <API level>`: the Android API level to build for, 28 by default.
    * `--clean-install`: removes the Android installation and the Android plugins of the asset before deploying.
    * The first build takes a while, as it builds the ROS 2 core from source. The Android build goes to `build_android`, `install_android` and `log_android`, apart from the Linux build.
6. The asset is in `install/asset/Ros2ForUnity`. Copy that folder into the `Assets` folder of your Unity project. Its Android parts:
    * `Plugins/Android/libs/arm64-v8a`: the native libraries, set to Android ARM64 only.
    * `Resources`: metadata files, which Android players read from there.
    * The Linux plugins, if you built them, are set to exclude Android, so that libraries of the same name do not collide.
7. (optional) Make a `.unitypackage` with `create_unity_package.sh`, as in [README-UBUNTU.md](README-UBUNTU.md#steps).

## Remarks

* `build.sh --clean-install` removes the whole `install` directory, the Android plugins included. Run `build_android.sh` again afterwards, which builds only what changed.
* The plugins include the C++ runtime of the NDK (`libc++_shared.so`). If another plugin of your project includes it as well, the build reports a duplicate file. Keep only one of them, preferably the one from the newer NDK.
* The device and the other ROS 2 machines have to be in the same network. ROS 2 discovery uses multicast by default, which some Wi-Fi networks filter, and which Android devices may drop unless the app holds a Wi-Fi multicast lock (`WifiManager.MulticastLock`, which needs the `CHANGE_WIFI_MULTICAST_STATE` permission).
* Like the standalone packages, the Android plugins include third-party libraries, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Built from source for Android, they also include spdlog (MIT), TinyXML-2 (zlib) and, from the NDK, the LLVM C++ runtime `libc++_shared.so` (Apache-2.0 with LLVM exceptions).
* This fork has not yet tested the Android plugins on a device. GitHub Actions checks the libraries of the release zips without a device.
