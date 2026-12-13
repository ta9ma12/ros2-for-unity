# ROS2 For Unity - Windows

[English](README-WINDOWS.md) | **日本語**

Windows 10 / 11（x64）でのアセットのビルド方法と、Windows で使うときの注意点です。概要とリリース zip については [README.ja.md](README.ja.md) を参照してください。

ビルドには、リリース zip と同じく、Windows 用の ROS 2 バイナリリリースとその pixi（conda-forge）環境を使います。Jazzy は `ros2-jazzy-20260128-windows-release-amd64.zip`、Humble は `ros2-humble-20260220-windows-release-amd64.zip` です。まっさらなマシンでのビルド手順は、すべて [`.github/workflows/build.yml`](.github/workflows/build.yml) で確認できます。

## ビルド

### 前提条件

1. Visual Studio 2022 と、そのワークロード `C++ によるデスクトップ開発`（Desktop development with C++）。
2. ROS 2 Jazzy または Humble。[Jazzy のインストールガイド](https://docs.ros.org/en/jazzy/Installation/Windows-Install-Binary.html) のとおり、バイナリリリースを pixi と一緒にインストールします。Humble の場合は、[ros2/ros2](https://github.com/ros2/ros2) の `humble` ブランチの `pixi.toml` と、Humble のバイナリリリースを使ってください。以下の例では、どちらも `C:\pixi_ws` にあり、ROS 2 は `C:\pixi_ws\ros2-windows` にあるものとします。git・CMake・colcon・vcstool も pixi 環境に入っています。
3. [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)。
4. 長いパス：ビルドでは深いパスができます。レジストリ `HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem` の値 `LongPathsEnabled` を `1` にするか、`C:\dev` のような短いパスに clone してください。

### 手順

1. `Developer PowerShell for VS 2022` を開き、pixi 環境を有効にして ROS 2 を source します。この端末でビルドしてください。
    ```powershell
    cd C:\pixi_ws
    pixi shell
    C:\pixi_ws\ros2-windows\local_setup.ps1
    ```
2. 使うディストリビューションのブランチを clone します。
    ```powershell
    $distro = "jazzy"   # または "humble"
    git clone -b $distro https://github.com/ta9ma12/ros2-for-unity.git C:\dev\ros2-for-unity
    cd C:\dev\ros2-for-unity
    ```
3. （任意）独自メッセージのリポジトリを `ros2_for_unity_custom_messages.repos` に書きます（[メッセージ](README.ja.md#メッセージ) を参照）。
4. ros2cs、メッセージのリポジトリ、独自メッセージを `src\ros2cs` に取り込みます。
    ```powershell
    .\pull_repositories.ps1
    ```
    すでにあるリポジトリは更新しません。新しい版を取り込むには、`src\ros2cs` を削除してからもう一度実行してください。
5. standalone 版か overlay 版でアセットをビルドします（[standalone と overlay](README.ja.md#standalone-と-overlay) を参照）。
    ```powershell
    .\build.ps1 -standalone   # standalone 版
    .\build.ps1               # overlay 版
    ```
    `-clean_install` を付けると、先に `install` ディレクトリを空にします。standalone 版と overlay 版を切り替えるときに使ってください。

    standalone 版のビルドでは、プラグインが必要とする ROS 2 以外の DLL もコピーします。pixi 環境の DLL（spdlog、{fmt}、OpenSSL など）と、見つかった中で最も新しい Visual C++ ランタイムです。これらは `dumpbin` で探すので、Developer PowerShell でビルドする必要があります。
6. アセットは `install\asset\Ros2ForUnity` にできます。このフォルダーを Unity プロジェクトの `Assets` フォルダーにコピーしてください。
7. （任意）`install\unity_package` に `.unitypackage` を作ります。Unity のライセンスが必要です。ライセンスが切れていると、スクリプトはエラーを出さずにパッケージを作りません。
    ```powershell
    .\create_unity_package.ps1 -unity_path <Unity.exe のパス>
    ```

## アセットの使い方

- standalone 版：インストールは不要です。アセットに ROS 2 の DLL と Visual C++ ランタイムが入っています。ROS 2 を source していない環境から Unity を起動してください。
- overlay 版：pixi 環境を有効にして ROS 2 を source した端末（上の手順 1）から Unity を起動する必要があります。たとえば `& "<Unity.exe のパス>" -projectPath <プロジェクト>` です。Unity Hub はバックグラウンドで動き続け、自分の環境で Editor を起動します。先に Unity Hub を終了するか、上のように Editor を直接起動してください。

## トラブルシューティング

- `<スクリプト> is not digitally signed` や `<スクリプト> cannot be loaded because running scripts is disabled on this system`：`Set-ExecutionPolicy Bypass -Scope Process` で、今の PowerShell セッションだけスクリプトの実行を許可してください（[実行ポリシー](https://learn.microsoft.com/ja-jp/powershell/module/microsoft.powershell.core/about/about_execution_policies) を参照）。
- `Can't detect ROS2 version. Source your ros2 distro first.`：`pull_repositories.ps1` の前に ROS 2 を source してください（手順 1）。
- パスが長すぎるというエラーや、`build` の深いところのファイルが見つからないというエラー：長いパスを有効にするか、もっと短いパスに clone してください（前提条件 4）。
- ビルドの出力に `Standalone: dumpbin was not found` と出る：Developer PowerShell for VS でビルドしてください（手順 1）。そうしないと standalone 版のアセットに DLL が欠けます。
- .NET がパッケージを復元できない：`dotnet nuget add source --name nuget.org https://api.nuget.org/v3/index.json` で nuget.org のフィードを追加してください。
- Unity と ROS 2 がお互いを見つけられない、または Unity の Console にエラーが出る：README.ja.md の [トラブルシューティング](README.ja.md#トラブルシューティング) を参照してください。
