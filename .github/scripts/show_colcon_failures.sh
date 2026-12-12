#!/bin/bash
# Shows the environment colcon built the failed packages in: the packages whose environment it
# sourced, and the PYTHONPATH, AMENT_PREFIX_PATH and CMAKE_PREFIX_PATH the build got.
# Usage: show_colcon_failures.sh <build base>...

for build_base in "$@"; do
  for rc in "$build_base"/*/colcon_build.rc; do
    [ -f "$rc" ] || continue
    [ "$(cat "$rc")" = 0 ] && continue
    dir=$(dirname "$rc")
    echo "== $(basename "$dir"): return code $(cat "$rc")"
    for prefix in "$dir"/colcon_command_prefix_*.sh; do
      [ -f "$prefix" ] || continue
      echo "sourced: $(grep -o 'share/[^/]*/package.sh' "$prefix" | cut -d/ -f2 | sort -u | tr '\n' ' ')"
      grep -E '^(PYTHONPATH|AMENT_PREFIX_PATH|CMAKE_PREFIX_PATH)=' "$prefix.env" 2>/dev/null
    done
  done
done
