#!/bin/bash
#
# DIY script part 2 (feeds 安装之后、编译之前执行)
# 作用: 修改默认 LAN IP、设置默认 root 密码
#
# 默认 IP    : 192.168.99.1
# root 密码  : password  （首次登录后请立即修改！）

set -euo pipefail

turboacc=feeds/turboacc/luci-app-turboacc
sed -i 's/+luci +luci-compat/+luci-base +luci-compat/' "$turboacc/Makefile"
sed -i '/sw_flow:depends("sfe_flow", 0)/d' "$turboacc/luasrc/model/cbi/turboacc.lua"
sed -i -E "s/(option (sw_flow|hw_flow) )'[01]'/\1'1'/; s/(option (sfe_flow|bbr_cca|fullcone_nat) )'[01]'/\1'0'/" \
  "$turboacc/root/etc/config/turboacc"

###################### 修改默认 LAN IP ######################
sed -i 's/192\.168\.1\.1/192.168.99.1/g' package/base-files/files/bin/config_generate
echo "默认 LAN IP 已修改为 192.168.99.1"

###################### 设置默认 root 密码 ######################
# 用 openssl 动态生成 sha512-crypt 哈希，写入 base-files 的 shadow。
# 若构建环境缺少 openssl，则使用预生成的 "password" 哈希（sha512-crypt）。
if command -v openssl >/dev/null 2>&1; then
  ROOTPWD="$(openssl passwd -6 'password')"
else
  ROOTPWD='$6$S/uN8vGRQ3GCLSj.$fobsL9rQXJqwX5ks.9qB42BvYYAv0ncTcO7VGOYI5aILfsgCHOZWsU7yCaRWm8R.t6ldDcnFnU2UfqqSBcf1D1'
fi
sed -i "s|^root:[^:]*:|root:${ROOTPWD}:|" package/base-files/files/etc/shadow
echo "默认 root 密码已设置为 password"
echo "diy-part2.sh 完成"
