#!/usr/bin/env sh
LC_ALL=C

vol=0
muted=0
if command -v wpctl >/dev/null 2>&1; then
  vout="$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true)"
  if [ -n "$vout" ]; then
    vol="$(printf '%s\n' "$vout" | awk '{printf "%d", ($2 * 100) + 0.5}')"
    printf '%s\n' "$vout" | grep -q '\[MUTED\]' && muted=1
  fi
fi

bri=0
has_bri=0
if command -v brightnessctl >/dev/null 2>&1; then
  bout="$(brightnessctl -c backlight -m 2>/dev/null | head -n 1 || true)"
  if [ -n "$bout" ]; then
    bri="$(printf '%s\n' "$bout" | awk -F, '{gsub(/%/,"",$4); print int($4)}')"
    has_bri=1
  fi
fi

wifi="disconnected"
if command -v nmcli >/dev/null 2>&1; then
  devs="$(nmcli -t -f TYPE,STATE dev 2>/dev/null || true)"
  if printf '%s\n' "$devs" | grep -q '^ethernet:connected$'; then
    wifi="ethernet"
  elif printf '%s\n' "$devs" | grep -q '^wifi:connected$'; then
    wifi="connected"
  elif [ "$(nmcli radio wifi 2>/dev/null || true)" = "disabled" ]; then
    wifi="off"
  fi
fi

bt="off"
if command -v bluetoothctl >/dev/null 2>&1; then
  if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
    if bluetoothctl devices Connected 2>/dev/null | grep -q '^Device '; then
      bt="connected"
    else
      bt="on"
    fi
  fi
fi

bat=0
bat_state="none"
for b in /sys/class/power_supply/BAT*; do
  if [ -r "$b/capacity" ] && [ -r "$b/status" ]; then
    bat="$(tr -cd '0-9' < "$b/capacity")"
    bat_state="$(cat "$b/status")"
    break
  fi
done

notif=0
if command -v swaync-client >/dev/null 2>&1; then
  nout="$(swaync-client -c 2>/dev/null | tr -cd '0-9' || true)"
  [ -n "$nout" ] && notif="$nout"
fi

cpu=0
if [ -r /proc/stat ]; then
  read -r _ u n s id io irq sirq st _ < /proc/stat
  tot=$((u + n + s + id + io + irq + sirq + st))
  idle=$((id + io))
  uid="$(id -u 2>/dev/null || echo 0)"
  prev_file="/tmp/qs-cpu-${uid}.stat"
  if [ -r "$prev_file" ]; then
    read -r pt pi < "$prev_file" || true
    dt=$((tot - ${pt:-0}))
    di=$((idle - ${pi:-0}))
    if [ "$dt" -gt 0 ]; then
      cpu=$(( (100 * (dt - di)) / dt ))
      [ "$cpu" -lt 0 ] && cpu=0
      [ "$cpu" -gt 100 ] && cpu=100
    fi
  fi
  printf '%s %s\n' "$tot" "$idle" > "$prev_file"
fi

mem_stats="$(awk '
  /^MemTotal:/     {mt=$2}
  /^MemAvailable:/ {ma=$2}
  /^SwapTotal:/    {st=$2}
  /^SwapFree:/     {sf=$2}
  END {
    ram = (mt > 0) ? int(((mt - ma) * 100) / mt) : 0
    if (st > 0) {
      swp = int(((st - sf) * 100) / st)
      hsw = 1
    } else {
      swp = 0
      hsw = 0
    }
    print ram, swp, hsw
  }
' /proc/meminfo 2>/dev/null || echo "0 0 0")"
set -- $mem_stats
ram="${1:-0}"
swp="${2:-0}"
has_swp="${3:-0}"

media=""
if command -v playerctl >/dev/null 2>&1; then
  mst="$(playerctl status 2>/dev/null || true)"
  if [ "$mst" = "Playing" ] || [ "$mst" = "Paused" ]; then
    mtitle="$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null | tr '\n|' '  ' | sed 's/^[[:space:]]*-[[:space:]]*//; s/[[:space:]]*-[[:space:]]*$//' || true)"
    [ -n "$mtitle" ] && media="${mst}~${mtitle}"
  fi
fi

printf '%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\n' \
  "${vol:-0}" "$muted" "${bri:-0}" "$has_bri" "$wifi" "$bt" "${bat:-0}" "$bat_state" "$notif" "${cpu:-0}" "$ram" "$swp" "$has_swp" "$media"
