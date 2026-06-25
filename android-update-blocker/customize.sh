#!/sbin/sh

###############################################################
# Android Update Blocker v2.0 - Customize (Installation Script)
###############################################################

SKIPUNZIP=1

ui_print ""
ui_print "============================================"
ui_print "    Android Update Blocker v2.0"
ui_print "    Optimized for Pixel 4a (A/B devices)"
ui_print "============================================"
ui_print ""

# Kiểm tra Android SDK
SDK=$(getprop ro.build.version.sdk)
ui_print "- Android SDK: $SDK"
[ "$SDK" -lt 21 ] && abort "Yêu cầu Android 5.0+ (SDK 21)!"

# Kiểm tra thiết bị có dùng A/B partition không (Pixel dùng A/B)
AB_UPDATE=$(getprop ro.build.ab_update)
ui_print "- A/B partition: ${AB_UPDATE:-unknown}"

DEVICE=$(getprop ro.product.model)
ui_print "- Thiết bị: $DEVICE"

# Giải nén tất cả file module
ui_print ""
ui_print "- Đang giải nén module files..."
unzip -o "$ZIPFILE" 'system/*' -d "$MODPATH" >&2
unzip -o "$ZIPFILE" 'service.sh' 'post-fs-data.sh' 'system.prop' -d "$MODPATH" >&2

# Cấp quyền đúng
ui_print "- Cấp quyền cho files..."
set_perm_recursive "$MODPATH" root root 0755 0644
set_perm "$MODPATH/service.sh"       root root 0755
set_perm "$MODPATH/post-fs-data.sh"  root root 0755

# Các stub binary PHẢI có quyền executable
set_perm "$MODPATH/system/bin/update_engine"   root root 0755
set_perm "$MODPATH/system/bin/update_verifier" root root 0755

ui_print ""
ui_print "  Sẽ thực hiện các lớp bảo vệ sau khi reboot:"
ui_print "  [1] ro.build.ab_update=false → ẩn UI System Update"
ui_print "  [2] Stub /system/bin/update_engine → engine không hoạt động"
ui_print "  [3] update_engine.conf → trỏ server về localhost"
ui_print "  [4] Hosts file → block OTA domains"
ui_print "  [5] service.sh → disable GMS components + iptables"
ui_print ""
ui_print "============================================"
ui_print "  Xong! Vui lòng REBOOT để áp dụng."
ui_print "============================================"
ui_print ""
