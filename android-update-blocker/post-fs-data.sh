#!/sbin/sh

###############################################################
# Android Update Blocker v2.0 - Post FS Data
# Chạy rất sớm trong quá trình boot.
# Đây là nơi đảm bảo props được set trước khi system đọc chúng.
###############################################################

MODDIR=${0%/*}

# Set props tắt A/B update ngay từ đầu boot
# system.prop đã được Magisk xử lý trước file này,
# nhưng ta set thêm ở đây để chắc chắn.
resetprop ro.build.ab_update false
resetprop ro.ota.disable true
resetprop persist.sys.ota.disable true
resetprop ro.config.ota false

# Stop update_engine service nếu init đã start nó
stop update_engine 2>/dev/null
stop update_verifier 2>/dev/null
