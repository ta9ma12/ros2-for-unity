#!/bin/bash
SCRIPT=$(readlink -f $0)
SCRIPTPATH=`dirname $SCRIPT`

display_usage() {
    echo "Usage: "
    echo ""
    echo "build_android.sh [--ndk-path <ANDROID_NDK>] [--api-level <API_LEVEL>] [--clean-install]"
    echo ""
    echo "Builds the Android (arm64-v8a) plugins and adds them to the asset in 'install/asset'."
    echo ""
    echo "Options:"
    echo "--ndk-path - Android NDK directory, default: ANDROID_NDK_HOME or ANDROID_NDK_ROOT."
    echo "             Unity's Android Build Support comes with one: <UNITY_EDITOR_DIR>/Editor/Data/PlaybackEngines/AndroidPlayer/NDK"
    echo "--api-level - Android API level the plugins are built for, default: 28."
    echo "              The Minimum API Level of the Unity project must not be lower."
    echo "--clean-install - removes the Android installation and the Android plugins of the asset before deploying"
}

OPTIONS=()
CLEAN_INSTALL=0

while [[ $# -gt 0 ]]; do
  key="$1"
  case $key in
    -p|--ndk-path)
      OPTIONS+=(--ndk-path "$2")
      shift # past argument
      shift # past value
      ;;
    -a|--api-level)
      OPTIONS+=(--api-level "$2")
      shift # past argument
      shift # past value
      ;;
    -c|--clean-install)
      CLEAN_INSTALL=1
      shift # past argument
      ;;
    -h|--help)
      display_usage
      exit 0
      ;;
    *)    # unknown option
      echo "Unknown option: $key"
      display_usage
      exit 1
      ;;
  esac
done

if [ ! -d "$SCRIPTPATH/src/ros2cs/android/src" ]; then
    echo "Pull repositories with 'pull_repositories_android.sh' first."
    exit 1
fi

ASSET_DIR="$SCRIPTPATH/install/asset/Ros2ForUnity"

if [ $CLEAN_INSTALL == 1 ]; then
    echo "Cleaning Android installation..."
    rm -rf "$SCRIPTPATH/install_android" "$ASSET_DIR/Plugins/Android"
fi

# colcon works on the current directory
cd "$SCRIPTPATH"

# Android plugins always include the ROS2 libraries
python3 "$SCRIPTPATH/src/scripts/metadata_generator.py" --standalone

if "$SCRIPTPATH/src/ros2cs/build_android.sh" "${OPTIONS[@]}"; then
    mkdir -p "$SCRIPTPATH/install/asset" && cp -R "$SCRIPTPATH/src/Ros2ForUnity" "$SCRIPTPATH/install/asset/"
    "$SCRIPTPATH/deploy_unity_plugins_android.sh" "$ASSET_DIR/Plugins/" || exit 1
    # Android players cannot read files of the asset, which stay inside the APK, so they read the metadata from Resources
    mkdir -p "$ASSET_DIR/Resources"
    cp "$SCRIPTPATH/src/Ros2ForUnity/metadata_ros2cs.xml" "$SCRIPTPATH/src/Ros2ForUnity/metadata_ros2_for_unity.xml" "$ASSET_DIR/Resources/"
else
    echo "Ros2cs Android build failed!"
    exit 1
fi
