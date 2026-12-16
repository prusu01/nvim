#!/bin/sh
# tmux status: CPU usage, used memory, CPU core temperature (max / average)

# CPU usage since the previous call (state kept in a small file)
state="${XDG_RUNTIME_DIR:-/tmp}/tmux-sysstat-cpu"
read -r _ u n s i w q sq st _ < /proc/stat
total=$((u + n + s + i + w + q + sq + st))
idle=$((i + w))
cpu=0
if [ -f "$state" ]; then
    read -r ptotal pidle < "$state"
    dt=$((total - ptotal))
    if [ "$dt" -gt 0 ]; then
        cpu=$(( (100 * (dt - (idle - pidle))) / dt ))
    fi
fi
echo "$total $idle" > "$state"

# used memory = total - available
mem=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%.1f/%.0fG", (t-a)/1048576, t/1048576}' /proc/meminfo)

# core temperatures from the coretemp sensor
temps=""
for d in /sys/class/hwmon/hwmon*; do
    if [ "$(cat "$d/name")" = "coretemp" ]; then
        for l in "$d"/temp*_label; do
            case "$(cat "$l")" in
                Core*) temps="$temps $(cat "${l%_label}_input")" ;;
            esac
        done
    fi
done
temp=$(echo "$temps" | awk '{m=0; s=0; for (i=1; i<=NF; i++) {if ($i>m) {m=$i}; s+=$i}; if (NF) {printf "%d/%d°C", m/1000, s/NF/1000} else {printf "n/a"}}')

printf 'CPU %d%% | MEM %s | T %s' "$cpu" "$mem" "$temp"
