---
title: "用 Hugo 写博客的完整工作流"
published: 2026-12-06
description: "从写第一行 Markdown 到文章上线，日常操作的完整流程"
tags: [Hugo, 教程, 效率]
category: "技术"
draft: false
comment: false
---

写博客最怕的是「流程太繁琐导致不想写」。所以这套工作流的目标只有一个：**从打开编辑器到文章上线，不超过 3 条命令**。

## 一、写文章

### 新建文件

```bash
cd <你的博客目录>/myblog
hugo new content content/posts/文章名.md
```

或者直接复制一篇旧文章改文件名——我通常这么做，因为 Front Matter 结构现成。

### 写 Front Matter

文件开头的元信息决定文章怎么展示：

```yaml
---
title: "文章标题"
date: 2026-12-06
tags: [标签1, 标签2]
categories: [技术]
description: "一句话摘要，会显示在列表页和搜索结果里"
---
```

`description` 建议一定写——它决定了别人在列表页和搜索结果里看到什么。

### 写正文

就是标准 Markdown。支持：

- 代码块（带语法高亮和复制按钮）
- 表格
- 任务列表
- 图片
- 引用块

### 插入图片

图片放 `assets/images/`，正文里引用：

```markdown
![说明文字](images/图片名.png)
```

Hugo 会自动处理路径，不用算相对层级。

## 二、本地预览

```bash
hugo server
```

打开 http://localhost:1313 ，改文章保存后浏览器自动刷新。

**预览时可以用手机看效果**：

```bash
hugo server --bind 0.0.0.0 --baseURL "http://<你的局域网IP>:1313/"
```

手机连同一 WiFi 访问即可。注意必须传 `baseURL`，否则链接会跳回 localhost。

## 三、发布

```bash
git add -A
git commit -m "新增文章：文章名"
git push
```

推送后 GitHub Actions 自动构建，约 1 分钟上线。

### 提交信息怎么写

建议用统一格式，日后好查：

```bash
git commit -m "新增文章：XXX"          # 新文章
git commit -m "更新文章：XXX"          # 修改已有文章
git commit -m "修复：XXX"              # 修错别字、修链接
git commit -m "调整样式：XXX"          # 改配置、换主题
```

## 四、验证上线

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://suixinhub.github.io/blog/
```

返回 200 就是成功了。如果 404，等 40-60 秒再试（部署有延迟）。

## 五、常用调整

### 改分类

直接改 Front Matter 的 `categories` 字段，分类页会自动更新，不用改任何配置。

### 文章排序

按 `date` 倒序（最新在前）。想让某篇置顶，调 `date` 或用 `weight`。

### 草稿

```yaml
draft: true
```

草稿不会发布（`hugo server -D` 预览时能看到）。

### 定时发布

```yaml
date: 2026-12-25
```

配合 `buildFuture: false`，未来日期的文章不会提前发布。

## 完整速查

| 想做什么 | 命令 |
|---|---|
| 本地预览 | `hugo server` |
| 预览含草稿 | `hugo server -D` |
| 新建文章 | `hugo new content content/posts/名.md` |
| 发布 | `git add -A && git commit -m "说明" && git push` |
| 看提交历史 | `git log --oneline -10` |
| 回退上一版 | `git revert HEAD` |
| 验证线上 | `curl -s -o /dev/null -w "%{http_code}\n" https://suixinhub.github.io/blog/` |
