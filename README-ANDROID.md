# ROS2 For Unity - Android

This readme explains how to build the asset with Android (`arm64-v8a`) plugins on Ubuntu. For general information, please see [README.md](README.md).

The Android build cross-compiles `ros2cs` and the ROS2 core libraries with the Android NDK and adds them to the asset. Android plugins are always standalone: the device needs no ROS2 installation. The middleware is Fast DDS (`rmw_fastrtps_cpp`).

## Using a release

Download `Ros2ForUnity_<distro>_standalone_android.zip` from the [releases](https://github.com/ta9ma12/ros2-for-unity/releases), with the standalone zip of the same distribution for the system of your Unity Editor, e.g. `Ros2ForUnity_jazzy_standalone_ubuntu24.zip`. Unzip the standalone zip into the `Assets` folder of your project, then the Android zip over it (replace the files that are in both). Then set up the project as in [Unity project settings](#unity-project-settings).

## Building

We assume that working directory is `~/ros2-for-unity` and we are using `ROS2 jazzy` (replace with `humble` where applicable).

### Prerequisites

* Everything the Ubuntu build needs, see [README-UBUNTU.md](README-UBUNTU.md).
* Android NDK. Install `Android Build Support` with `Android SDK & NDK Tools` for your Unity editor in Unity Hub, the NDK is then in `<UNITY_EDITOR_DIR>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK`.

### Steps

* Source ROS2.
    ```bash
    . /opt/ros/jazzy/setup.bash
    ```
* Enter `Ros2ForUnity` working directory.
    ```bash
    cd ~/ros2-for-unity
    ```
* Set up your custom messages in `ros2_for_unity_custom_messages.repos`
* Import necessary and custom messages repositories. Next to what `pull_repositories.sh` imports, this also imports the ROS2 core packages for Android into `src/ros2cs/android/src`.
    ```bash
    ./pull_repositories_android.sh
    ```
* (optionally) Build the Linux plugins as described in [README-UBUNTU.md](README-UBUNTU.md). Play mode in the Unity Editor runs on the Linux plugins, so without them the asset only works in Android builds.
    ```bash
    ./build.sh --standalone
    ```
* Build the Android plugins.
    ```bash
    ./build_android.sh --ndk-path <ANDROID_NDK>
    ```
    * e.g. `./build_android.sh --ndk-path ~/Unity/Hub/Editor/6000.0.51f1/Editor/Data/PlaybackEngines/AndroidPlayer/NDK`
    * `--api-level <API_LEVEL>` - Android API level the plugins are built for, default `28`.
    * `--clean-install` - removes the Android installation and the Android plugins of the asset before deploying.
    * The first build takes a while, as it builds the ROS2 core from source. The Android build goes to `build_android`, `install_android` and `log_android`, apart from the Linux build.
* Unity Asset is ready to import into your Unity project. You can find it in `install/asset/` directory. Android parts of it:
    * `Plugins/Android/libs/arm64-v8a` - native libraries, set to Android ARM64 only.
    * `Resources` - metadata files, which Android players read from there.
    * The Linux plugins, if you built them, are set to exclude Android, so that libraries of the same name do not collide.
* (optionally) Create `.unitypackage` with `create_unity_package.sh`, as described in [README-UBUNTU.md](README-UBUNTU.md).

## Unity project settings

In `Player Settings` for Android:

* `Scripting Backend`: `IL2CPP`
* `Target Architectures`: `ARM64`
* `Minimum API Level`: the `--api-level` of the build (`28` by default) or higher
* `Internet Access`: `Require`

## Remarks

* `build.sh --clean-install` removes the whole `install` directory, Android plugins included. Run `build_android.sh` again afterwards, which builds only what changed.
* The plugins include the C++ runtime of the NDK (`libc++_shared.so`). If another plugin of your project includes it as well, the build reports a duplicate file. Keep only one of them, preferably the one from the newer NDK.
* Like the standalone packages, the Android plugins include third-party libraries, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Built from source for Android, they also include spdlog (MIT), TinyXML-2 (zlib) and, from the NDK, the LLVM C++ runtime `libc++_shared.so` (Apache-2.0 with LLVM exceptions).
* The device and the other ROS2 machines have to be in the same network. ROS2 discovery uses multicast by default, which some Wi-Fi networks filter, and which Android devices may drop unless the app holds a Wi-Fi multicast lock (`WifiManager.MulticastLock`, which needs the `CHANGE_WIFI_MULTICAST_STATE` permission).
