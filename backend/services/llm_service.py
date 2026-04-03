import os
import json
from typing import AsyncGenerator
from anthropic import AsyncAnthropic
from openai import AsyncOpenAI
from dotenv import load_dotenv

load_dotenv()

anthropic_client = None
openai_client = None

def get_anthropic():
    global anthropic_client
    if not anthropic_client:
        anthropic_client = AsyncAnthropic(api_key=os.getenv("ANTHROPIC_API_KEY"))
    return anthropic_client

def get_openai():
    global openai_client
    if not openai_client:
        openai_client = AsyncOpenAI(api_key=os.getenv("OPENAI_API_KEY"))
    return openai_client

async def stream_anthropic(system: str, messages: list, model: str = None) -> AsyncGenerator[str, None]:
    client = get_anthropic()
    m = model or os.getenv("LLM_MODEL", "claude-sonnet-4-20250514")
    async with client.messages.stream(
        model=m,
        max_tokens=4096,
        system=system,
        messages=messages
    ) as stream:
        async for text in stream.text_stream:
            yield text

async def stream_openai(system: str, messages: list, model: str = None) -> AsyncGenerator[str, None]:
    client = get_openai()
    m = model or "gpt-4o"
    msgs = [{"role": "system", "content": system}] + messages
    stream = await client.chat.completions.create(model=m, messages=msgs, stream=True, max_tokens=4096)
    async for chunk in stream:
        if chunk.choices[0].delta.content:
            yield chunk.choices[0].delta.content

async def stream_llm(system: str, messages: list, provider: str = None, model: str = None) -> AsyncGenerator[str, None]:
    p = provider or os.getenv("LLM_PROVIDER", "anthropic")
    if p == "anthropic":
        async for token in stream_anthropic(system, messages, model):
            yield token
    elif p == "openai":
        async for token in stream_openai(system, messages, model):
            yield token
    else:
        raise ValueError(f"Unknown provider: {p}")
