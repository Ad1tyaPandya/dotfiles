#!/bin/bash
# usage: ./center_comment.sh "<comment>" [<tabs>]
# example: ./center_comment.sh "TODO: refactor" 2
#          ./center_comment.sh "Only comment"

comment="$1"
tabs="$2"

# error if comment is not provided
if [[ -z "$comment" ]]; then
    echo "Error: No comment provided. Usage: $0 \"<comment>\" [<tabs>]" >&2
    exit 1
fi

# default tabs to 0
if [[ -z "$tabs" ]]; then
    tabs=0
    echo "Tab count not provided, defaulting to 0 tab."
fi

# assuming 1 tab = 4 spaces
tab_str=""
for ((i = 0; i < tabs; i++)); do
    tab_str="${tab_str}    "
done

# the comment marker (customize for your language, e.g. #, //, etc.)
comment_marker="#"

# calculate
total_width=80
prefix="${tab_str}${comment_marker} "
prefix_len=${#prefix}
# + 2 for spacing
comment_len=${#comment}
equals_len=$((total_width - prefix_len - (comment_len + 2)))

if ((equals_len < 2)); then
    equals_left=0
    equals_right=0
else
    equals_left=$((equals_len / 2))
    equals_right=$((equals_len - equals_left))
fi

equals_left_str=$(printf '=%.0s' $(seq 1 $equals_left))
equals_right_str=$(printf '=%.0s' $(seq 1 $equals_right))

final_line="${prefix}${equals_left_str} ${comment} ${equals_right_str}"

echo "$final_line" | clip.exe
echo "$final_line"
