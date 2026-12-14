#!/bin/sh
# macbookchecker-wl with a fake modprobe and /proc/modules.
set -eu
hook=${1:-./macbookchecker-wl}
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
fails=0

cat > "$t/modprobe" <<'EOS'
#!/bin/sh
echo "modprobe $*" >> "$T/calls"
# FAIL: how many calls fail before one works
n=$(cat "$T/failcount" 2>/dev/null || echo 0)
if [ "$n" -gt 0 ]; then echo $((n - 1)) > "$T/failcount"; exit 1; fi
exit 0
EOS
chmod +x "$t/modprobe"

run() { # args...
	T=$t MACBOOKCHECKER_MODULES=$t/modules MACBOOKCHECKER_RUN=$t/run \
	MACBOOKCHECKER_MODPROBE=$t/modprobe MACBOOKCHECKER_SLEEP=true \
	MACBOOKCHECKER_LOGGER=echo MACBOOKCHECKER_DEFAULTS=$t/defaults \
	T=$t sh "$hook" "$@" > "$t/out" 2>&1 || echo "exit $?" >> "$t/out"
}
reset() { rm -rf "$t/calls" "$t/run" "$t/failcount" "$t/defaults"; : > "$t/calls"; }
check() { # name, expected calls (lines joined by |)
	got=$(paste -sd'|' "$t/calls")
	if [ "$got" = "$2" ]; then echo "ok   $1"; else echo "FAIL $1: calls [$got], wanted [$2]"; cat "$t/out"; fails=$((fails + 1)); fi
}
export T=$t

printf 'cfg80211 1 0 - Live 0\n' > "$t/modules"
reset; run pre suspend; run post suspend
check "no wl: nothing" ""

printf 'wl 1 0 - Live 0\ncfg80211 1 1 wl, Live 0\n' > "$t/modules"
reset; run pre suspend
check "wl: out before sleep" "modprobe -r wl"
[ -e "$t/run/wl-unloaded" ] && echo "ok   marker left" || { echo "FAIL marker"; fails=$((fails + 1)); }
run post suspend
check "wl: in again on waking" "modprobe -r wl|modprobe wl"
[ ! -e "$t/run/wl-unloaded" ] && echo "ok   marker gone" || { echo "FAIL marker kept"; fails=$((fails + 1)); }

reset; echo WL_RELOAD=no > "$t/defaults"; run pre suspend; run post suspend
check "WL_RELOAD=no: nothing" ""

reset; run post suspend
check "post without pre: nothing" ""

reset; run pre hibernate; echo 1 > "$t/failcount"; run post hibernate
check "reload fails once, second try" "modprobe -r wl|modprobe wl|modprobe wl"
grep -q "second try" "$t/out" && echo "ok   second try noted" || { echo "FAIL note"; fails=$((fails + 1)); }

reset; run pre suspend; echo 2 > "$t/failcount"; run post suspend
check "reload fails twice" "modprobe -r wl|modprobe wl|modprobe wl"
grep -q "exit 1" "$t/out" && grep -q "could not load" "$t/out" && echo "ok   failure noted, exit 1" || { echo "FAIL failure"; cat "$t/out"; fails=$((fails + 1)); }

reset; echo 1 > "$t/failcount"; run pre suspend; run post suspend
check "unload fails: sleeps with it, no reload" "modprobe -r wl"

[ "$fails" = 0 ] && echo "all passed" || { echo "$fails failed"; exit 1; }
