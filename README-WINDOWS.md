# Build on Windows

**English** | [日本語](README-WINDOWS.ja.md) · [Back to README](README.md)

Windows 10 / 11 (x64), for Jazzy and Humble.

## 1. Install the tools

- Visual Studio 2022 with `Desktop development with C++`
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- ROS 2 binary release with pixi, as in the [ROS 2 installation guide](https://docs.ros.org/en/jazzy/Installation/Windows-Install-Binary.html), into `C:\pixi_ws` (for Humble, use the `pixi.toml` of the `humble` branch of [ros2/ros2](https://github.com/ros2/ros2) and the Humble release). The release zips use `ros2-jazzy-20260128` and `ros2-humble-20260220`.
- Long paths enabled (`LongPathsEnabled` = `1` in `HKLM\SYSTEM\CurrentControlSet\Control\FileSystem`), or keep the clone in a short path like `C:\dev`.

## 2. Build

In `Developer PowerShell for VS 2022`:

```powershell
cd C:\pixi_ws
pixi shell
. C:\pixi_ws\ros2-windows\local_setup.ps1

$distro = "jazzy"   # or "humble"
git clone -b $distro https://github.com/ta9ma12/ros2-for-unity.git C:\dev\ros2-for-unity
cd C:\dev\ros2-for-unity

.\pull_repositories.ps1     # downloads ros2cs and the messages into src\ros2cs
.\build.ps1 -standalone     # or .\build.ps1 for overlay
```

The asset is in `install\asset\Ros2ForUnity`. Copy it into your project's `Assets` folder.

- Custom messages: add them before `pull_repositories.ps1`, see [Custom messages](README.md#custom-messages).
- `pull_repositories.ps1` does not update what is already in `src\ros2cs`. To get newer versions, delete `src\ros2cs` and run it again.
- Add `-clean_install` to `build.ps1` when you switch between standalone and overlay.
- Scripts refused (`not digitally signed`): run `Set-ExecutionPolicy Bypass -Scope Process` first.

## Overlay asset

Start Unity from the terminal of step 2 (pixi shell, ROS 2 sourced), e.g. `& "<path to Unity.exe>" -projectPath <your project>`. Quit Unity Hub first.
