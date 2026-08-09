# Frontend scaffold CLI

Create a Vite React TypeScript project with optional Tailwind, shadcn/ui,
Electron, and Capacitor setup.

The top-level `scaffold` scripts dispatch subcommands to implementation
scripts. `frontend` is currently the supported subcommand.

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

The callers are `scaffold.sh` and `scaffold.ps1`; the frontend
implementations are `scaffold-frontend.sh` and `scaffold-frontend.ps1`.

## Options

- `-d`: Project directory.
- `-b`: Bundler. Currently `vite`.
- `-f`: Framework. Currently `react`.
- `-l`: Language. Currently `typescript`.
- `-e`: Add Electron development support.
- `-c`: Initialize Capacitor.
- `-t`: Add Tailwind CSS.
- `-s`: Add the shadcn/ui starter. Requires `-t`.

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
docker build -t frontend-scaffold ./scaffold-cli
```

Generate a project into the current directory:

```sh
docker run --rm -it \
  --user "$(id -u):$(id -g)" \
  -v "$PWD:/workspace" \
  frontend-scaffold \
  frontend \
  -d /workspace/my-project \
  -b vite \
  -f react \
  -l typescript \
  -t -s
```

The `--user` option keeps generated files owned by the current Linux user. It
can usually be omitted with Docker Desktop on macOS or Windows.

Electron and Capacitor configuration can be generated in the container, but
Electron GUI execution and native mobile builds still require the appropriate
host runtimes and SDKs. The Electron Linux sandbox ownership step is skipped in
the container and must be configured on the host before running Electron.
