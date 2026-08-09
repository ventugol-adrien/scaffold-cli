# Scaffold CLI

Create frontend and Python projects from one command:

- `frontend`: Vite, React, TypeScript, Tailwind CSS, shadcn/ui, Electron, and
  Capacitor.
- `python`: uv, Pydantic, python-dotenv, and optional data, AI, HTTP, CLI, and
  server starters.

The top-level `scaffold` scripts dispatch to the `frontend` and `python`
subcommands.

## Requirements

- Frontend scaffolds require Node.js and npm.
- Python scaffolds require [uv](https://docs.astral.sh/uv/).
- Docker can run either scaffold without installing those tools on the host.

## Frontend scaffold

On macOS, Linux, or WSL:

```sh
./scaffold.sh \
  frontend \
  -d /path/to/project \
  -b vite \
  -f react \
  -l typescript \
  -t -s
```

On Windows PowerShell:

```powershell
./scaffold.ps1 frontend `
  -Directory "C:\path\to\project" `
  -Bundler vite `
  -Framework react `
  -Language typescript `
  -Tailwind -Shadcn
```

Frontend options:

- `-d` / `-Directory`: Project directory.
- `-b` / `-Bundler`: Bundler. Currently `vite`.
- `-f` / `-Framework`: Framework. Currently `react`.
- `-l` / `-Language`: Language. Currently `typescript`.
- `-e` / `-Electron`: Add Electron development support.
- `-c` / `-Capacitor`: Initialize Capacitor.
- `-t` / `-Tailwind`: Add Tailwind CSS.
- `-s` / `-Shadcn`: Add the shadcn/ui starter. Requires Tailwind.

## Python scaffold

The `python` subcommand creates a project with `uv init`, then always adds
`pydantic` and `python-dotenv` with `uv add`.

```sh
./scaffold.sh python \
  -d /path/to/project \
  -p -t -x -l -a -u -f -w
```

```powershell
./scaffold.ps1 python `
  -Directory "C:\path\to\project" `
  -Pandas -Pytorch -Httpx -LlamaCppPython `
  -Argparse -Uvicorn -Fastapi -Playwright
```

Optional Python packages:

- `-p`: Add `pandas`.
- `-t`: Add `pytorch` (`torch`).
- `-x`: Add `httpx`.
- `-l`: Add `llama-cpp-python`.
- `-a`: Generate a standard-library `argparse` CLI with built-in help.
- `-u`: Add `uvicorn[standard]` and generate a minimal ASGI app.
- `-f`: Add `fastapi` and generate an application served by Uvicorn.
- `-w`: Add `playwright`, install Chromium, and generate a page example.

The short shell flags correspond to the PowerShell switches `-Pandas`,
`-Pytorch`, `-Httpx`, `-LlamaCppPython`, `-Argparse`, `-Uvicorn`, `-Fastapi`,
and `-Playwright`.

Selected options generate these starter files:

- Pandas: `utils/pandas.py` with `load_dataframe(path)` for CSV files.
- HTTPX: `services/service.py` with async GET and POST examples using
  `SERVER_URI` from the environment.
- llama.cpp: `services/llama.py` with a schema-constrained request returning
  boolean, text, and number fields using `MODEL_PATH` from the environment.
- Playwright: `services/playwright.py` with an async Chromium page preview.
- Argparse: a help-only `cli()` that invokes `main()`; argparse comes from the
  Python standard library and is not added as a dependency.
- Uvicorn without FastAPI: `main.py` with a minimal ASGI application.
- FastAPI: `main.py` with lifespan handling, sync and async routes, a
  background-job route, an SSE route, and an echo WebSocket at `/ws`.

HTTPX and llama.cpp selections also create `.env.example` with their required
environment variables. FastAPI implies Uvicorn. When Argparse is combined with
a server option, its help-only CLI calls the generated server `main()`.

Run a generated project with:

```sh
cd /path/to/project
uv run python main.py
```

With Argparse selected, `uv run python main.py -h` prints the generated CLI
help. HTTPX requires `SERVER_URI` and llama.cpp requires `MODEL_PATH`; copy the
generated `.env.example` to `.env` and provide the values locally.

FastAPI routes:

| Method    | Path             | Purpose                       |
| --------- | ---------------- | ----------------------------- |
| `GET`     | `/sync`          | Synchronous response example  |
| `GET`     | `/async`         | Asynchronous response example |
| `POST`    | `/jobs/{job_id}` | Background task example       |
| `GET`     | `/events`        | Server-sent events stream     |
| WebSocket | `/ws`            | Echo text messages            |

## shadcn/ui starter

`shadcn-template` is the source of truth for the shadcn/ui starter screen. It is
a runnable Vite project containing the complete `src` tree used by generated
projects.

The scaffold initializes shadcn/ui with preset `b27GcrRo`, installs Button,
Card, and Badge, then overlays `shadcn-template/src` onto the generated Vite
project. It does not copy the template package manifest, lockfile, dependencies,
or build output.

Validate template changes before scaffolding:

```sh
cd shadcn-template
npm run lint
npm run typecheck
npm run build
```

## Docker

Build the portable scaffold image from the workspace root:

```sh
docker build -t scaffold-cli ./scaffold-cli
```

Generate a project into the current directory:

```sh
docker run --rm -it \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" \
  scaffold-cli \
  frontend \
  -d /workspace/my-project \
  -b vite \
  -f react \
  -l typescript \
  -t -s
```

Generate a Python project in Docker:

```sh
docker run --rm -it \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" \
  scaffold-cli \
  python \
  -d /workspace/my-python-project \
  -x -a -f -w
```

The `--user` option keeps generated files owned by the current Linux user. It
can usually be omitted with Docker Desktop on macOS or Windows.

Electron and Capacitor configuration can be generated in the container, but
Electron GUI execution and native mobile builds still require the appropriate
host runtimes and SDKs. The Electron Linux sandbox ownership step is skipped in
the container and must be configured on the host before running Electron.

The Docker image includes uv and native build tools for Python packages such as
`llama-cpp-python`. Playwright downloads Chromium when `-w` is selected and the
browser is not already present.
