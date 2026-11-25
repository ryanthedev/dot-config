#!/bin/zsh
# cmd-h / cmd-l inside Herdr: move between Herdr panes, and only when there is
# no pane further that way, fall through to theGrid's window focus (what
# cmd-h / cmd-l do everywhere else). Like vim-tmux-navigator.
# Wired up in bfd.yaml under apps: Herdr.
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

# Print the HERDR_APP_HOME of the Herdr process <pid> (empty for the main
# window, which has none, or on any failure / missing directory).
herdr_home_for_pid() {
  local home
  [[ $1 == <-> ]] || return 0
  home=$(ps eww -o command= -p "$1" 2>/dev/null | grep -o 'HERDR_APP_HOME=[^ ]*' | head -n1)
  home=${home#HERDR_APP_HOME=}
  [[ -n $home && -d $home ]] && print -r -- "$home"
  return 0
}

# Test hook: herdr-nav.sh resolve-home <pid>
if [[ $1 == resolve-home ]]; then herdr_home_for_pid "$2"; exit 0; fi

dir=$1                                   # left | right
case $dir in
  left)  grid=prev ;;
  right) grid=next ;;
  *) echo "usage: herdr-nav.sh left|right" >&2; exit 2 ;;
esac

# Target the frontmost Herdr window's own home (machine windows are started
# with their own HERDR_APP_HOME); the main window keeps the default.
fpid=$(lsappinfo info -only pid "$(lsappinfo front)" 2>/dev/null | grep -o '[0-9][0-9]*' | head -n1)
fhome=$(herdr_home_for_pid "$fpid")
[[ -n $fhome ]] && export HERDR_APP_HOME=$fhome

pane() { herdr-app status 2>/dev/null | sed -n 's/.*"focused_pane": "\(.*\)".*/\1/p'; }

before=$(pane)
herdr-app do pane.go "{\"direction\":\"$dir\"}" >/dev/null 2>&1
if [[ -z $before || $(pane) == $before ]]; then
  thegrid focus $grid --mouse >/dev/null 2>&1
fi
