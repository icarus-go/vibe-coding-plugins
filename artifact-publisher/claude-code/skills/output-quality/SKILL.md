---
name: output-quality
description: Quality checklist for generated artifacts. Covers HTML file structure validation, Chinese encoding integrity, code block annotation, external dependency checks, and Feishu document validation.
---

# Output Quality

通用输出质量检查清单。

## HTML 文件检查

- [ ] 文件存在且大小 > 1 KB
- [ ] 包含 `<html>`、`<head>`、`<body>` 完整结构
- [ ] `<meta charset="UTF-8">` 已声明
- [ ] 中文字符正常显示（不含 `?`、`□` 或乱码占位）
- [ ] 代码块有语言属性（`class="language-xxx"`）
- [ ] 无 `http://` 或 `https://` 的外部资源引用（脚本、字体、图片）
- [ ] 在主流浏览器（Chrome/Safari/Firefox）中可直接双击打开
- [ ] 若分析建议含 `swimlane_diagram`，HTML 中必须存在泳道结构（多列 lane + 跨列箭头），不能用普通流程图替代
- [ ] 所有 SVG 图表外层包裹 `.zoomable` 并含 `.fs-btn` 全屏按钮
- [ ] 行数 > 30 的代码块、列数 > 6 的表格同样含全屏按钮

## Bundle 检查（仅 ultra-plan full）

- [ ] `index.html` 存在
- [ ] 所有导航链接的目标文件存在
- [ ] 每个 HTML 文件都有独立的 `<title>`
- [ ] 所有页面引用了一致的顶部导航
- [ ] `index.html` 底部含文件清单

## 飞书文档检查

- [ ] 返回值包含有效的文档 URL（`https://*.feishu.cn/docx/...`）
- [ ] 文档可在飞书中打开（无权限错误）
- [ ] 标题层级正确（不跳级，例如不能 H1 直接跳 H3）
- [ ] 代码块有语言标注
- [ ] 中文内容无乱码

## 自动检查命令

```bash
# 文件存在 + 非空
[ -s "$FILE" ] || echo "FAIL: empty or missing"

# 检查外部依赖
grep -E 'src="https?://|href="https?://[^"]*\.(css|js)"' "$FILE" && echo "FAIL: external deps"

# 检查 charset
grep -q 'charset=UTF-8' "$FILE" || echo "FAIL: no charset"

# 检查中文是否乱码（统计 ? 数量）
[ "$(tr -dc '?' < "$FILE" | wc -c)" -lt 10 ] || echo "WARN: many ? chars"
```

## 失败处理

任一检查失败：
1. 不静默通过
2. 在最终输出中列出失败项
3. 询问用户是否需要重新渲染
