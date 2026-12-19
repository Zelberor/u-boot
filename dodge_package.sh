#!/bin/sh
set -e
SCRIPT_DIR=$(dirname "$(readlink -f "$0")")

OUTPUT_DIR="${SCRIPT_DIR}"/.output/android_images
mkdir -p "${OUTPUT_DIR}"

cd "${SCRIPT_DIR}"/.output/

# Based on https://wiki.postmarketos.org/wiki/Samsung_Galaxy_S24_Ultra_(samsung-e3q)#Creating_empty_dtbo_image
dd if=/dev/zero of="${OUTPUT_DIR}/empty_dtbo.img" count=1
avbtool add_hash_footer --partition_name dtbo --partition_size 16777216 --image "${OUTPUT_DIR}/empty_dtbo.img"

gzip -c u-boot-nodtb.bin >"${OUTPUT_DIR}/u-boot-nodtb.bin.gz"
cat "${OUTPUT_DIR}/u-boot-nodtb.bin.gz" dts/upstream/src/arm64/qcom/sm8750-oneplus-dodge.dtb >"${OUTPUT_DIR}/u-boot-nodtb.bin.gz+dtb"
mkbootimg --kernel "${OUTPUT_DIR}/u-boot-nodtb.bin.gz+dtb" \
	--pagesize 4096 \
	--kernel_offset 0x8000 \
	--second_offset 0x0 \
	--tags_offset 0x0 \
	--header_version 0 \
	-o "${OUTPUT_DIR}/boot.img"
