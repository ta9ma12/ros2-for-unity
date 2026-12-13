# ROS2 For Unity - Windows

**English** | [日本語](README-WINDOWS.ja.md)

How to build the asset on Windows 10 / 11 (x64), and remarks on using it there. For an overview and the release zips, see [README.md](README.md).

The build uses the ROS 2 binary releases for Windows and their pixi (conda-forge) environment, as the release zips do: `ros2-jazzy-20260128-windows-release-amd64.zip` for Jazzy and `ros2-humble-20260220-windows-release-amd64.zip` for Humble. [`.github/workflows/build.yml`](.github/workflows/build.yml) shows every step of the build on a clean machine.

## Building

### Prerequisites

1. Visual Studio 2022 with the `Desktop development with C++` workload.
2. ROS 2 Jazzy or Humble, from the binary release, with pixi, as in the [Jazzy installation guide](https://docs.ros.org/en/jazzy/Installation/Windows-Install-Binary.html). For Humble, use the `pixi.toml` of the `humble` branch of [ros2/ros2](https://github.com/ros2/ros2) and the Humble binary release. The examples below assume that both are in `C:\pixi_ws`, with ROS 2 in `C:\pixi_ws\ros2-windows`. The pixi environment also brings git, CMake, colcon and vcstool.
3. The [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0).
4. Long paths: the build creates deep paths. Set the registry value `LongPathsEnabled` in `HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem` to `1`, or clone the repository into a short path such as `C:\dev`.

### Steps

1. Open `Developer PowerShell for VS 2022`, activate the pixi environment and source ROS 2. Build in this terminal.
    ```powershell
    cd C:\pixi_ws
    pixi shell
    C:\pixi_ws\ros2-windows\local_setup.ps1
    ```
2. Clone the branch of your distribution.
    ```powershell
    $distro = "jazzy"   # or "humble"
    git clone -b $distro https://github.com/ta9ma12/ros2-for-unity.git C:\dev\ros2-for-unity
    cd C:\dev\ros2-for-unity
    ```
3. (optional) List the repositories of your custom messages in `ros2_for_unity_custom_messages.repos`, see [Messages](README.md#messages).
4. Import ros2cs, the message repositories and your custom messages into `src\ros2cs`:
    ```powershell
    .\pull_repositories.ps1
    ```
    It does not update repositories that are already there. To import newer versions, delete `src\ros2cs` and run it again.
5. Build the asset, in standalone or overlay mode (see [Standalone or overlay](README.md#standalone-or-overlay)):
    ```powershell
    .\build.ps1 -standalone   # standalone
    .\build.ps1               # overlay
    ```
    `-clean_install` empties the `install` directory first. Use it when you switch between standalone and overlay.

    The standalone build also copies the DLLs from outside ROS 2 that the plugins need: from the pixi environment (such as spdlog, {fmt} and OpenSSL) and the newest Visual C++ runtime it finds. It finds them with `dumpbin`, which is why it runs in the Developer PowerShell.
6. The asset is in `install\asset\Ros2ForUnity`. Copy that folder into the `Assets` folder of your Unity project.
7. (optional) Make a `.unitypackage` in `install\unity_package`. This needs a Unity licence: with an expired one, the script reports no error but makes no package.
    ```powershell
    .\create_unity_package.ps1 -unity_path <path to Unity.exe>
    ```

## Using the asset

- Standalone: nothing to install. The asset carries the ROS 2 DLLs and the Visual C++ runtime. Start Unity from an environment in which ROS 2 is not sourced.
- Overlay: Unity must start from a terminal in which the pixi environment is active and ROS 2 is sourced (step 1 above), for example `& "<path to Unity.exe>" -projectPath <your project>`. Unity Hub keeps running in the background and starts the Editor with its own environment: quit it first, or start the Editor directly as above.

## Troubleshooting

- `<script> is not digitally signed` or `<script> cannot be loaded because running scripts is disabled on this system`: allow scripts for the current PowerShell session with `Set-ExecutionPolicy Bypass -Scope Process`, see [Execution Policies](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_execution_policies).
- `Can't detect ROS2 version. Source your ros2 distro first.`: source ROS 2 (step 1) before `pull_repositories.ps1`.
- Errors about paths that are too long, or files that cannot be found deep in `build`: enable long paths, or clone into a shorter path (prerequisite 4).
- `Standalone: dumpbin was not found` in the build output: build in the Developer PowerShell for VS (step 1), otherwise the standalone asset misses DLLs.
- .NET cannot restore packages: add the nuget.org feed with `dotnet nuget add source --name nuget.org https://api.nuget.org/v3/index.json`.
- Unity and ROS 2 do not see each other, or the Unity Console shows errors: see [Troubleshooting](README.md#troubleshooting) in README.md.
