# Ubuntu でビルドする

[English](README-UBUNTU.md) | **日本語** · [README に戻る](README.ja.md)

Jazzy は Ubuntu 24.04、Humble は Ubuntu 22.04 でビルドします。

## 1. ツールを入れる

- ROS 2（[Jazzy](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) / [Humble](https://docs.ros.org/en/humble/Installation/Ubuntu-Install-Debs.html)）：`ros-<distro>-desktop` と `ros-dev-tools`
- そのほか：
    ```bash
    sudo apt install dotnet-sdk-8.0 patchelf
    ```
- 任意：`ros-<distro>-rmw-cyclonedds-cpp`。standalone 版に CycloneDDS も入れたいときに入れます（リリース zip には入っています）。

## 2. ビルドする

```bash
DISTRO=jazzy   # または humble
git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
cd ~/ros2-for-unity
source /opt/ros/$DISTRO/setup.bash

./pull_repositories.sh      # ros2cs とメッセージを src/ros2cs にダウンロード
./build.sh --standalone     # overlay 版は ./build.sh
```

アセットは `install/asset/Ros2ForUnity` にできます。プロジェクトの `Assets` フォルダーにコピーしてください。

- カスタムメッセージ：`pull_repositories.sh` の前に追加します（[カスタムメッセージ](README.ja.md#カスタムメッセージ) を参照）。
- `pull_repositories.sh` は `src/ros2cs` にすでにあるものを更新しません。新しい版にするには `src/ros2cs` を削除してからもう一度実行します。
- standalone 版と overlay 版を切り替えるときは、`build.sh` に `--clean-install` を付けます。

## overlay 版を使うとき

ROS 2 を source した端末（`source /opt/ros/<distro>/setup.bash`）から Unity を起動します。先に Unity Hub を終了するか、`-projectPath <プロジェクト>` を付けて Editor を直接起動してください。
