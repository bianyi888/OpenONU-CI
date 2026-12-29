# OpenONU-CI — ZTE ZXHN F7005MV3

独立编译中兴 F7005MV3（ZX279133 / NAND-UBI），使用 OpenONU main 上游源码及官方 ZTE 设备配置。

- 原生 PON、NPU、硬件加速、原主题与 TTYD。
- Momo（官方源码）替代 DAE/Honk，内置 SagerNet 官方最新稳定版 ARM64 musl sing-box。
- 保留原生 kmod-npu-tun，适配 Momo 软件包依赖。
- SSH/TTYD 执行 `sing-box-update --check` 查询、`sing-box-update` 升级、`sing-box-update --rollback` 回退；校验官方 SHA256。
- 编译产物包含 sysupgrade.bin、initramfs.itb、实际插件及软件包清单、配置和 SHA256。
- CI 检查不等同于实机验证。刷机前备份原厂分区和光参数，先测试 initramfs。

上游：[OpenONU](https://github.com/OpenONU/OpenONU) · [Momo](https://github.com/nikkinikki-org/OpenWrt-momo) · [sing-box](https://github.com/SagerNet/sing-box)。
