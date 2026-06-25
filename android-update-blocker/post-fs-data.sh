#!/sbin/sh

###############################################################
# Android Update Blocker - Post FS Data Script
# Chạy sớm trong quá trình boot (trước khi mount data)
###############################################################

MODDIR=${0%/*}

# Chặn update bằng cách override build props sớm nhất có thể
# resetprop chạy được ở giai đoạn này vì Magisk đã load
resetprop ro.ota.package ""
resetprop ro.ota.version ""

# Một số ROM dùng prop này để kiểm tra update
resetprop persist.sys.ota.disable 1
