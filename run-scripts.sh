#!/bin/bash
source ./env.txt

steps_string=$(node main.js $workspaces_dir $1)
IFS=',' read -ra steps <<< "$steps_string"

for step_number in "${!steps[@]}"; do
  if (( step_number % 2 == 0 )); then
    step=${steps[$step_number]}
    script=${steps[$step_number + 1]}
    echo "step($step_number): $step, script: $script"
    (cd "$workspaces_dir/$1/$source_dir" && $script)
  fi
done
