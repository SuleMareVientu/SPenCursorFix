#!/system/bin/sh
# S Pen & Touchscreen Boot Init Service for Galaxy Tab S8 (LineageOS)

set_kparam() {
    p="/sys/module/input_core/parameters/$1"
    [ -w "$p" ] && echo "$2" > "$p" 2>/dev/null || true
}

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 1
done

sleep 2

# Ensure Novatek stays in PALM_NORMAL (not PALM_SUPPORT_STYLUS which locks out multi-touch)
if [ -w /sys/class/sec/tsp/cmd ]; then
    echo "set_note_mode,0" > /sys/class/sec/tsp/cmd 2>/dev/null || true
fi

if [ -w /sys/module/i2c_core/parameters/sec_ts_block_spen_mode ]; then
    echo "1" > /sys/module/i2c_core/parameters/sec_ts_block_spen_mode 2>/dev/null || true
fi

# Persist kernel sec_touchscreen classifier parameters
set_kparam sec_touch_palm_hi 28
set_kparam sec_touch_palm_lo 8
set_kparam sec_touch_palm_diff 10
set_kparam sec_touch_hint_hi 18
set_kparam sec_touch_hint_diff 8
set_kparam sec_touch_edge_hi 20
set_kparam sec_touch_edge_px 60
set_kparam sec_touch_halo_px 650
set_kparam sec_touch_halo_ms 150
set_kparam sec_touch_hint_ms 200
set_kparam sec_touch_debug 0
