#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
root=$PWD
work=$(mktemp -d "${TMPDIR:-/tmp}/miows-ci.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/routines" "$work/tmp" "$work/templates" "$work/public" "$work/tests"
cp "$root"/routines/*.m "$work/routines/"
cp -R "$root/tests/data" "$work/tests/"
for dir in "$root"/examples/*/routines; do
  cp "$dir/"*.m "$work/routines/"
done
cp "$root/examples/starter/templates/"*.html "$work/templates/"
cp "$root/examples/starter/public/"*.css "$work/public/"
cd "$work"
set +u
unset ydb_gbldir gtmgbldir ydb_routines gtmroutines ydb_tmp gtm_tmp
export ydb_dir="$work/ydb"
if [[ -n "${YDB_ENV_SET:-}" ]]; then source "$YDB_ENV_SET"
elif [[ -f /opt/yottadb/current/ydb_env_set ]]; then source /opt/yottadb/current/ydb_env_set
elif [[ -f /usr/local/etc/ydb_env_set ]]; then source /usr/local/etc/ydb_env_set
elif [[ -n "${ydb_dist:-}" && -f "$ydb_dist/ydb_env_set" ]]; then source "$ydb_dist/ydb_env_set"
else echo 'YottaDB environment not found; set YDB_ENV_SET.' >&2; exit 2; fi
set -u
[[ "${ydb_gbldir:-}" == "$work/"* ]] || { echo 'Refusing to use a database outside isolated test workspace.' >&2; exit 2; }
export ydb_routines="$work/routines ${ydb_routines:-}"
export gtmroutines="$ydb_routines"
unset MWS_CONF MIO_API_KEY
# Keep a record of the actual runtime and character mode.
yottadb -version
printf 'Character mode: %s\n' "${ydb_chset:-M}"
mkdir -p "$root/test-results"
run_suite() {
  local entry=$1 marker=$2 output="$root/test-results/$3.log"
  set +e
  yottadb -run "$entry" >"$output" 2>&1
  local rc=$?
  set -e
  cat "$output"
  if ((rc != 0)) || grep -Ei 'FAIL:|(^|[[:space:]])ERR[[:space:]]|%YDB-[EF]-|%GTM-[EF]-|MUMPS error' "$output" >/dev/null || ! grep -Fxq "$marker" "$output"; then
    echo "Test gate failed: $entry" >&2; return 1
  fi
  if [[ "$3" == template ]]; then
    local spec count
    while read -r spec count; do
      grep -Fxq "MIOWS_FIXTURE ./tests/data/$spec.json $count" "$output" || { echo "Missing or incorrect fixture count: $spec" >&2; return 1; }
    done <<'COUNTS'
comments 12
delimiters 14
interpolation 42
inverted 22
partials 12
sections 34
_inheritance 27
_dynamic-names 21
COUNTS
  fi
  echo "PASS: $entry"
}
run_network() {
  python3 "$root/scripts/ci/network-smoke.py" "$root/test-results/network-server.log" 2>&1 | tee "$root/test-results/network.log"
}
compile_all() {
  local output="$root/test-results/compile.log" src
  : >"$output"
  for src in "$work/routines/"*.m; do
    if ! (cd "$work/routines" && "$ydb_dist/mumps" "$src") >>"$output" 2>&1; then
      cat "$output"; echo "Compilation failed: $src" >&2; return 1
    fi
  done
  cat "$output"
  if grep -E '%(YDB|GTM)-[EF]-' "$output"; then return 1; fi
  echo "PASS: every server and starter routine compiled" | tee -a "$output"
}
run_examples() {
  local spec dir entry log
  for spec in hello:EXHELLOT rest:EXRESTT blog:EXBLOGT contacts:EXCONTACTT realtime:EXLIVET secure:EXSECURET; do
    dir=${spec%:*}; entry=${spec#*:}
    log="$root/test-results/example-$dir.log"
    if ! (cd "$root/examples/$dir" && yottadb -run "$entry") >"$log" 2>&1; then
      cat "$log"; return 1
    fi
    cat "$log"
    if [[ -s "$log" ]]; then echo "Example test must be silent: $dir" >&2; return 1; fi
    echo "PASS: $dir"
  done
}
case "${1:-all}" in
  examples) run_examples ;;
  compile) compile_all ;;
  api) run_suite API^MIOCHECK MIOWS_API_COMPLETE api ;;
  core) run_suite CI^MIOCHECK MIOWS_CORE_COMPLETE core ;;
  template) run_suite TPL^MIOCHECK MIOWS_TEMPLATE_COMPLETE template ;;
  network) run_network ;;
  all) compile_all; run_examples; run_suite API^MIOCHECK MIOWS_API_COMPLETE api; run_suite CI^MIOCHECK MIOWS_CORE_COMPLETE core; run_suite TPL^MIOCHECK MIOWS_TEMPLATE_COMPLETE template; run_network ;;
  *) echo 'Usage: run-tests.sh [all|compile|api|core|template|network|examples]' >&2; exit 2 ;;
esac
