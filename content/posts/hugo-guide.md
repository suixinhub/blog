---
title: Hugo 常用命令速查
date: 2026-12-06
tags: [教程, Hugo]
categories: [技术]
description: Hugo 写博客的常用命令
---

## 本地预览

```bash
hugo server
```

浏览器打开 http://localhost:1313 实时预览，改文章自动刷新。

## 生成静态文件

```bash
hugo
```

生成的站点在 `public/` 目录，可直接部署到任何静态托管平台。

## 新建文章

```bash
hugo new content content/posts/标题.md
```

## 指定外网地址生成

```bash
hugo -b https://你的域名/
```
