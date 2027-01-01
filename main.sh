#!/bin/bash
source ./env.txt

set -euo pipefail
IFS=$'\n\t'

readonly PROGNAME=$(basename "$0")
readonly VERSION="0.0.1"
readonly DEFAULT_OUTDIR="${HOME}/.local/share/syssnap"

# Runtime variables (not readonly — set by argument parser)
OUTDIR="$DEFAULT_OUTDIR"
VERBOSE=false
OUTPUT_FILE=""

usage() {
  local mode="${1:-short}"
  if [[ "$mode" == "full" ]]; then
    cat <<EOF

USAGE:
  $PROGNAME [OPTIONS]
  $PROGNAME [name] [OPTIONS]

OPTIONS:
  -n, --name                          Name of project
  -V, --version                       Program version
  -h, --help                          Show this help

  [name] -s, [name] --source          Set source code URL
  [name] pull                         Pull latest code from 'main' branch
  [name] run                          Run steps configured in package.json > ped

EXAMPLES:
  $PROGNAME
  $PROGNAME -n "project" 
  $PROGNAME project -s "https://github.com/user/project"
  $PROGNAME project pull
  $PROGNAME project run

EOF
  else
    echo "Run '$PROGNAME --help' for full usage." >&2
  fi
}

validate() {
  if ([ $# -eq 0 ]); then
   echo "No arguments provided"
   usage
   exit 1
  fi

  if ([ -d "$workspaces_dir/$1" ]); then
    if([ $# -lt 2 ]); then
      echo "No arguments provided for project: $1"
      usage
      exit 1
    fi

    parse_project_args "$@"
  else
    parse_args "$@"
  fi
}

parse_project_args() {
  while [[ $# -ge 2 ]]; do
    case "$2" in
      pull)
        ./pull.sh $1
        shift 2
      ;;
      run)
        ./run-scripts.sh $1
        shift 2
      ;;
      -s|--source)
        [[ -z "${3-}" ]] && { usage; exit 1; }
        echo that
        return 0
        echo "source=$3" > "$workspaces_dir/$1/$config_file"
        shift 3
        ;;
      --)
        shift
        break
        ;;
      -*)
        echo "$PROGNAME: unknown option '$1'" >&2
        usage
        exit 1
        ;;
      *)
        echo "$PROGNAME: unexpected argument '$1'" >&2
        usage
        exit 1
        ;;
    esac
  done
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -n|--name)
        [[ -z "${2-}" ]] && { usage; exit 1; }
        if([ -d "$workspaces_dir/$2" ]); then
          echo "project: $2 already exists"
          usage
          exit 1
        fi

        mkdir -p "$workspaces_dir/$2"
        touch "$workspaces_dir/$2/$config_file"

        shift 2
        ;;
      -V|--version)
        echo "$PROGNAME $VERSION"
        exit 0
        ;;
      -h|--help)
        usage full
        exit 0
        ;;
      --)
        shift
        break
        ;;
      -*)
        echo "$PROGNAME: unknown option '$1'" >&2
        usage
        exit 1
        ;;
      *)
        echo "$PROGNAME: unexpected argument '$1'" >&2
        usage
        exit 1
        ;;
    esac
  done
}

main() {
  validate "$@"
}

main "$@"