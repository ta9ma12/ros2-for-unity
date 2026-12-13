# Windows でビルドする

[English](README-WINDOWS.md) | **日本語** · [README に戻る](README.ja.md)

Windows 10 / 11（x64）で、Jazzy と Humble をビルドできます。

## 1. ツールを入れる

- Visual Studio 2022 と `C++ によるデスクトップ開発`（Desktop development with C++）
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- ROS 2 のバイナリリリースを pixi と一緒に、[ROS 2 のインストールガイド](https://docs.ros.org/en/jazzy/Installation/Windows-Install-Binary.html) のとおり `C:\pixi_ws` に入れます（Humble は [ros2/ros2](https://github.com/ros2/ros2) の `humble` ブランチの `pixi.toml` と Humble のリリースを使います）。リリース zip は `ros2-jazzy-20260128` と `ros2-humble-20260220` を使っています。
- 長いパスを有効にする（`HKLM\SYSTEM\CurrentControlSet\Control\FileSystem` の `LongPathsEnabled` を `1`）か、`C:\dev` のような短いパスに clone します。

## 2. ビルドする

`Developer PowerShell for VS 2022` で：

```powershell
cd C:\pixi_ws
pixi shell
. C:\pixi_ws\ros2-windows\local_setup.ps1

$distro = "jazzy"   # または "humble"
git clone -b $distro https://github.com/ta9ma12/ros2-for-unity.git C:\dev\ros2-for-unity
cd C:\dev\ros2-for-unity

.\pull_repositories.ps1     # ros2cs とメッセージを src\ros2cs にダウンロード
.\build.ps1 -standalone     # overlay 版は .\build.ps1
```

アセットは `install\asset\Ros2ForUnity` にできます。プロジェクトの `Assets` フォルダーにコピーしてください。

- カスタムメッセージ：`pull_repositories.ps1` の前に追加します（[カスタムメッセージ](README.ja.md#カスタムメッセージ) を参照）。
- `pull_repositories.ps1` は `src\ros2cs` にすでにあるものを更新しません。新しい版にするには `src\ros2cs` を削除してからもう一度実行します。
- standalone 版と overlay 版を切り替えるときは、`build.ps1` に `-clean_install` を付けます。
- スクリプトが実行できない（`not digitally signed`）ときは、先に `Set-ExecutionPolicy Bypass -Scope Process` を実行します。

## overlay 版を使うとき

手順 2 の端末（pixi shell で ROS 2 を source したもの）から Unity を起動します。例：`& "<Unity.exe のパス>" -projectPath <プロジェクト>`。先に Unity Hub を終了してください。
