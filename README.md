# 京东云后羿 RE-CS-03 免拆刷 OpenWrt(AI 自动化版)

把京东云无线宝 AX3000「后羿」(RE-CS-03)从跑 PCDN 的矿渣,免拆机刷成带 **56GB 存储 + NSS 硬件加速** 的 OpenWrt 路由器。整个流程专为 **AI 代理自动化** 设计——人类只按一次 JOY 键。

> ⚠️ 仅供刷自己拥有的设备。刷机将终止京豆收益、失去保修,有变砖风险(有完整原厂备份方案兜底)。

## 🚀 快速开始(AI 用户)

1. 确认条件:
   - 京东云后羿 RE-CS-03(哪吒 RE-CS-03U 同流程),固件版本 ≤ `JDCOS-4.5.3.r4532`(更高版本漏洞可能被封堵)
   - Windows 电脑装了 Git Bash,网线直连路由器 LAN 口
   - 一个能执行命令的 AI 编程代理(Claude Code / ZCode 等)
2. 把 [AI_RUNBOOK.md](AI_RUNBOOK.md) 交给 AI,说:

   > **"阅读 AI_RUNBOOK.md,按手册帮我把局域网里的京东云后羿路由器刷成 OpenWrt"**

3. 你只需要:提供路由器管理密码和登录后的 sessionid、按一次 JOY 键、点一次浏览器上传按钮。全程约 30~60 分钟。

## 📦 最终成果

| 项目 | 刷机前 | 刷机后 |
|---|---|---|
| 系统 | JDCOS(跑PCDN,限速偷流量) | OpenWrt NSS SNAPSHOT(kernel 6.18,硬件加速) |
| 存储 | 被京东云占用 | **56GB ext4**(`/mnt/storage`,可做NAS/下载机) |
| WiFi | 不可控 | 双频可完全自定义(2.4G HE40 / 5G HE80) |
| 可玩性 | 无 | Docker、透明代理、OpenClash、全部插件生态 |

## 📖 手册结构

- **[AI_RUNBOOK.md](AI_RUNBOOK.md)** — AI 执行手册(核心):7 个 Phase、每步验证门、MD5 校验值、全部踩坑规避。机器可读,人类可读
- **tools/** — 实测过的辅助脚本:
  - `03-tel-cmd.sh` — telnet 命令执行器(/dev/tcp 实现,Windows telnet.exe 无法脚本化的替代)
  - `05-backup-part.sh` — 分区备份(双侧 MD5 校验)
  - 其余命令以手册内联形式给出,按实际环境微调
- 原厂固件、U-Boot、OpenWrt 镜像不入库(版权与体积),手册 Phase 1 含下载与校验命令

## 🛡️ 防砖设计

1. **写入前**:U-Boot/GPT 双文件 MD5 + GPT CRC32 结构校验 + 分区边界精确比对(写入量与 APPSBL 分区 640KB 精确相等,不可能写穿)
2. **写入中**:每条 dd 立即回读逐字节 MD5 比对
3. **写入后**:原厂 26 分区全量备份(283MB,双侧校验)+ ART 无线校准数据单独保存
4. **兜底**:不死 U-Boot Web 恢复 + TTL 串口(jdqca)双救援路径

## 🙏 致谢

- 漏洞与流程:恩山论坛社区公开分享(thread-8491313 等)
- U-Boot:[1980490718/u-boot-2016](https://github.com/1980490718/u-boot-2016)
- 教程:[godsun.pro](https://godsun.pro/blog/jdc-ax3000.html) · [gwrt.uk](https://gwrt.uk/jdc-ax3000.html)
- OpenWrt 固件:[pmyy-wt/jdc_re-cs-03](https://github.com/pmyy-wt/jdc_re-cs-03)(每日 NSS 自动构建)

## License

[MIT](LICENSE) — 使用本仓库造成的一切后果由使用者自行承担。
