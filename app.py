import os
import gradio as gr
from dotenv import load_dotenv
from client import chat_with_model

# Load environment variables
load_dotenv()

# System prompt for every chat
system_prompt = "You are a helpful assistant."

def chat_fn(user_message, history):
    # Build messages list
    messages = [{"role": "system", "content": system_prompt}]
    for u, b in history:
        messages.append({"role": "user", "content": u})
        messages.append({"role": "assistant", "content": b})
    messages.append({"role": "user", "content": user_message})

    # Get reply from local vLLM server
    return chat_with_model(messages)

# Launch Gradio chat interface
chat = gr.ChatInterface(
    chat_fn,
    title="🧠 GPT-OSS-20B Local Chat",
    description="Run gpt-oss-20b locally with vLLM and chat via your browser.",
)



if __name__ == "__main__":
    frontend_port = int(os.getenv("FRONTEND_PORT", 7860))
    chat.launch(server_port=frontend_port, share=True)  # Set share=True to allow public access if desired