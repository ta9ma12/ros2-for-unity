# ROS2 For Unity - Ubuntu

[English](README-UBUNTU.md) | **日本語**

Ubuntu でのアセットのビルド方法と、Ubuntu で使うときの注意点です。概要とリリース zip については [README.ja.md](README.ja.md) を参照してください。

| ROS 2 | ブランチ | Ubuntu |
|---|---|---|
| Jazzy | `jazzy` | 24.04 |
| Humble | `humble` | 22.04 |

## ビルド

### 前提条件

1. ROS 2 Jazzy または Humble。ROS 2 のインストールガイド（[Jazzy](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html)、[Humble](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html)）のとおり Debian パッケージでインストールし、`ros-<distro>-desktop` と `ros-dev-tools` を入れてください。
2. そのほかのツール：.NET 8 SDK と、standalone 版のビルドに使う `patchelf`。
    ```bash
    sudo apt install dotnet-sdk-8.0 patchelf
    ```
3. （任意）Cyclone DDS。standalone 版のリリース zip には、Fast DDS と並んで入っています。
    ```bash
    sudo apt install ros-jazzy-rmw-cyclonedds-cpp   # または ros-humble-rmw-cyclonedds-cpp
    ```

### 手順

1. 使うディストリビューションのブランチを clone し、ROS 2 を source します。ビルドに使う端末を新しく開くたびに source してください。
    ```bash
    DISTRO=jazzy   # または humble
    git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
    source /opt/ros/$DISTRO/setup.bash
    cd ~/ros2-for-unity
    ```
2. （任意）独自メッセージのリポジトリを `ros2_for_unity_custom_messages.repos` に書きます（[メッセージ](README.ja.md#メッセージ) を参照）。
3. ros2cs、メッセージのリポジトリ、独自メッセージを `src/ros2cs` に取り込みます。
    ```bash
    ./pull_repositories.sh
    ```
    すでにあるリポジトリは更新しません。新しい版を取り込むには、`src/ros2cs` を削除してからもう一度実行してください。
4. standalone 版か overlay 版でアセットをビルドします（[standalone と overlay](README.ja.md#standalone-と-overlay) を参照）。
    ```bash
    ./build.sh --standalone   # standalone 版
    ./build.sh                # overlay 版
    ```
    `--clean-install` を付けると、先に `install` ディレクトリを空にします。standalone 版と overlay 版を切り替えるときに使ってください。
5. アセットは `install/asset/Ros2ForUnity` にできます。このフォルダーを Unity プロジェクトの `Assets` フォルダーにコピーしてください。
6. （任意）`install/unity_package` に `.unitypackage` を作ります。Unity のライセンスが必要です。
    ```bash
    ./create_unity_package.sh -u <Unity Editor の実行ファイルのパス>
    ```

## アセットの使い方

- standalone 版：ROS 2 を source していない環境から Unity を起動してください。
- overlay 版：同じ ROS 2 ディストリビューションを source した環境から Unity を起動する必要があります。たとえば `source /opt/ros/jazzy/setup.bash` を実行した端末から起動します。デスクトップから起動する場合は、`source` の行を `~/.profile` に追加し、ログインし直してください。
- Unity Hub は一度起動するとバックグラウンドで動き続け、自分が起動されたときの環境で Editor を起動します。Editor に ROS 2 の環境が渡らない場合は、Unity Hub を終了して ROS 2 を source した端末から起動し直すか、Editor を直接起動してください：`<Unity Editor の実行ファイルのパス> -projectPath <プロジェクト>`。

## トラブルシューティング

- `Can't detect ROS2 version. Source your ros2 distro first.`：`pull_repositories.sh` の前に ROS 2 を source してください。
- `Patchelf missing. Standalone build requires patchelf.`：`sudo apt install patchelf` を実行してください。
- `Pull repositories with 'pull_repositories.sh' first.`：`build.sh` の前に `pull_repositories.sh` を実行してください。
- Unity と ROS 2 がお互いを見つけられない、または Unity の Console にエラーが出る：README.ja.md の [トラブルシューティング](README.ja.md#トラブルシューティング) を参照してください。
