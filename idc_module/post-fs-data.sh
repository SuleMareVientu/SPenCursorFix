#!/system/bin/sh
# S Pen Digitizer & Palm Rejection Early-Boot Setup for Galaxy Tab S8 (LineageOS)
# Executed during post-fs-data BEFORE zygote and system_server start.

MODDIR="${0%/*}"
SOURCE="$MODDIR/sec_e-pen.idc"

# 1. Bind-mount sec_e-pen.idc to /vendor/usr/idc and /product/usr/idc
TARGET_VENDOR="/vendor/usr/idc/sec_e-pen.idc"
if [ -f "$SOURCE" ] && [ -f "$TARGET_VENDOR" ]; then
    chcon --reference="$TARGET_VENDOR" "$SOURCE" 2>/dev/null || chcon u:object_r:vendor_file:s0 "$SOURCE" 2>/dev/null
    mount -o bind "$SOURCE" "$TARGET_VENDOR"
fi

TARGET_PRODUCT="/product/usr/idc/sec_e-pen.idc"
if [ -f "$SOURCE" ] && [ -f "$TARGET_PRODUCT" ]; then
    chcon --reference="$TARGET_PRODUCT" "$SOURCE" 2>/dev/null || chcon u:object_r:system_file:s0 "$SOURCE" 2>/dev/null
    mount -o bind "$SOURCE" "$TARGET_PRODUCT"
fi

# 2. Keep the AOSP palm filter disabled; the kernel handles palm slots directly.
resetprop persist.device_config.input_native_boot.palm_rejection_enabled 0 2>/dev/null || setprop persist.device_config.input_native_boot.palm_rejection_enabled 0 2>/dev/null
