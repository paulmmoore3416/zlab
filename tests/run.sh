#!/usr/bin/env bash
# Run every lab job against the live system and compare with tests/expected.txt.
# Usage: tests/run.sh   (needs ZOSMF_URL reachable, i.e. `zlab up` done)
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
Z="python3 tools/zosmf.py"
pass=0 fail=0 n=0
while read -r path expect opt; do
  [[ -z $path || $path == \#* ]] && continue
  if [[ $path == @put ]]; then
    $Z put "$expect" "$opt" >/dev/null || { echo "upload failed: $expect"; exit 1; }
    continue
  fi
  n=$((n + 1)); envs=(); label="${path#labs/}"
  if [[ ${opt:-} == as=* ]]; then
    cred=${opt#as=}; envs=(ZOSMF_USER="${cred%/*}" ZOSMF_PASS="${cred#*/}"); label="$label (as ${cred%/*})"
  fi
  got=$(env "${envs[@]}" $Z job "$path" --quiet 2>&1 >/dev/null | sed -n 's/^RESULT [^ ]* [^ ]* //p')
  ok=0
  case $expect in
    CC\<=*)   [[ $got =~ ^CC\ ([0-9]+)$ ]] && (( 10#${BASH_REMATCH[1]} <= ${expect#CC<=} )) && ok=1 ;;
    ABEND:*)  [[ $got == "ABEND ${expect#ABEND:}" ]] && ok=1 ;;
    JCLERROR) [[ $got == "JCL ERROR" ]] && ok=1 ;;
  esac
  if ((ok)); then pass=$((pass + 1)); printf '  \033[32mPASS\033[0m  %-64s %s\n' "$label" "$got"
  else fail=$((fail + 1)); printf '  \033[31mFAIL\033[0m  %-64s got [%s] want [%s]\n' "$label" "$got" "$expect"; fi
done < tests/expected.txt
echo; echo "$pass/$n lab jobs behaved as expected"
((fail == 0))
