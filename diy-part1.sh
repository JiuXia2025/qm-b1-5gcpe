#!/bin/bash
#
# DIY script part 1 (在更新 feeds 之前执行)
# 作用: 添加自定义 feeds、注入 QM B1 设备文件
#
# 构建环境: GitHub Actions (ubuntu-22.04)，工作目录为 openwrt 源码根目录
# 本仓库通过 $GITHUB_WORKSPACE 引用（本地运行时回退到脚本所在目录）

set -e

REPO_DIR="${GITHUB_WORKSPACE:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
echo "REPO_DIR=${REPO_DIR}"

###################### 添加自定义 feeds ######################
# 注意：feeds 名称只能由字母/数字/下划线组成（OpenWrt scripts/feeds 正则限制）
# Argon 主题 + Argon 配置工具
echo 'src-git argon https://github.com/jerrykuku/luci-theme-argon.git' >> feeds.conf.default
echo 'src-git argon_config https://github.com/jerrykuku/luci-app-argon-config.git' >> feeds.conf.default

# Vantage 主题 (anothaDev, 支持 OpenWrt 24.10 / 25.12)
echo 'src-git vantage https://github.com/anothaDev/luci-theme-vantage.git' >> feeds.conf.default

# QModem: 5G/4G 模组管理 (qmodem + luci-app-qmodem-next)
echo 'src-git qmodem https://github.com/FUjr/QModem.git;main' >> feeds.conf.default

# luci-app-modeminfo: 模组信号/信息显示 (solomonricky 维护版)
echo 'src-git modeminfo https://github.com/solomonricky/luci-app-modeminfo.git' >> feeds.conf.default

# luci-app-taskplan: 定时任务 (sirpdboy v3)
echo 'src-git taskplan https://github.com/sirpdboy/luci-app-taskplan.git' >> feeds.conf.default

# luci-app-partexp: 一键分区扩容 (sirpdboy)
echo 'src-git partexp https://github.com/sirpdboy/luci-app-partexp.git' >> feeds.conf.default

# qosmate: QoS (后端 + LuCI 前端两个仓库)
echo 'src-git qosmate https://github.com/hudra0/qosmate.git' >> feeds.conf.default
echo 'src-git qosmate_luci https://github.com/hudra0/luci-app-qosmate.git' >> feeds.conf.default

# 说明: automount 使用 lede 自带的 package/lean/automount（无需额外 feed），
#       luci-app-ttyd 在 lede 的 luci feed 中自带，也无需额外 feed。

###################### 注入 QM B1 设备文件 ######################
DEV_SRC="${REPO_DIR}/qm_b1_copile_230518"

# 1) 设备树
cp "${DEV_SRC}/mt7621_qm_b1.dts" target/linux/ramips/dts/mt7621_qm_b1.dts

# 2) board.d：LED 与网络配置（覆盖上游 ramips/mt7621 对应文件）
cp "${DEV_SRC}/01_leds"    target/linux/ramips/mt7621/base-files/etc/board.d/01_leds
cp "${DEV_SRC}/02_network" target/linux/ramips/mt7621/base-files/etc/board.d/02_network

# 3) 在 image/mt7621.mk 末尾追加 qm_b1 设备定义（幂等，避免重复追加）
if ! grep -q '^define Device/qm_b1$' target/linux/ramips/image/mt7621.mk; then
  echo "" >> target/linux/ramips/image/mt7621.mk
  sed -n '/^define Device\/qm_b1$/,/^TARGET_DEVICES += qm_b1$/p' "${DEV_SRC}/mt7621.mk" >> target/linux/ramips/image/mt7621.mk
fi

grep -n 'Device/qm_b1' target/linux/ramips/image/mt7621.mk
