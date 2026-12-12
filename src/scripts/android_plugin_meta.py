"""Write Unity import settings (.meta) that keep the Android plugins and the plugins of other platforms apart.

With Unity's default import settings, a native plugin is used on any platform, Android included. Both
plugin sets have libraries with the same names, which would then collide in Android builds. So:

- Android plugins (default): Android only, for one CPU (ARM64 by default),
- other plugins (--exclude): any platform except Android, otherwise Unity's default settings.

GUIDs are derived from the plugin paths, so they stay the same from build to build.
"""

import argparse
import hashlib
import pathlib

HEADER = """\
fileFormatVersion: 2
guid: {guid}
PluginImporter:
  externalObjects: {{}}
  serializedVersion: 2
  iconMap: {{}}
  executionOrder: {{}}
  defineConstraints: []
  isPreloaded: 0
  isOverridable: 0
  isExplicitlyReferenced: 0
  validateReferences: 1
  platformData:
"""

FOOTER = """\
  userData:
  assetBundleName:
  assetBundleVariant:
"""

ANDROID_PLATFORM_DATA = """\
  - first:
      : Any
    second:
      enabled: 0
      settings:
        Exclude Android: 0
        Exclude Editor: 1
        Exclude Linux64: 1
        Exclude OSXUniversal: 1
        Exclude WebGL: 1
        Exclude Win: 1
        Exclude Win64: 1
  - first:
      Android: Android
    second:
      enabled: 1
      settings:
        CPU: {cpu}
  - first:
      Any:
    second:
      enabled: 0
      settings: {{}}
  - first:
      Editor: Editor
    second:
      enabled: 0
      settings:
        DefaultValueInitialized: true
"""

EXCLUDE_ANDROID_PLATFORM_DATA = """\
  - first:
      : Any
    second:
      enabled: 1
      settings:
        Exclude Android: 1
"""


def native_plugins(plugin_dir: pathlib.Path) -> list:
    # Unity takes versioned names of libraries (libfoo.so.1) for plugins as well
    return sorted(p for p in plugin_dir.iterdir() if p.is_file() and not p.name.endswith(".meta")
                  and (p.name.endswith(".so") or ".so." in p.name))


def plugin_guid(plugin: pathlib.Path) -> str:
    # The platform and CPU folders are part of the key, so same-named libraries of other platforms differ
    key = "ros2-for-unity/" + "/".join(plugin.absolute().parts[-3:])
    return hashlib.md5(key.encode("utf-8")).hexdigest()


def main():
    parser = argparse.ArgumentParser(description="Write .meta files for the native plugins in a folder.")
    parser.add_argument("plugin_dir", type=pathlib.Path, help="folder with the native libraries")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--cpu", default="ARM64", help="Android CPU of the plugins, default: ARM64")
    group.add_argument("--exclude", action="store_true",
                       help="keep the plugins out of Android builds, for plugins of other platforms")
    args = parser.parse_args()

    if args.exclude:
        platform_data = EXCLUDE_ANDROID_PLATFORM_DATA
        description = "any platform except Android"
    else:
        platform_data = ANDROID_PLATFORM_DATA.format(cpu=args.cpu)
        description = "Android ({})".format(args.cpu)

    plugins = native_plugins(args.plugin_dir)
    for plugin in plugins:
        meta = plugin.with_name(plugin.name + ".meta")
        meta.write_text(HEADER.format(guid=plugin_guid(plugin)) + platform_data + FOOTER)
    print("Wrote import settings, {}, for {} plugins in '{}'".format(description, len(plugins), args.plugin_dir))


if __name__ == "__main__":
    main()
