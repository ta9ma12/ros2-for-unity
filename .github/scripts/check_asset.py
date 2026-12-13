"""Check the native plugins of a built asset, for the platform they are built for.

All platforms: each native library that the C# assemblies load by name is shipped (or, for overlay
builds, found in the ROS 2 installation given with --extra-dir).

The libraries loaded at run time are those loaded by name, the RMW implementations, and the libraries
they need. Other shipped libraries, e.g. tf2_ros, which needs rclcpp, are listed but not checked.

- linux --standalone: each library loaded at run time resolves the libraries it needs (ldd) without
  the ROS 2 installation; each plugin has import settings that exclude Android.
- windows --standalone: each DLL loaded at run time imports only shipped DLLs and Windows system DLLs.
- android: each library is a 64-bit ARM shared object with 16 KB aligned load segments, whose SONAME is
  its file name (Unity packs the plugins into the APK by file name); each library it needs is shipped
  or is an NDK system library at the API level; each undefined (not weak) symbol is defined by the
  libraries it needs; each library has Android import settings; the metadata is in Resources.

Usage: check_asset.py {linux,windows,android} <asset dir (Ros2ForUnity)> [options]
"""

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

PLUGIN_DIRS = {"linux": "Plugins/Linux/x86_64", "windows": "Plugins/Windows/x86_64",
               "android": "Plugins/Android/libs/arm64-v8a"}
VC_RUNTIME = re.compile(r"^(msvcp140.*|vcruntime140.*|concrt140|vccorlib140)\.dll$")

parser = argparse.ArgumentParser()
parser.add_argument("platform", choices=PLUGIN_DIRS)
parser.add_argument("asset", type=Path)
parser.add_argument("--standalone", action="store_true")
parser.add_argument("--extra-dir", action="append", default=[], type=Path,
                    help="where the ROS 2 libraries of an overlay build are")
parser.add_argument("--ndk", type=Path)
parser.add_argument("--api", default="28")
args = parser.parse_args()

plugins = args.asset / PLUGIN_DIRS[args.platform]
errors = []


ENVIRONMENT = {**os.environ, "LC_ALL": "C"}


def run(*command, env=ENVIRONMENT):
    return subprocess.run([str(c) for c in command], check=True, capture_output=True, text=True, env=env).stdout


def file_name(name, suffix):
    if args.platform == "windows":
        return f"{name}{suffix}.dll"
    return f"lib{name}{suffix}.so"


def loaded_by_name():
    """LoadLibraryNoSuffix(x) loads lib x.so / x.dll, LoadLibrary(x) lib x_native.so / x_native.dll"""
    loaded = {file_name("rcl", ""), file_name("rcutils", ""), file_name("ros2cs", "_native"),
              file_name("rmw_fastrtps_cpp", "")}
    assemblies = sorted(args.asset.glob("Plugins/*_assembly.dll"))
    for assembly in assemblies:
        package = assembly.name[:-len("_assembly.dll")]
        strings = {m.decode("utf-16-le") for m in re.findall(rb"(?:[\x20-\x7e]\x00){3,}", assembly.read_bytes())}
        for string in strings:
            if string.startswith(package + "__rosidl_"):
                loaded.add(file_name(string, ""))
            elif string.startswith(package + "_") and "__rosidl_typesupport_" in string:
                loaded.add(file_name(string, "_native"))
    return loaded, len(assemblies)


def run_time_closure(shipped, needs):
    """The shipped libraries loaded at run time: loaded by name, RMW implementations, and what they need"""
    loaded, _ = loaded_by_name()
    loaded = {lib.lower() for lib in loaded}
    roots = {lib for lib in shipped if lib.lower() in loaded or "rmw_cyclonedds_cpp" in lib}
    closure, queue = set(), sorted(roots)
    while queue:
        lib = queue.pop()
        if lib not in closure:
            closure.add(lib)
            queue.extend(dep for dep in needs(lib) if dep in shipped)
    others = sorted(set(shipped) - closure)
    print(f"{len(closure)} libraries loaded at run time; {len(others)} other libraries, not checked:", others[:10])
    return closure


def check_loaded_by_name():
    loaded, assemblies = loaded_by_name()
    dirs = [plugins] + args.extra_dir
    missing = sorted(lib for lib in loaded if not any((d / lib).exists() for d in dirs))
    for lib in missing:
        errors.append(f"{lib}: loaded by name from C#, but not found in {', '.join(map(str, dirs))}")
    print(f"{assemblies} message assemblies, {len(loaded)} libraries loaded by name from C#, {len(missing)} missing")


def check_linux():
    libs = {p.name: p for p in plugins.iterdir()
            if (p.name.endswith(".so") or ".so." in p.name) and not p.name.endswith(".meta")}
    for name, lib in sorted(libs.items()):
        meta = lib.parent / (name + ".meta")
        if not meta.is_file() or "Exclude Android: 1" not in meta.read_text():
            errors.append(f"{name}: no import settings that exclude Android")
    print(f"{len(libs)} libraries")
    if args.standalone:
        def needs(name):
            return re.findall(r"\(NEEDED\)\s+Shared library: \[(.+?)\]", run("readelf", "-d", libs[name]))
        environment = {k: v for k, v in ENVIRONMENT.items() if k != "LD_LIBRARY_PATH"}
        for name in sorted(run_time_closure(libs, needs)):
            output = run("ldd", libs[name], env=environment)
            for line in output.splitlines():
                if "not found" in line or "/opt/ros/" in line:
                    errors.append(f"{name}: {line.strip()}")


def check_windows():
    import pefile
    system32 = Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32"
    dlls = {p.name.lower(): p for p in plugins.glob("*.dll")}
    print(f"{len(dlls)} DLLs")
    if not args.standalone:
        return
    imports, delayed, linkers = {}, set(), {}
    for name, path in dlls.items():
        pe = pefile.PE(str(path), fast_load=True)
        pe.parse_data_directories(directories=[pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_IMPORT"],
                                               pefile.DIRECTORY_ENTRY["IMAGE_DIRECTORY_ENTRY_DELAY_IMPORT"]])
        imports[name] = [e.dll.decode().lower() for e in getattr(pe, "DIRECTORY_ENTRY_IMPORT", [])]
        delayed.update(e.dll.decode().lower() for e in getattr(pe, "DIRECTORY_ENTRY_DELAY_IMPORT", []))
        linkers[name] = (pe.OPTIONAL_HEADER.MajorLinkerVersion, pe.OPTIONAL_HEADER.MinorLinkerVersion)
    # The Visual C++ runtime shipped has to be at least as new as the toolset (linker) of every DLL that
    # uses it: std::mutex of the toolsets from 14.40 crashes with an older msvcp140.dll
    if "msvcp140.dll" in dlls:
        runtime = pefile.PE(str(dlls["msvcp140.dll"]))
        info = runtime.VS_FIXEDFILEINFO[0]
        version = (info.FileVersionMS >> 16, info.FileVersionMS & 0xFFFF)
        users = {name: linkers[name] for name in dlls if any(VC_RUNTIME.match(dll) for dll in imports[name])}
        newer = sorted(name for name, linker in users.items() if linker > version)
        newest = max(users.values(), default=None)
        print(f"Visual C++ runtime {version[0]}.{version[1]}, newest toolset of the DLLs using it: {newest}")
        if newer:
            errors.append(f"msvcp140.dll {version[0]}.{version[1]} is older than the toolset of {len(newer)} DLLs,"
                          f" e.g. {[(name, users[name]) for name in newer[:3]]}")
    for name in sorted(run_time_closure(dlls, lambda n: imports[n])):
        for dll in imports[name]:
            system = dll.startswith(("api-ms-win-", "ext-ms-")) or (system32 / dll).exists()
            if dll not in dlls and (VC_RUNTIME.match(dll) or not system):
                errors.append(f"{name}: imports {dll}, which is not shipped")
    print(f"Delay-loaded DLLs that are not shipped, not checked: {sorted(delayed - dlls.keys())}")


def check_android():
    prebuilt = next((args.ndk / "toolchains" / "llvm" / "prebuilt").iterdir())
    readelf, nm = prebuilt / "bin" / "llvm-readelf", prebuilt / "bin" / "llvm-nm"
    system_dir = prebuilt / "sysroot" / "usr" / "lib" / "aarch64-linux-android" / args.api

    def symbols(lib, option):
        names = set()
        for line in run(nm, "-D", option, lib).splitlines():
            fields = line.split()
            if len(fields) >= 2:
                names.add((fields[-2], fields[-1].split("@")[0]))
        return names

    libs = {p.name: p for p in sorted(plugins.glob("*.so"))}
    # Some of them, such as libc++.so, are linker scripts
    system = {p.name: p for p in system_dir.glob("*.so") if p.open("rb").read(4) == b"\x7fELF"}
    needed, defined = {}, {}
    for name, path in libs.items():
        header = run(readelf, "-h", path)
        if "ELF64" not in header or "AArch64" not in header or "DYN" not in header:
            errors.append(f"{name}: not a 64-bit ARM shared object")
        for align in re.findall(r"^\s*LOAD\s.*\s(0x[0-9a-f]+)$", run(readelf, "-lW", path), re.M):
            if int(align, 16) < 0x4000:
                errors.append(f"{name}: load segment aligned to {align}, below 16 KB")
        dynamic = run(readelf, "-d", path)
        soname = re.findall(r"\(SONAME\)\s+Library soname: \[(.+?)\]", dynamic)
        if soname != [name]:
            errors.append(f"{name}: SONAME {soname}")
        needed[name] = re.findall(r"\(NEEDED\)\s+Shared library: \[(.+?)\]", dynamic)
        for lib in needed[name]:
            if lib not in libs and lib not in system:
                errors.append(f"{name}: needs {lib}, which is neither shipped nor an NDK system library")
        meta = path.parent / (name + ".meta")
        if not meta.is_file() or "Android: Android" not in meta.read_text():
            errors.append(f"{name}: no import settings for Android")
    for name, path in {**libs, **system}.items():
        defined[name] = {symbol for kind, symbol in symbols(path, "--defined-only")}
    for name in libs:
        # The dynamic linker looks symbols up in the libraries needed, breadth first
        scope, queue = set(), list(needed[name])
        while queue:
            lib = queue.pop(0)
            if lib not in scope and lib in defined:
                scope.add(lib)
                queue.extend(needed.get(lib, []))
        available = set().union(defined[name], *(defined[lib] for lib in scope))
        missing = sorted(symbol for kind, symbol in symbols(libs[name], "--undefined-only")
                         if kind == "U" and symbol not in available)
        if missing:
            errors.append(f"{name}: {len(missing)} undefined symbols, e.g. {missing[:3]}")
    for metadata in ("metadata_ros2cs.xml", "metadata_ros2_for_unity.xml"):
        if not (args.asset / "Resources" / metadata).is_file():
            errors.append(f"Resources/{metadata} is missing")
    print(f"{len(libs)} libraries; NDK system libraries needed:",
          sorted({lib for n in needed.values() for lib in n if lib in system}))


if not plugins.is_dir() or not any(plugins.iterdir()):
    sys.exit(f"No plugins in {plugins}")
{"linux": check_linux, "windows": check_windows, "android": check_android}[args.platform]()
check_loaded_by_name()
for error in errors[:200]:
    print("ERROR:", error)
print(f"{len(errors)} errors")
sys.exit(1 if errors else 0)
