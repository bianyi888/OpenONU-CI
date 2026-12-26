# OpenONU-CI — Nokia XG-040G-MF

独立自动编译仓库，仅面向诺基亚 XG-040G-MF (AN7583 / UBI)。以 OpenONU main 为上游，保留原始硬件驱动、PON/OMCI、原 NPU/PPE 硬件加速、USB 支持和默认主题。

- Momo（上游源码）、官方 SagerNet sing-box 最新稳定版 ARM64、TTYD。
- 精简 DAE/Honk、Tailscale、Samba、静态 GeoIP/GeoSite；保留 USB 存储。
- Releases 自动发布 MF 镜像、实际软件包清单、构建配置及 SHA256。
- 内核在线升级：SSH/TTYD 执行 `sing-box-update --check` 查询，`sing-box-update` 升级，`sing-box-update --rollback` 回退。升级前检查配置，校验官方 SHA256，并保留上一版；在线替换二进制后 APK 软件包版本仍是固件构建时版本。首次使用需设备可访问 GitHub。
- Momo 默认关闭，按需配置并启用；保留 Momo 默认的外部仪表盘下载支持。
- 首次刷机依照 [OpenONU](https://github.com/OpenONU/OpenONU) MF 专用说明，先备份原厂分区和光参数。不要将 sysupgrade 镜像直接用于原厂升级界面。
- 仅 CI 检查不能证明真机兼容性或硬件加速实际生效；透明代理流量仍需 CPU 加解密。

上游项目：[OpenONU](https://github.com/OpenONU/OpenONU)、[Momo](https://github.com/nikkinikki-org/OpenWrt-momo)、[sing-box](https://github.com/SagerNet/sing-box)。
