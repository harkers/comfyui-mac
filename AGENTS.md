# AGENTS.md — comfyui-mac

> High-signal context for OpenCode sessions. Everything here answers: "Would an agent likely miss this without help?"

## Repo state

**Tasks 1-11 complete.** Toolkit built and pushed to GitHub (scaffold, preflight, memcheck, api, render, install, pull_models, stage1_verify, MVR workflows, README, e2e verification).

**Video generation breakthrough:** HunyuanVideo FP8 now works on Apple Silicon via `ComfyUI-AppleSilicon-FP8` compatibility layer. Verified: 512×288, 65-frame bat+vampire video rendered in ~4.5 min. The canonical implementation plan lives in `todo.md`.

**Active research:** Testing higher resolutions (640p+) and longer durations (30s+) with context windows.

## Two systems in one repo

| Directory | Purpose | Stack |
|---|---|---|
| `.opencode/` | OpenCode ECC plugin config | TypeScript, npm, `tsc` |
| `.agents/skills/` | ECC skill definitions | Markdown |
| *(root)* | **Planned:** ComfyUI Mac toolkit | Python 3.12, uv, pytest, bash |

Do not confuse the plugin config with the Python project. They build independently.

## `.opencode/` — plugin build

- **Build:** `cd .opencode && npm run build` (runs `tsc`). Output is `dist/`.
- **Critical:** Without `.opencode/dist/index.js`, OpenCode detects slash commands but **silently skips plugin hooks and tools**. The installer fails fast if the build step is missing.
- **Skills path:** `.opencode/opencode.json` references skills at `"../skills"`, which resolves to `.agents/skills/`.

## Planned Python project (from `todo.md`)

- **Package manager:** uv
- **Python:** 3.12
- **Entry point:** `render.py` (CLI)
- **Library code:** `lib/` (`preflight.py`, `memcheck.py`, `api.py`)
- **Tests:** `tests/` with pytest + `conftest.py`
- **Scripts:** `install.sh`, `pull_models.sh`, `stage1_verify.py`

## CLI exit codes (`render.py`)

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | Not verified / config drifted |
| 2 | ComfyUI not running |
| 3 | Failed after starting |
| 4 | Timeout |

## Important paths

| Path | Meaning |
|---|---|
| `~/projects/comfyui-mac` | This repo (code) |
| `~/comfyui-mac` | **Runtime ComfyUI install** (NOT in repo) |
| `~/.comfyui-mac/verified` | Stage-1 verification flag file |
| `scripts/update_todo.py` | Post-commit hook — run `python scripts/update_todo.py <N>` after each task |
| `~/comfyui-mac/custom_nodes/ComfyUI-HunyuanVideoWrapper/hyvideo/diffusion/pipelines/pipeline_hunyuan_video.py` | Patched: autocast device type `"cuda"` → `"mps"` |
| `~/comfyui-mac/custom_nodes/ComfyUI-AppleSilicon-FP8/` | Required custom node for FP8 video on Apple Silicon |

## Generated outputs

| File | Description |
|---|---|
| `~/comfyui-mac/output/bats_video_test_00001.mp4` | First working bat video (512×288, 33 frames, ~2s) |
| `~/comfyui-mac/output/bats_vampire_00001.mp4` | Bat + vampire video (512×288, 65 frames, ~2.7s) |

## ComfyUI context

- **Hardware target:** Apple Silicon (MPS backend, not CUDA)
- **Custom nodes:** 7 packs (VideoHelperSuite, ComfyUI-GGUF, HunyuanVideoWrapper, LatentSyncWrapper, Frame-Interpolation, VEnhancer, **AppleSilicon-FP8**)
- **Dropped nodes:** LTX-Video and WanVideoWrapper have no native MPS path (WanVideo works via standalone Wan2GP)
- **Model downloads:** ~25GB from HuggingFace (LatentSync, HunyuanVideo-GGUF, HunyuanVideo FP8, VEnhancer, RIFE)
- **Workflow JSONs:** Stored in `workflows/` as API-exported `.json` files (not UI graphs)
