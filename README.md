Ros2 For Unity
===============

**English** | [日本語](README.ja.md)

ROS2 For Unity connects Unity to ROS 2 natively: your scenes run real ROS 2 nodes, publishers, subscribers, services and clients on the ROS 2 middleware (rcl and DDS). There is no bridge in between, so:

- throughput is higher and latency much lower than with bridging solutions,
- Unity behaves like any other ROS 2 node: `ros2 topic`, QoS settings and ROS 2 time work as usual,
- all standard ROS 2 messages are included, and custom messages are generated from ordinary ROS 2 packages,
- the asset brings helpers for Unity: a `MonoBehaviour` that spins the nodes, initialisation and shutdown, a clock, transformations and a sensor base class.

This repository is a fork of [RobotecAI/ros2-for-unity](https://github.com/RobotecAI/ros2-for-unity). It adds:

- ROS 2 **Jazzy** (Ubuntu 24.04 and Windows), next to Humble,
- **Android** (arm64-v8a) plugins for both distributions,
- release zips for every supported platform, built and checked by GitHub Actions.

> [!NOTE]
> Robotec supports the upstream project only for [AWSIM](https://github.com/tier4/AWSIM) users of Autoware, and recommends [Open 3D Engine (O3DE)](https://o3de.org/) with its ROS 2 integration as an alternative to Unity. This fork is maintained separately from Robotec.

## Contents

- [Supported platforms](#supported-platforms)
- [Quick start](#quick-start)
- [Standalone or overlay](#standalone-or-overlay)
- [Using ROS 2 in your scripts](#using-ros-2-in-your-scripts)
- [Messages](#messages)
- [Building from source](#building-from-source)
- [Troubleshooting](#troubleshooting)
- [Licence](#licence)

## Supported platforms

| ROS 2 | Branch | Ubuntu | Windows | Android |
|---|---|---|---|---|
| Jazzy | `jazzy` (default) | 24.04 | 10 / 11, x64 | arm64-v8a, API level 28 or later |
| Humble | `humble` | 22.04 | 10 / 11, x64 | arm64-v8a, API level 28 or later |

- Each branch builds one ROS 2 distribution. To build from source, use the branch of your distribution.
- Unity: this fork is tested with Unity 6 (6000.0.51f1). The upstream project supports Unity 2020 and later.
- What has been tested: GitHub Actions builds and checks the release zips of every platform, and the Ubuntu zips have been run in the Unity Editor and in Linux players. Unity on Windows and Android devices have not been tested by this fork yet. The release notes list the checks of each release.
- Foxy, Galactic and Ubuntu 20.04: use the [upstream releases](https://github.com/RobotecAI/ros2-for-unity/releases) (up to 1.3.0).

## Quick start

1. Download the zip for your ROS 2 distribution and system from [Releases](https://github.com/ta9ma12/ros2-for-unity/releases):

   | ROS 2 | Ubuntu | Windows |
   |---|---|---|
   | Jazzy | `Ros2ForUnity_jazzy_standalone_ubuntu24.zip` | `Ros2ForUnity_jazzy_standalone_windows11.zip` |
   | Humble | `Ros2ForUnity_humble_standalone_ubuntu22.zip` | `Ros2ForUnity_humble_standalone_windows11.zip` |

   These standalone zips need no ROS 2 installation. There are also overlay zips, see [Standalone or overlay](#standalone-or-overlay). For Android, see [README-ANDROID.md](README-ANDROID.md).
2. Unzip it into the `Assets` folder of your Unity project, so that you get `Assets/Ros2ForUnity`.
3. Start Unity. With a standalone zip, do not source ROS 2 in the environment Unity starts from.
4. Try the examples: add an empty GameObject to a scene, add the `ROS2UnityComponent`, `ROS2TalkerExample` and `ROS2ListenerExample` scripts to it, and press Play. The Console shows the messages that the listener hears.
5. Check from ROS 2: in a terminal with ROS 2 sourced, run `ros2 topic echo /chatter std_msgs/msg/String`.

If nothing arrives, see [Troubleshooting](#troubleshooting).

To update the asset, delete `Assets/Ros2ForUnity` and unzip the new zip.

## Standalone or overlay

| | standalone | overlay |
|---|---|---|
| Contains | the asset, the ROS 2 libraries and everything they need | the asset and the messages only |
| ROS 2 on the machine | not needed; do not source it for Unity | the same distribution must be installed and sourced before Unity starts |
| Zip | `Ros2ForUnity_<distro>_standalone_<system>.zip` | `Ros2ForUnity_<distro>_overlay_<system>.zip` |

Choose standalone unless you want Unity to use the ROS 2 installation of the machine. Android plugins are always standalone.

With an overlay zip, Unity has to start from an environment in which ROS 2 is sourced:

- Ubuntu: `source /opt/ros/<distro>/setup.bash`, then start Unity from that terminal (see [README-UBUNTU.md](README-UBUNTU.md#using-the-asset)).
- Windows: activate the pixi environment of the ROS 2 binary release and source its `local_setup.ps1`, then start Unity from that terminal (see [README-WINDOWS.md](README-WINDOWS.md#using-the-asset)).

## Using ROS 2 in your scripts

**Initialise Ros2ForUnity.** Create the object that wraps ROS 2, in one of two ways:

- `ROS2UnityComponent`, a `MonoBehaviour` attached to a GameObject in the scene:
    ```c#
    using ROS2;
    ...
    // If ROS2UnityComponent lives in another GameObject, get it from there.
    ROS2UnityComponent ros2Unity = GetComponent<ROS2UnityComponent>();
    ```
- or `ROS2UnityCore`, a plain class that you can create anywhere:
    ```c#
    using ROS2;
    ...
    ROS2UnityCore ros2Unity = new ROS2UnityCore();
    ```

**Create a node.** Check first that Ros2ForUnity is initialised:

```c#
private ROS2Node ros2Node;
...
if (ros2Unity.Ok()) {
    ros2Node = ros2Unity.CreateNode("ROS2UnityListenerNode");
}
```

**Publish messages:**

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

**Subscribe to a topic:**

```c#
private ISubscription<std_msgs.msg.String> chatter_sub;
...
if (ros2Unity.Ok()) {
    chatter_sub = ros2Node.CreateSubscription<std_msgs.msg.String>(
        "chatter", msg => Debug.Log("Unity listener heard: [" + msg.Data + "]"));
}
```

**Provide a service:**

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

**Call a service:**

```c#
private IClient<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response> addTwoIntsClient;
...
addTwoIntsClient = ros2Node.CreateClient<example_interfaces.srv.AddTwoInts_Request, example_interfaces.srv.AddTwoInts_Response>(
    "add_two_ints");

example_interfaces.srv.AddTwoInts_Request request = new example_interfaces.srv.AddTwoInts_Request();
request.A = 1;
request.B = 2;
var response = addTwoIntsClient.Call(request);

// or asynchronously
Task<example_interfaces.srv.AddTwoInts_Response> asyncTask = addTwoIntsClient.CallAsync(request);
asyncTask.ContinueWith((task) => { Debug.Log("Got answer " + task.Result.Sum); });
```

### Examples

The asset comes with example scripts in `Ros2ForUnity/Scripts`. Each of them looks for `ROS2UnityComponent` in its own GameObject, so add them to the GameObject that has `ROS2UnityComponent`:

- Topics: `ROS2TalkerExample` publishes on `chatter`, `ROS2ListenerExample` subscribes to it. Check with `ros2 node list` and `ros2 topic echo /chatter std_msgs/msg/String`.
- Services: `ROS2ServiceExample` provides `add_two_ints`, `ROS2ClientExample` calls it.

## Messages

The release zips contain these message packages: `action_msgs`, `actionlib_msgs`, `builtin_interfaces`, `composition_interfaces`, `diagnostic_msgs`, `example_interfaces`, `geometry_msgs`, `lifecycle_msgs`, `nav_msgs`, `rcl_interfaces`, `rosgraph_msgs`, `sensor_msgs`, `shape_msgs`, `statistics_msgs`, `std_msgs`, `std_srvs`, `stereo_msgs`, `test_msgs`, `tf2_msgs`, `trajectory_msgs`, `unique_identifier_msgs`, `visualization_msgs`, and for Jazzy also `service_msgs` and `type_description_interfaces`.

For other messages, build the asset from source with your message packages:

- list their repositories in `ros2_for_unity_custom_messages.repos` (the file shows the format), which `pull_repositories` imports into `src/ros2cs/custom_messages`, or
- copy the packages into `src/ros2cs/custom_messages` yourself, after `pull_repositories` has created `src/ros2cs`.

## Building from source

Build from source to add your own messages, or to change the asset or the libraries.

- [Ubuntu](README-UBUNTU.md)
- [Windows](README-WINDOWS.md)
- [Android](README-ANDROID.md) (built on Ubuntu)

The build imports [ros2cs](https://github.com/ta9ma12/ros2cs), the C# library under the asset, into `src/ros2cs`: the branch that `ros2cs.repos` names, the same distribution as this branch. ros2cs has READMEs of its own, but to build the asset, follow the ones of this repository.

## Troubleshooting

**Unity and ROS 2 do not see each other**

- Use the same `ROS_DOMAIN_ID` (0 if unset) in Unity's environment and on the ROS 2 side.
- If you limit discovery to one machine, do it on both sides: `ROS_LOCALHOST_ONLY=1` for Humble, `ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST` for Jazzy.
- Between machines, they must be in the same network, and the firewall must let DDS traffic through. Some Wi-Fi networks filter the multicast that discovery uses.
- The `ros2` CLI keeps a daemon that can hold stale information after network or distribution changes: run `ros2 daemon stop` and try again.

**Messages in the Unity Console**

- `No ROS environment sourced. You need to source your ROS2 ...`: an overlay asset found no ROS 2 in Unity's environment. Start Unity from a terminal in which ROS 2 is sourced. Unity Hub keeps running in the background and starts the Editor with its own environment, so quit Unity Hub first, or start the Editor directly with `-projectPath <your project>`.
- `You should not source ROS2 in 'ros2-for-unity' standalone build`: start Unity from an environment in which ROS 2 is not sourced.
- `ROS2 versions in 'ros2cs' and 'ros2-for-unity' metadata files are not the same` or `... doesn't match currently sourced version`: files of different distributions or builds are mixed, or another distribution is sourced. Delete `Assets/Ros2ForUnity`, unzip one zip again, and source the distribution of that zip (overlay only).

For build problems and OS-specific remarks, see [Ubuntu](README-UBUNTU.md#troubleshooting), [Windows](README-WINDOWS.md#troubleshooting) and [Android](README-ANDROID.md#remarks).

## Licence

ROS2 For Unity is licensed under the Apache License 2.0, see [LICENSE.AL2](LICENSE.AL2) and [NOTICE](NOTICE). The zips also contain third-party software, listed with its licences in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Acknowledgements

Open-source release of ROS2 For Unity was made possible through cooperation with [TIER IV](https://tier4.jp). Thanks to encouragement, support and requirements driven by TIER IV the project was significantly improved in terms of portability, stability, core structure and user-friendliness.
