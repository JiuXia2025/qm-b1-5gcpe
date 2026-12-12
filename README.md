**English** | [中文](https://p3terx.com/archives/build-openwrt-with-github-actions.html)

# QM B1（MT7621）OpenWrt 固件编译

[![LICENSE](https://img.shields.io/github/license/mashape/apistatus.svg?style=flat-square&label=LICENSE)](https://github.com/P3TERX/Actions-OpenWrt/blob/master/LICENSE)

> 基于 P3TERX/Actions-OpenWrt 模板，源码使用 [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)（OpenWrt 25.12 线），
> 设备文件为 `qm_b1_copile_230518/`（MT7621 + 双 MT76 Wi-Fi，16MB Flash / 128MB RAM）。
> 基于 GitHub Actions 编译，推送后 Actions 页面手动触发 `Build OpenWrt` 即可。

## 本固件特性

- **目标设备**：`ramips/mt7621`，设备名 `qm_b1`（`qm,b1`）
- **主机名**：`NexCPE`
- **默认 IP**：192.168.99.1（首次登录后请立即修改）
- **默认 root 密码**：`password`（首次登录后请立即修改）
- **语言**：简体中文（`CONFIG_LUCI_LANG_zh_Hans=y`，自动带齐所有 `luci-i18n-*-zh-cn`）
- **主题**：argon（默认，含 luci-app-argon-config 配置页）+ Vantage（可在 LuCI → 系统 → 系统 → 语言和界面 切换）
- **插件**：
  - [QModem](https://github.com/FUjr/QModem)（`qmodem` + `luci-app-qmodem-next`，5G/4G 模组管理）
  - [luci-app-modeminfo](https://github.com/solomonricky/luci-app-modeminfo)（信号/基站/IMEI/固件版本）
  - [luci-app-taskplan](https://github.com/sirpdboy/luci-app-taskplan)（定时任务）
  - [luci-app-ttyd](https://github.com/coolsnowwolf/luci)（Web 终端）
  - automount（lede 自带，USB 存储自动挂载/格式化）
  - [luci-app-partexp](https://github.com/sirpdboy/luci-app-partexp)（分区一键扩容）
  - [qosmate](https://github.com/hudra0/qosmate) + luci-app-qosmate（QoS）
- **ModemManager**：`modemmanager` + `mbim-utils` + `qmi-utils`（libmbim/libqmi，默认启用 MBIM/QMI/QRTR）
- **5G 模组**：移远 **RG200U-CN**（USB 接口），内核驱动：
  kmod-usb-net-qmi-wwan / cdc-mbim / cdc-ncm / cdc-ether(ECM) / rndis /
  usb-serial-option / usb-serial-wwan / usb-wdm

## ModemManager 与 QModem 的关系（重要）

QModem 与 ModemManager **都会探测并独占模组的 AT/控制端口，不能同时接管同一只模组**。二选一：

- **推荐**：用 QModem 负责拨号与管理（针对移远模组做了专门适配），此时 ModemManager 仅作备用，
  可在 Web 中关闭其开机自启（`/etc/init.d/modemmanager disable`），避免端口争抢；
- 或者：以 ModemManager 为主（`mmcli` 管理），关闭/卸载 QModem 相关包。

另外：RG200U-CN 出厂 USB composition 决定 `/dev/ttyUSB*` 与网络接口（usb0/usb1/wwan0 等）的出现方式，
如需切换 RNDIS / ECM / NCM / MBIM 模式，通常通过 AT 命令 `AT+QCFG="usbnet",x` 或 `AT+QCFG="usbnet"` 查询，
修改后需重启模组（AT+CFUN=1,1）。具体取值请以《移远 RG200U-CN AT 命令手册》为准。

## 说明

- `mt7621_qm_b1.dts` 中只启用了 port@0（WAN）和 port@1（LAN）两个网口，如需使用更多 LAN 口，
  需要把 port@2..4 的 `status` 改为 `okay` 并相应修改 `02_network`。
- 5G 模组为移远 RG200U-CN（USB 接口），如确需 PCIe MHI 类型则改为 `kmod-mhi-net` / `kmod-mhi-wwan-mbim` 等。
- 16MB Flash 空间有限，新增插件请自行评估。
- Wi-Fi 使用 `wpad-mbedtls`（OpenWrt 主线默认路线）；`wpad-openssl` 在 lede 的 25.12 线上链接会报 `undefined reference to 'BN_*'`，不要切回去，除非确认 OpenSSL 配置。
- Vantage 主题需 OpenWrt ≥ 24.10 才能正常工作（lede master 为 25.12，满足要求）。

## 目录结构

| 路径 | 说明 |
|---|---|
| `.config` | 编译配置（目标/主题/插件/中文汉化） |
| `diy-part1.sh` | 拉取前执行：添加 feeds、注入 QM B1 设备文件 |
| `diy-part2.sh` | feeds 安装后执行：修改默认 IP、root 密码 |
| `files/etc/uci-defaults/` | 首次启动脚本（固定 argon 为默认主题） |
| `qm_b1_copile_230518/` | QM B1 设备定义（dts / mt7621.mk / board.d） |

## 使用

1. Fork / 使用本仓库，按需修改 `.config`、`diy-part*.sh`。
2. Actions → Build OpenWrt → Run workflow。
3. 编译完成后在 Artifacts / Releases 下载固件。

CI 默认会：clone lede → 装 feeds（含 qmodem/vantage/argon 等自定义源）→
注入 QM B1 设备文件 → `make defconfig` → 编译 → 上传固件。

---

# Actions-OpenWrt

[![LICENSE](https://img.shields.io/github/license/mashape/apistatus.svg?style=flat-square&label=LICENSE)](https://github.com/P3TERX/Actions-OpenWrt/blob/master/LICENSE)
![GitHub Stars](https://img.shields.io/github/stars/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Stars&logo=github)
![GitHub Forks](https://img.shields.io/github/forks/P3TERX/Actions-OpenWrt.svg?style=flat-square&label=Forks&logo=github)

A template for building OpenWrt with GitHub Actions

## Usage

- Click the [Use this template](https://github.com/P3TERX/Actions-OpenWrt/generate) button to create a new repository.
- Generate `.config` files using [Lean's OpenWrt](https://github.com/coolsnowwolf/lede) source code. ( You can change it through environment variables in the workflow file. )
- Push `.config` file to the GitHub repository.
- Select `Build OpenWrt` on the Actions page.
- Click the `Run workflow` button.
- When the build is complete, click the `Artifacts` button in the upper right corner of the Actions page to download the binaries.

## Tips

- It may take a long time to create a `.config` file and build the OpenWrt firmware. Thus, before create repository to build your own firmware, you may check out if others have already built it which meet your needs by simply [search `Actions-Openwrt` in GitHub](https://github.com/search?q=Actions-openwrt).
- Add some meta info of your built firmware (such as firmware architecture and installed packages) to your repository introduction, this will save others' time.

## Credits

- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)
- [Mikubill/transfer](https://github.com/Mikubill/transfer)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [Mattraks/delete-workflow-runs](https://github.com/Mattraks/delete-workflow-runs)
- [dev-drprasad/delete-older-releases](https://github.com/dev-drprasad/delete-older-releases)
- [peter-evans/repository-dispatch](https://github.com/peter-evans/repository-dispatch)

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © [**P3TERX**](https://p3terx.com)
