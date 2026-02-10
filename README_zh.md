# OmniParser: 纯视觉 GUI 智能体屏幕解析工具

<p align="center">
  <img src="imgs/logo.png" alt="Logo">
</p>

[![arXiv](https://img.shields.io/badge/Paper-green)](https://arxiv.org/abs/2408.00203)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**OmniParser** 是一个全面的屏幕解析方法，能够将用户界面截图转化为结构化且易于理解的元素。这显著增强了 GPT-4V 等模型生成能够准确对应界面区域的动作的能力。

## 最新动态 (News)
- **[2025/3]** 支持轨迹的本地记录，您可以结合 OmniParser+OmniTool 为您所在领域的智能体构建训练数据管道。[文档编写中]
- **[2025/3]** 我们正在逐步增加多智能体编排功能，并改进 OmniTool 的用户界面以提供更好的体验。
- **[2025/2]** 发布 **OmniParser V2** [模型权重](https://huggingface.co/microsoft/OmniParser-v2.0)。[观看视频](https://1drv.ms/v/c/650b027c18d5a573/EWXbVESKWo9Buu6OYCwg06wBeoM97C6EOTG6RjvWLEN1Qg?e=alnHGC)
- **[2025/2]** 推出 **OmniTool**：通过 OmniParser + 您选择的视觉模型来控制 Windows 11 虚拟机。OmniTool 开箱即支持以下大语言模型 - OpenAI (4o/o1/o3-mini), DeepSeek (R1), Qwen (2.5VL) 或 Anthropic Computer Use。[观看视频](https://1drv.ms/v/c/650b027c18d5a573/EehZ7RzY69ZHn-MeQHrnnR4BCj3by-cLLpUVlxMjF4O65Q?e=8LxMgX)
- **[2025/1]** V2 版本即将到来。OmniParser v2 在新的 grounding 基准测试 [Screen Spot Pro](https://github.com/likaixin2000/ScreenSpot-Pro-GUI-Grounding/tree/main) 上达到了 **39.5%** 的新 SOTA 结果！详情请阅读[此处](https://github.com/microsoft/OmniParser/tree/master/docs/Evaluation.md)。
- **[2024/11]** 发布 OmniParser V1.5，特性包括：1) 更细粒度/小图标的检测，2) 预测每个屏幕元素是否可交互。示例见 `demo.ipynb`。
- **[2024/10]** OmniParser 成为 HuggingFace 模型中心排名第一的趋势模型（始于 2024/10/29）。
- **[2024/10]**欢迎在 [HuggingFace Space](https://huggingface.co/spaces/microsoft/OmniParser) 上查看我们的演示！
- **[2024/10]** 交互区域检测模型和图标功能描述模型均已发布！[HuggingFace 模型](https://huggingface.co/microsoft/OmniParser)
- **[2024/09]** OmniParser 在 [Windows Agent Arena](https://microsoft.github.io/WindowsAgentArena/) 上取得了最佳性能！

## 安装指南 (Install)

首先克隆代码仓库，然后安装环境：

```bash
cd OmniParser
conda create -n "omni" python==3.12
conda activate omni
pip install -r requirements.txt
```

### 下载模型权重

请确保在 `weights` 文件夹中下载了 V2 权重（确保 caption 权重文件夹名为 `icon_caption_florence`）。如果未下载，请运行以下命令：

```bash
# 下载模型权重到本地目录 OmniParser/weights/
for f in icon_detect/{train_args.yaml,model.pt,model.yaml} icon_caption/{config.json,generation_config.json,model.safetensors}; do huggingface-cli download microsoft/OmniParser-v2.0 "$f" --local-dir weights; done
mv weights/icon_caption weights/icon_caption_florence
```

## 使用示例 (Examples)

我们在 `demo.ipynb` 中提供了一些简单的示例。

## Gradio 演示

要运行 Gradio 演示，只需运行：

```bash
python gradio_demo.py
```

## 模型权重许可 (License)

对于 HuggingFace 模型中心的模型检查点，请注意：
- **icon_detect** 模型使用 **AGPL** 许可，因为它继承自原始的 YOLO 模型。
- **icon_caption_blip2** 和 **icon_caption_florence** 使用 **MIT** 许可。

请参阅每个模型文件夹中的 LICENSE 文件：https://huggingface.co/microsoft/OmniParser。


## 部署与 API 服务

我们提供了详细的部署指南和一键部署脚本，支持快速搭建 RESTful API 服务。

- **[部署指南 (DEPLOY_zh.md)](DEPLOY_zh.md)**: 包含环境配置、模型下载和常见问题解答。
- **一键部署脚本**:
    - **Linux/macOS**: 运行 `./deploy.sh`
    - **Windows**: 运行 `deploy.ps1`


服务启动后，API 文档可访问 `http://localhost:8000/docs`。

## 引用 (Citation)


我们的技术报告可以在[这里](https://arxiv.org/abs/2408.00203)找到。
如果您觉得我们的工作有用，请考虑引用：

```bibtex
@misc{lu2024omniparserpurevisionbased,
      title={OmniParser for Pure Vision Based GUI Agent}, 
      author={Yadong Lu and Jianwei Yang and Yelong Shen and Ahmed Awadallah},
      year={2024},
      eprint={2408.00203},
      archivePrefix={arXiv},
      primaryClass={cs.CV},
      url={https://arxiv.org/abs/2408.00203}, 
}
```
