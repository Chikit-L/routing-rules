# Nextin

Nextin 使用 Mihomo/Clash 风格 YAML。建议把 `rule/AI/Muse/shared/Muse.list` 注册为独立 rule-provider，策略组名称使用现有的 `AI` 组：

```yaml
Muse:
  type: http
  behavior: classical
  format: text
  path: ./rule-providers/Muse.list
  url: https://raw.githubusercontent.com/Chikit-L/routing-rules/main/rule/AI/Muse/shared/Muse.list

rules:
  - RULE-SET,Muse,AI
```

