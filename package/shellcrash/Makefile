# SPDX-License-Identifier: GPL-2.0-only
#
# ShellCrash 打包说明
# -------------------
# 上游 ShellCrash 只有 tar.gz + install.sh，没有 OpenWrt 包定义。本包把它拆成
# 「程序」与「用户配置」两部分，做到升级只动程序：
#
#   程序（本包拥有，升级时整体替换）
#     /etc/ShellCrash/{init.sh,start.sh,menu.sh,version,libs,menus,starts,lang}
#     /etc/init.d/shellcrash
#
#   用户配置（本包不拥有，升级时不受影响）
#     /etc/ShellCrash/{configs,yamls,jsons,ruleset,task,tools,bin}
#     /etc/ShellCrash/CrashCore.*
#
# 固件 sysupgrade 时靠 /lib/upgrade/keep.d/shellcrash 保留用户配置；
# 包内 apk upgrade 时因为上述目录不在包文件清单里，自然不会被覆盖。
#
# files/program 与 files/shellcrash.init 由 CI 从上游 tar.gz 解出后填充。

include $(TOPDIR)/rules.mk

PKG_NAME:=shellcrash
PKG_VERSION:=1.9.4
PKG_RELEASE:=1
PKG_LICENSE:=GPL-2.0-or-later
PKG_MAINTAINER:=penYo22

include $(INCLUDE_DIR)/package.mk

define Package/shellcrash
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Web Servers/Proxies
  TITLE:=ShellCrash - run mihomo/sing-box as client in shell
  URL:=https://github.com/juewuy/ShellCrash
  DEPENDS:=+curl +ca-bundle +nftables
  PKGARCH:=all
endef

define Package/shellcrash/description
  ShellCrash 用 shell 脚本驱动 mihomo / sing-box，提供菜单式配置与透明代理。

  程序文件由本包管理；用户配置保存在 /etc/ShellCrash/{configs,yamls,jsons,ruleset,task}，
  升级固件或升级本包都不会覆盖，预置内核 CrashCore.* 同样保留。
endef

define Build/Compile
endef

define Package/shellcrash/install
	$(INSTALL_DIR) $(1)/etc/ShellCrash
	$(CP) ./files/program/. $(1)/etc/ShellCrash/
	# 内核随包发布，单独装到别的机器上也能直接跑，无需联网下载
	$(INSTALL_DATA) ./files/core/CrashCore.tar.gz $(1)/etc/ShellCrash/CrashCore.tar.gz
	$(INSTALL_DIR) $(1)/usr/share/shellcrash
	$(INSTALL_BIN) ./files/setup.sh $(1)/usr/share/shellcrash/setup.sh
	$(INSTALL_DIR) $(1)/etc/uci-defaults
	$(INSTALL_BIN) ./files/96-shellcrash $(1)/etc/uci-defaults/96-shellcrash
	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/shellcrash.init $(1)/etc/init.d/shellcrash
	$(INSTALL_DIR) $(1)/lib/upgrade/keep.d
	$(INSTALL_DATA) ./files/keep.d $(1)/lib/upgrade/keep.d/shellcrash
endef

# 设备上 apk add 时初始化；镜像构建时 IPKG_INSTROOT 非空，跳过（改由 uci-defaults 首启执行）
define Package/shellcrash/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
/usr/share/shellcrash/setup.sh
exit 0
endef

define Package/shellcrash/prerm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
[ -x /etc/init.d/shellcrash ] && /etc/init.d/shellcrash stop
[ -x /etc/init.d/shellcrash ] && /etc/init.d/shellcrash disable
exit 0
endef

# 只在真正卸载时清理；升级（PKG_UPGRADE=1）不动用户配置
define Package/shellcrash/postrm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0
[ "$${PKG_UPGRADE}" = "1" ] && exit 0
rm -f /etc/init.d/shellcrash
sed -i '/^export CRASHDIR=/d; /^alias crash=/d' /etc/profile 2>/dev/null
exit 0
endef

$(eval $(call BuildPackage,shellcrash))
