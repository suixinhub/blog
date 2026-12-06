---
title: "Hugo 常用命令速查"
published: 2026-12-06
description: "Hugo 写博客的常用命令与日常发布流程"
tags: [教程, Hugo, 工具]
category: "技术"
draft: false
comment: false
---

## 本地预览

```bash
hugo server
```

浏览器打开 http://localhost:1313 实时预览，改文章自动刷新。

常用变体：

```bash
hugo server -D                    # 包含草稿文章
hugo server --bind 0.0.0.0        # 局域网可访问（手机调试用）
hugo server --navigateToChanged   # 改动后自动跳转到对应页面
```

## 生成静态文件

```bash
hugo
```

生成的站点在 `public/` 目录，可直接部署到任何静态托管平台。

加 `--minify` 压缩体积（生产环境用）：

```bash
hugo --minify
```

## 新建文章

```bash
hugo new content content/posts/文章名.md
```

生成的文件带 Front Matter 模板：

```yaml
---
title: 文章名
date: 2026-12-06
tags: []
categories: []
description: ""
---
```

## 日常发布三步

```bash
git add -A
git commit -m "新增文章：XXX"
git push
```

推送后 GitHub Actions 自动构建，约 1 分钟上线。

## 常用 Front Matter 字段

| 字段 | 作用 | 示例 |
|---|---|---|
| `title` | 文章标题 | `Hugo 常用命令` |
| `date` | 发布日期 | `2026-12-06` |
| `tags` | 标签（细粒度） | `[教程, Hugo]` |
| `categories` | 分类（大类） | `[技术]` |
| `description` | 摘要，显示在列表页 | `一句话说明` |
| `draft` | 是否草稿 | `true`（默认不发布） |
| `cover.image` | 封面图 | `images/cover.jpg` |
| `weight` | 排序权重 | `10`（越小越靠前） |
| `toc` | 是否显示目录 | `false` |

## 目录结构

```
myblog/
├── hugo.yaml              ← 站点配置
├── content/
│   ├── posts/             ← 文章放这里
│   ├── about.md           ← 关于页
│   └── search.md          ← 搜索页
├── assets/images/         ← 图片资源
├── static/                ← 不经处理的静态文件
└── themes/PaperMod/       ← 主题
```

## 常见问题

**改了文章但线上没更新？**

先看 Actions 是否构建成功：

```bash
curl -s "https://api.github.com/repos/suixinhub/blog/actions/runs?per_page=1"
```

**本地预览正常但线上样式丢了？**

检查 `hugo.yaml` 的 `baseURL` 是否与实际访问地址一致（含子路径 `/blog/`）。
