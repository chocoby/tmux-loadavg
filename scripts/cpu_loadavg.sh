#!/usr/bin/env bash

case "$(uname -s)" in
  Linux)
    if values="$(cat /proc/loadavg)"; then
      read -r loadavg _ <<< "$values"
    fi
    ;;
  Darwin)
    if values="$(sysctl -n vm.loadavg)"; then
      read -r _ loadavg _ <<< "$values"
    fi
    ;;
esac

if [[ ${loadavg:-} =~ ^[0-9]+[.][0-9]+$ ]]; then
  printf '%s\n' "$loadavg"
else
  printf '%s\n' 'N/A'
fi
