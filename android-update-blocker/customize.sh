#!/sbin/sh

###############################################################
# Android Update Blocker - Customize Script
# Chạy trong quá trình cài đặt module
###############################################################

SKIPUNZIP=1

ui_print ""
ui_print "============================================"
ui_print "      Android Update Blocker v1.0"
ui_print "         by LoofahViet"
ui_print "============================================"
ui_print ""

# Kiểm tra phiên bản Android
ui_print "- Kiểm tra phiên bản Android..."
SDK=$(getprop ro.build.version.sdk)
ui_print "  SDK version: $SDK"

if [ "$SDK" -lt 21 ]; then
  ui_print "! Android 5.0+ (SDK 21) là yêu cầu tối thiểu."
  abort "Thiết bị không tương thích!"
fi

# Giải nén các file cần thiết
ui_print "- Đang giải nén module files..."
unzip -o "$ZIPFILE" 'system/*' -d "$MODPATH" >&2
unzip -o "$ZIPFILE" 'service.sh' 'post-fs-data.sh' -d "$MODPATH" >&2

# Cấp quyền thực thi cho scripts
set_perm_recursive "$MODPATH" root root 0755 0644
set_perm "$MODPATH/service.sh" root root 0755
set_perm "$MODPATH/post-fs-data.sh" root root 0755

# Kiểm tra file hosts sẽ được ghi đè
if [ -f "$MODPATH/system/etc/hosts" ]; then
  ui_print "- Chuẩn bị chặn update servers qua hosts file..."
fi

ui_print ""
ui_print "============================================"
ui_print "  Cài đặt hoàn tất! Vui lòng reboot."
ui_print "  Installation complete! Please reboot."
ui_print "============================================"
ui_print ""
