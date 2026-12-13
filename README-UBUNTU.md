# ROS2 For Unity - Ubuntu

**English** | [日本語](README-UBUNTU.ja.md)

How to build the asset on Ubuntu, and remarks on using it there. For an overview and the release zips, see [README.md](README.md).

| ROS 2 | Branch | Ubuntu |
|---|---|---|
| Jazzy | `jazzy` | 24.04 |
| Humble | `humble` | 22.04 |

## Building

### Prerequisites

1. ROS 2 Jazzy or Humble, installed from the Debian packages as in the ROS 2 installation guide ([Jazzy](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html), [Humble](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html)), with `ros-<distro>-desktop` and `ros-dev-tools`.
2. The other tools: the .NET 8 SDK, and `patchelf` for standalone builds.
    ```bash
    sudo apt install dotnet-sdk-8.0 patchelf
    ```
3. (optional) Cyclone DDS, which the standalone release zips carry next to Fast DDS:
    ```bash
    sudo apt install ros-jazzy-rmw-cyclonedds-cpp   # or ros-humble-rmw-cyclonedds-cpp
    ```

### Steps

1. Clone the branch of your distribution and source ROS 2. Source it in every new terminal you build in.
    ```bash
    DISTRO=jazzy   # or humble
    git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
    source /opt/ros/$DISTRO/setup.bash
    cd ~/ros2-for-unity
    ```
2. (optional) List the repositories of your custom messages in `ros2_for_unity_custom_messages.repos`, see [Messages](README.md#messages).
3. Import ros2cs, the message repositories and your custom messages into `src/ros2cs`:
    ```bash
    ./pull_repositories.sh
    ```
    It does not update repositories that are already there. To import newer versions, delete `src/ros2cs` and run it again.
4. Build the asset, in standalone or overlay mode (see [Standalone or overlay](README.md#standalone-or-overlay)):
    ```bash
    ./build.sh --standalone   # standalone
    ./build.sh                # overlay
    ```
    `--clean-install` empties the `install` directory first. Use it when you switch between standalone and overlay.
5. The asset is in `install/asset/Ros2ForUnity`. Copy that folder into the `Assets` folder of your Unity project.
6. (optional) Make a `.unitypackage` in `install/unity_package`. This needs a Unity licence.
    ```bash
    ./create_unity_package.sh -u <path to the Unity Editor executable>
    ```

## Using the asset

- Standalone: start Unity from an environment in which ROS 2 is not sourced.
- Overlay: Unity must start from an environment in which the same ROS 2 distribution is sourced, for example from a terminal after `source /opt/ros/jazzy/setup.bash`. To start Unity from the desktop with ROS 2 sourced, add the `source` line to `~/.profile` and log in again.
- Unity Hub keeps running in the background after its first start, and starts the Editor with the environment it was started with. If the Editor does not get your ROS 2 environment, quit Unity Hub and start it again from a terminal with ROS 2 sourced, or start the Editor directly: `<path to the Unity Editor executable> -projectPath <your project>`.

## Troubleshooting

- `Can't detect ROS2 version. Source your ros2 distro first.`: source ROS 2 before `pull_repositories.sh`.
- `Patchelf missing. Standalone build requires patchelf.`: `sudo apt install patchelf`.
- `Pull repositories with 'pull_repositories.sh' first.`: run `pull_repositories.sh` before `build.sh`.
- Unity and ROS 2 do not see each other, or the Unity Console shows errors: see [Troubleshooting](README.md#troubleshooting) in README.md.
