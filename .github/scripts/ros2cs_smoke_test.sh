#!/bin/bash
# The ros2cs talker publishes to the ros2 CLI, and the ros2 CLI to the ros2cs listener.
# Usage: ros2cs_smoke_test.sh <colcon install dir> [<plugin directory of a standalone asset>], with ROS 2
# sourced. With a plugin directory, the talker and the listener run with the libraries of that directory
# and nothing of ROS 2: in an environment with only HOME, PATH (/usr/bin:/bin), .NET, LD_LIBRARY_PATH (the
# plugin directory) and the discovery range of ROS 2
INSTALL=$(readlink -f "$1")
PLUGINS=${2:+$(readlink -f "$2")}
EXAMPLES=$INSTALL/lib/ros2cs_examples/dotnet
# The examples target .NET 6
export DOTNET_ROLL_FORWARD=Major
DOTNET=$(command -v dotnet)
DOTNET_HOME=${DOTNET_ROOT:-$(dirname "$(readlink -f "$DOTNET")")}
source "$INSTALL/setup.bash"

# Runs a ros2cs example in place of the (background) shell, so that it can be stopped with kill
ros2cs() {
    if [ -z "$PLUGINS" ]; then
        exec dotnet "$EXAMPLES/$1.dll"
    fi
    exec env -i HOME="$HOME" PATH=/usr/bin:/bin DOTNET_ROOT="$DOTNET_HOME" DOTNET_ROLL_FORWARD=Major \
        LD_LIBRARY_PATH="$PLUGINS" \
        ${ROS_LOCALHOST_ONLY:+ROS_LOCALHOST_ONLY=$ROS_LOCALHOST_ONLY} \
        ${ROS_AUTOMATIC_DISCOVERY_RANGE:+ROS_AUTOMATIC_DISCOVERY_RANGE=$ROS_AUTOMATIC_DISCOVERY_RANGE} \
        "$DOTNET" "$EXAMPLES/$1.dll"
}

ros2cs ros2cs_talker > talker.log 2>&1 &
TALKER=$!
timeout 60 ros2 topic echo --once /chatter std_msgs/msg/String > echo.log 2>&1
kill $TALKER; wait $TALKER 2>/dev/null

ros2cs ros2cs_listener > listener.log 2>&1 &
LISTENER=$!
sleep 5
timeout 60 ros2 topic pub -t 10 -r 2 /chatter std_msgs/msg/String "{data: from_ros2_cli}" > pub.log 2>&1
sleep 2
kill $LISTENER; wait $LISTENER 2>/dev/null

echo "--- ros2cs talker"; grep -v DEBUG talker.log | head -3
echo "--- ros2 topic echo"; cat echo.log
echo "--- ros2cs listener"; grep -v DEBUG listener.log | head -5
grep -q "Hello World: " echo.log && grep -q "I heard: \[from_ros2_cli\]" listener.log
