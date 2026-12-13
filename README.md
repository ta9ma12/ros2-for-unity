Ros2 For Unity
===============

**English** | [日本語](README.ja.md)

Unity asset that makes your scene a real ROS 2 node (no bridge). This is a fork of [RobotecAI/ros2-for-unity](https://github.com/RobotecAI/ros2-for-unity) that adds ROS 2 Jazzy and Android.

## Supported

| ROS 2 | Branch | Ubuntu | Windows | Android |
|---|---|---|---|---|
| Jazzy | `jazzy` | 24.04 | 10 / 11 (x64) | arm64-v8a (API 28+) |
| Humble | `humble` | 22.04 | 10 / 11 (x64) | arm64-v8a (API 28+) |

Tested with Unity 6 (6000.0.51f1) on Ubuntu. Unity on Windows and Android devices are not tested yet.

## Quick start

1. Download a zip from [Releases](https://github.com/ta9ma12/ros2-for-unity/releases), e.g. `Ros2ForUnity_jazzy_standalone_ubuntu24.zip`.
    - `standalone`: no ROS 2 installation needed. Do not source ROS 2 before starting Unity.
    - `overlay`: smaller, but ROS 2 must be installed and sourced before starting Unity.
    - Android: see [README-ANDROID.md](README-ANDROID.md).
2. Unzip it into your Unity project's `Assets` folder (you get `Assets/Ros2ForUnity`).
3. In a scene, create an empty GameObject and add `ROS2UnityComponent`, `ROS2TalkerExample` and `ROS2ListenerExample` to it.
4. Press Play. The Console shows the messages, and a ROS 2 terminal shows them too:
    ```bash
    ros2 topic echo /chatter std_msgs/msg/String
    ```

## Use in your scripts

```c#
using ROS2;

ROS2UnityComponent ros2Unity = GetComponent<ROS2UnityComponent>();
if (ros2Unity.Ok()) {
    ROS2Node node = ros2Unity.CreateNode("my_unity_node");

    // publish
    var pub = node.CreatePublisher<std_msgs.msg.String>("chatter");
    pub.Publish(new std_msgs.msg.String { Data = "Hello" });

    // subscribe
    var sub = node.CreateSubscription<std_msgs.msg.String>(
        "chatter", msg => Debug.Log(msg.Data));
}
```

Services: see `ROS2ServiceExample.cs` and `ROS2ClientExample.cs` in `Ros2ForUnity/Scripts`.

## Build

Build the asset yourself to add custom messages:

- [Ubuntu](README-UBUNTU.md)
- [Windows](README-WINDOWS.md)
- [Android](README-ANDROID.md)

## Custom messages

The release zips contain the standard messages (`std_msgs`, `geometry_msgs`, `sensor_msgs`, `nav_msgs`, `tf2_msgs` and more). To use your own:

1. Add your message package under `repositories:` in `ros2_for_unity_custom_messages.repos`:
    ```yaml
    repositories:
      src/ros2cs/custom_messages/my_msgs:
        type: git
        url: https://github.com/<you>/my_msgs.git
        version: main
    ```
    Or copy the package folder into `src/ros2cs/custom_messages/` (after `pull_repositories` has created `src/ros2cs`).
2. Build the asset as in the build instructions above (`pull_repositories`, then `build`).
3. Copy the new `install/asset/Ros2ForUnity` into your project, replacing the old one.
4. Use the messages in C# like the standard ones: `my_msgs.msg.MyMessage`.

## Troubleshooting

- Nothing arrives: use the same `ROS_DOMAIN_ID` in Unity's environment and in ROS 2, and the same network. If ROS 2 is limited to localhost (`ROS_LOCALHOST_ONLY=1` for Humble, `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST` for Jazzy), set it for Unity too.
- `ROS2 version in 'ros2cs' metadata doesn't match currently sourced version`: an overlay asset needs ROS 2 of the same distribution sourced. Start Unity from a terminal where it is sourced (quit Unity Hub first, it keeps its own environment).
- `You should not source ROS2 in 'ros2-for-unity' standalone build`: start Unity without ROS 2 sourced.

## Licence

Apache License 2.0 ([LICENSE.AL2](LICENSE.AL2)). Third-party software in the zips: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The open-source release of ROS2 For Unity was made possible through cooperation with [TIER IV](https://tier4.jp).
