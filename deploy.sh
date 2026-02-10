#!/bin/bash

# OmniParser 一键部署脚本 (Linux)
# 
# 此脚本将自动执行以下操作：
# 1. 检查 Python 环境
# 2. 创建并激活虚拟环境
# 3. 安装依赖
# 4. 下载模型权重
# 5. 启动服务

set -e

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo_green() { echo -e "${GREEN}$1${NC}"; }
echo_yellow() { echo -e "${YELLOW}$1${NC}"; }
echo_error() { echo -e "${RED}$1${NC}"; }

# 1. 检查 Python
if ! command -v python3 &> /dev/null; then
    echo_error "未检测到 python3，请先安装 Python 3.10+。"
    exit 1
fi

PYTHON_VERSION=$(python3 --version)
echo_green "检测到 Python: $PYTHON_VERSION"

# 2. 创建虚拟环境
VENV_DIR="venv"
if [ ! -d "$VENV_DIR" ]; then
    echo_yellow "正在创建虚拟环境 '$VENV_DIR'..."
    python3 -m venv "$VENV_DIR"
else
    echo_yellow "虚拟环境 '$VENV_DIR' 已存在。"
fi

# 激活虚拟环境
source "$VENV_DIR/bin/activate"

# 3. 安装依赖
echo_yellow "正在安装/更新依赖..."
pip install --upgrade pip
pip install huggingface_hub
pip install -r requirements.txt

# 4. 下载模型权重
WEIGHTS_DIR="weights"
mkdir -p "$WEIGHTS_DIR"

echo_yellow "正在检查模型权重..."

# 检查关键文件
MODEL_FILES=(
    "weights/icon_detect/model.pt"
    "weights/icon_caption_florence/model.safetensors"
)

NEED_DOWNLOAD=false
for file in "${MODEL_FILES[@]}"; do
    if [ ! -f "$file" ]; then
        NEED_DOWNLOAD=true
        break
    fi
done

if [ "$NEED_DOWNLOAD" = true ]; then
    echo_yellow "正在下载模型权重 (这可能需要一些时间)..."
    
    # icon_detect
    huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/train_args.yaml --local-dir weights
    huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.pt --local-dir weights
    huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.yaml --local-dir weights
    
    # icon_caption
    huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/config.json --local-dir weights
    huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/generation_config.json --local-dir weights
    huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/model.safetensors --local-dir weights

    # 重命名文件夹
    if [ -d "weights/icon_caption" ]; then
        if [ -d "weights/icon_caption_florence" ]; then
            rm -rf "weights/icon_caption_florence"
        fi
        mv weights/icon_caption weights/icon_caption_florence
    fi
    
    echo_green "模型下载完成。"
else
    echo_green "检测到模型权重已存在，跳过下载。"
fi

# 5. 启动服务
echo_green "准备就绪！正在启动 API 服务..."
echo_green "访问 http://localhost:8000/docs 查看 API 文档"

exec uvicorn server:app --host 0.0.0.0 --port 8000
