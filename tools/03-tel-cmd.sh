#!/usr/bin/env bash
# tel-cmd.sh — /dev/tcp 版 telnet 命令执行器
# 用法: tel-cmd.sh [-H host] [-p port] [-u user] [-P pass] cmd1 [cmd2 ...]
set -u
HOST=192.168.68.1 PORT=23 TUSER="" TPASS=""
while getopts "H:p:u:P:" o 2>/dev/null; do
  case "$o" in
    H) HOST=$OPTARG ;; p) PORT=$OPTARG ;;
    u) TUSER=$OPTARG ;; P) TPASS=$OPTARG ;;
  esac
done
shift $((OPTIND-1))
[ $# -lt 1 ] && { echo "usage: $0 [-u user] [-P pass] cmd..."; exit 2; }

# 连接失败必须给出提示:bash的非交互shell在exec重定向失败时会直接退出,
# 所以先用子shell探测,再真正建立连接
if ! (exec 3<>/dev/tcp/$HOST/$PORT) 2>/dev/null; then
  echo "CONNECT_FAIL: $HOST:$PORT 连不上(telnetd未开启或网络不通)"
  exit 1
fi
exec 3<>/dev/tcp/$HOST/$PORT
echo "CONNECTED $HOST:$PORT"

# 读输出直到连续2次1秒无新数据;过滤telnet协商控制字节
drain() {
  local chunk="" idle=0
  while [ "$idle" -lt 2 ]; do
    chunk=""
    IFS= read -t 1 -r -n 4096 chunk <&3 || true
    if [ -n "$chunk" ]; then
      printf '%s' "$chunk" | tr -d '\000-\010\013\014\016-\037\177'
      idle=0
    else
      idle=$((idle+1))
    fi
  done
  echo ""
}

echo "=== BANNER ==="
drain
if [ -n "$TUSER" ]; then
  printf '%s\r\n' "$TUSER" >&3
  sleep 0.8
  echo "=== LOGIN ==="
  drain
fi
if [ -n "$TPASS" ]; then
  printf '%s\r\n' "$TPASS" >&3
  sleep 0.8
  echo "=== PASS ==="
  drain
fi
for cmd in "$@"; do
  printf '%s\r\n' "$cmd" >&3
  sleep 0.6
  echo "=== CMD: $cmd ==="
  drain
done
exec 3<&- 3>&-
