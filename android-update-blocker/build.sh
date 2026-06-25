#!/bin/bash

###############################################################
# Build Script - Android Update Blocker v2.0
###############################################################

MODULE_ID="android-update-blocker"
VERSION="v2.0"
OUTPUT_DIR="../dist"
OUTPUT_FILE="${OUTPUT_DIR}/${MODULE_ID}-${VERSION}.zip"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'

echo -e "${YELLOW}================================================${NC}"
echo -e "${YELLOW}  Build: Android Update Blocker Magisk Module ${VERSION}${NC}"
echo -e "${YELLOW}================================================${NC}"

command -v zip &>/dev/null || { echo -e "${RED}Lỗi: zip chưa cài.${NC}"; exit 1; }

mkdir -p "$OUTPUT_DIR"
rm -f "$OUTPUT_FILE"

cd "$(dirname "$0")" || exit 1

echo -e "- Đang đóng gói..."

zip -r "$OUTPUT_FILE" \
  META-INF/ \
  system/ \
  module.prop \
  system.prop \
  customize.sh \
  service.sh \
  post-fs-data.sh \
  -x "*.git*" -x "build.sh" -x "__MACOSX/*" -x "*.DS_Store" -x "blocker.log"

if [ $? -eq 0 ]; then
  SIZE=$(du -sh "$OUTPUT_FILE" | cut -f1)
  echo -e ""
  echo -e "${GREEN}================================================${NC}"
  echo -e "${GREEN}  Build thành công!${NC}"
  echo -e "${GREEN}  File: $OUTPUT_FILE${NC}"
  echo -e "${GREEN}  Kích thước: $SIZE${NC}"
  echo -e "${GREEN}================================================${NC}"
  echo -e ""
  echo -e "Nội dung module:"
  unzip -l "$OUTPUT_FILE"
  echo -e ""
  echo -e "Cài đặt:"
  echo -e "  1. Copy ZIP vào điện thoại"
  echo -e "  2. Magisk → Modules → Install from storage"
  echo -e "  3. Chọn ${MODULE_ID}-${VERSION}.zip → Reboot"
else
  echo -e "${RED}Build thất bại!${NC}"; exit 1
fi
