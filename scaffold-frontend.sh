#!/bin/bash

set -e

# Frontend project scaffold implementation

SCRIPT_DIRECTORY=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

BUNDLER=''
FRAMEWORK=''
LANGUAGE=''
DIRECTORY=''
ELECTRON='false'
CAPACITOR='false'
TAILWIND='false'
SHADCN='false'

print_usage() {
  printf "Usage: %s frontend -d <directory> -b vite -f react -l typescript [-e] [-c] [-t] [-s]\n" "$0"
}

while getopts 'd:b:f:l:ects' flag; do
  case "${flag}" in
    d) DIRECTORY="${OPTARG}" ;;
    b) BUNDLER="${OPTARG}" ;;
    f) FRAMEWORK="${OPTARG}" ;;
    l) LANGUAGE="${OPTARG}" ;;
    e) ELECTRON='true' ;;
    c) CAPACITOR='true' ;;
    t) TAILWIND='true' ;;
    s) SHADCN='true' ;;
    *) print_usage
       exit 1 ;;
  esac
done

echo -e "Building ${DIRECTORY} with ${BUNDLER} and ${FRAMEWORK} in ${LANGUAGE}.\nElectron: ${ELECTRON}\nCapacitor: ${CAPACITOR}\nTailwind: ${TAILWIND}\nShadcn: ${SHADCN}"

if [ -z "$BUNDLER" ] || [ -z "$FRAMEWORK" ] || [ -z "$LANGUAGE" ] || [ -z "$DIRECTORY" ]; then
  print_usage
  exit 1
fi
if [ "$SHADCN" = "true" ] && [ "$TAILWIND" != "true" ]; then
  printf "Shadcn requires the Tailwind option (-t).\n"
  exit 1
fi
if [ "$BUNDLER" = "vite" ] && [ "$FRAMEWORK" = "react" ] && [ "$LANGUAGE" = "typescript" ]; then
  PROJECT_NAME=$(basename "$DIRECTORY")
  PROJECT_PARENT=$(dirname "$DIRECTORY")
  mkdir -p "$PROJECT_PARENT"
  PROJECT_PARENT=$(cd "$PROJECT_PARENT" && pwd) || exit 1
  PROJECT_DIRECTORY="$PROJECT_PARENT/$PROJECT_NAME"

  cd "$PROJECT_PARENT" || exit 1
  npx --yes create-vite@latest "$PROJECT_NAME" --template react-ts --no-interactive --no-immediate

  cd "$PROJECT_DIRECTORY" || exit 1
  npm install --no-fund --no-audit
  npm install -D oxlint --no-fund --no-audit

  OPTIONAL_DEPENDENCIES=''
  OPTIONAL_DEV_DEPENDENCIES=''

  if [ "$SHADCN" = "true" ]; then
    OPTIONAL_DEPENDENCIES="$OPTIONAL_DEPENDENCIES @fontsource-variable/inter"
  fi
  if [ "$TAILWIND" = "true" ]; then
    OPTIONAL_DEV_DEPENDENCIES="$OPTIONAL_DEV_DEPENDENCIES tailwindcss @tailwindcss/vite"
  fi
  if [ "$ELECTRON" = "true" ]; then
    OPTIONAL_DEV_DEPENDENCIES="$OPTIONAL_DEV_DEPENDENCIES electron concurrently wait-on"
  fi
  if [ "$CAPACITOR" = "true" ]; then
    OPTIONAL_DEPENDENCIES="$OPTIONAL_DEPENDENCIES @capacitor/core"
    OPTIONAL_DEV_DEPENDENCIES="$OPTIONAL_DEV_DEPENDENCIES @capacitor/cli"
  fi
  if [ -n "$OPTIONAL_DEPENDENCIES" ]; then
    npm install $OPTIONAL_DEPENDENCIES --no-fund --no-audit
  fi
  if [ -n "$OPTIONAL_DEV_DEPENDENCIES" ]; then
    npm install -D $OPTIONAL_DEV_DEPENDENCIES --no-fund --no-audit
  fi

  if [ "$TAILWIND" = "true" ]; then
    sed -i '/import react from/a import tailwindcss from "@tailwindcss\/vite"' vite.config.ts
    sed -i 's/plugins: \[react()\]/plugins: [react(), tailwindcss()]/' vite.config.ts
    printf '\n@import "tailwindcss";\n' >> src/index.css
  fi

  if [ "$SHADCN" = "true" ]; then
    sed -i '/"moduleResolution": "bundler",/a\    "paths": { "@/*": ["./src/*"] },' tsconfig.app.json
    sed -i "/import react from/a import { fileURLToPath, URL } from 'node:url'" vite.config.ts
    sed -i '/plugins: \[/i\  resolve: {\n    alias: {\n      "@": fileURLToPath(new URL("./src", import.meta.url)),\n    },\n  },' vite.config.ts

    npx --yes shadcn@latest init --preset b27GcrRo --template vite --yes
    npx --yes shadcn@latest add button card badge --yes
    cp -R "$SCRIPT_DIRECTORY/shadcn-template/src/." src/
  fi

  if [ "$ELECTRON" = "true" ]; then
    if [ "$(uname -s)" = "Linux" ] && [ "${SCAFFOLD_CONTAINER:-false}" != "true" ]; then
      ELECTRON_SANDBOX="node_modules/electron/dist/chrome-sandbox"
      sudo chown root:root "$ELECTRON_SANDBOX"
      sudo chmod 4755 "$ELECTRON_SANDBOX"
    fi
    mkdir -p electron
    cp "$SCRIPT_DIRECTORY/electronMain.cjs" electron/main.cjs
    npm pkg set main="electron/main.cjs"
    npm pkg set 'scripts.electron:dev=concurrently -k "vite --host 127.0.0.1" "wait-on http://127.0.0.1:5173 && electron electron/main.cjs"'
  fi

  if [ "$CAPACITOR" = "true" ]; then
    APP_ID_NAME=$(printf '%s' "$PROJECT_NAME" | tr -cd '[:alnum:]_')
    case "$APP_ID_NAME" in
      [0-9]*) APP_ID_NAME="app$APP_ID_NAME" ;;
    esac
    CI=1 npx --yes cap init "$PROJECT_NAME" "com.example.$APP_ID_NAME" --web-dir dist
  fi
fi
