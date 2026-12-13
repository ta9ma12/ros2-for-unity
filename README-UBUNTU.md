# Build on Ubuntu

**English** | [日本語](README-UBUNTU.ja.md) · [Back to README](README.md)

Jazzy builds on Ubuntu 24.04, Humble on Ubuntu 22.04.

## 1. Install the tools

- ROS 2 ([Jazzy](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) / [Humble](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html)): `ros-<distro>-desktop` and `ros-dev-tools`
- The rest:
    ```bash
    sudo apt install dotnet-sdk-8.0 patchelf
    ```
- Optional: `ros-<distro>-rmw-cyclonedds-cpp`, to have CycloneDDS in a standalone asset too (the release zips have it).

## 2. Build

```bash
DISTRO=jazzy   # or humble
git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
cd ~/ros2-for-unity
source /opt/ros/$DISTRO/setup.bash

./pull_repositories.sh      # downloads ros2cs and the messages into src/ros2cs
./build.sh --standalone     # or ./build.sh for overlay
```

The asset is in `install/asset/Ros2ForUnity`. Copy it into your project's `Assets` folder.

- Custom messages: add them before `pull_repositories.sh`, see [Custom messages](README.md#custom-messages).
- `pull_repositories.sh` does not update what is already in `src/ros2cs`. To get newer versions, delete `src/ros2cs` and run it again.
- Add `--clean-install` to `build.sh` when you switch between standalone and overlay.

## Overlay asset

Start Unity from a terminal where ROS 2 is sourced (`source /opt/ros/<distro>/setup.bash`). Quit Unity Hub first, or start the Editor directly with `-projectPath <your project>`.
