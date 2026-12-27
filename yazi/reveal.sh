#!/bin/bash
# Show a file, selected, in the desktop's file manager (yazi `F`).
[[ $OSTYPE == darwin* ]] && exec open -R "$1"
uri=$(jq -rn --arg path "$(realpath -s -- "$1")" '"file://" + ($path | split("/") | map(@uri) | join("/"))')
exec gdbus call --session --dest org.freedesktop.FileManager1 --object-path /org/freedesktop/FileManager1 \
  --method org.freedesktop.FileManager1.ShowItems "['$uri']" "" >/dev/null
