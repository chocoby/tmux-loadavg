#!/usr/bin/env bash
set -eu
unset TMUX

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d /tmp/tmux-loadavg.XXXXXX)"
socket="$test_dir/socket"
plugin_dir="$test_dir/plugin with spaces"

cleanup() {
  tmux -S "$socket" kill-server 2>/dev/null || true
  rm -rf "$test_dir"
}
trap cleanup EXIT

test_status_right() {
  mkdir "$plugin_dir"
  cp -R "$repo_dir/loadavg.tmux" "$repo_dir/scripts" "$plugin_dir/"
  tmux -S "$socket" -f /dev/null new-session -d -s loadavg /bin/sh
  tmux -S "$socket" set-option -g default-shell /bin/sh
  tmux -S "$socket" set-option -g status-right 'LA: #{cpu_loadavg} / #{cpu_loadavg}'
  tmux -S "$socket" run-shell "'$plugin_dir/loadavg.tmux'"

  local status
  local attempt
  # Read the asynchronous #() result from the same tmux client that started it.
  for ((attempt = 0; attempt < 5; attempt++)); do
    status="$(tmux -S "$socket" display-message -p '#{T:status-right}' \; \
      run-shell 'sleep 0.2' \; display-message -p '#{T:status-right}')"
    status="${status##*$'\n'}"
    if [[ $status =~ ^LA:\ [0-9]+[.][0-9]+\ /\ [0-9]+[.][0-9]+$ ]]; then
      return 0
    fi
  done

  printf 'Expected two numeric load averages, got: <%s>\n' "$status" >&2
  return 1
}

test_collection_failure() {
  mkdir "$test_dir/bin"
  printf '#!/bin/sh\nexit 1\n' > "$test_dir/bin/cat"
  cp "$test_dir/bin/cat" "$test_dir/bin/sysctl"
  chmod +x "$test_dir/bin/cat" "$test_dir/bin/sysctl"

  local result
  if result="$(PATH="$test_dir/bin:$PATH" "$repo_dir/scripts/cpu_loadavg.sh")" &&
     [[ $result == N/A ]]; then
    return 0
  fi

  printf 'Expected N/A on collection failure, got: <%s>\n' "$result" >&2
  return 1
}

test_status_right
test_collection_failure
