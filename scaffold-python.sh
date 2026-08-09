#!/bin/bash

set -e

# Python project scaffold implementation

SCRIPT_DIRECTORY=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

DIRECTORY=''
PANDAS='false'
PYTORCH='false'
HTTPX='false'
LLAMA_CPP='false'
ARGPARSE='false'
UVICORN='false'
FASTAPI='false'
PLAYWRIGHT='false'

print_usage() {
  printf "Usage: %s -d <directory> [-p] [-t] [-x] [-l] [-a] [-u] [-f] [-w]\n" "$0"
  printf "  -p  Add pandas\n"
  printf "  -t  Add pytorch\n"
  printf "  -x  Add httpx\n"
  printf "  -l  Add llama-cpp-python\n"
  printf "  -a  Add argparse\n"
  printf "  -u  Add uvicorn\n"
  printf "  -f  Add fastapi\n"
  printf "  -w  Add playwright\n"
}

while getopts 'd:ptxlaufw' flag; do
  case "${flag}" in
    d) DIRECTORY="${OPTARG}" ;;
    p) PANDAS='true' ;;
    t) PYTORCH='true' ;;
    x) HTTPX='true' ;;
    l) LLAMA_CPP='true' ;;
    a) ARGPARSE='true' ;;
    u) UVICORN='true' ;;
    f) FASTAPI='true' ;;
    w) PLAYWRIGHT='true' ;;
    *) print_usage
       exit 1 ;;
  esac
done

echo -e "Building Python project in ${DIRECTORY}.\nPandas: ${PANDAS}\nPyTorch: ${PYTORCH}\nHTTPX: ${HTTPX}\nllama-cpp-python: ${LLAMA_CPP}\nArgparse: ${ARGPARSE}\nUvicorn: ${UVICORN}\nFastAPI: ${FASTAPI}\nPlaywright: ${PLAYWRIGHT}"

if [ -z "$DIRECTORY" ]; then
  print_usage
  exit 1
fi
PROJECT_NAME=$(basename "$DIRECTORY")
PROJECT_PARENT=$(dirname "$DIRECTORY")
mkdir -p "$PROJECT_PARENT"
PROJECT_PARENT=$(cd "$PROJECT_PARENT" && pwd)
PROJECT_DIRECTORY="$PROJECT_PARENT/$PROJECT_NAME"

cd "$PROJECT_PARENT"
uv init --no-readme --no-workspace "$PROJECT_NAME"
cd "$PROJECT_DIRECTORY"

uv add pydantic python-dotenv

OPTIONAL_DEPENDENCIES=()
[ "$PANDAS" = "true" ] && OPTIONAL_DEPENDENCIES+=(pandas)
[ "$PYTORCH" = "true" ] && OPTIONAL_DEPENDENCIES+=(torch)
[ "$HTTPX" = "true" ] && OPTIONAL_DEPENDENCIES+=(httpx)
[ "$LLAMA_CPP" = "true" ] && OPTIONAL_DEPENDENCIES+=(llama-cpp-python)
if [ "$UVICORN" = "true" ] || [ "$FASTAPI" = "true" ]; then
  OPTIONAL_DEPENDENCIES+=("uvicorn[standard]")
fi
[ "$FASTAPI" = "true" ] && OPTIONAL_DEPENDENCIES+=(fastapi)
[ "$PLAYWRIGHT" = "true" ] && OPTIONAL_DEPENDENCIES+=(playwright)

if [ "${#OPTIONAL_DEPENDENCIES[@]}" -gt 0 ]; then
  uv add "${OPTIONAL_DEPENDENCIES[@]}"
fi

GENERATOR_ARGUMENTS=("$PROJECT_DIRECTORY")
[ "$PANDAS" = "true" ] && GENERATOR_ARGUMENTS+=(--pandas)
[ "$HTTPX" = "true" ] && GENERATOR_ARGUMENTS+=(--httpx)
[ "$LLAMA_CPP" = "true" ] && GENERATOR_ARGUMENTS+=(--llama-cpp-python)
[ "$ARGPARSE" = "true" ] && GENERATOR_ARGUMENTS+=(--argparse)
[ "$UVICORN" = "true" ] && GENERATOR_ARGUMENTS+=(--uvicorn)
[ "$FASTAPI" = "true" ] && GENERATOR_ARGUMENTS+=(--fastapi)
[ "$PLAYWRIGHT" = "true" ] && GENERATOR_ARGUMENTS+=(--playwright)

uv run python "$SCRIPT_DIRECTORY/python-template/generate.py" "${GENERATOR_ARGUMENTS[@]}"

if [ "$PLAYWRIGHT" = "true" ]; then
  uv run playwright install chromium
fi
