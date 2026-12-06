#!/usr/bin/env bash
# ============================================================
#  一键发布博客
#  用法：
#    ./publish.sh                    # 提交说明自动生成
#    ./publish.sh "新增文章：XXX"     # 自定义提交说明
#  推送后 GitHub Actions 自动构建上线（约 3 分钟）
#  线上地址：https://suixinhub.github.io/blog/
# ============================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

MSG="${1:-}"
MAX_RETRY=3
RETRY_WAIT=30
ACTIONS_URL="https://github.com/suixinhub/blog/actions"
SITE_URL="https://suixinhub.github.io/blog/"

# ---------- 1. 环境检查 ----------
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	echo "❌ 当前目录不是 git 仓库：$SCRIPT_DIR"
	exit 1
fi

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
echo "📂 仓库：$SCRIPT_DIR"
echo "🌿 分支：$BRANCH"
echo

# ---------- 2. 敏感文件拦截 ----------
# 只拦截明确的凭据文件，避免误伤文章标题里含 secret 之类的正常文件
SENSITIVE="$(git status --porcelain | awk '{print $NF}' | grep -iE '(^|/)\.env($|\.)|\.pem$|\.key$|(^|/)id_rsa|(^|/)\.netrc$|(^|/)\.npmrc$' || true)"
if [ -n "$SENSITIVE" ]; then
	echo "⛔ 检测到疑似敏感文件，已中止发布，避免凭据泄露："
	echo "$SENSITIVE" | sed 's/^/    /'
	echo
	echo "   请确认后再手动处理。"
	exit 1
fi

# ---------- 3. 提交改动（若有） ----------
HAS_CHANGE=0
if [ -n "$(git status --porcelain)" ]; then
	HAS_CHANGE=1
	echo "📝 待发布改动："
	git status --short | sed 's/^/    /'
	echo

	# 自动生成提交说明
	if [ -z "$MSG" ]; then
		TS="$(date '+%Y-%m-%d %H:%M')"
		NEW_POSTS="$(git status --porcelain -- src/content/posts | awk '$1=="??"{print $2}' || true)"
		if [ -n "$NEW_POSTS" ]; then
			NAMES="$(echo "$NEW_POSTS" | sed 's|.*/||; s|\.[mM][dD][xX]*$||' | paste -sd'、' -)"
			MSG="新增文章：${NAMES}（${TS}）"
		else
			MSG="博客更新：${TS}"
		fi
	fi
	echo "💬 提交说明：$MSG"

	git add -A || { echo "❌ git add 失败"; exit 1; }
	if git commit -q -m "$MSG"; then
		echo "✅ 已提交"
	else
		echo "❌ git commit 失败"
		exit 1
	fi
	echo
fi

# ---------- 4. 推送（含网络抖动重试） ----------
AHEAD="$(git rev-list --count "origin/${BRANCH}..${BRANCH}" 2>/dev/null || echo 0)"

if [ "$HAS_CHANGE" -eq 0 ] && [ "${AHEAD:-0}" -eq 0 ]; then
	echo "ℹ️  没有待发布的改动，线上已是最新。"
	echo "    $SITE_URL"
	exit 0
fi

if [ "${AHEAD:-0}" -gt 0 ]; then
	echo "📤 待推送提交 ${AHEAD} 个"
fi

PUSH_OK=0
for attempt in $(seq 1 "$MAX_RETRY"); do
	echo "🚀 推送中（第 ${attempt}/${MAX_RETRY} 次）..."
	git push origin "$BRANCH" 2>&1 | grep -v 'CRLF'
	PUSH_STATUS="${PIPESTATUS[0]}"

	if [ "$PUSH_STATUS" -eq 0 ]; then
		PUSH_OK=1
		break
	fi
	# 兜底：本地是否已无待推送提交
	if [ "$(git rev-list --count "origin/${BRANCH}..${BRANCH}" 2>/dev/null || echo 1)" = "0" ]; then
		PUSH_OK=1
		break
	fi
	if [ "$attempt" -lt "$MAX_RETRY" ]; then
		echo "⚠️  推送失败，多为 GitHub 网络抖动，等待 ${RETRY_WAIT} 秒后重试..."
		sleep "$RETRY_WAIT"
	fi
done

echo
if [ "$PUSH_OK" -ne 1 ]; then
	echo "❌ 推送失败。提交已安全保留在本地，不会丢失。"
	echo "   网络恢复后重新运行本脚本即可（不会产生重复提交）。"
	exit 1
fi

echo "✅ 推送成功！GitHub Actions 正在自动构建上线（约 3 分钟）"
echo
echo "   构建进度：$ACTIONS_URL"
echo "   线上地址：$SITE_URL"
echo
echo "💡 提示："
echo "   · draft: true 的文章不会发布"
echo "   · 图片路径需带 /blog/ 前缀，如 /blog/assets/images/xxx.png"
