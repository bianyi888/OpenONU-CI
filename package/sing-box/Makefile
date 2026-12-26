include $(TOPDIR)/rules.mk

PKG_NAME:=sing-box
PKG_VERSION:=$(shell cat $(CURDIR)/version)
PKG_RELEASE:=1
PKG_LICENSE:=GPL-3.0-or-later
PKG_LICENSE_FILES:=LICENSE
PKG_MAINTAINER:=SagerNet upstream binary
# Preserve the checksum-verified upstream binary.
RSTRIP:=:

include $(INCLUDE_DIR)/package.mk

define Package/sing-box
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Official SagerNet sing-box ARM64
  URL:=https://github.com/SagerNet/sing-box
  DEPENDS:=@aarch64 +ca-bundle +curl +jsonfilter
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	cp $(CURDIR)/files/LICENSE $(PKG_BUILD_DIR)/LICENSE
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/sing-box/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(CURDIR)/files/sing-box $(1)/usr/bin/sing-box
	$(INSTALL_BIN) $(CURDIR)/files/sing-box-update $(1)/usr/bin/sing-box-update
endef

$(eval $(call BuildPackage,sing-box))
