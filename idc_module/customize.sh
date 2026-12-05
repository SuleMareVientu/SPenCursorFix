#!/system/bin/sh
SKIPMOUNT=false
PROPFILE=false
POSTFSDATA=true
LATESTARTSERVICE=true

ui_print "************************************************"
ui_print "* S Pen Digitizer & Palm Rejection Fix v1.5.2  *"
ui_print "************************************************"
ui_print "- Configuring early boot digitizer mount..."

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/sec_e-pen.idc" 0 0 0644

# 1. Bind-mount sec_e-pen.idc immediately
SOURCE="$MODPATH/sec_e-pen.idc"
TARGET_VENDOR="/vendor/usr/idc/sec_e-pen.idc"
if [ -f "$SOURCE" ] && [ -f "$TARGET_VENDOR" ]; then
    chcon --reference="$TARGET_VENDOR" "$SOURCE" 2>/dev/null || chcon u:object_r:vendor_file:s0 "$SOURCE" 2>/dev/null
    mount -o bind "$SOURCE" "$TARGET_VENDOR" 2>/dev/null || true
fi

TARGET_PRODUCT="/product/usr/idc/sec_e-pen.idc"
if [ -f "$SOURCE" ] && [ -f "$TARGET_PRODUCT" ]; then
    chcon --reference="$TARGET_PRODUCT" "$SOURCE" 2>/dev/null || chcon u:object_r:system_file:s0 "$SOURCE" 2>/dev/null
    mount -o bind "$SOURCE" "$TARGET_PRODUCT" 2>/dev/null || true
fi

# 2. Keep the AOSP palm filter disabled; the kernel handles palm slots directly.
ui_print "- Disabling AOSP palm filter (kernel handles palm slots)..."
resetprop persist.device_config.input_native_boot.palm_rejection_enabled 0 2>/dev/null || setprop persist.device_config.input_native_boot.palm_rejection_enabled 0 2>/dev/null
device_config set_sync_disabled_for_tests none >/dev/null 2>&1 || true
device_config put input_native_boot palm_rejection_enabled 0 >/dev/null 2>&1 || true

ui_print "- Complete! Reboot to activate."
