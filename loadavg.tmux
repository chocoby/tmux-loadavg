#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

source "$CURRENT_DIR/scripts/helpers.sh"

# Expand the path in the tmux job's shell, after tmux parses the format.
# shellcheck disable=SC2016
cpu_loadavg='#("$TMUX_LOADAVG_SCRIPT")'
cpu_loadavg_interpolation_string='#{cpu_loadavg}'

do_interpolation() {
  local string="$1"
  printf '%s\n' "${string//$cpu_loadavg_interpolation_string/$cpu_loadavg}"
}

update_tmux_option() {
  local option="$1"
  local option_value
  local new_option_value

  option_value="$(get_tmux_option "$option")" || return 1
  new_option_value="$(do_interpolation "$option_value")" || return 1

  set_tmux_option "$option" "$new_option_value"
}

tmux set-environment -g TMUX_LOADAVG_SCRIPT "$CURRENT_DIR/scripts/cpu_loadavg.sh" || exit 1
update_tmux_option "status-right"
