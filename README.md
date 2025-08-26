# ComfyUI Video (RunPod Serverless) — based on official worker

This repo extends the **official RunPod `worker-comfyui`** image to add **video support** using
**ComfyUI-VideoHelperSuite (VHS)** and `ffmpeg`. It keeps RunPod's serverless handler intact.

## What you get
- ✅ Based on `runpod/worker-comfyui:5.4.0-sdxl`
- ✅ `ffmpeg` installed for encoding
- ✅ VHS custom nodes preinstalled
- ✅ A sample WAV at `/workspace/ComfyUI/input/audio/sample.wav`
- ✅ A sample workflow `workflow_video_sdxl.json` that produces **MP4** and muxes that audio

---

## Deploy on RunPod
1) Create a new GitHub repo (private or public) and push these files.
2) In **RunPod → Serverless → New Endpoint**:
   - **Source**: GitHub Repo (this one)
   - **Runtime**: Dockerfile
   - **GPU**: Any with >= 8GB VRAM for SDXL demo
   - (Optional) Set environment for S3 uploads (see the official worker docs)
3) Deploy. The base image already exposes the handler (`/run`, `/runsync`, `/status`).

> Heads-up: The worker **returns images in JSON** by default. Videos created by `VHS_VideoCombine`
  are written to `/workspace/ComfyUI/output`. To auto-upload videos, configure S3 on the worker
  (see official **Configuration Guide** in the upstream repo).

---

## Test with the sample workflow

The provided `workflow_video_sdxl.json`:
- Generates a **batch of frames** (SDXL) using a single prompt
- **Combines frames → MP4** using `VHS_VideoCombine`
- **Muxes audio** from `/workspace/ComfyUI/input/audio/sample.wav`

### 1) Quick test via `curl` (sync)
Replace `<ENDPOINT_ID>` and `<API_KEY>`.
```bash
curl -sS -X POST \      -H "Authorization: Bearer <API_KEY>" \      -H "Content-Type: application/json" \      "https://api.runpod.ai/v2/<ENDPOINT_ID>/runsync" \      -d @workflow_video_sdxl.json
```

If successful, your MP4 will be in:
```
/workspace/ComfyUI/output/video/demo_<timestamp>.mp4
```

### 2) Change the prompt, seed, frames
- Edit the JSON: the positive prompt (`node 2`), negative prompt (`node 3`),
  `batch_size` in `EmptyLatentImage` (node `4`), and `steps/cfg/seed` in `KSampler` (node `5`).
- Change output fps / quality in `VHS_VideoCombine` (node `8`): `frame_rate`, `crf`, `pix_fmt`.

### 3) Mux your own audio
- Place your file in `/workspace/ComfyUI/input/audio/your_audio.wav` (or .mp3/.m4a)
  (e.g. via a Network Volume or baking it into the image).
- Update `VHS_LoadAudio` (`node 7`) → `audio_file`.

---

## Notes / Gotchas
- The **connection format** in the workflow uses `[ "node_id_as_string", output_index ]` lists,
  as produced by **Workflow → Export (API)**. Do **not** use names like `"IMAGE"`;
  outputs are addressed by **numeric index** (e.g., `0`, `1`, `2`).
- `VHS_VideoCombine` supports `"format": "video/h264-mp4"` for MP4/H.264 and many others (AV1, WebM).
- To return videos via the API, configure S3 on the worker to upload the generated files.

---

## Credits
- RunPod Worker: https://github.com/runpod-workers/worker-comfyui
- Video Helper Suite: https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite
