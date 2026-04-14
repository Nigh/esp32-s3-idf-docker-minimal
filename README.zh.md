# esp-idf-docker-slim

[English](README.md)

ESP-IDF 官方 Docker 开发环境的 slim版本，比官方镜像小约 30%

- Docker Hub 镜像：`xianii/esp-idf-slim`
- 当前 IDF 版本来源：`Dockerfile` 中的 `ARG IDF_VERSION`（当前为 `v5.5.3`）

---

## 1. 快速使用（Docker Hub）

```bash
docker compose pull
docker compose run --rm esp-dev bash
```

容器内可直接执行：

```bash
idf.py --version
idf.py build
```

---

## 2. VS Code Dev Container 统一配置说明

### 2.1 创建配置文件

在项目目录创建：`.devcontainer/devcontainer.json`

示例内容：

```json
{
  "name": "ESP-IDF v5.5.3 (slim)",
  "dockerComposeFile": ["../docker-compose.yml"],
  "service": "esp-dev",
  "workspaceFolder": "/workspace",
  "postCreateCommand": "bash -lc 'idf.py --version && python3 --version'",
  "shutdownAction": "stopCompose",
  "customizations": {
    "vscode": {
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

### 2.2 docker-compose 文件放哪里？

- 默认假设 `docker-compose.yml` 在项目根目录。
- 因为 `devcontainer.json` 在 `.devcontainer/` 目录下，所以路径写 `../docker-compose.yml`。

### 2.3 默认映射的是哪个目录？如何改？

当前 `docker-compose.yml` 默认是：

```yaml
- ./:/workspace
```

含义：**将 compose 所在目录（通常是项目根目录）映射到容器内 `/workspace`**。

如果你要映射其他目录，改成：

```yaml
- /absolute/path/to/your_project:/workspace
```

### 2.4 `/dev` 映射是否必须？

- 仅编译：可去掉 `- /dev:/dev`。
- 烧录/串口调试：保留。

---

## 3. 本地构建

如果你要本地构建 Docker 并测试：

```bash
docker build -t esp-idf-slim:local .
docker run --rm -it -v /absolute/path/to/your_project:/workspace esp-idf-slim:local bash
```
