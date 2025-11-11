#!/bin/bash

# If on WSL install wslview using
# sudo apt install wslu
# https://wslu.wedotstud.io/wslu/install.html

# Get the remote URL (assuming origin)
remote_url=$(git config --get remote.origin.url)
if [[ -z "$remote_url" ]]; then
    echo "Not in GIT repo"
    exit 1
fi

# Detect current branch
current_branch=$(git rev-parse --abbrev-ref HEAD)
if [[ "$current_branch" == "HEAD" ]]; then
    echo "In deteached HEAD state, go to branch pushed to remote"
    exit 1
fi

# Convert SSH or HTTPS remote to web URL
if [[ "$remote_url" =~ ^git@([^:]+):([^/]+)\/(.+).git$ ]]; then
    # SSH format: git@github.com:user/repo.git
    host="${BASH_REMATCH[1]}"
    owner="${BASH_REMATCH[2]}"
    repo="${BASH_REMATCH[3]}"
    web_url="https://$host/$owner/$repo"
elif [[ "$remote_url" =~ ^https:\/\/([^/]+)\/([^/]+)\/(.+).git$ ]]; then
    # HTTPS format: https://github.com/user/repo.git
    host="${BASH_REMATCH[1]}"
    owner="${BASH_REMATCH[2]}"
    repo="${BASH_REMATCH[3]}"
    web_url="https://$host/$owner/$repo"
else
    echo "Unsupported remote URL format: $remote_url"
    exit 1
fi

# Build compare URL
compare_url="${web_url}/compare/main...${current_branch}"

# Currently copies to system buffer if any arguments are added
if [[ $# -gt 0 ]]; then
    echo "$compare_url" | clip.exe
fi

# Open in current browser
if command -v xdg-open &>/dev/null; then
    xdg-open "$compare_url"
elif command -v open &>/dev/null; then
    open "$compare_url"
elif command -v wslview &>/dev/null; then
    wslview "$compare_url"
else
    echo "Open the url manually:"
    echo "$compare_url"
fi
