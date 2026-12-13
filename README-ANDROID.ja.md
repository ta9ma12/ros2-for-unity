# Android

[English](README-ANDROID.md) | **日本語** · [README に戻る](README.ja.md)

Jazzy と Humble の Android（arm64-v8a、API 28 以上）に対応しています。Android 用プラグインは常に standalone で、Fast DDS を使います。

## リリースを使う

Editor はシーンを Editor 自身の OS 用のプラグインで動かすので、同じディストリビューションの zip が 2 つ必要です。

1. Editor の OS 用の standalone 版 zip を `Assets` に展開します（例：`Ros2ForUnity_jazzy_standalone_ubuntu24.zip`）。
2. `Ros2ForUnity_jazzy_standalone_android.zip` も `Assets` に展開します。両方にあるファイルは上書きします。
3. Android の `Player Settings` で次のように設定します。
    - `Scripting Backend`：`IL2CPP`
    - `Target Architectures`：`ARM64`
    - `Minimum API Level`：28 以上
    - `Internet Access`：`Require`

## ビルドする

Ubuntu で、[README-UBUNTU.ja.md](README-UBUNTU.ja.md#1-ツールを入れる) のツールに加えて Android NDK を用意します（例：Unity Hub で Editor に `Android Build Support` を `Android SDK & NDK Tools` と一緒に追加。リリース zip は NDK r27d を使っています）。

```bash
DISTRO=jazzy   # または humble
git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
cd ~/ros2-for-unity
source /opt/ros/$DISTRO/setup.bash

./pull_repositories_android.sh   # Android 用の ROS 2 ソースもダウンロード
./build.sh --standalone          # Editor 用の Linux プラグイン
./build_android.sh --ndk-path ~/Unity/Hub/Editor/<version>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK
```

アセット（Linux 用と Android 用のプラグイン）は `install/asset/Ros2ForUnity` にできます。プロジェクトの `Assets` フォルダーにコピーしてください。

- 初回の Android ビルドは、ROS 2 のコアをソースからビルドするので時間がかかります。
- `--api-level <n>` で API レベルを変えられます（既定は 28）。
- `build.sh --clean-install` は Android 用プラグインも消します。そのあとで `build_android.sh` をもう一度実行してください。

## 注意

- 端末はほかの ROS 2 マシンと同じネットワークにつなぎます。Wi-Fi によっては ROS 2 の探索に使うマルチキャストが遮断されます。Android ではアプリに Wi-Fi マルチキャストロック（`WifiManager.MulticastLock`）が必要な場合もあります。
- ほかのプラグインにも `libc++_shared.so` が入っている場合は、1 つだけ（新しい NDK のもの）残します。
- 実機ではまだ確認していません。
