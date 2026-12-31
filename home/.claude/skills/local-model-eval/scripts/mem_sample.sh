#!/bin/zsh
# Sample RSS of comma-separated PIDs and system free pages once per second.
# Usage: zsh mem_sample.sh /tmp/mem.log 1800 13576,15010
LOG=${1:-/tmp/mem.log}
DURATION=${2:-1800}
PIDS=${3:-}
: > "$LOG"
for i in $(seq 1 "$DURATION"); do
  TS=$(date +%s)
  RSS=$(ps -p "$PIDS" -o rss= 2>/dev/null | awk '{s+=$1} END {print s+0}')
  FREE=$(vm_stat | awk '/Pages free/{gsub(/\./,"",$3); print $3}')
  echo "$TS rss_kb=$RSS free_pages=$FREE" >> "$LOG"
  sleep 1
done
