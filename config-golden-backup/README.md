# 黄金配置备份（2026-11-30）

> 这是**经过验证的、四个模型全部正常**的服务器配置快照。
> 用途：当配置被 `setup.py --setup` 重新生成、或出现异常时，按本说明一键恢复。

## ⚠️ 最重要的教训：为什么配置会"坏掉"

PolyStrata 的 `setup.py --setup` **不会**把 `reasoning_budget_tokens` 写进生成的配置。
而服务器有个默认行为：**你不设思考上限，它就按"输出上限的四分之三"去思考**。
当客户端传 `max_tokens=200000` 时，它会推导出约 **15 万 token 的思考预算**，
导致模型空转几十分钟不输出答案（表现为卡死/重复啰嗦）。

**这个字段不是被删的，是 `setup.py` 生成新配置时天然不带。**
所以：每次跑 `setup.py --setup` 重新生成配置后，**必须重新补上这一行**。

四个配置里都已包含：
```json
"reasoning_budget_tokens": 1024
```

## 本备份包含什么

### 运行配置（4 个，`strata-*.json`）
全部带着 `reasoning_budget_tokens: 1024`，256K 上下文，MTP/Tail Skip/会话缓存/int8 KV 原样保留：
- `strata-qwen36-...-q4_k_m.json` — Qwen3.6-35B-A3B Heretic Q4_K_M（8080，55-59 tok/s，`--tail-skip 6`）
- `strata-gemma4-...-q2_k_xl.json` — Gemma4 26B Q2_K_XL（8081，42-44 tok/s）
- `strata-gemma4-...-q4_k_m.json` — Gemma4 26B Q4_K_M（8082，32 tok/s）
- `strata-groot-q4_k_m.json` — Groot 19B-A3B Q4_K_M（8083，46-48 tok/s）

### 启动脚本（5 个，`*.bat`）
- `start_poly8080.bat` — Qwen 启动（含 `set STRATA_POLY_MIRROR=1`）
- `run-gemma4-...q2_k_xl.bat`、`run-gemma4-...q4_k_m.bat`、`run-groot-q4_k_m.bat` — 另外三个模型启动脚本
- `switch_model.bat` — 命令行切换脚本（计划任务路径）

### 计划任务定义（4 个，`task_*.xml`）
`schtasks /query /tn <任务名> /xml` 的导出，任务名：
- `poly_qwen36`（Qwen）、`gemma_q2`、`gemma_q4`、`poly_groot`

## 如何恢复

### 场景 1：某个配置文件坏了 / 重新 setup 后丢了思考上限
1. 把对应的 `strata-*.json` 复制回服务器：
   `E:\tools\PolyStrata-main\terminal\`
2. 确认里面**有** `"reasoning_budget_tokens": 1024`（没有就手动加，见上）。
3. 让配置生效：
   - **web 面板切换**：直接在面板切到该模型即可（切换时会读新 config）。
   - **计划任务路径**：`E:\tools\switch_model.bat {qwen|q2|q4|groot}`，或
     `schtasks /end /tn <任务名> && taskkill /f /im strata-poly.exe && schtasks /run /tn <任务名>`。

### 场景 2：启动脚本坏了
把对应 `.bat` 复制回原位：
- `start_poly8080.bat` → `E:\tools\`
- `run-*.bat` → `E:\tools\PolyStrata-main\terminal\`
- `switch_model.bat` → `E:\tools\`

### 场景 3：计划任务丢了
用 XML 重建（以 poly_qwen36 为例，在服务器管理员 CMD 执行）：
```
schtasks /create /tn poly_qwen36 /xml "E:\tools\PolyStrata-main\terminal\task_poly_qwen36.xml" /f
```
其余三个任务名同理。

## 验证配置是否正常

切换/启动后，用原故障条件验证（不传 budget，故意给超大 max_tokens）：
```
POST http://10.0.0.14:8080/v1/chat/completions
Authorization: Bearer sk-gemma-local
{
  "model": "<该模型 id>",
  "messages": [{"role":"user","content":"What is 17 * 23? Answer with just the number."}],
  "max_tokens": 200000
}
```
**正常表现**：几秒内返回 `391`，引擎日志显示 `budget 1024 (max 200000)`，
不出现 `budget 15xxxx` 或长时间只有 `thinking:` 无答案。

## 黄金参数（别乱动，替代方案都实测更慢）
- `--max-context 262144`、`--vram-reserve-mib 120`、默认 int8 KV
- `STRATA_POLY_MIRROR=1`（启动脚本里）、Qwen 专属 `--tail-skip 6`
- `--conversation-cache-mib auto`（8192MiB，最多 4 对话）
- vision 全开（CPU 编码）：`gpu:false, max_tokens:8192, threads:8`
- 不要发 `temperature`/`top_p`/`top_k`

## 备份时间
2026-11-30。当时四个模型均实测正常：
- 四模型逐个 web 切换 + `max_tokens=200000` 验证 → 3-11 秒返回正确答案，无大 budget 日志
- 50 轮连续压力测试 50/50 通过，52.5 tok/s，无卡死、无重复生成
