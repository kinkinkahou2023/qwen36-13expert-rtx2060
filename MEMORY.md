# MEMORY.md — 跨 Agent 永久记忆（唤醒文件）

> 任何 agent（Pi / Codex / OpenCode）新会话开始，读这个文件即可接管。
> 唤醒口令：对 agent 说 **"读 MEMORY.md 接管项目"**。
> 位置：`C:\Users\G\Documents\Default Project\MEMORY.md`
> 在线版：https://gist.github.com/kinkinkahou2023/2ff47dcc27ec0c68463ab8a1bba745de
> 仓库版：https://github.com/kinkinkahou2023/qwen36-13expert-rtx2060/blob/main/MEMORY.md

## 0. 项目核心
在 **6GB RTX 2060** 上跑 35B 级大模型：**256K 原生上下文 + 55 tok/s + 视觉**。仓库 0 star 待推广。
- 仓库：https://github.com/kinkinkahou2023/qwen36-13expert-rtx2060
- 硬件：RTX 2060 6GB / Xeon E5-2697 v2（无 AVX2）/ 64GB RAM / driver 576
- 引擎：PolyStrata `strata-poly`，CUDA 12.9 本机为 sm_75 编译

## 1. 四模型（全部 256K 上下文 + 视觉 + key `sk-gemma-local`）
| 选项 | 模型 | 端口 | 任务 | 启动脚本 | decode | 专家显存 |
|---|---|---|---|---|---|---|
| 1 | Qwen3.6-35B-A3B Heretic Q4_K_M ★ | 8080 | poly_qwen36 | E:\tools\start_poly8080.bat | 55-59 | 1413/10496 |
| 2 | Gemma 4 26B UD-Q2_K_XL | 8081 | gemma_q2 | run-gemma4-...q2_k_xl.bat | 42-44 | 717/3840 |
| 3 | Gemma 4 26B UD-Q4_K_M | 8082 | gemma_q4 | run-gemma4-...q4_k_m.bat | 32 | 227/3840 |
| 4 | Groot 19B-A3B Q4_K_M（开机自启） | 8083 | poly_groot | run-groot-q4_k_m.bat | 46-48 | 1129/5248 |

- 切换：桌面 `切换模型.bat` 选 1/2/3/4/5，或服务器 `E:\tools\switch_model.bat {qwen|q2|q4|groot}`
- 纯手动控制，无守护；开机只自动起 Groot；4 端口防火墙已放行
- 聊天页：`http://10.0.0.14:8080/`（换端口对应其他模型）

## 2. ★ 黄金配置（别乱"优化"，替代方案都实测更慢）
- `--max-context 262144`（原生上限，无需 YaRN）
- `--vram-reserve-mib 120`（512 中位 43.9 vs 120 的 54.7）
- KV = 默认 **int8**；禁用 `--kv q8_0`(~25)、`int8k`(慢)、`--kv-resident`(~35)
- `STRATA_POLY_MIRROR=1`（启动脚本里，CPU 专家 pinned，10.8GB/s vs 2.9GB/s）
- Qwen 专属 `--tail-skip 6`（去掉掉到 48.7）
- `--conversation-cache-mib auto`（8192MiB，最多 4 对话）
- 视觉全开：`vision`={exe:strata-vision.exe, mmproj:对应, gpu:false, max_tokens:8192, threads:8}
- **绝不发** `temperature`/`top_p`/`top_k`（关掉 MTP 速度减半）
- 50K prompt：71.5s 冷，再问 5.8s（cache_n=50423 全命中）

## 3. 模型 ID / 客户端配置
- Qwen: `qwen3.6-35b-a3b-uncensored-heretic-native-mtp-preserved-q4_k_m`（旧 `qwen3.6-35b-a3b-heretic-q4_k_m` 已失效 model_not_found）
- Gemma Q2: `gemma-4-26b-a4b-it-ud-q2_k_xl`；Q4: `gemma-4-26b-a4b-it-ud-q4_k_m`；Groot: `groot-19b-a3b-261023-q4_k_m`
- Codex `~/.codex/config.toml` + OpenCode `service.json` key = `sk-gemma-local`（错 key = HTTP 401）
- 本项目 `opencode.json` 是项目级覆盖，刷新脚本只改全局 → 模型显示旧时先查它
- 旧会话固化 model id 在 `~/.local/share/opencode/opencode.db`；无损续写用 `/fork`（自动压缩已关）
- API: `http://10.0.0.14:<port>/v1`，网页: `http://10.0.0.14:<port>/`

## 4. SSH 访问服务器
```
plink: C:\Users\G\QwenTools\plink.exe
hostkey: SHA256:76pIvjrRr/s8bE8JtICMzqX4UenmADnaHuWJDC7098w
pw: g, user: G@10.0.0.14
模板: & $plink -ssh -batch -pw g -hostkey $hk G@10.0.0.14 "cmd /c <命令>"
```
⚠️ 复杂命令写成 .bat 传服务器执行（plink 会拆 `&` 和 `%`）；本机无 Python/Git，有 Node（`C:\Users\G\AppData\Local\node-runtime\node-v22.23.5-win-x64\node.exe`）和 7z；服务器有 Python（`D:\StrataDeploy\control\python\python.exe`）。

## 5. 一键安装包 / 分享
- `installer/install-2060.bat`（推荐）+ `install-any-nvidia.bat`：检测环境 → 选我们验证的 Heretic Q4_K_M（不下官方 23GB）→ 下载 PolyStrata → 7z 组装 CUDA 12.9 → 本地编译 → 0.0.0.0:8080 + key → 计划任务
- `installer/switch_model.bat`：四模型服务器端切换；`installer/README.md`：说明
- GGUF 不进 Git（21.8/9.8/15.8/11.6GB），脚本引导用户放置/下载
- 仓库 README 已推并验证，含全部实测日志和 32K→256K 全过程

## 6. 历史 / 回退
- 桌面：`黄金参数-256K终极版.md`（权威调优）、`64K调优结果.md`、`128K试验记录.md`、`配置快照-改64K前.md`
- 服务器配置备份：`*.bak-128k-golden`、`*.bak-64k-golden`、`*.bak-32k-final`
- 调优史：32K(50) → 64K(55-60) → 128K(58-60) → 256K(55-59)，全部零成本；KV/vram/context 实验已穷尽，别重做

## 7. 跨 Agent 记忆操作（当前会话 2026-11-28 新增）
- **token 落盘**：`C:\Users\G\.config\opencode\gh_token.txt`（明文，读它，别打印），有 `public_repo` + `gist` 权限，目前有效
- **拉取脚本**：`C:\Users\G\Documents\Default Project\pull_memory.js`（双击 `桌面\读MEMORY.bat`）→ 从 Git 拉 MEMORY.md 覆盖本地
- **推送脚本**：`C:\Users\G\Documents\Default Project\push_memory.js` → 更新后推回 Git
- **唤醒**：任何 agent 新会话说"读 MEMORY.md" → 跑 pull_memory.js 并遵循内容；改配置后更新 MEMORY.md + 跑 push_memory.js
- **AGENTS.md**：当前只写"读 MEMORY.md"引导 + Git 读写代码（3-38 行），系统提示词开销由你手动控制（CC Switch 插四要素：Git 地址/token/MEMORY.md/命令解释）
- **Gist**：https://gist.github.com/kinkinkahou2023/2ff47dcc27ec0c68463ab8a1bba745de
- **多会话归档**：`memory/INDEX.md` 已建（时间线），归档整理暂停中（本机无 Python，需用 Node 重写脚本）

## 8. 稳定性故障根因 + 黄金备份（2026-11-30）
- **病根（更正）**：不是"删了"，是 `setup.py --setup` 生成新配置时**天然不写** `reasoning_budget_tokens`；旧 Strata profile 有这行，换 PolyStrata 重新生成时没搬过来。客户端 `max_tokens=200000` + 无 budget → 服务端推导 15 万思考预算 → 卡死
- **已修**：4 个 config 全加 `"reasoning_budget_tokens": 1024`（各自备份 `*.bak-20261130-prethinkfix`）
- **★ 全量设置备份（2026-11-30）**：GitHub `config-golden-backup/full-settings-2026-11-30/`（commit 0dddbd51c45）——5 个模型全部设置：5 config（全带 tail-skip6）+ 4 启动脚本 + 5 expert-profile + 5 tokenizer（每套 5 文件含 chat_template/merges/vocab/token_type/tokenizer.json）+ 4 计划任务 XML，共 43 文件
- **★ 黄金配置备份在 GitHub**：`config-golden-backup/`（commit 026332f20f04）含 4 个修好的 config + 5 启动脚本 + 4 计划任务 XML + 恢复说明 README。以后 setup 重新生成配置后照它恢复/补那行
- **Web 面板切换机制**：`POST /api/models/load` 同 8080 进程内换引擎，切换时读该模型 run config → budget 改动下次切换即生效，无需重启 server
- **实测排除**：MTP(draft 86-100%)、Conversation Cache、Tail Skip 6、CUDA/MoE 均非故障源；50轮压力 50/50 通过、52.5 tok/s、rep=0；强制12K生成 83.7 tok/s 无病态循环
- **验证**：4 模型逐个切换 + max_tokens=200000 全 3-11s 返回正确答案、HUGE_BUDGET_LINES=0
- 注1：当前 PolyStrata 引擎下 `temperature=0` 未关闭 MTP（draft 仍88.8%），与旧 README 描述不同
- 注2：run-*.bat 用固定端口 8081/8082/8083，但 web 面板切换走 /api/models/load 同 8080，switch_model.bat 是另一套（计划任务）路径

## 9. 第 5 个模型：Tiel Coder 35B-A3B（Coder 系列，2026-11-30 新增）
- **和其他模型一样走 8080 web 面板切换**（`POST /api/models/load`），没有独立端口！只用 8080；面板模型数 4→5
- 模型 id `tiel-coder-35b-a3b-ud-iq3_xxs`，key `sk-gemma-local`
- 这是 **3.6 系 Coder**（Ornith 1.5 的 coding 量化，`qwen35moe` 架构，和 Qwen3.6 同架构），PolyStrata 原生支持 `--family tiel`
- ⚠️ **官方版 Qwen3-Coder-30B-A3B 是 `qwen3moe` 架构，strata-poly 不支持**（白名单无此架构），装不了。要 Coder 就用这个 Tiel Coder
- **2026-12-01 升级**：新增 UD-Q4_K_XL（22.75GB），模型 id `tiel-coder-35b-a3b-ud-q4_k_xl`，配置 `strata-tiel-ud-q4_k_xl.json`（同样黄金参数：256K/tail-skip6/vram120/budget1024），面板现 6 个模型。Q4 速度 49.0 tok/s（IQ3_XXS 49.9，基本持平，专家 1008/10496 在显存，质量更高）。两个 Tiel 版本都保留，面板可切。sha256 校验通过（22749880160 字节）
- 安装：`setup.py --setup --family tiel --model UD-IQ3_XXS|UD-Q4_K_XL --gguf-dir D:\AI-Models\Tiel-Coder-35B-A3B ...`（port 8084 只是安装占位，实际不用；国内 ModelScope 源 peculiar-ragdoll）
- **调参后速度 49.9 tok/s**（32K=41.8 → 256K=46.2 → +tail-skip6=49.9）。配置 `strata-tiel-ud-iq3_xxs.json`：`--max-context 262144 --vram-reserve-mib 120 --tail-skip 6 --conversation-cache-mib auto`，`reasoning_budget_tokens:1024`，启动 bat 加 `STRATA_POLY_MIRROR=1`
- 显存：2190/10496 专家在显存（2.2GiB），PCIe 11GB/s；2180+ CPU 专家 pinned 8.5GiB
- **关于 tail-skip 6**：对全部 5 个模型都做了严谨 A/B（2000 tok 长输出，正确答案 391），**全部有收益，已全加**：
  | 模型 | 无 tail-skip | 有 6 | 收益 |
  | Gemma Q2 | 40.6 | 44.7 | +10% |
  | Gemma Q4 | 33.2 | 37.6 | +13% |
  | Groot | 47.1 | 49.2 | +4.5% |
  | Qwen/Tiel | 早就 6（黄金经验） | — | — |
- 实测推翻了"tail-skip 只适用 qwen35moe"的推测：gemma4 架构同样受益（尽管作者默认没设）
- ⚠️ **重要**：`unload/load` 不重读 json 配置（服务进程缓存配置对象），只有**重启 8080 服务进程**或**先切到别的模型再切回**才让配置改动生效
- **Web UI 只有 monitor/requests 等标签，这个版本（0.1.66）没有网页聊天页**（app.js 里 "chat" 出现 0 次，/chat 等 URL 404）；聊天用 PolyStrata 自带的 `tools/chat.py`
- **桌面快捷方式**：`PolyStrata-Chat-Terminal.lnk` → `E:\tools\chat8080.bat` → `python tools/chat.py --port 8080 --api-key sk-gemma-local`；支持 `/model list`、`/model switch <名>`、`/image`、`/think`、`/reset`、`/quit`。已验证能连服务列出 5 个模型
- 桌面另有两个快捷方式：`启动模型.lnk`（启动 8080）、`PolyStrata-Chat.lnk`（打开 http://127.0.0.1:8080/ 监控页）
- **API monitor 已开启**：`E:\tools\start_poly8080.bat` 启动参数加了 `--api-monitor`（2026-11-30），重启后 `/api/requests` 保留最近 100 条请求，Requests 标签能看到历史。备份 `start_poly8080.bat.bak-20261130-preapi`
- **开机启动 = 官方推荐法，只有一个任务**：`poly_qwen36`（SYSTEM + Highest + **Priority=4 Normal**，官方要求这两项否则专家加载慢 20 倍），热加载 6.5s，Qwen 推理 54.8 tok/s
- 已删光旧任务：gemma_q2 / gemma_q4 / poly_groot / poly_gemma / poly_watch / strata_driver_dl / strata_heretic / strata_inkling / dl_cuda / dl_model / dl_hauhau2（+对应下载脚本/日志），都是手工调试残留；仅剩 SpeechModelDownloadTask（Windows 系统自带，非依赖，保留）
- 8081-8084 无监听，只用 8080
- 5 个模型都在 8080 web 面板切换，没有独立端口/独立任务

## 10. 待办
- 仓库 0 star，需推广（README 营销头部已更新上线；r/LocalLLaMA、HN、中文社区待发）
- token 目前有效（未撤销），用完可撤销；下次推需重新生成
