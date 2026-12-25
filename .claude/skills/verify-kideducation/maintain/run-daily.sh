#!/bin/bash
# KidEducation 每日維護的 bootstrap：launchd 每天 21:17 執行。
# control-kideducation maintain install 會把本檔複製到 ~/kideducation-maintain/bin/，並在 plist 設好 PATH、KIDEDUCATION_PYTHON、KIDEDUCATION_MAINTAIN_REF。
# 只做四件事：整段掛上 caffeinate -is、排除電池闔蓋 DarkWake、確保專用 clone 存在並切到目標版本、交給 clone 裡的 control-kideducation maintain run。
set -u

CAFFEINATE="${KIDEDUCATION_CAFFEINATE:-/usr/bin/caffeinate}"
if [ -z "${KIDEDUCATION_CAFFEINATED:-}" ] && [ -x "$CAFFEINATE" ]; then
  export KIDEDUCATION_CAFFEINATED=1
  # -i 擋閒置睡眠；-s 在接上電源時連闔蓋／系統睡眠一併擋住，讓 git clone／fetch 與後續模擬器測試不會睡斷
  exec "$CAFFEINATE" -is /bin/bash "$0" "$@"
fi

ROOT="$HOME/kideducation-maintain"
CLONE="$ROOT/project-kid-education"
REPO_URL="https://github.com/godmosword/project-kid-education.git"
REF="${KIDEDUCATION_MAINTAIN_REF:-origin/main}"
PYTHON="${KIDEDUCATION_PYTHON:-/usr/bin/python3}"

OSASCRIPT="${KIDEDUCATION_OSASCRIPT:-/usr/bin/osascript}"  # 測試時換成 /usr/bin/true，不跳通知
PMSET="${KIDEDUCATION_PMSET:-/usr/bin/pmset}"
IOREG="${KIDEDUCATION_IOREG:-/usr/sbin/ioreg}"
LOCK_STALE_MINUTES=180  # 和 maintain run 的 LOCK_STALE（3 小時）一致

fail() {
  echo "$(date '+%F %T') bootstrap 失敗：$1" >&2
  "$OSASCRIPT" -e "display notification \"blocked：bootstrap $1\" with title \"KidEducation 每日維護\"" >/dev/null 2>&1
  exit 5
}

mkdir -p "$ROOT" || fail "建不了 $ROOT"
# 鎖裡的 PID 還活著、而且真的是每日維護（命令列有 control-kideducation）：不要動它的 clone。
#   3 小時內＝還在跑，跳過；超過 3 小時＝卡住了（agent 90 分鐘就逾時），通知人來處理，也不動 clone。
# PID 活著但不是每日維護：重開機後 PID 被別的程序拿去用，當成舊鎖，交給 maintain run 回收並補紀錄。
if [ -f "$ROOT/.lock/owner.json" ]; then
  pid=$(grep -o '"pid": *[0-9]*' "$ROOT/.lock/owner.json" | grep -o '[0-9]*$')
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && ps -p "$pid" -o command= 2>/dev/null | grep -q 'control-kideducation'; then
    if [ -z "$(find "$ROOT/.lock/owner.json" -mmin +"$LOCK_STALE_MINUTES" 2>/dev/null)" ]; then
      echo "$(date '+%F %T') skip：上一次每日維護還在跑（PID ${pid}）"
      exit 0
    fi
    fail "上一次每日維護卡住超過 3 小時（PID ${pid}），請手動結束它"
  fi
fi

# 未插電（Battery Power）且螢幕闔上無外接螢幕（AppleClamshellCausesSleep=Yes）時，macOS Power Nap DarkWake 只有約 2 秒就會強制睡回，
# caffeinate 在電池模式下擋不住系統睡眠；硬跑只會讓 git 或 claude 斷線變成假性 blocked，因此乾淨 skip。
if [ -x "$PMSET" ] && [ -x "$IOREG" ]; then
  clamshell=$("$IOREG" -r -k AppleClamshellState -d 4 2>/dev/null || true)
  if "$PMSET" -g batt 2>/dev/null | grep -q "Battery Power" \
     && printf '%s\n' "$clamshell" | grep -q '"AppleClamshellState" = Yes' \
     && printf '%s\n' "$clamshell" | grep -q '"AppleClamshellCausesSleep" = Yes'; then
    echo "$(date '+%F %T') skip：未插電且闔上螢幕（DarkWake 下系統會強制睡眠），跳過本輪"
    exit 0
  fi
fi

if [ ! -d "$CLONE/.git" ]; then
  rm -rf "$CLONE"
  git clone -q "$REPO_URL" "$CLONE" || fail "git clone"
fi
git -C "$CLONE" fetch -q origin || fail "git fetch"
git -C "$CLONE" checkout -q -f --detach "$REF" || fail "切換到 $REF"

ARGS=(maintain run --ref "$REF")
if [ "${KIDEDUCATION_MAINTAIN_NO_PUSH:-}" = "1" ]; then
  ARGS+=(--no-push)
fi
exec "$PYTHON" "$CLONE/.claude/skills/verify-kideducation/control-kideducation" "${ARGS[@]}"
