#!/bin/bash

###############################################################
# Build Script - Đóng gói Magisk Module thành file ZIP
###############################################################

MODULE_ID="android-update-blocker"
VERSION="v1.0"
OUTPUT_DIR="../dist"
OUTPUT_FILE="${OUTPUT_DIR}/${MODULE_ID}-${VERSION}.zip"

# Màu sắc terminal
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}============================================${NC}"
echo -e "${YELLOW}  Build: Android Update Blocker Magisk Module${NC}"
echo -e "${YELLOW}============================================${NC}"

# Kiểm tra zip có cài chưa
if ! command -v zip &>/dev/null; then
  echo -e "${RED}Lỗi: 'zip' chưa được cài đặt. Vui lòng cài zip trước.${NC}"
  exit 1
fi

# Tạo thư mục output
mkdir -p "$OUTPUT_DIR"

# Xoá file zip cũ nếu có
if [ -f "$OUTPUT_FILE" ]; then
  rm -f "$OUTPUT_FILE"
  echo -e "- Đã xoá file zip cũ."
fi

# Đóng gói module
echo -e "- Đang đóng gói module..."

cd "$(dirname "$0")" || exit 1

zip -r "$OUTPUT_FILE" \
  META-INF/ \
  system/ \
  module.prop \
  customize.sh \
  service.sh \
  post-fs-data.sh \
  -x "*.git*" -x "build.sh" -x "__MACOSX/*" -x "*.DS_Store"

if [ $? -eq 0 ]; then
  SIZE=$(du -sh "$OUTPUT_FILE" | cut -f1)
  echo -e ""
  echo -e "${GREEN}============================================${NC}"
  echo -e "${GREEN}  Build thành công!${NC}"
  echo -e "${GREEN}  File: $OUTPUT_FILE${NC}"
  echo -e "${GREEN}  Kích thước: $SIZE${NC}"
  echo -e "${GREEN}============================================${NC}"
  echo -e ""
  echo -e "Hướng dẫn cài đặt:"
  echo -e "  1. Copy file ZIP vào điện thoại"
  echo -e "  2. Mở Magisk → Modules → Install from storage"
  echo -e "  3. Chọn file ${MODULE_ID}-${VERSION}.zip"
  echo -e "  4. Reboot"
else
  echo -e "${RED}Build thất bại!${NC}"
  exit 1
fi
