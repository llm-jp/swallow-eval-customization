#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOUSAGE'
Usage:
  scripts/lm_eval_en_vendor.sh summary
  scripts/lm_eval_en_vendor.sh custom-commits
  scripts/lm_eval_en_vendor.sh custom-files
  scripts/lm_eval_en_vendor.sh diffstat
  scripts/lm_eval_en_vendor.sh diff
  scripts/lm_eval_en_vendor.sh export-patches <output-dir>

The script reports or exports customizations applied to lm-evaluation-harness-en
after the recorded vendor import commit.
EOUSAGE
}

repo_root="$(git rev-parse --show-toplevel)"
metadata_file="$repo_root/vendor/lm-evaluation-harness-en.env"

if [[ ! -f "$metadata_file" ]]; then
  echo "metadata file not found: $metadata_file" >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$metadata_file"

command="${1:-summary}"
range="${LOCAL_IMPORT_COMMIT}..HEAD"

print_metadata() {
  cat <<EOMETA
Vendor path:        ${LOCAL_PATH}
Upstream repo:      ${UPSTREAM_REPO_URL}
Tracking ref:       ${UPSTREAM_TRACKING_REF}
Baseline tag:       ${UPSTREAM_BASELINE_TAG}
Import commit:      ${LOCAL_IMPORT_COMMIT}
Import message:     ${LOCAL_IMPORT_DESCRIPTION}
Current branch:     $(git branch --show-current)
Current HEAD:       $(git rev-parse --short HEAD)
EOMETA
}

case "$command" in
  summary)
    print_metadata
    echo
    echo "Customization commits since import:"
    git log --reverse --date=short --format='  %h  %ad  %s' "$range" -- "$LOCAL_PATH"
    echo
    echo "Customized files:"
    git diff --name-status "$range" -- "$LOCAL_PATH"
    echo
    echo "Diffstat:"
    git diff --stat "$range" -- "$LOCAL_PATH"
    ;;
  custom-commits)
    git log --reverse --date=short --format='%h %ad %s' "$range" -- "$LOCAL_PATH"
    ;;
  custom-files)
    git diff --name-status "$range" -- "$LOCAL_PATH"
    ;;
  diffstat)
    git diff --stat "$range" -- "$LOCAL_PATH"
    ;;
  diff)
    git diff "$range" -- "$LOCAL_PATH"
    ;;
  export-patches)
    if [[ $# -lt 2 ]]; then
      echo "export-patches requires an output directory" >&2
      usage >&2
      exit 1
    fi
    output_dir="$2"
    mkdir -p "$output_dir"
    git format-patch --output-directory "$output_dir" "$range" -- "$LOCAL_PATH"
    echo "exported patches to $output_dir"
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    echo "unknown command: $command" >&2
    usage >&2
    exit 1
    ;;
esac
