#!/bin/bash
#
# DIY script part 2 (feeds 安装之后、编译之前执行)
# 作用: 修改默认 LAN IP、设置默认 root 密码
#
# 默认 IP    : 192.168.99.1
# root 密码  : password  （首次登录后请立即修改！）

set -e

###################### 修改默认 LAN IP ######################
# lede(25.12) 中默认 LAN IP 仍定义于 package/base-files/files/bin/config_generate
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
