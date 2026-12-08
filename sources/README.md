# 原有来源登记

原有规则分散在 VS Code 的 GitHub Gist Explorer 中，当前工作区没有这些 Gist 的本地副本。待取得各 Gist 的 raw URL 后，在这里登记来源与目标文件：

| 来源 | 目标 | 状态 |
|---|---|---|
| Loon Gist | `clients/loon/` | 待确认 AI 策略组 |
| Nextin Gist | `clients/nextin/` | 已建立适配说明 |
| Android 规则 Gist | `clients/android/` | 待确认客户端内核 |
| 自用分流 Gist | `clients/self/` | 待确认原始格式 |
| Shadowrocket Gist | `clients/shadowrocket/` | 已建立 Muse 适配片段 |

## 外部规则集缓存

已从参考配置中解析并下载 95 个外部规则集，统一整理到 `rule/<类别>/<服务>/<客户端或内核>/<来源>/`。包括 ACL4SSR、blackmatrix7、MetaCubeX 和本参考仓库的规则文件，覆盖 `.list`、`.yaml`、`.mrs`、`.srs` 等格式。

- URL 清单：`sources/upstream-urls.txt`
- 下载与校验记录：`sources/upstream-manifest.csv`
- 规则注册表：`sources/registry.csv`
- 本地副本：`rule/<类别>/<服务>/<客户端或内核>/<来源>/`

重新下载时运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\download-upstream.ps1
```

