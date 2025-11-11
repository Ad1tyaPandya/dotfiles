#!/bin/bash

: '
 A Script that helps find all expressive comments
 Usual use case for finding questions or TODOS left behind while writing code
 that still need to be answered at the end of the coding session
 
 Usage:
   ./better-comments.sh [type] [-s|--simple]
   
   type: Filter by comment type (!, ?, TODO, *)
   -s, --simple: Show only comments without file locations
'

# ==================================== Init ====================================

# Color Codes
RED='\033[31m'
BLUE='\033[34m'
ORANGE='\033[33m'
GREEN='\033[32m'
NC='\033[0m' # No Color

# Pattern matching for both '#!' and '# !'
declare -A patterns
patterns["!"]="^ *# *!"
patterns["?"]="^ *# *\\?"
patterns["TODO"]="^ *# *TODO"
patterns["*"]="^ *# *\\*"

# Color Map
declare -A colors
colors["!"]=$RED
colors["?"]=$BLUE
colors["TODO"]=$ORANGE
colors["*"]=$GREEN

# Display mode
SIMPLE_MODE=false

function search_and_print() {
    local type="$1"
    local pattern="${patterns[$type]}"
    local color="${colors[$type]}"

    # Find in all python files, strict beginning of comment
    matches=$(grep -E -inr "${pattern}" --include="*.py" .)
    if [[ "$matches" != "" ]]; then
        echo -e "${color}${type} Comments:${NC}\n"

        # Show only the comments under their heading
        if [[ "$SIMPLE_MODE" == true ]]; then
            echo -e "${matches}" | while IFS=: read -r file line text; do
                text="${text#"${text%%[![:space:]]*}"}"
                # Remove the comment prefix (# followed by !, ?, TODO, or *)
                text=$(echo "$text" | sed -E 's/^# *(!|\?|TODO|\*) *//')
                echo -e "${color}${text}${NC}"
            done
        else
            # Default mode: show file locations and comments
            echo -e "${matches}" | while IFS=: read -r file line text; do
                abs_file=$(realpath "$file")
                text="${text#"${text%%[![:space:]]*}"}"
                # Remove the comment prefix (# followed by !, ?, TODO, or *)
                text=$(echo "$text" | sed -E 's/^# *(!|\?|TODO|\*) *//')

                LINK="file://$abs_file:#L$line"
                HYPERLINK="\033]8;;${LINK}\a${file}:${line}\033]8;;\a"

                echo -e "\"$abs_file\", line $line${NC}\n${color}${text}${NC}"
            done
        fi
        echo ""
    fi
}

# ============================= Main Logic Section =============================

# Argument handling
filter=""
for arg in "$@"; do
    case "$arg" in
    -s | --simple)
        SIMPLE_MODE=true
        ;;
    *)
        if [[ "$filter" == "" ]]; then
            filter="$arg"
        fi
        ;;
    esac
done

if [[ "$filter" == "" ]]; then
    filter="ALL"
    for t in "TODO" "!" "?" "*"; do
        search_and_print "$t"
    done
else
    # Exit condition on input
    f=${filter^^}
    if [[ "$f" != "!" && "$f" != "?" && "$f" != "*" && "$f" != "TODO" ]]; then
        echo "Unknown comment type: $filter"
        echo "Valid types: !  ?  TODO  *"
        exit 1
    fi
    search_and_print "$f"
fi
