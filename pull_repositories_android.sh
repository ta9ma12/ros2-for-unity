#!/bin/bash

# Pulls what 'pull_repositories.sh' pulls, then the ROS 2 core packages that 'build_android.sh'
# cross-compiles for Android.

SCRIPT=$(readlink -f $0)
SCRIPTPATH=`dirname $SCRIPT`

cd "$SCRIPTPATH"
./pull_repositories.sh || exit 1

echo ""
echo "========================================="
echo "Pulling ros2cs Android dependencies:"
cd "$SCRIPTPATH/src/ros2cs"
./get_repos_android.sh
