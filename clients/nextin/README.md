# Nextin

Nextin 使用 Mihomo/Clash 风格 YAML。建议把 `rule/Muse.list` 注册为独立 rule-provider，策略组名称使用现有的 `AI` 组：

```yaml
Muse:
  type: http
  behavior: classical
  format: text
  path: ./rule-providers/Muse.list
  url: https://raw.githubusercontent.com/OWNER/REPO/main/rule/Muse.list

rules:
  - RULE-SET,Muse,AI
```

将 `OWNER/REPO` 替换为实际 GitHub 仓库地址。

