# Tiel Coder 35B-A3B（第 5 个模型，2026-11-30）

Coder 系列模型，端口 **8084**。这是 3.6 系的 Coder（qwen35moe 架构），PolyStrata 原生支持。

## ⚠️ 关于 Qwen3-Coder-30B-A3B 官方版
官方版架构是 `qwen3moe`，PolyStrata 的 `strata-poly` 引擎**不支持**（架构白名单里没有，只有 qwen35moe/gemma4/glm5next 等）。它只能用 llama.cpp 跑。要 Coder 且留在 PolyStrata 体系里，就用这个 Tiel Coder。

## 配置要点（调参后 49.9 tok/s）
- `--max-context 262144`、`--vram-reserve-mib 120`、`--tail-skip 6`、`--conversation-cache-mib auto`
- `reasoning_budget_tokens: 1024`（防止 thinking 失控）
- 启动 bat 含 `STRATA_POLY_MIRROR=1`
- 速度演进：32K=41.8 → 256K=46.2 → +tail-skip6=49.9 tok/s

## 安装来源
国内 ModelScope：`peculiar-ragdoll/Tiel-Coder-35B-A3B-GGUF-MTP`
- `Tiel-Coder-35B-A3B-MTP-UD-IQ3_XXS.gguf`（13.6GB，sha256 校验通过）
- `mmproj-BF16.gguf`（902MB）

## 恢复
把 `strata-tiel-ud-iq3_xxs.json` 复制到 `E:\tools\PolyStrata-main\terminal\`，
`run-tiel-ud-iq3_xxs.bat` 同目录。计划任务 `tiel_serve` 启动。
模型文件在 `D:\AI-Models\Tiel-Coder-35B-A3B\`。
