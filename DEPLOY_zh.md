# OmniParser 部署指南

本文档提供 OmniParser 项目的详细部署说明，包括环境准备、模型下载和一键启动脚本。

## 目录
- [环境要求](#环境要求)
- [快速部署 (Windows)](#快速部署-windows)
- [手动部署](#手动部署)
- [Docker 部署 (可选)](#docker-部署-可选)
- [常见问题](#常见问题)

## 环境要求

- 操作系统: Windows, Linux, or macOS
- Python: 3.10 或更高版本
- CUDA (推荐): 如果需要 GPU 加速，请安装对应版本的 CUDA Toolkit (推荐 11.8+)
- 硬盘空间: 至少 10GB (用于存储模型权重和依赖)


## 快速部署

### Linux / macOS

我们提供了一个各类 Unix shell 脚本 `deploy.sh`，可以自动处理环境配置、依赖安装和模型下载。

1. 给脚本添加执行权限：
   ```bash
   chmod +x deploy.sh
   ```
2. 运行脚本：
   ```bash
   ./deploy.sh
   ```

### Windows

我们提供了一个 PowerShell 脚本 `deploy.ps1`。


> **注意**: 如果遇到权限错误，请先运行 `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` 允许运行脚本。

脚本将自动执行以下步骤：
1. 创建名为 `venv` 的虚拟环境。
2. 安装所有必要的 Python 依赖。
3. 检查并在缺失时自动从 HuggingFace 下载 OmniParser v2 模型权重。
4. 启动 FastAPI 服务 (默认端口 8000)。

## 手动部署

如果您更喜欢手动管理环境，请按照以下步骤操作：

### 1. 创建虚拟环境

```bash
conda create -n "omni" python==3.12
conda activate omni
# 或者使用 venv
python -m venv venv
# Windows 激活
.\venv\Scripts\activate
# Linux/Mac 激活
source venv/bin/activate
```

### 2. 安装依赖

```bash
pip install -r requirements.txt
pip install huggingface_hub  # 用于下载模型
```

### 3. 下载模型权重

运行以下命令下载模型：

```bash
# 下载模型权重到本地目录 weights/
huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/train_args.yaml --local-dir weights
huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.pt --local-dir weights
huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.yaml --local-dir weights

huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/config.json --local-dir weights
huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/generation_config.json --local-dir weights
huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/model.safetensors --local-dir weights

# 重命名目录以匹配代码
mv weights/icon_caption weights/icon_caption_florence
```

### 4. 启动服务

```bash
python server.py
# 或者
uvicorn server:app --host 0.0.0.0 --port 8000
```

## 常见问题

### Q: 模型下载速度很慢怎么办？
A: `huggingface-cli` 可能会受到网络环境影响。您可以尝试配置 HuggingFace 镜像源，例如：
```bash
export HF_ENDPOINT=https://hf-mirror.com
```
(Windows PowerShell: `$env:HF_ENDPOINT = "https://hf-mirror.com"`)

### Q: 启动时报错 `OutOfMemory`
A: OmniParser 需要加载两个模型 (YOLO 和 Florence-2)。如果显存不足，请尝试在 CPU 上运行 (修改代码中的 device 设置)，或者减小 `batch_size`。

### Q: 缺少 `Weights` 文件夹报错
A: 请确保运行了部署脚本或手动下载了模型，并且目录结构如下：
```
OmniParser/
  weights/
    icon_detect/
      model.pt
      ...
    icon_caption_florence/
      model.safetensors
      ...
```
