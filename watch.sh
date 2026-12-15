#!/bin/bash
# 监控 LEDE 编译进度
# 用法: ./watch.sh          查看一次
#       ./watch.sh loop     持续跟踪
TOK="${GH_TOKEN:?需要 GH_TOKEN}"
REPO="Misakkl/lede-build"

api() {
	curl -s -H "Authorization: Bearer $TOK" \
	     -H "Accept: application/vnd.github+json" "$1"
}

show() {
	local r
	r=$(api "https://api.github.com/repos/$REPO/actions/runs?per_page=1")
	echo "$r" | grep -oP '"(status|conclusion|html_url|name)":\s*"[^"]*"' | head -8
	local id
	id=$(echo "$r" | grep -oP '(?<="id": )\d+' | head -1)
	[ -z "$id" ] && return

	echo "--- 各 job 状态 ---"
	api "https://api.github.com/repos/$REPO/actions/runs/$id/jobs" \
	| grep -oP '"(name|status|conclusion)":\s*("[^"]*"|null)' \
	| paste - - - 2>/dev/null | head -20

	echo "--- 最新日志 ---"
	local jid
	jid=$(api "https://api.github.com/repos/$REPO/actions/runs/$id/jobs" \
	      | grep -oP '(?<="id": )\d+' | sed -n '2p')
	[ -n "$jid" ] && api "https://api.github.com/repos/$REPO/actions/jobs/$jid/logs" 2>/dev/null | tail -15

	echo "--- Releases ---"
	api "https://api.github.com/repos/$REPO/releases" \
	| grep -oP '"(tag_name|name|size)":\s*("[^"]*"|\d+)' | head -12
}

if [ "${1:-}" = "loop" ]; then
	while true; do
		clear
		date
		show
		echo
		echo "(Ctrl+C 退出)"
		sleep 60
	done
else
	show
fi
