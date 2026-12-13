Ros2 For Unity
===============

[English](README.md) | **日本語**

Unity のシーンを、ブリッジなしで本物の ROS 2 ノードにするアセットです。[RobotecAI/ros2-for-unity](https://github.com/RobotecAI/ros2-for-unity) のフォークで、ROS 2 Jazzy と Android に対応させています。

## 対応環境

| ROS 2 | ブランチ | Ubuntu | Windows | Android |
|---|---|---|---|---|
| Jazzy | `jazzy` | 24.04 | 10 / 11（x64） | arm64-v8a（API 28 以上） |
| Humble | `humble` | 22.04 | 10 / 11（x64） | arm64-v8a（API 28 以上） |

Ubuntu 上の Unity 6（6000.0.51f1）で動作を確認しています。Windows 上の Unity と Android 実機は未確認です。

## クイックスタート

1. [Releases](https://github.com/ta9ma12/ros2-for-unity/releases) から zip をダウンロードします（例：`Ros2ForUnity_jazzy_standalone_ubuntu24.zip`）。
    - `standalone`：ROS 2 のインストール不要。Unity の起動前に ROS 2 を source しないでください。
    - `overlay`：サイズは小さいが、ROS 2 をインストールし、Unity の起動前に source する必要があります。
    - Android：[README-ANDROID.ja.md](README-ANDROID.ja.md) を参照。
2. Unity プロジェクトの `Assets` フォルダーに展開します（`Assets/Ros2ForUnity` ができます）。
3. シーンに空の GameObject を作り、`ROS2UnityComponent`・`ROS2TalkerExample`・`ROS2ListenerExample` を追加します。
4. Play を押します。Console にメッセージが出ます。ROS 2 の端末でも確認できます：
    ```bash
    ros2 topic echo /chatter std_msgs/msg/String
    ```

## スクリプトから使う

```c#
using ROS2;

ROS2UnityComponent ros2Unity = GetComponent<ROS2UnityComponent>();
if (ros2Unity.Ok()) {
    ROS2Node node = ros2Unity.CreateNode("my_unity_node");

    // パブリッシュ
    var pub = node.CreatePublisher<std_msgs.msg.String>("chatter");
    pub.Publish(new std_msgs.msg.String { Data = "Hello" });

    // サブスクライブ
    var sub = node.CreateSubscription<std_msgs.msg.String>(
        "chatter", msg => Debug.Log(msg.Data));
}
```

サービスは `Ros2ForUnity/Scripts` の `ROS2ServiceExample.cs` と `ROS2ClientExample.cs` を見てください。

## ビルド

カスタムメッセージを加えるには、アセットを自分でビルドします。

- [Ubuntu](README-UBUNTU.ja.md)
- [Windows](README-WINDOWS.ja.md)
- [Android](README-ANDROID.ja.md)

## カスタムメッセージ

リリース zip には標準メッセージ（`std_msgs`・`geometry_msgs`・`sensor_msgs`・`nav_msgs`・`tf2_msgs` など）が入っています。自作のメッセージを使うには：

1. `ros2_for_unity_custom_messages.repos` の `repositories:` の下に、メッセージパッケージを追加します。
    ```yaml
    repositories:
      src/ros2cs/custom_messages/my_msgs:
        type: git
        url: https://github.com/<you>/my_msgs.git
        version: main
    ```
    または、パッケージのフォルダーを `src/ros2cs/custom_messages/` にコピーします（`pull_repositories` で `src/ros2cs` ができたあと）。
2. 上のビルド手順のとおりにビルドします（`pull_repositories` → `build`）。
3. できた `install/asset/Ros2ForUnity` を、プロジェクトの古いものと置き換えます。
4. C# では標準メッセージと同じように使えます：`my_msgs.msg.MyMessage`。

## トラブルシューティング

- メッセージが届かない：Unity の環境と ROS 2 側で、`ROS_DOMAIN_ID` とネットワークを揃えてください。ROS 2 側を localhost に限定している場合（Humble は `ROS_LOCALHOST_ONLY=1`、Jazzy は `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST`）は、Unity にも同じ設定をしてください。
- `ROS2 version in 'ros2cs' metadata doesn't match currently sourced version`：overlay 版には、同じディストリビューションの ROS 2 の source が必要です。source した端末から Unity を起動してください（Unity Hub は自分の環境を持ち続けるので、先に終了しておきます）。
- `You should not source ROS2 in 'ros2-for-unity' standalone build`：ROS 2 を source せずに Unity を起動してください。

## ライセンス

Apache License 2.0（[LICENSE.AL2](LICENSE.AL2)）。zip に含まれるサードパーティーのソフトウェア：[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)（英語）。

ROS2 For Unity のオープンソース公開は、[TIER IV](https://tier4.jp) との協力によって実現しました。
