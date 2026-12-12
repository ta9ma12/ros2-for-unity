#!/bin/bash
# The ros2cs talker publishes to the ros2 CLI, and the ros2 CLI to the ros2cs listener.
# Usage: ros2cs_smoke_test.sh <colcon install dir>, with ROS 2 sourced
INSTALL=$(readlink -f "$1")
EXAMPLES=$INSTALL/lib/ros2cs_examples/dotnet
# The examples target .NET 6
export DOTNET_ROLL_FORWARD=Major
source "$INSTALL/setup.bash"

dotnet "$EXAMPLES/ros2cs_talker.dll" > talker.log 2>&1 &
TALKER=$!
timeout 60 ros2 topic echo --once /chatter std_msgs/msg/String > echo.log 2>&1
kill $TALKER; wait $TALKER 2>/dev/null

dotnet "$EXAMPLES/ros2cs_listener.dll" > listener.log 2>&1 &
LISTENER=$!
sleep 5
timeout 60 ros2 topic pub -t 10 -r 2 /chatter std_msgs/msg/String "{data: from_ros2_cli}" > pub.log 2>&1
sleep 2
kill $LISTENER; wait $LISTENER 2>/dev/null

echo "--- ros2cs talker"; grep -v DEBUG talker.log | head -3
echo "--- ros2 topic echo"; cat echo.log
echo "--- ros2cs listener"; grep -v DEBUG listener.log | head -5
grep -q "Hello World: " echo.log && grep -q "I heard: \[from_ros2_cli\]" listener.log
