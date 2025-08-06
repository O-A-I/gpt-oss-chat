#!/usr/bin/env bash
set -e

# 0) cd into repo root
cd "$(dirname "$0")"

# 1) Check for python3.12
if ! command -v python3.12 >/dev/null; then
  echo "Error: python3.12 not found. Please install Python 3.12+" >&2
  echo "  • Ubuntu/Debian: sudo add-apt-repository ppa:deadsnakes/ppa && sudo apt update && sudo apt install python3.12 python3.12-venv python3-distutils -y" >&2
  echo "  • macOS w/ Homebrew: brew install python@3.12" >&2
  exit 1
fi

# 2) Install uv if missing, so we can create a 3.12 venv
if ! command -v uv >/dev/null; then
  echo "Installing uv…"
  pip install --user uv
  export PATH="$HOME/.local/bin:$PATH"
fi

# 3) Create & activate a python3.12 venv
if [ ! -d .venv ]; then
  echo "Creating Python 3.12 venv…"
  uv venv --python python3.12 --seed
fi
# shellcheck disable=SC1091
source .venv/bin/activate

# 4) Upgrade pip quietly
pip install --upgrade pip >/dev/null

# 5) Try to install the GPT-OSS build of vLLM
echo "Installing GPT-OSS vLLM build (0.10.1+gptoss)…"
if pip install --pre vllm==0.10.1+gptoss \
     --extra-index-url https://wheels.vllm.ai/gpt-oss/ \
     --extra-index-url https://download.pytorch.org/whl/nightly/cu128; then
  echo "✅ GPT-OSS build installed."
else
  echo "⚠️  Could not find openai_harmony==0.1.0 on the index. Falling back to standard vLLM…"
  pip install vllm[all]
fi

# 5b) Make sure we have the matching OpenAI SDK for Harmony
echo "Upgrading OpenAI Python client to latest…"
pip install --upgrade openai

# 6) Install your app’s requirements
echo "Installing application requirements…"
pip install -r requirements.txt

#### if "quantization": "mxfp4" not working? -
# echo "Patching model config to use deepspeedfp quantization…"
# python3 - << 'EOF'
# import json, pathlib
# cfg_path = pathlib.Path("models/gpt-oss-20b/config.json")
# cfg = json.loads(cfg_path.read_text())
# # override the old mxfp4 setting
# cfg["quantization"] = "deepspeedfp"
# cfg_path.write_text(json.dumps(cfg, indent=2))
# EOF

# 7) Launch vLLM in the background
MODEL="openai/gpt-oss-20b"
echo "⇒ Starting vLLM serve on port 8000 (model=${MODEL})…"
nohup vllm serve "$MODEL" --port 8000 > vllm.log 2>&1 &

# 8) Give vLLM a moment to bind
sleep 5

# 9) Export ports for your chat client
export LLM_PORT=8000
export FRONTEND_PORT=8001

# 10) Launch the Gradio UI
echo "⇒ Launching Gradio UI on port ${FRONTEND_PORT}…"
exec python app.py
