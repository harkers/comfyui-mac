#!/bin/bash
bash ~/comfyui-mac/start_comfyui.sh > /dev/null 2>&1 &
echo "Started ComfyUI"
sleep 5

for i in $(seq 1 30); do
  if curl -s http://127.0.0.1:8190/system_stats > /dev/null 2>&1; then
    echo "ComfyUI ready on port 8190"
    break
  fi
  echo "Waiting... ($i)"
  sleep 2
done
