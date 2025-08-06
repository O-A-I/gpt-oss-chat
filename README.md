# gpt-oss-chat
An open source chat GUI for using gpt-oss models. [20b, 120b]
Run GPT-OSS-20B locally using vLLM and chat through a web UI.

## 🔧 Requirements
- GPU with ≥40 GB VRAM (e.g., NVIDIA A100 40 GB)
- Python 3.12+
- `git`, `wget` (or similar) to fetch model weights


## 🚀 Quick Start

#### 1. Clone the repo
```bash
    git clone https://github.com/O-A-I/gpt-oss-chat.git
    cd gpt-oss-chat
```
#### 2. Install dependencies
```bash
pip install -r requirements.txt
```
or using uv
```bash
uv venv --python python3.12 --seed
source .venv/bin/activate
uv pip install --pre vllm==0.10.1+gptoss \
    --extra-index-url https://wheels.vllm.ai/gpt-oss/ \
    --extra-index-url https://download.pytorch.org/whl/nightly/cu128 \
    --index-strategy unsafe-best-match
```
#### 3. Download the model
#### Example: Hugging Face model download or OpenAI release
```bash
mkdir -p models && cd models
git clone https://huggingface.co/openai/gpt-oss-20b.git
```

#### 4. Launch the server (vLLM)
```bash
python server.py --model models/gpt-oss-20b --port 8000
```
#### 5. Launch the web UI in another shell 
```bash
python app.py
```
Then, open your browser at the URL shown by Gradio (e.g., `http://localhost:8000`).

#### 6. Startup shell script

```bash
chmod +x startup.sh
./startup.sh
```


#### 🛠️ Configuration
- `.env` stores `MODEL_PATH` and `LLM_PORT`.
- `server.py` launches the vLLM server.
- `app.py` launches the Gradio UI.


#### 🐞 Troubleshooting
- **CUDA out of memory**: try a smaller GPU or use model quantization (coming soon).
- **Port already in use**: edit `LLM_PORT` in your `.env`.
