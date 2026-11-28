#!/usr/bin/env bash
# 06-pull-part.sh — 从路由器拉取指定字节数(路由器侧 nc 推送,PC 侧 /dev/tcp 拉取)
# 用法: pull-part.sh <port> <outfile> <bytes>
# 说明: 仅在路由器侧有可监听的 nc 时可用;固件自带 busybox nc 不支持 -l,
#       推荐改用 04-ssh-router.sh get(scp),此脚本留作通用方案。
set -u
ROUTER_IP=${ROUTER_IP:-192.168.68.1}
PORT=${1:?port} OUT=${2:?outfile} BYTES=${3:?bytes}
[ $((BYTES % 512)) -ne 0 ] && { echo "BYTES必须是512倍数"; exit 2; }
if [ $((BYTES % 4096)) -eq 0 ]; then BS=4096; else BS=512; fi
CNT=$((BYTES / BS))
echo "拉取 $OUT : $BYTES 字节 (bs=$BS count=$CNT)"
PORT="$PORT" OUT="$OUT" BS="$BS" CNT="$CNT" ROUTER_IP="$ROUTER_IP" timeout 180 bash -c '
  exec 3<>/dev/tcp/$ROUTER_IP/$PORT || { echo CONNECT_FAIL; exit 1; }
  dd bs=$BS count=$CNT <&3 > "$OUT" 2>/dev/null
' || { echo "PULL超时或失败"; exit 1; }
actual=$(stat -c %s "$OUT" 2>/dev/null || echo 0)
if [ "$actual" -eq "$BYTES" ]; then
  echo "PULL_OK $OUT ($actual 字节)"
  md5sum "$OUT"
else
  echo "PULL_SIZE_MISMATCH 期望=$BYTES 实际=$actual"
  exit 1
fi
