#!/usr/bin/env bash
# Everything, in order: images, app, machine spec, benchmark, post-boot zygote,
# edge page cache, zero-loss reload and recycling, behavior checks. Results go to results/<date>/.
#   ./run.sh                 all stages
#   ./run.sh bench           chosen stages (images provision machine bench zygote page-cache zero-loss behavior)
set -euo pipefail
cd "$(dirname "$0")"
valid_stages="images provision machine bench zygote page-cache zero-loss behavior"
STAGES=("${@:-$valid_stages}")
read -r -a STAGES <<< "${STAGES[*]}"

for stage in "${STAGES[@]}"; do
    if [[ " $valid_stages " != *" $stage "* ]]; then
        printf "Unknown stage '%s'. Valid stages: %s\n" "$stage" "$valid_stages" >&2
        exit 1
    fi
done

missing_tools=()
for tool in docker wrk taskset curl python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        missing_tools+=("$tool")
    fi
done
if (( ${#missing_tools[@]} )); then
    printf 'Missing required commands: %s\n' "${missing_tools[*]}" >&2
    exit 1
fi

for stage in "${STAGES[@]}"; do
    bash "scripts/$stage.sh"
done
