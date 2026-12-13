Ros2 For Unity
===============

[English](README.md) | **日本語**

ROS2 For Unity は、Unity を ROS 2 にネイティブに接続するアセットです。シーンの中で本物の ROS 2 のノード・パブリッシャー・サブスクライバー・サービス・クライアントが、ROS 2 のミドルウェア（rcl と DDS）の上で動きます。ブリッジを挟まないので、次の利点があります。

- ブリッジ方式より通信量を多くさばけ、遅延もずっと小さい。
- Unity がほかの ROS 2 ノードと同じように振る舞う。`ros2 topic`、QoS 設定、ROS 2 の時刻がそのまま使える。
- 標準の ROS 2 メッセージはすべて同梱。独自メッセージも、普通の ROS 2 パッケージから生成できる。
- Unity 向けの補助機能つき：ノードを回す `MonoBehaviour`、初期化と終了処理、時計、座標変換、センサーの基底クラス。

このリポジトリは [RobotecAI/ros2-for-unity](https://github.com/RobotecAI/ros2-for-unity) のフォークで、次を追加しています。

- ROS 2 **Jazzy**（Ubuntu 24.04 と Windows）への対応（Humble にも引き続き対応）
- 両ディストリビューションの **Android**（arm64-v8a）用プラグイン
- 対応する全プラットフォームのリリース zip。GitHub Actions でビルドと検査をしています。

> [!NOTE]
> Robotec による上流プロジェクトのサポートは、Autoware の [AWSIM](https://github.com/tier4/AWSIM) 利用者向けに限られています。Robotec は Unity の代わりとして、ROS 2 との連携機能を持つ [Open 3D Engine (O3DE)](https://o3de.org/) を勧めています。このフォークは Robotec とは別に保守しています。

## 目次

- [対応プラットフォーム](#対応プラットフォーム)
- [クイックスタート](#クイックスタート)
- [standalone と overlay](#standalone-と-overlay)
- [スクリプトから ROS 2 を使う](#スクリプトから-ros-2-を使う)
- [メッセージ](#メッセージ)
- [ソースからのビルド](#ソースからのビルド)
- [トラブルシューティング](#トラブルシューティング)
- [ライセンス](#ライセンス)

## 対応プラットフォーム

| ROS 2 | ブランチ | Ubuntu | Windows | Android |
|---|---|---|---|---|
| Jazzy | `jazzy`（既定） | 24.04 | 10 / 11、x64 | arm64-v8a、API レベル 28 以降 |
| Humble | `humble` | 22.04 | 10 / 11、x64 | arm64-v8a、API レベル 28 以降 |

- ブランチごとに 1 つの ROS 2 ディストリビューションをビルドします。ソースからビルドするときは、使うディストリビューションのブランチを使ってください。
- Unity：このフォークは Unity 6（6000.0.51f1）で確認しています。上流プロジェクトは Unity 2020 以降に対応しています。
- 確認済みの範囲：全プラットフォームのリリース zip を GitHub Actions でビルド・検査しています。Ubuntu の zip は Unity Editor と Linux Player でも動かしました。Windows 上の Unity と Android 実機は、このフォークではまだ確認していません。各リリースで何を確認したかは、リリースノートに書いています。
- Foxy・Galactic・Ubuntu 20.04 には、[上流のリリース](https://github.com/RobotecAI/ros2-for-unity/releases)（1.3.0 まで）を使ってください。

## クイックスタート

1. [Releases](https://github.com/ta9ma12/ros2-for-unity/releases) から、使う ROS 2 ディストリビューションと OS に合った zip をダウンロードします。

   | ROS 2 | Ubuntu | Windows |
   |---|---|---|
   | Jazzy | `Ros2ForUnity_jazzy_standalone_ubuntu24.zip` | `Ros2ForUnity_jazzy_standalone_windows11.zip` |
   | Humble | `Ros2ForUnity_humble_standalone_ubuntu22.zip` | `Ros2ForUnity_humble_standalone_windows11.zip` |

   これらは ROS 2 のインストールが不要な standalone 版です。overlay 版の zip もあります（[standalone と overlay](#standalone-と-overlay) を参照）。Android は [README-ANDROID.ja.md](README-ANDROID.ja.md) を参照してください。
2. Unity プロジェクトの `Assets` フォルダーに展開し、`Assets/Ros2ForUnity` ができるようにします。
3. Unity を起動します。standalone 版の場合、Unity を起動する環境では ROS 2 を source しないでください。
4. サンプルを試します。シーンに空の GameObject を追加し、`ROS2UnityComponent`・`ROS2TalkerExample`・`ROS2ListenerExample` の 3 つのスクリプトを付けて、Play を押します。リスナーが受け取ったメッセージが Console に出ます。
5. ROS 2 側から確認します。ROS 2 を source した端末で `ros2 topic echo /chatter std_msgs/msg/String` を実行します。

届かない場合は [トラブルシューティング](#トラブルシューティング) を参照してください。

アセットを更新するときは、`Assets/Ros2ForUnity` を削除してから新しい zip を展開してください。

## standalone と overlay

| | standalone | overlay |
|---|---|---|
| 中身 | アセット、ROS 2 のライブラリ、それらが必要とするものすべて | アセットとメッセージだけ |
| マシン上の ROS 2 | 不要。Unity 用に source しない | 同じディストリビューションをインストールし、Unity の起動前に source する |
| zip | `Ros2ForUnity_<distro>_standalone_<system>.zip` | `Ros2ForUnity_<distro>_overlay_<system>.zip` |

マシンにインストールされた ROS 2 を Unity に使わせたい場合を除き、standalone 版を選んでください。Android 用プラグインは常に standalone です。

overlay 版では、ROS 2 を source した環境から Unity を起動する必要があります。

- Ubuntu：`source /opt/ros/<distro>/setup.bash` を実行した端末から Unity を起動します（[README-UBUNTU.ja.md](README-UBUNTU.ja.md#アセットの使い方) を参照）。
- Windows：ROS 2 バイナリリリースの pixi 環境を有効にし、その `local_setup.ps1` を実行した端末から Unity を起動します（[README-WINDOWS.ja.md](README-WINDOWS.ja.md#アセットの使い方) を参照）。

## スクリプトから ROS 2 を使う

**Ros2ForUnity を初期化する。** ROS 2 をラップするオブジェクトを、次のどちらかの方法で作ります。

- シーン内の GameObject に付ける `MonoBehaviour` の `ROS2UnityComponent`：
    ```c#
    using ROS2;
    ...
    // ROS2UnityComponent が別の GameObject にある場合は、そちらから取得する
    ROS2UnityComponent ros2Unity = GetComponent<ROS2UnityComponent>();
    ```
- または、どこでも作れる普通のクラスの `ROS2UnityCore`：
    ```c#
    using ROS2;
    ...
    ROS2UnityCore ros2Unity = new ROS2UnityCore();
    ```

**ノードを作る。** 先に Ros2ForUnity が初期化済みか確認します。

```c#
private ROS2Node ros2Node;
...
if (ros2Unity.Ok()) {
    ros2Node = ros2Unity.CreateNode("ROS2UnityListenerNode");
}
```

**メッセージをパブリッシュする：**

```c#
private IPublisher<std_msgs.msg.String> chatter_pub;
...
if (ros2Unity.Ok()) {
    chatter_pub = ros2Node.CreatePublisher<std_msgs.msg.String>("chatter");
}
...
std_msgs.msg.String msg = new std_msgs.msg.String();
msg.Data = "Hello Ros2ForUnity!";
chatter_pub.Publish(msg);
```

**トピックをサブスクライブする：**

```c#
private ISubscription<std_msgs.msg.String> chatter_sub;
...
if (ros2Unity.Ok()) {
    chatter_sub = ros2Node.CreateSubscription<std_msgs.msg.String>(
        "chatter", msg => Debug.Log("Unity listener heard: [" + msg.Data + "]"));
}
```

**サービスを提供する：**

```c#
public example_interfaces.srv.AddTwoInts_Response addTwoInts(example_interfaces.srv.AddTwoInts_Request msg)
{
    example_interfaces.srv.AddTwoInts_Response response = new example_interfaces.srv.AddTwoInts_Response();
    response.Sum = msg.A + msg.B;
    return response;
}
...
IService<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response> service =
    ros2Node.CreateService<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response>(
        "add_two_ints", addTwoInts);
```

**サービスを呼び出す：**

```c#
private IClient<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response> addTwoIntsClient;
...
addTwoIntsClient = ros2Node.CreateClient<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response>(
    "add_two_ints");

example_interfaces.srv.AddTwoInts_Request request = new example_interfaces.srv.AddTwoInts_Request();
request.A = 1;
request.B = 2;
var response = addTwoIntsClient.Call(request);

// 非同期で呼ぶ場合
Task<example_interfaces.srv.AddTwoInts_Response> asyncTask = addTwoIntsClient.CallAsync(request);
asyncTask.ContinueWith((task) => { Debug.Log("Got answer " + task.Result.Sum); });
```

### サンプル

アセットの `Ros2ForUnity/Scripts` にサンプルスクリプトがあります。どれも自分と同じ GameObject から `ROS2UnityComponent` を探すので、`ROS2UnityComponent` を付けた GameObject に追加してください。

- トピック：`ROS2TalkerExample` が `chatter` にパブリッシュし、`ROS2ListenerExample` がそれをサブスクライブします。`ros2 node list` や `ros2 topic echo /chatter std_msgs/msg/String` で確認できます。
- サービス：`ROS2ServiceExample` が `add_two_ints` を提供し、`ROS2ClientExample` がそれを呼び出します。

## メッセージ

リリース zip には次のメッセージパッケージが入っています：`action_msgs`、`actionlib_msgs`、`builtin_interfaces`、`composition_interfaces`、`diagnostic_msgs`、`example_interfaces`、`geometry_msgs`、`lifecycle_msgs`、`nav_msgs`、`rcl_interfaces`、`rosgraph_msgs`、`sensor_msgs`、`shape_msgs`、`statistics_msgs`、`std_msgs`、`std_srvs`、`stereo_msgs`、`test_msgs`、`tf2_msgs`、`trajectory_msgs`、`unique_identifier_msgs`、`visualization_msgs`。Jazzy 版にはさらに `service_msgs` と `type_description_interfaces` も入っています。

ほかのメッセージを使うには、メッセージパッケージを加えてアセットをソースからビルドします。

- リポジトリを `ros2_for_unity_custom_messages.repos` に書く（書き方はファイル内の例のとおり）。`pull_repositories` が `src/ros2cs/custom_messages` に取り込みます。または、
- `pull_repositories` で `src/ros2cs` ができたあと、パッケージを `src/ros2cs/custom_messages` に自分でコピーする。

## ソースからのビルド

独自メッセージを加える場合や、アセットやライブラリを変更する場合は、ソースからビルドします。

- [Ubuntu](README-UBUNTU.ja.md)
- [Windows](README-WINDOWS.ja.md)
- [Android](README-ANDROID.ja.md)（Ubuntu 上でビルド）

ビルドでは、アセットの土台の C# ライブラリ [ros2cs](https://github.com/ta9ma12/ros2cs) を `src/ros2cs` に取り込みます。取り込むのは `ros2cs.repos` に書かれたブランチで、このブランチと同じディストリビューションです。ros2cs にも独自の README がありますが、アセットのビルドにはこのリポジトリの README に従ってください。

## トラブルシューティング

**Unity と ROS 2 がお互いを見つけられない**

- Unity の環境と ROS 2 側で、同じ `ROS_DOMAIN_ID`（未設定なら 0）を使ってください。
- 探索を 1 台のマシン内に限定する場合は、両側で同じ設定にします。Humble では `ROS_LOCALHOST_ONLY=1`、Jazzy では `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST` です。
- 別のマシンと通信する場合は、同じネットワークにいて、ファイアウォールが DDS の通信を通す必要があります。Wi-Fi ネットワークによっては、探索に使うマルチキャストを遮断します。
- `ros2` CLI はデーモンを使っていて、ネットワークやディストリビューションを変えたあとに古い情報を持ち続けることがあります。`ros2 daemon stop` を実行してから再度試してください。

**Unity の Console に出るメッセージ**

- `No ROS environment sourced. You need to source your ROS2 ...`：overlay 版のアセットが、Unity の環境に ROS 2 を見つけられませんでした。ROS 2 を source した端末から Unity を起動してください。Unity Hub はバックグラウンドで動き続け、自分の環境で Editor を起動します。先に Unity Hub を終了するか、`-projectPath <プロジェクト>` を付けて Editor を直接起動してください。
- `You should not source ROS2 in 'ros2-for-unity' standalone build`：ROS 2 を source していない環境から Unity を起動してください。
- `ROS2 versions in 'ros2cs' and 'ros2-for-unity' metadata files are not the same` や `... doesn't match currently sourced version`：別のディストリビューションやビルドのファイルが混ざっているか、別のディストリビューションが source されています。`Assets/Ros2ForUnity` を削除して 1 つの zip を展開し直し、（overlay 版の場合は）その zip のディストリビューションを source してください。

ビルドの問題や OS ごとの注意点は、[Ubuntu](README-UBUNTU.ja.md#トラブルシューティング)・[Windows](README-WINDOWS.ja.md#トラブルシューティング)・[Android](README-ANDROID.ja.md#注意点) を参照してください。

## ライセンス

ROS2 For Unity のライセンスは Apache License 2.0 です（[LICENSE.AL2](LICENSE.AL2)、[NOTICE](NOTICE)）。zip にはサードパーティーのソフトウェアも含まれます。その一覧とライセンスは [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)（英語）にあります。

## 謝辞

ROS2 For Unity のオープンソース公開は、[TIER IV](https://tier4.jp) との協力によって実現しました。TIER IV の後押しと支援、そして要件のおかげで、移植性・安定性・コア構造・使いやすさが大きく向上しました。
