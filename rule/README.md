# 规则目录

所有规则集都放在本目录，按用途分类：

| 目录 | 内容 |
|---|---|
| `AI/` | OpenAI、Claude、Gemini、Muse 等 AI 规则 |
| `Social/` | GitHub、Telegram、Twitter、TikTok 等社交/社区服务 |
| `Media/` | YouTube、Netflix、Disney+、Hulu、HBO 等影音服务 |
| `Google/` | Google 与 Google FCM |
| `Apple/` | Apple 相关规则与推送 |
| `Microsoft/` | Microsoft、OneDrive |
| `Games/` | Steam 等游戏服务 |
| `Ads/` | 广告拦截规则 |
| `Privacy-Direct/` | 局域网、私有网络、直连和解封规则 |
| `China-Direct/` | 中国大陆域名/IP、FakeIP 白名单 |
| `Proxy/` | 全球代理、非中国和代理媒体规则 |
| `Commerce/` | Amazon、PayPal 等支付/电商服务 |
| `Download/` | 下载服务 |
| `Misc/` | 暂未归类的规则 |

根目录的 `AI.list` 和 `Muse.list` 保持现有订阅地址可用。

目录结构：`rule/<类别>/<服务>/<客户端或内核>/<文件>`。

例如：`rule/AI/OpenAI/mihomo/openai-geosite.mrs`。

同一服务的文本规则、Mihomo YAML/MRS 和 sing-box SRS 分别保留。GeoIP 与域名规则通过文件名中的 `geoip`、`geosite` 区分。

