# MiniMind-
MiniMind 训练与使用全流程指南
学习如何训练模型参考
https://github.com/jingyaogong/minimind

自己不会弄让OpenCode 来完成项目搭建和下载对AI一句话
https://gh-proxy.at9.net/jingyaogong/minimind    读下这个项目，我这台电脑能运行吗

一边聊天一边AI给你做了
# 🚀 MiniMind 训练与使用全流程指南

本项目分为三个核心阶段：**预训练 (Pretraining)** $\rightarrow$ **指令微调 (SFT)** $\rightarrow$ **模型使用 (Inference/WebUI)**。

## 📋 流程概览
1. **第一阶段**：运行 `run_pretrain.bat` $\rightarrow$ 得到 `out\pretrain_768.pth`。
2. **第二阶段**：运行 SFT 脚本 $\rightarrow$ 得到 `out\full_sft_768.pth`。
3. **第三阶段**：使用 `eval_llm.py` 或 `WebUI` 进行对话。

---

## 🛠 第一阶段：预训练 (Pretraining)

**目标**：从零开始训练基础模型。

* **启动方式**：直接双击运行 `run_pretrain.bat`。
* **预计耗时**：约 3.7 ~ 4 小时（1 个 epoch）。
* **产出文件**：`out\pretrain_768.pth` (约 131MB)。
* **断点续训**：
    * 系统每 1000 步（约 7 分钟）会自动保存一次 `checkpoints\`。
    * 如果训练中断，使用命令：`.\run_pretrain.bat -Resume` 继续训练。

---

## 🛠 第二阶段：指令微调 (SFT)

**目标**：在预训练模型基础上，通过指令数据提升对话能力。

你可以根据需求选择两种路径：

### 路径 A：快速微调（使用子集数据）
* **特点**：速度快（约 4 小时），模型能聊，但能力稍弱。
* **命令**：
  ```powershell
  cd D:\xiaomoxing\minimind
  .\run_sft.bat -Data dataset\sft_t2t_mini.jsonl
  ```

### 路径 B：全量微调（推荐）
* **特点**：模型能力最强，效果最完整。
* **启动方式**：使用 `run_sft_full.bat`。
* **手动执行命令**（备用）：
  ```powershell
  cd D:\xiaomoxing\minimind\trainer
  ..\.venv\Scripts\python.exe -u train_full_sft.py --batch_size 8 --log_interval 50 --epochs 1
  ```
* **断点续训**：使用 `run_sft_resume.bat`。
* **产出文件**：`out\full_sft_768.pth`。

---

## 💬 第三阶段：模型使用与部署

完成 SFT 后，你可以通过以下三种方式使用模型：

### 1. 直接命令行对话 (最快)
直接在根目录下运行，无需转换格式：
```powershell
cd D:\xiaomoxing\minimind
.\.venv\Scripts\python.exe eval_llm.py --weight full_sft
```

### 2. 转换为 HuggingFace (HF) 格式
如果你想使用 Transformers 库或上传模型，需先转换：
```powershell
cd D:\xiaomoxing\minimind\scripts
..\.venv\Scripts\python.exe convert_model.py
# 转换后的输出路径为: ../out/full_sft_hf
```

### 3. 启动 Web 界面 (可视化)
转换完成后，将模型移动到 scripts 目录并启动 Streamlit：
```powershell
# 1. 移动模型 (Windows 命令)
Copy-Item -Recurse ..\out\full_sft_hf ..\scripts\full_sft_hf

# 2. 启动 WebUI
cd D:\xiaomoxing\minimind\scripts
..\.venv\Scripts\streamlit.exe run web_demo.py
```

---

## ⚠️ 技术细节与注意事项 (Tips)

### 💻 Windows 环境适配
* **多进程问题**：由于训练脚本没有 `if __name__ == '__main__':` 保护，**严禁**设置 `--num_workers > 0`，否则会导致进程无限递归。请保持默认值 `0`。
* **显卡精度**：如果你使用的是 Turing 架构显卡（如 RTX 20系列），由于不支持原生 `bf16`，日志显示 `"已回退为 float16"` 是正常现象，代码已自动处理。

### 🌡 显卡功耗与温度管理
 比如用RTX2070显卡训练。
如果训练时显卡过热，可以通过管理员权限调整功耗墙：

| 模式 | 命令 | 说明 |
| :--- | :--- | :--- |
| **低功耗模式** | `nvidia-smi -pl 140` | 降低功耗，减小发热 |
| **高功耗模式** | `nvidia-smi -pl 175` | 提升性能 |

**监控建议**：
使用 `nvidia-smi -l 5` 每 5 秒监控一次温度。**如果温度超过 85°C，请立即按下 `Ctrl+C` 停止训练，并改用低功耗模式。**
