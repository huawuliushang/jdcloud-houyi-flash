#!/usr/bin/env bash
# 05-backup-part.sh <pN> <名称> [SKIP扇区] [COUNT扇区] — 备份分区到PC并双侧MD5校验
# 依赖: 04-ssh-router.sh(先设 KEY/ROUTER_IP/PORT 环境变量)
set -u
cd "$(dirname "$0")"
PN=$1 NAME=$2 SKIP=${3:-0} CNT=${4:-}
R=/tmp/bk.img
DDCMD="dd if=/dev/mmcblk0p$PN of=$R bs=4096"
if [ "$SKIP" != "0" ] || [ -n "$CNT" ]; then
  DDCMD="dd if=/dev/mmcblk0p$PN of=$R bs=512 skip=$SKIP ${CNT:+count=$CNT}"
fi
echo "--- p$PN ($NAME) ---"
sleep 1
KEY=$KEY ROUTER_IP=$ROUTER_IP PORT=$PORT ./04-ssh-router.sh cmd "$DDCMD" >/dev/null 2>&1
sleep 1.5
RMD5=$(KEY=$KEY ROUTER_IP=$ROUTER_IP PORT=$PORT ./04-ssh-router.sh cmd "md5sum $R" 2>/dev/null | awk '{print $1}')
if [ -z "$RMD5" ]; then sleep 3; RMD5=$(KEY=$KEY ROUTER_IP=$ROUTER_IP PORT=$PORT ./04-ssh-router.sh cmd "md5sum $R" 2>/dev/null | awk '{print $1}'); fi
sleep 1.5
KEY=$KEY ROUTER_IP=$ROUTER_IP PORT=$PORT ./04-ssh-router.sh get $R "../backup/p${PN}_${NAME}.img" >/dev/null 2>&1
sleep 1
LMD5=$(md5sum "../backup/p${PN}_${NAME}.img" 2>/dev/null | awk '{print $1}')
SZ=$(stat -c %s "../backup/p${PN}_${NAME}.img" 2>/dev/null || echo 0)
if [ -n "$RMD5" ] && [ "$RMD5" = "$LMD5" ]; then
  echo "p$PN $NAME OK md5=$LMD5 大小=$SZ"
else
  echo "p$PN $NAME ❌MD5不一致 远程=[$RMD5] 本地=[$LMD5]"
fi
KEY=$KEY ROUTER_IP=$ROUTER_IP PORT=$PORT ./04-ssh-router.sh cmd "rm -f $R" >/dev/null 2>&1
