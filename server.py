import os
import subprocess
from dotenv import load_dotenv

# Load environment variables
load_dotenv()
model_path = os.getenv("MODEL_PATH")
port = os.getenv("LLM_PORT", "8000")

if not model_path or not os.path.isdir(model_path):
    raise ValueError("Please set MODEL_PATH in your .env file to a valid model directory.")

print(f"Starting vLLM server on port {port} with model at {model_path}...")

# Launch vLLM OpenAI-compatible API server
# Include explicit tokenizer path to handle multi-shard safetensors
subprocess.run([
    "python", "-m", "vllm.entrypoints.openai.api_server",
    "--model", model_path,
    "--tokenizer", model_path,
    "--port", port
])