#!/bin/sh
# ShellCrash 初始化/升级钩子（幂等）
#
# 首次安装：跑上游 init.sh，铺出 configs/ yamls/ jsons/ 等目录结构
# 升级：只补 /etc/profile 与 init.d 自启，绝不碰用户配置

CRASHDIR=/etc/ShellCrash
[ -d "$CRASHDIR" ] || exit 0

if [ ! -f "$CRASHDIR/configs/ShellCrash.cfg" ]; then
	export CRASHDIR
	version=$(cat "$CRASHDIR/version" 2>/dev/null)
	my_alias=crash
	. "$CRASHDIR/init.sh" >/dev/null 2>&1
fi

# init.d 里的 shellcrash.procd 是从 /etc/profile 读 CRASHDIR 的，必须写这里
grep -q '^export CRASHDIR=' /etc/profile 2>/dev/null \
	|| echo 'export CRASHDIR="/etc/ShellCrash"' >> /etc/profile
grep -q 'alias crash=' /etc/profile 2>/dev/null \
	|| echo 'alias crash="ash /etc/ShellCrash/menu.sh"' >> /etc/profile

[ -x /etc/init.d/shellcrash ] && /etc/init.d/shellcrash enable 2>/dev/null

exit 0
