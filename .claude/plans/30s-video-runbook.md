# Runbook: 30-Second Bat+Vampire Video on Apple Silicon

## Goal
Render a 30-second (720 frames @ 24fps) bat+vampire video using HunyuanVideo on Apple Silicon via ComfyUI.

## Stop Conditions
- ✅ **Success:** MP4 file saved to `~/comfyui-mac/output/` with ≥720 frames
- ❌ **Failure:** All 3 phases exhausted with no working path
- ⚠️ **Safety abort:** ComfyUI server becomes unresponsive or system memory exceeds 120GB (swap death)

## Phase Plan (Sequential)

### Phase 1: Context Windows (Primary)
**Approach:** Use `HyVideoContextOptions` node to split 721 frames into overlapping windows.

**Settings:**
- `context_schedule`: `uniform_standard` (sequential processing)
- `context_frames`: 65 (model's native window size)
- `context_stride`: 4 (latent stride)
- `context_overlap`: 4 (blend overlap)

**Expected:** ~12 windows of 65 frames each to cover 721 frames.

**Risk mitigation:** 
- Start with 512×288 resolution (known working)
- Monitor swap usage; abort if >20GB swap

### Phase 2: FP32 Compute (If Phase 1 fails)
**Approach:** Use `base_precision: "fp32"` to avoid BF16 overflow.

**Trade-off:** 2× memory usage (~24GB model load). Requires 128GB RAM.

### Phase 3: Wan2GP Standalone (If ComfyUI fails)
**Approach:** Install [Wan2GP](https://github.com/deepbeepmeep/Wan2GP) MPS branch.

**Trade-off:** Different model weights, separate app, not integrated with toolkit.

## Model Tier Strategy
- **Research/planning:** Use cloud models (fast reasoning)
- **Code changes:** Use local `tools` alias (low latency)
- **Long renders:** Background with polling (30+ min each)

## Safety Gates
1. Tests must pass before each commit
2. ComfyUI must remain responsive after each attempt
3. Memory check before each render: abort if <20GB free
4. Checkpoint: commit after each successful sub-task

## Monitoring Commands
```bash
# Watch ComfyUI progress
tail -f ~/comfyui-mac/comfyui.log | grep -E "(it/s|executed|Error|%)"

# Check queue status
curl -s http://127.0.0.1:8190/queue | python3 -c "import sys,json; d=json.load(sys.stdin); print(f'running={len(d.get(\"queue_running\",[]))} pending={len(d.get(\"queue_pending\",[]))}')"

# Check output files
ls -la ~/comfyui-mac/output/bats_* | tail -5

# Memory check
vm_stat | awk '/Pages free/{free=$3} /Pages active/{active=$3} END{print "Free pages:", free, "Active:", active}'
```

## Tasks
1. Research HyVideoContextOptions settings for 720 frames
2. Build context-window workflow JSON
3. Test context-window render
4. If fail: try FP32 fallback
5. If fail: evaluate Wan2GP
6. Update AGENTS.md with findings
