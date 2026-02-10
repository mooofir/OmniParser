<#
.SYNOPSIS
OmniParser 一键部署脚本 (Windows)

.DESCRIPTION
此脚本将自动执行以下操作：
1. 检查 Python 环境
2. 创建并激活虚拟环境 (可选)
3. 安装依赖
4. 下载模型权重 (需安装 huggingface-cli)
5. 启动服务

.NOTES
文件名: deploy.ps1
作者: OmniParser Team
#>

# 设置错误处理
$ErrorActionPreference = "Stop"

# 检查 Python 是否安装
try {
    $pythonVersion = python --version 2>&1
    Write-Host "检测到 Python: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Error "未检测到 Python，请先安装 Python 3.10+。"
    exit 1
}

# 虚拟环境名称
$VenvName = "venv"

# 检查虚拟环境是否存在，不存在则创建
if (-not (Test-Path $VenvName)) {
    Write-Host "正在创建虚拟环境 '$VenvName'..." -ForegroundColor Cyan
    python -m venv $VenvName
} else {
    Write-Host "虚拟环境 '$VenvName' 已存在。" -ForegroundColor Yellow
}

# 激活虚拟环境
$VenvPath = ".\$VenvName\Scripts\Activate.ps1"
if (Test-Path $VenvPath) {
    Write-Host "正在激活虚拟环境..." -ForegroundColor Cyan
    # 在当前会话中激活
    & $VenvPath
} else {
    Write-Error "无法找到激活脚本: $VenvPath"
    exit 1
}

# 安装依赖
Write-Host "正在安装/更新依赖..." -ForegroundColor Cyan
pip install --upgrade pip
# 确保安装 huggingface_hub 用于下载模型
pip install huggingface_hub
pip install -r requirements.txt

# 下载模型权重
$WeightsDir = "weights"
if (-not (Test-Path $WeightsDir)) {
    New-Item -ItemType Directory -Force -Path $WeightsDir | Out-Null
}

Write-Host "正在检查模型权重..." -ForegroundColor Cyan

# 定义模型文件列表 (简化检查，只检查关键文件是否存在)
$ModelFiles = @(
    "weights/icon_detect/model.pt",
    "weights/icon_caption_florence/model.safetensors"
)

$NeedDownload = $false
foreach ($file in $ModelFiles) {
    if (-not (Test-Path $file)) {
        $NeedDownload = $true
        break
    }
}

if ($NeedDownload) {
    Write-Host "正在下载模型权重 (这可能需要一些时间)..." -ForegroundColor Yellow
    # 使用 huggingface-cli 下载
    try {
        # icon_detect
        huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/train_args.yaml --local-dir weights
        huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.pt --local-dir weights
        huggingface-cli download microsoft/OmniParser-v2.0 icon_detect/model.yaml --local-dir weights
        
        # icon_caption
        huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/config.json --local-dir weights
        huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/generation_config.json --local-dir weights
        huggingface-cli download microsoft/OmniParser-v2.0 icon_caption/model.safetensors --local-dir weights

        # 重命名文件夹以匹配代码预期
        if (Test-Path "weights/icon_caption") {
            if (Test-Path "weights/icon_caption_florence") {
                Remove-Item -Recurse -Force "weights/icon_caption_florence"
            }
            Rename-Item "weights/icon_caption" "icon_caption_florence"
        }
        
        Write-Host "模型下载完成。" -ForegroundColor Green
    } catch {
        Write-Error "模型下载失败，请检查网络连接或手动下载。"
        exit 1
    }
} else {
    Write-Host "检测到模型权重已存在，跳过下载。" -ForegroundColor Green
}

# 启动服务
Write-Host "准备就绪！正在启动 API 服务..." -ForegroundColor Green
Write-Host "访问 http://localhost:8000/docs 查看 API 文档" -ForegroundColor Cyan

uvicorn server:app --host 0.0.0.0 --port 8000
