#!/bin/sh
# macbookchecker on a made-up MacBook Air (sysfs and /proc), without
# logind, the journal, dpkg or lspci.
set -eu
checker=${1:-./macbookchecker}
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
s=$t/sys p=$t/proc
mkdir -p "$s/class/dmi/id" "$s/power/suspend_stats" "$s/bus/pci/devices/0000:02:00.0" \
	"$s/class/drm/card0-eDP-1" "$s/class/drm/card0-DP-1" "$p/acpi/button/lid/LID0" "$t/home/.config/zacos9"
echo "Apple Inc." > "$s/class/dmi/id/sys_vendor"
echo "MacBookAir3,2" > "$s/class/dmi/id/product_name"
echo "s2idle [deep]" > "$s/power/mem_sleep"
echo "freeze mem disk" > "$s/power/state"
echo 3 > "$s/power/suspend_stats/fail"
echo 1 > "$s/power/suspend_stats/success"
echo "0000:02:00.0" > "$s/power/suspend_stats/last_failed_dev"
echo -16 > "$s/power/suspend_stats/last_failed_errno"
echo suspend > "$s/power/suspend_stats/last_failed_step"
d=$s/bus/pci/devices/0000:02:00.0
echo 0x028000 > "$d/class"; echo 0x14e4 > "$d/vendor"; echo 0x4353 > "$d/device"
echo connected > "$s/class/drm/card0-eDP-1/status"
echo disconnected > "$s/class/drm/card0-DP-1/status"
echo "state:      open" > "$p/acpi/button/lid/LID0/state"
printf 'Device\tS-state\t  Status   Sysfs node\nLID0\t  S3\t*enabled   platform:PNP0C0D:00\nARPT\t  S4\t*enabled   pci:0000:02:00.0\nEHC1\t  S3\t*disabled  pci:0000:00:04.1\n' > "$p/acpi/wakeup"
printf 'wl 6402048 0 - Live 0\n' > "$p/modules"
echo "BOOT_IMAGE=/vmlinuz ro quiet" > "$p/cmdline"
printf 'system-sleep=0\ndisplay-sleep=10\n' > "$t/home/.config/zacos9/desktop.conf"

MACBOOKCHECKER_SYSFS=$s MACBOOKCHECKER_PROC=$p MACBOOKCHECKER_DEFAULTS=$t/none \
MACBOOKCHECKER_HOME=$t/home MACBOOKCHECKER_NO_SYSTEM=1 \
	bash "$checker" -o "$t/report.txt" > "$t/out" 2>&1
fails=0
want() {
	if grep -qF -- "$1" "$t/report.txt"; then echo "ok   $1"; else echo "FAIL missing: $1"; fails=$((fails + 1)); fi
}
want "MacBookAir3,2"
want "[14e4:4353]"
want "眠る準備に失敗したことが 3 回"
want "機器 0000:02:00.0"
want "Wi-Fi は wl（broadcom-sta）で動いています。眠る前に外し"
want "放っておいても眠りません"
want "ARPT"
grep -qF "保存しました: $t/report.txt" "$t/out" && echo "ok   saved" || { echo "FAIL not saved"; cat "$t/out"; fails=$((fails + 1)); }
if grep -qF "Apple の機械ではありません" "$t/report.txt"; then echo "FAIL thinks it isn't a Mac"; fails=$((fails + 1)); fi
[ "$fails" = 0 ] && echo "all passed" || { echo "$fails failed"; cat "$t/report.txt"; exit 1; }
