FROM debian:bookworm-slim

ARG DEBIAN_FRONTEND=noninteractive
ARG IDF_VERSION=v5.5.3
ARG IDF_PATH=/opt/esp/idf
ARG IDF_TOOLS_PATH=/opt/esp
ARG XPACK_CMAKE_VERSION=3.31.9-1
ARG XPACK_NINJA_VERSION=1.13.1-1

ENV IDF_PATH=${IDF_PATH}
ENV IDF_TOOLS_PATH=${IDF_TOOLS_PATH}
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV PATH=/opt/xpack/cmake/bin:/opt/xpack/ninja/bin:${PATH}

# 最小系统依赖（避免 recommends，减少体积）
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    dfu-util \
    fd-find \
    file \
    git \
    jq \
    libffi-dev \
    less \
    lsof \
    procps \
    ripgrep \
    libssl-dev \
    libusb-1.0-0 \
    make \
    python3 \
    python3-pip \
    python3-venv \
    tree \
    xz-utils \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && rm -rf /var/lib/apt/lists/*

# 使用 xPack 二进制安装 cmake / ninja（最小体积）
# 若 xPack 资产名称变更导致 404，则自动回退到 apt 版本保证可构建
RUN set -eux; \
    mkdir -p /opt/xpack/cmake /opt/xpack/ninja; \
    if curl -fL "https://github.com/xpack-dev-tools/cmake-xpack/releases/download/v${XPACK_CMAKE_VERSION}/xpack-cmake-${XPACK_CMAKE_VERSION}-linux-x64.tar.gz" -o /tmp/xpack-cmake.tar.gz \
      && curl -fL "https://github.com/xpack-dev-tools/ninja-build-xpack/releases/download/v${XPACK_NINJA_VERSION}/xpack-ninja-build-${XPACK_NINJA_VERSION}-linux-x64.tar.gz" -o /tmp/xpack-ninja.tar.gz; then \
        tar -xzf /tmp/xpack-cmake.tar.gz -C /opt/xpack/cmake --strip-components=1; \
        tar -xzf /tmp/xpack-ninja.tar.gz -C /opt/xpack/ninja --strip-components=1; \
        rm -f /tmp/xpack-cmake.tar.gz /tmp/xpack-ninja.tar.gz; \
        ln -sf /opt/xpack/cmake/bin/cmake /usr/bin/cmake; \
        ln -sf /opt/xpack/ninja/bin/ninja /usr/bin/ninja; \
    else \
        echo "[WARN] xPack 下载失败，回退到 apt 安装 cmake/ninja-build"; \
        apt-get update; \
        apt-get install -y --no-install-recommends cmake ninja-build; \
        rm -rf /var/lib/apt/lists/*; \
    fi; \
    cmake --version; \
    ninja --version

RUN mkdir -p /opt/esp \
    && git clone --depth=1 --branch "${IDF_VERSION}" https://github.com/espressif/esp-idf.git "${IDF_PATH}" \
    && git -C "${IDF_PATH}" submodule update --init --recursive --depth 1

# 安装所有目标工具链
RUN "${IDF_PATH}/install.sh" \
    && python3 -m pip cache purge || true

# shell 启动即自动加载 IDF 环境，避免每次手动 get_idf
RUN printf '%s\n' \
    'export IDF_PATH=/opt/esp/idf' \
    'export IDF_TOOLS_PATH=/opt/esp' \
    '. /opt/esp/idf/export.sh >/dev/null 2>&1' \
    > /etc/profile.d/esp-idf.sh \
    && chmod +x /etc/profile.d/esp-idf.sh \
    && printf '%s\n' \
    '[ -f /etc/profile.d/esp-idf.sh ] && . /etc/profile.d/esp-idf.sh' \
    >> /root/.bashrc

WORKDIR /workspace
