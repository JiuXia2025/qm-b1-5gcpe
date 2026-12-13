define Device/qm_b1
  $(Device/dsa-migration)
  IMAGE_SIZE := 16064k
  IMAGE/sysupgrade.bin := append-kernel | append-rootfs | pad-rootfs | append-metadata | check-size 15000000
  DEVICE_VENDOR := QM
  DEVICE_MODEL := B1
  DEVICE_PACKAGES := kmod-mt76x2 kmod-mmc-mtk kmod-usb3 \
	-wpad-openssl wpad-basic-openssl -default-settings-chn -luci
endef
TARGET_DEVICES += qm_b1
