# 自用分流规则集

个人自用的代理分流规则仓库。参考 [kenzok8/ruleset](https://github.com/kenzok8/ruleset/tree/22ea6593301d4510d34d364c925a2069a800c338) 的组织方式：

- `rule/<类别>/<服务>/<客户端或内核>/<来源>/` 是规则真源与适配文件；
- `clients/` 按 Loon、Nextin、Android、自用分流和 Shadowrocket 分开；
- 规则名单与客户端配置分离，避免同一域名在多个 Gist 中重复维护；
- 需要远程订阅时使用 GitHub raw URL，客户端只负责引用，不负责保存规则内容。

## 目录

```text
rule/                 规则真源
clients/loon/         Loon 适配说明与片段
clients/nextin/       Nextin/Mihomo 适配说明与片段
clients/android/      Android 客户端适配说明与片段
clients/self/         自用分流适配说明与片段
clients/shadowrocket/ Shadowrocket 适配说明与片段
sources/              来源登记、下载清单与规则注册表
tools/                下载、整理、校验辅助脚本
```

## 当前规则

| 文件 | 作用 |
|---|---|
| `rule/Muse.list` | Muse.ai 主站、Hatch 后端与 Meta 鉴权域名，统一归入 AI |
| `rule/AI.list` | 其他没有独立规则文件的 AI 服务 |

上游规则集统一收纳在 `rule/` 下，具体来源、客户端、格式和校验值见 [`sources/registry.csv`](sources/registry.csv)。

Muse 当前收录：`muse.ai`、`metaaivm.com`、`hatch-api.meta.ai`、`auth.meta.com`、`meta.graph.meta.com`。

## 适配原则

1. 新增服务先改 `rule/`，不要直接改某个客户端文件。
2. 规则文件使用域名后缀或精确域名，避免把整个 `meta.com`、`facebook.com` 等大域名误纳入代理。
3. 各客户端只引用适配后的规则；策略组名称由客户端现有配置决定。
4. Loon 当前未发现名为 `AI` 的策略组，因此本轮不自动写入 Loon，避免生成无效策略引用。

## 参考来源

- [kenzok8/ruleset 固定版本](https://github.com/kenzok8/ruleset/tree/22ea6593301d4510d34d364c925a2069a800c338)
- [Muse 官方入口](https://muse.ai/)

