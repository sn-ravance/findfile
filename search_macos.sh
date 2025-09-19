#!/bin/bash

# Usage: ./search_macos.sh [-p path] [-n name_pattern] [-i] [-t types]
# Example: ./search_macos.sh -p / -n "*ngrok*" -i -t dfx
# Types: d = directory, f = file, x = executable

# Defaults
SEARCH_PATH="/"
NAME_PATTERN="*"
CASE_INSENSITIVE=false
SEARCH_TYPES="f"  # default to files

# Parse options
while getopts "p:n:it:" opt; do
  case $opt in
    p) SEARCH_PATH="$OPTARG" ;;
    n) NAME_PATTERN="$OPTARG" ;;
    i) CASE_INSENSITIVE=true ;;
    t) SEARCH_TYPES="$OPTARG" ;;
    *) echo "Usage: $0 [-p path] [-n name_pattern] [-i (case-insensitive)] [-t types: dfx]" >&2; exit 1 ;;
  esac
done

# Build name flag
if $CASE_INSENSITIVE; then
  NAME_FLAG="-iname"
else
  NAME_FLAG="-name"
fi

echo "Searching in $SEARCH_PATH for pattern '$NAME_PATTERN' (types: $SEARCH_TYPES)..."

# Run searches in parallel
pids=()

if [[ "$SEARCH_TYPES" == *"d"* ]]; then
  {
    echo "--- Directories ---"
    find "$SEARCH_PATH" -type d $NAME_FLAG "$NAME_PATTERN" 2>/dev/null
  } &
  pids+=($!)
fi

if [[ "$SEARCH_TYPES" == *"f"* ]]; then
  {
    echo "--- Files ---"
    find "$SEARCH_PATH" -type f $NAME_FLAG "$NAME_PATTERN" 2>/dev/null
  } &
  pids+=($!)
fi

if [[ "$SEARCH_TYPES" == *"x"* ]]; then
  {
    echo "--- Executables ---"
    find "$SEARCH_PATH" -type f -perm +111 $NAME_FLAG "$NAME_PATTERN" 2>/dev/null
  } &
  pids+=($!)
fi

# Wait for all background jobs to finish
for pid in "${pids[@]}"; do
  wait $pid
done

echo "Search completed."
