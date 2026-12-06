#!/usr/bin/env bash
# Self-test for the incident simulator: break each scenario, apply the
# reference fix (what a competent operator would do), and require
# `zscenario check` to pass.  Runs where Hercules runs (inside the VM:
# zlab ssh 'bash ~/zlab/tests/scenarios.sh', or on a CI runner).
set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
export ZLAB_REPO="$REPO" PATH="$REPO/tools:$PATH"
Z="python3 $REPO/tools/zosmf.py"
S="python3 $REPO/tools/zscenario"
jnum() { $Z jobs "$1" 2>/dev/null | awk -v n="$1" '$1==n{j=$2} END{gsub(/[^0-9]/,"",j); print j+0}'; }
pass=0; fail=0
fix() {
  case $1 in
    1) mvscmd '$SI' >/dev/null; sleep 8 ;;
    2) mvscmd 'C HERC01L' >/dev/null; sleep 8 ;;
    3) mvscmd "\$AJ$(jnum HERC01PY)" >/dev/null; sleep 6 ;;
    4) mvscmd -w 8 'S FTPD' >/dev/null ;;
    5) $Z cat HERC01.ZLAB.FEED.DAILY | sed 's/^\(300003.\{22\}\)0012,500\./\1001250020/' > /tmp/feed.txt
       $Z put /tmp/feed.txt HERC01.ZLAB.FEED.DAILY >/dev/null
       $Z sub "HERC01.ZLAB.JCL(NIGHTLY)" --quiet >/dev/null 2>&1 ;;
    6) mvscmd '$TI1,A' >/dev/null; sleep 6 ;;
    7) cat > /tmp/permit.jcl <<'J'
//HERC01PM JOB (ZLAB),'GRANT READ',CLASS=A,MSGCLASS=X
//TSO      EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  PERMIT HERC01.ZLAB.CUSTOMER.* CLASS(DATASET) ID(HERC03) ACCESS(READ)
/*
//RAKFPROF EXEC RAKFPROF
J
       $Z job /tmp/permit.jcl --quiet >/dev/null 2>&1 ;;
  esac
}
if (($#)); then list=("$@"); else list=(1 2 3 4 5 6 7); fi
for n in "${list[@]}"; do
  echo "== scenario $n"
  $S start "$n" >/dev/null || { echo "   start failed"; fail=$((fail+1)); continue; }
  if $S check "$n" >/dev/null 2>&1; then echo "   FAIL: check passed before the fix (scenario did not break anything)"; fail=$((fail+1)); $S reset "$n" >/dev/null; continue; fi
  fix "$n"
  if $S check "$n"; then pass=$((pass+1)); else fail=$((fail+1)); fi
  $S reset "$n" >/dev/null 2>&1
done
echo; echo "$pass passed, $fail failed"
((fail == 0))
