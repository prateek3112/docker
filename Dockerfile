# Base image
FROM python:3.11-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git ffmpeg libsm6 libxext6 curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Clone SimSwap repo automatically
RUN git clone https://github.com/neuralchen/SimSwap.git /app

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt \
    && pip install gradio

# Download pretrained model automatically
RUN mkdir -p /app/models \
    && curl -L -o /app/models/faceswap.pth https://huggingface.co/path/to/faceswap.pth

# Add a Gradio web interface
RUN echo "\
import gradio as gr\n\
from inference import run_faceswap\n\
def swap_face(source_image, target_image):\n\
    return run_faceswap(source_image, target_image)\n\
gr.Interface(fn=swap_face, inputs=['image','image'], outputs='image', title='SimSwap Face Swap')\
.launch(server_name='0.0.0.0', server_port=7860)\
" > /app/webui.py

# Expose port
EXPOSE 7860

# Run web UI
CMD ["python", "webui.py"]
