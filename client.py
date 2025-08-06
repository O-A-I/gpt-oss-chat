import os
import openai
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Configure OpenAI Python SDK to point at local vLLM server
openai.api_key = ""
openai.api_type = "open_ai"  # optional, but explicit
openai.base_url = f"http://localhost:{os.getenv('LLM_PORT', '8000')}/v1"


def chat_with_model(messages, model="gpt-oss-20b", temperature=0.7):
    response = openai.chat.completions.create(
        model=model,
        messages=messages,
        temperature=temperature,
    )
    return response.choices[0].message.content