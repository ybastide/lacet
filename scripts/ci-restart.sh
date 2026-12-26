#!/bin/bash
# scripts/ci-restart.sh <run id>: restarts a workflow run each time GitHub finds no machine for one of its jobs, up to 4
# times. A run that failed any other way is left alone. Needs gh, and GH_REPO (owner/name).
set -euo pipefail

max=4
pause=${CI_RESTART_PAUSE:-60}
run="repos/$GH_REPO/actions/runs/$1"

# A call GitHub doesn't answer is made again: the workflow's own time limit ends that.
ended() {
  read -r status attempt < <(gh api "$run" --jq '"\(.status) \(.run_attempt)"') &&
    [ "$status" = completed ] && [ "$attempt" -gt "$seen" ]
}

no_machine() {
  local jobs job notes
  jobs=$(gh api "$run/jobs" --jq '.jobs[] | select(.conclusion == "cancelled" or .conclusion == "failure") | .id') || exit
  for job in $jobs; do
    notes=$(gh api "repos/$GH_REPO/check-runs/$job/annotations" --jq '.[].message') || exit
    [[ "$notes" != *"not acquired by Runner"* ]] || return 0
  done
  return 1
}

# A pull request's restarted run would cancel the one for a newer push, and a closed one needs none.
wanted() {
  local event sha
  read -r event sha < <(gh api "$run" --jq '"\(.event) \(.head_sha)"') || exit
  [ "$event" != pull_request ] ||
    [ "$(gh api "repos/$GH_REPO/commits/$sha/pulls" --jq "any(.[]; .state == \"open\" and .head.sha == \"$sha\")")" = true ]
}

seen=0
for ((restarts = 0; ; restarts++)); do
  until ended; do sleep "$pause"; done
  seen=$attempt
  no_machine || { echo "Attempt $attempt had its machines: nothing to restart."; exit; }
  wanted || { echo "The pull request is closed or has a newer commit: not restarted."; exit; }
  [ "$restarts" -lt "$max" ] || { echo "Still no machine after $max restarts."; exit 1; }
  gh run rerun "$1" --failed
  echo "Attempt $attempt got no machine: restarted."
done
