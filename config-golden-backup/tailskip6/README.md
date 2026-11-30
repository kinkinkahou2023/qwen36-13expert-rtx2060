# tail-skip 6 更新（2026-11-30，5 个模型全部加上）

对全部 5 个模型做了严谨 A/B 对照（2000 token 长输出，答案均正确 391）：

| 模型 | 无 tail-skip | tail-skip 6 | 收益 |
|---|---|---|---|
| Gemma Q2 | 40.6 | 44.7 | +10% |
| Gemma Q4 | 33.2 | 37.6 | +13% |
| Groot | 47.1 | 49.2 | +4.5% |
| Qwen3.6 | — | 已有 6 | 黄金经验 |
| Tiel Coder | — | 已有 6 | 实测 +8% |

实测推翻了"tail-skip 只适用 qwen35moe"的推测：gemma4 架构同样受益。

本目录的 3 个 json 是更新后的版本（Gemma Q2/Q4、Groot），都带 `--tail-skip 6`。
恢复到 `E:\tools\PolyStrata-main\terminal\`，重启 8080 服务或切换模型后生效。

⚠️ 配置改动必须重启服务进程或切走再切回才生效（unload/load 不重读配置）。
