# QM B1 · ImmortalWrt 25.12.2

固定使用 [ImmortalWrt v25.12.2 正式版](https://github.com/immortalwrt/immortalwrt/tree/v25.12.2) 和该标签指定的官方 feeds，内核为 Linux 6.12.103。目标为 `ramips/mt7621`，设备标识 `qm,b1`，16 MiB SPI NOR、128 MiB RAM。构建和更新检查都只跟踪此标签，不自动升级。

## 固件内容

- LuCI 基础管理、网络、防火墙和简体中文翻译。使用 ImmortalWrt LuCI 源自带的 Argon 作为唯一默认主题，不另外拉取主题或安装独立的 Argon 配置插件。
- [QModem 3.3.0](https://github.com/FUjr/QModem/tree/v3.3.0) 核心与 `luci-app-qmodem-next` 管理界面，关闭可选的反馈加密工具。不要直接分享未脱敏的诊断包。
- 移远 RG200U-CN 使用 USB 接口，配置 ECM、MBIM、RNDIS、NCM 网络驱动、串口驱动和 `umbim`。保留通用 QMI 驱动，不启用厂商 QMI 或 PCIe MHI 驱动。
- [TurboACC](https://github.com/chenmozhijin/turboacc/tree/530092c532839efb96e9f328d34dbf3adff4b557/luci-app-turboacc) 使用系统原生 firewall4 和 nftables，默认开启软件及硬件流量卸载，不替换内核或防火墙，不启用 Shortcut-FE、WED、BBR 和 FullCone NAT。
- SD 卡使用 `kmod-mmc-mtk`、`kmod-mmc` 和 `block-mount`，支持 FAT32、exFAT、ext4。

保留原仓库管理设置：主机名 `NexCPE`，管理地址 `192.168.99.1`，用户名 `root`，初始密码 `password`。首次登录后请立即修改密码。

## 构建与验证

1. 在 GitHub Actions 中选择 **ImmortalWrt 25.12.2 Builder → Run workflow**。
2. `diy-part1.sh` 添加固定提交的 QModem 和 TurboACC 源及板级配置。安装 feeds 后加载 `.config`、`files/` 并执行 `diy-part2.sh`，让 TurboACC 使用已选的 LuCI 基础组件，避免引入额外主题。
3. `make defconfig` 后检查软件包和主题。使用 1024 KiB SquashFS 块，不生成额外的 initramfs 镜像。刷机文件在追加元数据和签名后限 **15,000,000 字节**，CI 再复核一次。缺失或超限时不发布，不截断镜像。原厂固件分区仍从 `0x50000` 开始，大小为 `0xfb0000`（16064 KiB）。
4. 成功后从 Artifacts 或 Releases 下载固件。由其他固件迁移前请先备份，确认设备型号和分区匹配，建议不保留旧网络配置。

## 实机检查

- 在 QModem 中确认识别到 `rg200u-cn`、AT 端口和数据接口，再按运营商设置 APN 并测试拨号。实际接口名称取决于模组当前的 USB 模式。
- 在 **网络 → TurboACC** 查看卸载选项。`uci get firewall.@defaults[0].flow_offloading` 和 `uci get firewall.@defaults[0].flow_offloading_hw` 应返回 `1`。这只表示已启用，不能证明实际流量已卸载。MT7621 的 PPE 适用于受支持的有线 LAN/WAN 转发，USB 5G 模组流量不能保证硬件卸载。测试时使用两端主机转发流量，而非路由器本机测速。
- 插卡后用 `block info` 检查 `/dev/mmcblk*`，在 **系统 → 挂载点** 中按分区 UUID 配置挂载。不会自动格式化存储卡。

## 板级适配

`qm_b1_copile_230518/` 内的 DTS 使用 ImmortalWrt 的 `switch0/ports` 和 NVMEM，保留原始分区、GPIO、Wi-Fi 校准数据及 MAC 偏移。`port@0` 为 WAN，`port@1` 为 LAN。`mt7621.mk`、`01_leds`、`02_network` 仅包含 QM B1 片段，构建时合入上游对应文件，不替换其他设备的定义。

构建工作流基于 [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)。
