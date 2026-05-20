#!/usr/bin/env bash

WIDTH="${SUNSHINE_CLIENT_WIDTH:-1920}"
HEIGHT="${SUNSHINE_CLIENT_HEIGHT:-1080}"
FPS="${SUNSHINE_CLIENT_FPS%.*}"
FPS="${FPS:-60}"
FPS_MHZ=$(( FPS * 1000 ))
RES="${WIDTH}x${HEIGHT}"

NAME="sunshine-vmon"

STRIP_ANSI='s/\x1b\[[0-9;]*m//g'

# Detect all physical outputs (exclude virtual ones)
OUTPUTS=$(kscreen-doctor -o | sed "$STRIP_ANSI" | awk '/^Output:/{print $3}' | grep -v "Virtual")

# Detect primary output
PRIMARY=$(kscreen-doctor -o | sed "$STRIP_ANSI" | awk '/^Output:/{name=$3} /priority 1/{print name}' | grep -v "Virtual")

# Save for stop script
echo "$OUTPUTS" > /tmp/sunshine-vmon-outputs.txt
echo "$PRIMARY" > /tmp/sunshine-vmon-primary.txt

# Create virtual display
krfb-virtualmonitor --resolution "$RES" --name "$NAME" --password "sunshinepass" --port 5905 &
echo $! > /tmp/sunshine-vmon.pid

sleep 3

# Add custom mode
kscreen-doctor output.Virtual-${NAME}.addCustomMode.${WIDTH}.${HEIGHT}.${FPS_MHZ}.full

# Build disable args for all physical outputs
DISABLE_ARGS=""
while IFS= read -r output; do
  [ -z "$output" ] && continue
  DISABLE_ARGS="$DISABLE_ARGS output.${output}.disable"
done <<< "$OUTPUTS"

# Disable all physical + enable virtual
kscreen-doctor \
  $DISABLE_ARGS \
  output.Virtual-${NAME}.enable \
  output.Virtual-${NAME}.mode.${RES}@${FPS} \
  output.Virtual-${NAME}.priority.1

# Tell Sunshine to capture the virtual display
CONF="${HOME}/.config/sunshine/sunshine.conf"
sed -i '/^output_name/d' "$CONF"
echo "output_name = Virtual-${NAME}" >> "$CONF"
