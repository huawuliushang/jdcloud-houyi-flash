#!/usr/bin/env bash
# 04-ssh-router.sh — SSH/SCP 统一封装(兼容固件自带老dropbear)
# 用法:
#   KEY=.ssh-key ROUTER_IP=192.168.68.1 PORT=2222 04-ssh-router.sh cmd "远程命令"
#   KEY=.ssh-key ROUTER_IP=192.168.68.1 PORT=2222 04-ssh-router.sh get <远程路径> <本地路径>
#   KEY=.ssh-key ROUTER_IP=192.168.68.1 PORT=2222 04-ssh-router.sh put <本地路径> <远程路径>
# 密码登录备选(不装公钥时):
#   printf '#!/bin/sh\necho "<密码>"\n' > askpass.sh && chmod +x askpass.sh
#   SSH_ASKPASS=$PWD/askpass.sh SSH_ASKPASS_REQUIRE=force DISPLAY=:0 ssh ... root@$ROUTER_IP '<命令>'
set -u
KEY=${KEY:-.ssh-key}
ROUTER_IP=${ROUTER_IP:-192.168.68.1}
PORT=${PORT:-2222}
USER=${USER_NAME:-root}
SSH_OPTS=(-i "$KEY" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null
          -o HostKeyAlgorithms=ssh-rsa
          -o PubkeyAcceptedAlgorithms=+ssh-rsa
          -o ConnectTimeout=10)
case "${1:-}" in
  cmd) shift; exec ssh "${SSH_OPTS[@]}" -p $PORT "$USER@$ROUTER_IP" "$@" ;;
  get) shift; exec scp -O "${SSH_OPTS[@]}" -P $PORT "$USER@$ROUTER_IP:$1" "$2" ;;
  put) shift; exec scp -O "${SSH_OPTS[@]}" -P $PORT "$1" "$USER@$ROUTER_IP:$2" ;;
  *) echo "usage: KEY=.ssh-key 04-ssh-router.sh cmd|get|put ..."; exit 2 ;;
esac
