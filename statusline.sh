#!/bin/bash

# Read JSON input from stdin
input=$(cat)

# Get current working directory (replace home with ~)
cwd=$(pwd | sed "s|^$HOME|~|")

# Get git branch if in a git repo
git_branch=$(git branch --show-current 2>/dev/null | sed 's/.*/(&)/')

# Extract context window usage
usage=$(echo "$input" | jq '.context_window.current_usage')

if [ "$usage" != "null" ]; then
    # Calculate current tokens (input + cache_creation + cache_read)
    current=$(echo "$usage" | jq '.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens')

    # Get context window size
    size=$(echo "$input" | jq '.context_window.context_window_size')

    # Calculate percentage
    pct=$((current * 100 / size))

    # Format context info
    context_info=$(printf "%d%%" "$pct")
else
    context_info=""
fi

# Output status line with colors
# Green for cwd, default for git branch, yellow for context
printf "\033[32m%s\033[0m %s \033[33m%s\033[0m" "$cwd" "$git_branch" "$context_info"
