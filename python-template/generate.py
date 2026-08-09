from __future__ import annotations

import argparse
from pathlib import Path

PANDAS_MODULE = '''from pathlib import Path

import pandas as pd


def load_dataframe(path: str | Path) -> pd.DataFrame:
    return pd.read_csv(path)
'''

HTTPX_MODULE = '''import os
from typing import Any

import httpx
from dotenv import load_dotenv

load_dotenv()


def _server_uri() -> str:
    server_uri = os.getenv("SERVER_URI")
    if not server_uri:
        raise RuntimeError("SERVER_URI is not configured")
    return server_uri.rstrip("/")


async def get_example(endpoint: str = "/get") -> dict[str, Any]:
    async with httpx.AsyncClient(base_url=_server_uri()) as client:
        response = await client.get(endpoint)
        response.raise_for_status()
        return response.json()


async def post_example(
    payload: dict[str, Any], endpoint: str = "/post"
) -> dict[str, Any]:
    async with httpx.AsyncClient(base_url=_server_uri()) as client:
        response = await client.post(endpoint, json=payload)
        response.raise_for_status()
        return response.json()
'''

LLAMA_MODULE = '''import json
import os
from typing import Any

from dotenv import load_dotenv
from llama_cpp import Llama
from pydantic import BaseModel

load_dotenv()


class StructuredOutput(BaseModel):
    boolean: bool
    text: str
    number: float


def request_structured_output(prompt: str = "Return an example object.") -> StructuredOutput:
    model_path = os.getenv("MODEL_PATH")
    if not model_path:
        raise RuntimeError("MODEL_PATH is not configured")

    model = Llama(model_path=model_path)
    response: dict[str, Any] = model.create_chat_completion(
        messages=[{"role": "user", "content": prompt}],
        response_format={
            "type": "json_object",
            "schema": StructuredOutput.model_json_schema(),
        },
    )
    content = response["choices"][0]["message"]["content"]
    if not isinstance(content, str):
        raise RuntimeError("The model did not return JSON text")
    return StructuredOutput.model_validate_json(content)


def print_structured_output() -> None:
    result = request_structured_output()
    print(json.dumps(result.model_dump(), indent=2))
'''

PLAYWRIGHT_MODULE = '''from playwright.async_api import async_playwright


async def print_page_preview(url: str, limit: int = 500) -> None:
    async with async_playwright() as playwright:
        browser = await playwright.chromium.launch()
        try:
            page = await browser.new_page()
            await page.goto(url)
            content = await page.content()
            print(content[:limit])
        finally:
            await browser.close()
'''

DEFAULT_MAIN = '''def main() -> None:
    print("Hello from {project_name}!")
'''

LLAMA_MAIN = '''from services.llama import print_structured_output


def main() -> None:
    print_structured_output()
'''

UVICORN_MAIN = '''import uvicorn


async def app(scope, receive, send) -> None:
    if scope["type"] != "http":
        return
    await send(
        {
            "type": "http.response.start",
            "status": 200,
            "headers": [(b"content-type", b"application/json")],
        }
    )
    await send({"type": "http.response.body", "body": b'{"status":"ok"}'})


def main() -> None:
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
'''

FASTAPI_MAIN = '''import asyncio
from contextlib import asynccontextmanager
from collections.abc import AsyncIterator

import uvicorn
from fastapi import BackgroundTasks, FastAPI, WebSocket, WebSocketDisconnect
from fastapi.responses import StreamingResponse


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    app.state.ready = True
    yield
    app.state.ready = False


app = FastAPI(lifespan=lifespan)


@app.get("/sync")
def sync_endpoint() -> dict[str, str]:
    return {"message": "sync response"}


@app.get("/async")
async def async_endpoint() -> dict[str, str]:
    await asyncio.sleep(0)
    return {"message": "async response"}


def run_job(job_id: str) -> None:
    print(f"Finished job {job_id}")


@app.post("/jobs/{job_id}", status_code=202)
async def job_endpoint(job_id: str, background_tasks: BackgroundTasks) -> dict[str, str]:
    background_tasks.add_task(run_job, job_id)
    return {"job_id": job_id, "status": "accepted"}


async def event_stream() -> AsyncIterator[str]:
    for index in range(3):
        yield f"data: event {index}\\n\\n"
        await asyncio.sleep(1)


@app.get("/events")
async def sse_endpoint() -> StreamingResponse:
    return StreamingResponse(event_stream(), media_type="text/event-stream")


@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket) -> None:
    await websocket.accept()
    try:
        while True:
            message = await websocket.receive_text()
            await websocket.send_text(message)
    except WebSocketDisconnect:
        pass


def main() -> None:
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
'''

CLI_BLOCK = '''

def cli() -> None:
    parser = argparse.ArgumentParser(description="{description}")
    parser.parse_args()
    main()
'''

ENTRYPOINT = '''

if __name__ == "__main__":
    {entrypoint}()
'''


def write_module(project: Path, relative_path: str, content: str) -> None:
    destination = project / relative_path
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.parent != project:
        (destination.parent / "__init__.py").touch()
    destination.write_text(content, encoding="utf-8")


def render_main(args: argparse.Namespace) -> str:
    if args.fastapi:
        content = FASTAPI_MAIN
    elif args.uvicorn:
        content = UVICORN_MAIN
    elif args.llama_cpp_python:
        content = LLAMA_MAIN
    else:
        content = DEFAULT_MAIN.format(project_name=args.project.name)

    entrypoint = "main"
    if args.argparse:
        content = "import argparse\n\n" + content
        content += CLI_BLOCK.format(description=f"Run {args.project.name}")
        entrypoint = "cli"

    return content.rstrip() + ENTRYPOINT.format(entrypoint=entrypoint)


def write_env_example(project: Path, args: argparse.Namespace) -> None:
    entries: list[str] = []
    if args.httpx:
        entries.append("SERVER_URI=")
    if args.llama_cpp_python:
        entries.append("MODEL_PATH=")
    if entries:
        (project / ".env.example").write_text("\n".join(entries) + "\n", encoding="utf-8")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("project", type=Path)
    parser.add_argument("--pandas", action="store_true")
    parser.add_argument("--httpx", action="store_true")
    parser.add_argument("--llama-cpp-python", action="store_true")
    parser.add_argument("--argparse", action="store_true")
    parser.add_argument("--uvicorn", action="store_true")
    parser.add_argument("--fastapi", action="store_true")
    parser.add_argument("--playwright", action="store_true")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    project = args.project.resolve()

    if args.pandas:
        write_module(project, "utils/pandas.py", PANDAS_MODULE)
    if args.httpx:
        write_module(project, "services/service.py", HTTPX_MODULE)
    if args.llama_cpp_python:
        write_module(project, "services/llama.py", LLAMA_MODULE)
    if args.playwright:
        write_module(project, "services/playwright.py", PLAYWRIGHT_MODULE)

    write_env_example(project, args)
    (project / "main.py").write_text(render_main(args), encoding="utf-8")


if __name__ == "__main__":
    main()
