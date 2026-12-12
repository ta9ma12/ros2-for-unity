#!/bin/bash

SCRIPT=$(readlink -f $0)
SCRIPTPATH=`dirname $SCRIPT`

if [ $# -eq 0 ] || [ $1 = "-h" ] || [ $1 = "--help" ]; then
  echo "Usage:"
  echo "deploy_unity_plugins_android.sh <PLUGINS_DIR>"
  echo ""
  echo "PLUGINS_DIR - Ros2ForUnity/Plugins folder."
  exit 1
fi

pluginDir=$1
installDir="$SCRIPTPATH/install_android"
androidDir="${pluginDir}/Android/libs/arm64-v8a"

if [ ! -d "$installDir/lib/dotnet" ]; then
  echo "Android build not found in '$installDir'. Build it with 'build_android.sh' first."
  exit 1
fi

mkdir -p "${androidDir}"
# C# assemblies do not depend on the platform, all platforms share them
find "$installDir/lib/dotnet/" -maxdepth 1 -not -name "*.pdb" -type f -exec cp {} "${pluginDir}" \;
# Native libraries, which Unity packs into the APK
find "$installDir/lib/" -maxdepth 1 -name "lib*.so" -not -name "*_python.so" \( -type f -o -type l \) -exec cp {} "${androidDir}" \;
# Vendor packages of Jazzy install their libraries to opt/<package>/lib
if [ -d "$installDir/opt" ]; then
  find "$installDir/opt/" -path "*/lib/lib*.so" \( -type f -o -type l \) -exec cp {} "${androidDir}" \;
fi
# Import settings: Android, ARM64 only
python3 "$SCRIPTPATH/src/scripts/android_plugin_meta.py" "${androidDir}"
