# Base off the official RunPod worker for ComfyUI (includes the serverless handler)
# Pick a tag that matches your models; 'sdxl' tag includes SDXL essentials.
FROM runpod/worker-comfyui:5.4.0-sdxl

USER root

# Add ffmpeg for video encoding
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Install Video Helper Suite (VHS) custom nodes
RUN git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite \        /workspace/ComfyUI/custom_nodes/ComfyUI-VideoHelperSuite

# Install VHS Python deps (and extras that help)
RUN pip install --no-cache-dir -r /workspace/ComfyUI/custom_nodes/ComfyUI-VideoHelperSuite/requirements.txt \        imageio[ffmpeg] opencv-python

# Preload a sample audio file so the demo workflow can mux audio immediately
RUN mkdir -p /workspace/ComfyUI/input/audio
COPY assets/sample.wav /workspace/ComfyUI/input/audio/sample.wav

# Nothing else to change: the default entrypoint/handler from the base image remains.
# Exposes the usual /run and /runsync Serverless endpoints.
