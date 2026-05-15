<div align="center">

# SCIAS

## 面向智慧课堂的师生行为智能检测与分析系统

**S**mart **C**lassroom **I**ntelligence **A**nalysis **S**ystem

![C++](https://img.shields.io/badge/C%2B%2B-17-blue)
![Qt](https://img.shields.io/badge/Qt-6.5%2B-green)
![ONNX Runtime](https://img.shields.io/badge/ONNX%20Runtime-GPU-red)
![License](https://img.shields.io/badge/License-MIT-orange)

</div>

---

## 系统简介

SCIAS 是一套基于 AI 的智慧课堂行为分析系统，利用 YOLOv11 深度学习模型实时检测课堂中师生的行为状态，并通过多模态大模型生成专业的教育督导报告。系统集成了实时视频分析、课堂考勤、数据统计和 AI 专家督导四大功能模块。

<div align="center">
<img src="res/logo/logo.png" width="80">
</div>

## 核心功能

| 模块 | 说明 |
|------|------|
| **实时监控** | 基于 YOLOv11 的课堂行为实时检测，支持多目标跟踪 |
| **课堂考勤** | 自动识别学生出勤状态，生成考勤记录 |
| **数据分析** | 师生行为多维分析，生成时间序列图表（参与度、丰富度、分化指数等） |
| **AI 专家督导** | 接入智谱 GLM-4V 多模态大模型，对分析图表进行专业教育诊断 |

## 技术栈

- **UI 框架**: Qt 6.5+ (QML / FluentUI)
- **推理引擎**: ONNX Runtime GPU (CUDA 12.x)
- **视觉库**: OpenCV 4.8
- **AI 模型**: YOLOv11 (ONNX)
- **大模型**: 智谱 GLM-4V (多模态视觉分析)
- **构建系统**: CMake 3.16+
- **语言**: C++17 / Python / QML

## 环境要求

| 依赖 | 版本 |
|------|------|
| Qt | 6.5+ (MSVC 2019 x64) |
| CMake | 3.16+ |
| Visual Studio | 2019/2022 (MSVC) |
| CUDA | 12.x |
| Python | 3.10+ (AI 督导模块) |
| ONNX Runtime GPU | 1.22.1 |
| OpenCV | 4.8 |

## 项目结构

```
SCIAS/
├── CMakeLists.txt          # CMake 构建配置
├── res.qrc                 # Qt 资源文件
├── src/                    # C++ 入口
├── qml/                    # QML 界面 + 后端逻辑 (YOLO 推理、视频渲染)
├── res/                    # 图标与资源
├── agent/                  # AI 专家督导 (Python + 智谱 API)
├── model/                  # ONNX 模型 + 配置文件
│   ├── config/             # 各场景模型配置 (YAML)
│   └── *.onnx              # YOLOv11 推理模型
├── 3rd/                    # 第三方依赖
│   ├── onnxruntime/        # ONNX Runtime
│   ├── opencv/             # OpenCV
│   └── yaml-cpp/           # YAML 解析库
└── .gitignore
```

## 快速开始

### 1. 获取依赖

由于 `3rd/` 和 `model/` 目录文件较大（约 8GB），未纳入 Git 版本控制。需要从以下来源获取：

- **ONNX Runtime GPU 1.22.1**: 从 [ONNX Runtime releases](https://github.com/microsoft/onnxruntime/releases/tag/v1.22.1) 下载 `onnxruntime-win-x64-gpu-1.22.1.zip`，解压至 `3rd/`
- **OpenCV 4.8**: 从 [OpenCV releases](https://github.com/opencv/opencv/releases/tag/4.8.0) 下载 Windows 预编译包
- **YOLOv11 ONNX 模型**: 使用 Ultralytics YOLOv11 导出，或联系项目维护者获取

### 2. 构建项目

```bash
mkdir build && cd build
cmake .. -G "Visual Studio 17 2022" -A x64
cmake --build . --config Release
```

或在 Qt Creator 中打开 `CMakeLists.txt`，选择 MSVC 2019/2022 Kit 直接构建。

### 3. 运行

构建完成后，可执行文件位于 `build/bin/` 或 `build/Release/` 目录下。

> **注意**: 首次运行需确保 CUDA 驱动已安装，且 `3rd/` 下的 DLL 文件已正确复制到可执行文件目录。

## AI 专家督导配置

在 `agent/call_agent.py` 中配置你的智谱 API Key：

```python
agent = SCIASVisionAgent(api_key="your_zhipu_api_key_here")
```

系统会自动将分析生成的图表发送给 GLM-4V 多模态大模型，获取专业的教育诊断报告。

## 行为识别编码体系

**教师行为**: Normal 讲解 | Board 板书 | Book 课本 | Slides 幻灯片 | Using-multimedia 多媒体
**学生行为**: Attend 专注 | Writing 写字 | Bow-Head 低头 | Using-Phone 手机 | Yawn 打哈欠 | Sleeping 睡觉

## 版权信息

Copyright © 2026 School of Computer Science and Technology, DGUT
