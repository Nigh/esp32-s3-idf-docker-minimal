# esp32-s3-idf-docker-slim

ESP32-S3 的最小化 ESP-IDF 开发环境 Docker 镜像。

- Docker Hub 镜像：`xianii/esp32-s3-dev-slim`
- 当前 IDF 版本来源：`Dockerfile` 中的 `ARG IDF_VERSION`（当前为 `v5.5.3`）

---

## 1. VS Code Dev Container 配置

你可以在项目中新增 `.devcontainer/devcontainer.json`，示例如下：

```json
{
  "name": "ESP-IDF v5.5.3 (ultra-lean)",
  "dockerComposeFile": "./docker-compose.yml",
  "service": "esp-dev",
  "workspaceFolder": "/workspace",
  "postCreateCommand": "bash -lc 'idf.py --version && python3 --version'",

  "shutdownAction": "stopCompose",

  "customizations": {
    "vscode": {
      "settings": {
        "terminal.integrated.defaultProfile.linux": "bash",
        "files.eol": "\n",
        "C_Cpp.default.configurationProvider": "ms-vscode.cmake-tools"
      },
      "extensions": [
        "ms-vscode.cpptools",
        "ms-vscode.cmake-tools",
        "ms-python.python",
        "ms-vscode.makefile-tools"
      ]
    }
  },

  "remoteUser": "root"
}
```

---

## 2. 本地构建

如果你要本地修改 Dockerfile 并测试：

```bash
docker build -t esp32-s3-dev-slim:local .
docker run --rm -it -v /absolute/path/to/your_project:/workspace esp32-s3-dev-slim:local bash
```
