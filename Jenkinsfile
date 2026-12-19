// pr-check for the macOS-only PhotoManager app. Runs on the m1-macos agent
// (label 'macos'); a Linux pod cannot build Xcode projects. No signing, no credentials.
pipeline {
    agent { label 'macos' }
    options {
        timeout(time: 45, unit: 'MINUTES')
        timestamps()
    }
    stages {
        stage('Build and test') {
            steps {
                sh '''#!/bin/bash
set -u
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
[ -d "$DEVELOPER_DIR" ] || unset DEVELOPER_DIR

# Shared Xcode lock: one Xcode job at a time on this host (same semantics as cloudstack-ios, CS-512).
LOCK="$HOME/.cloudstack-xcode.lock"
XL_ID="${BUILD_TAG:-run-$$}"
XL_LIMIT=2700
XL_MARGIN=$((XL_LIMIT / 10)); [ "$XL_MARGIN" -le 300 ] || XL_MARGIN=300
XL_WAIT=$((XL_LIMIT - XL_MARGIN))
xl_field() { sed -n "s/^$1=//p" "$LOCK/holder" 2>/dev/null | head -n1; }
xl_desc() {
  local s
  if [ -f "$LOCK/holder" ]; then
    s=$(xl_field start)
    echo "id=$(xl_field id) pid=$(xl_field pid) start=$s ($(( $(date +%s) - ${s:-0} ))s ago)"
  else
    echo "an Xcode job that recorded no holder"
  fi
}
xl_alive() { local p; p=$(xl_field pid); [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }
xl_old() { [ -n "$(find "$LOCK" -maxdepth 0 -mmin +60 2>/dev/null || true)" ]; }
xl_take() {
  mkdir "$LOCK" 2>/dev/null || return 1
  { echo "id=$XL_ID"; echo "pid=$$"; echo "start=$(date +%s)"; } > "$LOCK/holder.$$" \
    && mv "$LOCK/holder.$$" "$LOCK/holder" || { rm -rf "$LOCK"; return 1; }
}
xl_reclaim() {
  local m="$LOCK.reclaim"
  find "$m" -maxdepth 0 -mmin +1 -exec rm -rf {} + 2>/dev/null || true
  mkdir "$m" 2>/dev/null || return 1
  if { [ "$1" = dead ] && [ -f "$LOCK/holder" ] && ! xl_alive; } || { [ "$1" = old ] && xl_old; }; then rm -rf "$LOCK"; fi
  rmdir "$m"
  [ ! -e "$LOCK" ]
}
xl_release() { if [ "$(xl_field pid)" = "$$" ]; then rm -rf "$LOCK"; fi; return 0; }
trap xl_release EXIT
trap 'exit 143' TERM
trap 'exit 130' INT
trap 'exit 129' HUP
n=0
until xl_take; do
  if [ -f "$LOCK/holder" ] && ! xl_alive; then
    echo "clearing $LOCK: its holder is gone ($(xl_desc))"
    if xl_reclaim dead; then continue; fi
  elif xl_old; then
    echo "clearing $LOCK: older than 60m ($(xl_desc))"
    if xl_reclaim old; then continue; fi
  fi
  if [ "$n" -ge "$XL_WAIT" ]; then
    echo "timed out after ${XL_WAIT}s waiting for $LOCK, held by $(xl_desc)"
    exit 1
  fi
  if [ $((n % 60)) -eq 0 ]; then echo "waiting for $LOCK (${n}s of ${XL_WAIT}s), held by $(xl_desc)"; fi
  sleep 1
  n=$((n+1))
done

rm -rf build/TestResults.xcresult
xcodebuild -project PhotoManager.xcodeproj -scheme PhotoManager \
  -destination "platform=macOS,arch=$(uname -m)" \
  -derivedDataPath build/DerivedData \
  -resultBundlePath build/TestResults.xcresult \
  CODE_SIGNING_ALLOWED=NO test
'''
            }
        }
    }
}
