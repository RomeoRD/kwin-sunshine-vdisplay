#!/usr/bin/env bash

NAME="sunshine-vmon"

OUTPUTS=$(cat /tmp/sunshine-vmon-outputs.txt 2>/dev/null)
PRIMARY=$(cat /tmp/sunshine-vmon-primary.txt 2>/dev/null)

# Build enable args
ENABLE_ARGS=""
while IFS= read -r output; do
  [ -z "$output" ] && continue
  ENABLE_ARGS="$ENABLE_ARGS output.${output}.enable"
done <<< "$OUTPUTS"

# Restore physical monitors
if [ -n "$ENABLE_ARGS" ]; then
  kscreen-doctor $ENABLE_ARGS

  if [ -n "$PRIMARY" ]; then
    kscreen-doctor output.${PRIMARY}.priority.1
  fi
fi

# Kill virtual display
if [ -f /tmp/sunshine-vmon.pid ]; then
  kill "$(cat /tmp/sunshine-vmon.pid)" 2>/dev/null || true
  rm -f /tmp/sunshine-vmon.pid
fi

# Restore Sunshine output to primary
CONF="${HOME}/.config/sunshine/sunshine.conf"
sed -i '/^output_name/d' "$CONF"
if [ -n "$PRIMARY" ]; then
  echo "output_name = ${PRIMARY}" >> "$CONF"
fi

# Cleanup
rm -f /tmp/sunshine-vmon-outputs.txt /tmp/sunshine-vmon-primary.txt
