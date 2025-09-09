#!/bin/bash

# --- Animation and Progress Bar Functions ---

spinner() {
    local pid=$1; local delay=0.1; local spinstr='|/-\'
    while ps -p $pid > /dev/null; do
        printf " [%c]  " "$spinstr"; spinstr=${spinstr#?}${spinstr%???}
        sleep $delay; printf "\b\b\b\b\b\b";
    done; printf "    \b\b\b\b";
}

progress_bar() {
    local current=$1; local total=$2; local width=50
    local percent=$(( (current * 100) / total ))
    local completed=$(( (current * width) / total )); local remaining=$(( width - completed ))
    printf -v completed_bar "%*s" "$completed" ""; completed_bar=${completed_bar// /#}
    printf -v remaining_bar "%*s" "$remaining" ""; remaining_bar=${remaining_bar// /-}
    printf " Progress: [%s%s] %d%%" "$completed_bar" "$remaining_bar" "$percent"
}

# --- Main Script Logic ---

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <structure_file>"; exit 1;
fi
structure_file="$1"
if [ ! -f "$structure_file" ]; then
    echo "Error: File '$structure_file' not found."; exit 1;
fi

echo "Analyzing and preparing directory structure..."

# Pre-process the file to get a clean list of commands and a total count
# This is more efficient as it calls awk only once.
commands_to_run=$(mktemp)
awk '
# Skip any line that is completely blank or just a comment
/^[[:space:]]*$/ {next}
/^[[:space:]]*#/ {next}

{
    # Make a copy of the original line for depth calculation
    line_for_depth = $0;

    # Remove comment part for processing
    sub(/[[:space:]]*#.*$/, "");

    # --- ROBUSTNESS FIX #1: SKIP EMPTY STRUCTURAL LINES ---
    # Create a temporary version of the line to check if it is purely structural
    check_line = $0;
    gsub(/│|[├└]──|[[:space:]]/, "", check_line);
    if (check_line == "") {
        next; # Skip this line entirely
    }

    # --- DEPTH CALCULATION ---
    # Depth is 0 for the root, and increases based on indentation
    depth = 0;
    if (match(line_for_depth, /── /)) {
        # Calculate indentation length based on characters before the "──"
        indent_len = RSTART - 1;
        # A standard indent level is 4 characters (e.g., "│   ")
        depth = int(indent_len / 4) + 1;
    }

    # --- NAME EXTRACTION ---
    # Remove all tree structure characters to get the clean name
    gsub(/│[[:space:]]*/, "");
    gsub(/[├└]──[[:space:]]*/, "");
    gsub(/^[[:space:]]+|[[:space:]]+$/, ""); # Trim whitespace
    name = $0;

    # --- SAFETY FIX ---
    # Strip any leading slashes to prevent writing to the system root.
    if (depth == 0) {
        sub(/^\//, "", name);
    }

    # --- PATH CONSTRUCTION ---
    # Store the clean name at its calculated depth
    path_parts[depth] = name;

    # Reconstruct the full path by joining all parent parts
    current_path = path_parts[0];
    for (i = 1; i <= depth; i++) {
        current_path = current_path "/" path_parts[i];
    }

    # --- COMMAND GENERATION ---
    # Generate mkdir for directories (ending in /) and touch for files
    if (substr(current_path, length(current_path)) == "/") {
        dir_path = substr(current_path, 1, length(current_path) - 1);
        print "mkdir -p \047" dir_path "\047";
    } else {
        # For files, first ensure the parent directory exists
        parent_dir = current_path;
        sub(/\/[^\/]*$/, "", parent_dir);
        if (parent_dir != "" && depth > 0) {
            print "mkdir -p \047" parent_dir "\047";
        }
        print "touch \047" current_path "\047";
    }
}' "$structure_file" > "$commands_to_run"

total_items=$(wc -l < "$commands_to_run")
current_item=0

echo "Creating $total_items files and directories..."

# Execute the generated commands one by one with progress feedback
while IFS= read -r command_to_run; do
    ( eval "$command_to_run" ) &
    spinner $!
    current_item=$((current_item + 1))
    printf "\r"
    progress_bar $current_item $total_items
done < "$commands_to_run"

# Clean up the temporary file
rm "$commands_to_run"

# Final ASCII art success message
cat << "EOF"

    
Directory structure created successfully in the current directory!
EOF