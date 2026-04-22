# esp-idf-docker-slim

[中文](README.zh.md)

This is a slim Docker environment derived from the official ESP-IDF development image, with an image size roughly 30% smaller than the official setup.

- Docker Hub image: `xianii/esp-idf-slim`
- IDF version source: `ARG IDF_VERSION` in `Dockerfile` (currently `v5.5.3`)

---

## 1. Quick Start (from Docker Hub)

```bash
docker compose pull
docker compose run --rm esp-dev bash
```

Inside the container, you can run:

```bash
idf.py --version
idf.py build
```

The image also includes a minimal AI/dev productivity toolchain:

- `rg` (`ripgrep`): fast code/text search
- `fd` (`fd-find` alias): fast file discovery
- `jq`: JSON parsing and transformation
- `less`: pager for long output
- `lsof`, `procps`: process and port troubleshooting
- `file`, `tree`: file inspection and quick directory overview

---

## 2. Unified VS Code Dev Container Setup

### 2.1 Create the config file

Create this file in your project: `.devcontainer/devcontainer.json`

Example:

```json
{
  "name": "ESP-IDF v5.5.3 (slim)",
  "dockerComposeFile": ["../docker-compose.yml"],
  "service": "esp-dev",
  "workspaceFolder": "/workspace",
  "postCreateCommand": "bash -lc 'idf.py --version && python3 --version'",
  "shutdownAction": "stopCompose",
  "containerEnv": {
    "HOME": "/home/esp"
  },
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-vscode.cpptools",
        "ms-vscode.cmake-tools",
        "ms-python.python",
        "ms-vscode.makefile-tools"
      ]
    }
  }
}
```

### 2.2 Where should `docker-compose.yml` be placed?

- By default, this assumes `docker-compose.yml` is in the project root.
- Since `devcontainer.json` is under `.devcontainer/`, use `../docker-compose.yml`.

### 2.3 Which directory is mapped by default? How to change it?

Current default in `docker-compose.yml`:

```yaml
- ./:/workspace
```

Meaning: **the directory where `docker-compose.yml` is located (usually project root) is mounted to `/workspace` in container**.

If you want to mount a different project directory:

```yaml
- /absolute/path/to/your_project:/workspace
```

### 2.4 Is `/dev` mapping required?

- Build only: you can remove `- /dev:/dev`.
- Flashing or serial debugging: keeping it is recommended.

---

## 3. Local Build and Verification

If you want to build and test the Docker locally:

```bash
docker build -t esp-idf-slim:local .
docker run --rm -it -v /absolute/path/to/your_project:/workspace esp-idf-slim:local bash
```
