# ROS2 For Unity - Android

[English](README-ANDROID.md) | **日本語**

Android アプリ（`arm64-v8a`）でのアセットの使い方と、Android 用プラグインを Ubuntu でビルドする方法です。概要は [README.ja.md](README.ja.md) を参照してください。

Android 用プラグインには、Android NDK でクロスコンパイルした ros2cs と ROS 2 のコアライブラリが入っています。常に standalone なので、端末に ROS 2 のインストールは不要です。ミドルウェアは Fast DDS（`rmw_fastrtps_cpp`）です。

| ROS 2 | ブランチ | Android |
|---|---|---|
| Jazzy | `jazzy` | arm64-v8a、API レベル 28 以降 |
| Humble | `humble` | arm64-v8a、API レベル 28 以降 |

## リリースを使う

Android 用の zip には、Android に必要なものしか入っていません。Unity Editor はシーンを Editor 自身の OS 用のプラグインで動かすので、同じディストリビューションの、Editor の OS 用の standalone 版 zip も必要です。

1. [Releases](https://github.com/ta9ma12/ros2-for-unity/releases) から次の 2 つをダウンロードします。
    - `Ros2ForUnity_<distro>_standalone_android.zip`
    - 同じディストリビューションの、Unity Editor の OS 用の standalone 版 zip（例：`Ros2ForUnity_jazzy_standalone_ubuntu24.zip`）
2. standalone 版の zip をプロジェクトの `Assets` フォルダーに展開します。
3. その上に、同じ `Assets` フォルダーへ Android 用の zip を展開します。両方にあるファイルは同じものなので、上書きしてください。
4. [Unity プロジェクトの設定](#unity-プロジェクトの設定) のとおりにプロジェクトを設定します。

## Unity プロジェクトの設定

Android の `Player Settings` で次のように設定します。

* `Scripting Backend`：`IL2CPP`
* `Target Architectures`：`ARM64`
* `Minimum API Level`：28（リリース zip の API レベル、または自分でビルドしたときの `--api-level`）以降
* `Internet Access`：`Require`

## ビルド

Android 用プラグインは Ubuntu でビルドします。Android のビルドは Ubuntu のビルドの前提条件と手順を土台にしているので、まず [README-UBUNTU.ja.md](README-UBUNTU.ja.md) を確認してください。

### 前提条件

* Ubuntu のビルドに必要なものすべて（[README-UBUNTU.ja.md](README-UBUNTU.ja.md#前提条件) を参照）。
* Android NDK。たとえば Unity Editor の NDK を使えます。Unity Hub で Editor に `Android Build Support` を `Android SDK & NDK Tools` と一緒にインストールすると、NDK は `<Unity Editor のディレクトリ>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK` に入ります。リリース zip は NDK r27d（27.3.13750724）でビルドしています。

### 手順

1. 使うディストリビューションのブランチを clone し、ROS 2 を source します（[README-UBUNTU.ja.md](README-UBUNTU.ja.md#手順) と同じ）。
    ```bash
    DISTRO=jazzy   # または humble
    git clone -b $DISTRO https://github.com/ta9ma12/ros2-for-unity.git ~/ros2-for-unity
    source /opt/ros/$DISTRO/setup.bash
    cd ~/ros2-for-unity
    ```
2. （任意）独自メッセージのリポジトリを `ros2_for_unity_custom_messages.repos` に書きます（[メッセージ](README.ja.md#メッセージ) を参照）。
3. リポジトリを取り込みます。`pull_repositories.sh` が取り込むものに加えて、Android 用の ROS 2 コアのソースも `src/ros2cs/android/src` に取り込みます。
    ```bash
    ./pull_repositories_android.sh
    ```
4. （推奨）Linux 用の standalone 版プラグインをビルドします。Linux の Unity Editor はこれでシーンを動かします。これがないと、アセットは Android ビルドでしか動きません。
    ```bash
    ./build.sh --standalone
    ```
5. Android 用プラグインをビルドします。
    ```bash
    ./build_android.sh --ndk-path <Android NDK>
    ```
    * 例：`./build_android.sh --ndk-path ~/Unity/Hub/Editor/6000.0.51f1/Editor/Data/PlaybackEngines/AndroidPlayer/NDK`
    * `--api-level <API レベル>`：ビルド対象の Android API レベル。既定は 28。
    * `--clean-install`：デプロイの前に、Android のインストール先とアセット内の Android 用プラグインを削除します。
    * 初回は ROS 2 のコアをソースからビルドするので時間がかかります。Android のビルド結果は、Linux のビルドとは別の `build_android`・`install_android`・`log_android` に入ります。
6. アセットは `install/asset/Ros2ForUnity` にできます。このフォルダーを Unity プロジェクトの `Assets` フォルダーにコピーしてください。Android 関係の部分は次のとおりです。
    * `Plugins/Android/libs/arm64-v8a`：ネイティブライブラリ。Android の ARM64 だけで使う設定です。
    * `Resources`：メタデータファイル。Android の Player はここから読みます。
    * Linux 用プラグインもビルドした場合、それらは Android では使わない設定なので、同じ名前のライブラリがぶつかりません。
7. （任意）[README-UBUNTU.ja.md](README-UBUNTU.ja.md#手順) のとおり、`create_unity_package.sh` で `.unitypackage` を作ります。

## 注意点

* `build.sh --clean-install` は `install` ディレクトリ全体を削除するので、Android 用プラグインも消えます。そのあとで `build_android.sh` をもう一度実行してください。変更があった部分だけビルドします。
* プラグインには NDK の C++ ランタイム（`libc++_shared.so`）が入っています。プロジェクトのほかのプラグインにも入っていると、ビルドでファイルの重複が報告されます。どちらか 1 つだけ残してください。新しい NDK のものを残すのがおすすめです。
* 端末とほかの ROS 2 マシンは同じネットワークにいる必要があります。ROS 2 の探索は既定でマルチキャストを使います。Wi-Fi ネットワークによってはこれを遮断します。また Android 端末は、アプリが Wi-Fi マルチキャストロック（`WifiManager.MulticastLock`、`CHANGE_WIFI_MULTICAST_STATE` 権限が必要）を持っていないとマルチキャストを捨てることがあります。
* standalone 版と同様に、Android 用プラグインにもサードパーティーのライブラリが入っています（[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)、英語）。Android 向けにソースからビルドしたため、spdlog（MIT）、TinyXML-2（zlib）、NDK の LLVM C++ ランタイム `libc++_shared.so`（Apache-2.0 with LLVM exceptions）も含みます。
* このフォークでは、Android 用プラグインをまだ実機で確認していません。リリース zip のライブラリは、GitHub Actions で実機なしに検査しています。
