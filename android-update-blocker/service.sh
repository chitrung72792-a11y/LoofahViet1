#!/sbin/sh

###############################################################
# Android Update Blocker - Service Script
# Chạy mỗi lần boot với quyền root sau khi hệ thống khởi động
###############################################################

MODDIR=${0%/*}
LOG="/data/adb/modules/android-update-blocker/blocker.log"

log_msg() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG"
}

log_msg "=== Android Update Blocker đang khởi động ==="

# Đợi hệ thống boot hoàn tất
until [ "$(getprop sys.boot_completed)" = "1" ]; do
  sleep 3
done

log_msg "Hệ thống boot xong, bắt đầu chặn update..."

##############################################
# 1. Override system properties để tắt update
##############################################

# Tắt OTA update check
resetprop ro.ota.disable 1
resetprop persist.sys.ota.disable 1

# Giả vờ đã ở phiên bản mới nhất (trick update checker)
CURRENT_BUILD=$(getprop ro.build.id)
resetprop ro.ota.version "$CURRENT_BUILD"

log_msg "Đã set props tắt OTA update"

##############################################
# 2. Vô hiệu hoá các update service / app
##############################################

disable_pkg() {
  PKG="$1"
  if pm list packages | grep -q "$PKG"; then
    pm disable-user --user 0 "$PKG" >/dev/null 2>&1
    if [ $? -eq 0 ]; then
      log_msg "Đã tắt: $PKG"
    else
      log_msg "Không tắt được (cần quyền system): $PKG"
    fi
  else
    log_msg "Không tìm thấy package: $PKG"
  fi
}

# AOSP / Pixel Updater
disable_pkg "com.android.vending"              # Chỉ disable nếu bạn không dùng Play Store
# -- Thay bằng chỉ disable update service cụ thể --

# Tắt service update của Google Play (chỉ phần system update)
pm disable-user --user 0 \
  "com.google.android.gms/.update.SystemUpdateActivity" 2>/dev/null

# Pixel / AOSP OTA updater
disable_pkg "com.android.update"
disable_pkg "com.google.android.systemupdater"

# Samsung
disable_pkg "com.wssyncmldm"
disable_pkg "com.samsung.android.fota.service"
disable_pkg "com.samsung.android.fotaclient"

# Xiaomi / MIUI
disable_pkg "com.android.updater"
disable_pkg "com.miui.ota"

# OnePlus / OxygenOS
disable_pkg "com.oneplus.ota"
disable_pkg "com.oneplus.factorymode"

# Oppo / ColorOS
disable_pkg "com.coloros.ota"

# Vivo
disable_pkg "com.vivo.ota"
disable_pkg "com.bbk.theme"

# Realme
disable_pkg "com.realme.ota"

# Huawei
disable_pkg "com.huawei.android.hwouc"

# Nokia / HMD
disable_pkg "com.hmdglobal.app.fota"

# Sony
disable_pkg "com.sonyericsson.updatecenter"

##############################################
# 3. Stop các update-related jobs đang chạy
##############################################

# Dừng job check update của GMS
cmd jobscheduler cancel com.google.android.gms -1 2>/dev/null

# Dừng các background task liên quan update
am broadcast -a "android.server.checkin.CHECKIN" --ez "force" "false" 2>/dev/null

##############################################
# 4. Force-stop các update app đang chạy
##############################################
am force-stop com.android.vending 2>/dev/null
am force-stop com.google.android.gms 2>/dev/null || true

log_msg "=== Chặn update hoàn tất ==="
