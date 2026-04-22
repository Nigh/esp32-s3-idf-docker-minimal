# esp-idf-docker-slim

[English](README.md)

这是一个基于 ESP-IDF 官方开发镜像裁剪的精简版 Docker 环境，镜像体积约比官方方案小 30%。

- Docker Hub 镜像：`xianii/esp-idf-slim`
- IDF 版本来源：`Dockerfile` 中的 `ARG IDF_VERSION`（当前为 `v5.5.3`）

---

## 1. 快速开始（直接使用 Docker Hub）

```bash
docker compose pull
docker compose run --rm esp-dev bash
```

进入容器后可执行：

```bash
idf.py --version
idf.py build
```

镜像还内置了一组精简但高频的 AI/开发辅助工具链：

- `rg`（`ripgrep`）：快速代码/文本检索
- `fd`（`fd-find` 别名）：快速查找文件
- `jq`：JSON 解析与处理
- `less`：长输出分页查看
- `lsof`、`procps`：进程与端口排查
- `file`、`tree`：文件类型识别与目录结构速览

---

## 2. 统一使用 VS Code Dev Container

### 2.1 创建配置文件

在你的项目中创建：`.devcontainer/devcontainer.json`

示例：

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

### 2.2 `docker-compose.yml` 应该放在哪里？

- 默认假设 `docker-compose.yml` 位于项目根目录。
- 因为 `devcontainer.json` 位于 `.devcontainer/`，所以路径写 `../docker-compose.yml`。

### 2.3 默认映射哪个目录？如何修改？

当前 `docker-compose.yml` 默认挂载：

```yaml
- ./:/workspace
```

含义：**将 `docker-compose.yml` 所在目录（通常是项目根目录）挂载到容器内 `/workspace`**。

如果你希望挂载其他项目目录，可改为：

```yaml
- /absolute/path/to/your_project:/workspace
```

### 2.4 `/dev` 映射是否必须？

- 仅编译：可移除 `- /dev:/dev`。
- 烧录或串口调试：建议保留。

---

## 3. 本地构建与验证

如果你希望在本地构建镜像并测试：

```bash
docker build -t esp-idf-slim:local .
docker run --rm -it -v /absolute/path/to/your_project:/workspace esp-idf-slim:local bash
```
