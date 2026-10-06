#!/bin/bash
# Parallel ranged download with per-part resume and per-part temp files.
# Args: URL TOTAL_SIZE OUTPUT_BASENAME N_PARTS
set -u
cd /tmp

url="$1"
total="$2"
out="$3"
n="${4:-12}"
partsz=$(( (total + n - 1) / n ))

download_part() {
  local i=$1
  local start=$(( i * partsz ))
  local end=$(( start + partsz - 1 ))
  [ "$end" -ge "$total" ] && end=$(( total - 1 ))
  local expected=$(( end - start + 1 ))
  local f c
  f=$(printf "/tmp/pdl_%s_%02d" "$out" "$i")
  c="${f}.chunk"
  local attempt=0
  while true; do
    local have
    have=$(stat -c %s "$f" 2>/dev/null || echo 0)
    if [ "$have" -ge "$expected" ]; then
      echo "part $i done"
      return 0
    fi
    attempt=$((attempt + 1))
    if [ "$attempt" -gt 600 ]; then
      echo "part $i GAVE UP"
      return 1
    fi
    rm -f "$c"
    curl -sL --max-time 420 --speed-limit 10000 --speed-time 20 \
      -r "$(( start + have ))-$end" -o "$c" "$url"
    if [ -s "$c" ]; then
      cat "$c" >> "$f"
    fi
    sleep 1
  done
}

for i in $(seq 0 $(( n - 1 ))); do
  download_part "$i" &
done
wait

echo "--- assembling $out ---"
cat /tmp/pdl_${out}_* > "/tmp/${out}"
ls -la "/tmp/${out}"
