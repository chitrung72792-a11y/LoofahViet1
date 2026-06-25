#!/sbin/sh

###############################################################
# Android Update Blocker v2.0 - Service Script (Pixel 4a)
# Chạy mỗi lần boot với quyền root sau khi hệ thống khởi động.
# Tập trung vào việc disable GMS update components và block network.
###############################################################

MODDIR=${0%/*}
LOG="$MODDIR/blocker.log"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG"; }

# Truncate log cũ nếu quá 100KB
[ "$(wc -c < "$LOG" 2>/dev/null || echo 0)" -gt 102400 ] && : > "$LOG"

log "=== Android Update Blocker v2.0 khởi động ==="

# Đợi boot hoàn tất
until [ "$(getprop sys.boot_completed)" = "1" ]; do sleep 3; done
log "Boot xong, bắt đầu áp dụng..."

##############################################
# 1. Kill update_engine nếu đang chạy
##############################################
killall update_engine 2>/dev/null && log "Đã kill update_engine"
killall update_verifier 2>/dev/null && log "Đã kill update_verifier"

##############################################
# 2. Disable GMS update components (Pixel specific)
#    GMS hay tự re-enable, nên disable lại mỗi boot.
##############################################

# Hàm disable 1 component của GMS
disable_component() {
  PKG="$1"
  COMP="$2"
  pm disable-user --user 0 "${PKG}/${COMP}" >/dev/null 2>&1
  if [ $? -eq 0 ]; then
    log "Disabled: ${PKG}/${COMP}"
  else
    # Thử cách khác nếu cách trên fail
    settings put global "${PKG}_disabled" 1 2>/dev/null
  fi
}

# GMS System Update components (Pixel / Google devices)
GMS="com.google.android.gms"
disable_component "$GMS" "com.google.android.gms.update.SystemUpdateActivity"
disable_component "$GMS" "com.google.android.gms.update.SystemUpdateService"
disable_component "$GMS" "com.google.android.gms.update.SystemUpdateService\$ActiveReceiver"
disable_component "$GMS" "com.google.android.gms.update.SystemUpdateService\$Receiver"
disable_component "$GMS" "com.google.android.gms.update.SystemUpdateService\$SecretCodeReceiver"
disable_component "$GMS" "com.google.android.gms.update.phone.PopupDialog"
disable_component "$GMS" "com.google.android.gms.update.phone.MainActivity"

# Tắt update_engine_client nếu có
pm disable-user --user 0 com.android.update >/dev/null 2>&1
pm disable-user --user 0 com.google.android.systemupdater >/dev/null 2>&1

##############################################
# 3. Block network ở tầng kernel bằng iptables
#    Chặn theo uid của update_engine process.
##############################################

# UID của update_engine trên Pixel
UE_UID=$(id -u update_engine 2>/dev/null)
if [ -n "$UE_UID" ] && [ "$UE_UID" -gt 0 ]; then
  iptables  -I OUTPUT -m owner --uid-owner "$UE_UID" -j DROP 2>/dev/null \
    && log "iptables: block uid=$UE_UID (update_engine)"
  ip6tables -I OUTPUT -m owner --uid-owner "$UE_UID" -j DROP 2>/dev/null
fi

# Block các IP/domain OTA bằng iptables OUTPUT drop
# (hosts file dự phòng, iptables là lớp kernel-level)
BLOCK_HOSTS="
ota.google.com
ota.googleapis.com
androidota.googleapis.com
dl.google.com
checkin.android.com
update.googleapis.com
"
for HOST in $BLOCK_HOSTS; do
  # Giải địa chỉ IP và thêm rule
  for IP in $(nslookup "$HOST" 2>/dev/null | awk '/^Address: /{print $2}'); do
    iptables  -I OUTPUT -d "$IP" -j DROP 2>/dev/null
    ip6tables -I OUTPUT -d "$IP" -j DROP 2>/dev/null
    log "iptables: block $HOST ($IP)"
  done
done

##############################################
# 4. Dùng am để cancel update-related broadcasts
##############################################
am broadcast \
  -a "android.intent.action.PACKAGE_REPLACED" \
  --ez "android.intent.extra.REPLACING" false \
  -p "$GMS" 2>/dev/null

# Cancel SystemUpdate job nếu có
cmd jobscheduler cancel "$GMS" com.google.android.gms.update.SystemUpdateJob 2>/dev/null

##############################################
# 5. Force-stop update checker nếu đang chạy
##############################################
am force-stop "$GMS" 2>/dev/null

##############################################
# 6. Reset lại props phòng trường hợp bị ghi đè
##############################################
resetprop ro.build.ab_update false
resetprop ro.ota.disable true
resetprop persist.sys.ota.disable true

log "=== Hoàn tất. Update bị chặn hoàn toàn. ==="
