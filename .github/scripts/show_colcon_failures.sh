#!/bin/bash
# Shows the environment colcon built the failed packages in: the packages whose environment it
# sourced and the PYTHONPATH, AMENT_PREFIX_PATH and CMAKE_PREFIX_PATH the build got, then the
# PYTHONPATH that the workspace packages add and the one their setup script gives.
# Usage: show_colcon_failures.sh <build base> <install base>

BUILD_BASE=$1
INSTALL_BASE=$2

for rc in "$BUILD_BASE"/*/colcon_build.rc; do
  [ -f "$rc" ] || continue
  [ "$(cat "$rc")" = 0 ] && continue
  dir=$(dirname "$rc")
  echo "== $(basename "$dir"): return code $(cat "$rc")"
  echo "colcon files: $(ls "$dir" | grep -i colcon | tr '\n' ' ')"
  for prefix in "$dir"/colcon_command_prefix_*; do
    case "$prefix" in *.env) continue ;; esac
    [ -f "$prefix" ] || continue
    echo "sourced by $(basename "$prefix"): $(grep -o 'share/[^/]*/package\.[a-z]*' "$prefix" | cut -d/ -f2 | sort -u | tr '\n' ' ')"
    grep -E '^(PYTHONPATH|AMENT_PREFIX_PATH|CMAKE_PREFIX_PATH)=' "$prefix.env" 2>/dev/null
  done
done

echo "== PYTHONPATH hooks in $INSTALL_BASE"
grep -H . "$INSTALL_BASE"/share/*/environment/pythonpath.dsv "$INSTALL_BASE"/share/*/hook/pythonpath.dsv 2>/dev/null
echo "== Python package directories in $INSTALL_BASE"
ls -d "$INSTALL_BASE"/lib/python3*/* "$INSTALL_BASE"/local/lib/python3*/* 2>/dev/null
echo "== PYTHONPATH from $INSTALL_BASE/setup.bash"
bash -c ". '$INSTALL_BASE/setup.bash' && echo \"\$PYTHONPATH\" | tr ':' '\n'"
