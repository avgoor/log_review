#!/bin/bash

# Recursively download files from an Artifactory directory listing
# Usage: download_dir <url> [local_path]
download_dir() {
    local URL="$1"
    local LOCAL_PATH="${2:-.}"

    # Ensure the URL ends with a slash
    [[ "$URL" != */ ]] && URL="$URL/"

    echo "Fetching listing from: $URL"

    # 1. Fetch the HTML
    # 2. Extract href attributes
    # 3. Filter out the parent directory link (../)
    local ENTRIES
    ENTRIES=$(curl -s "$URL" | \
            grep -oE 'href="([^"#]+)"' | \
            cut -d'"' -f2 | \
            grep -v '^../$')

    if [ -z "$ENTRIES" ]; then
        echo "No entries found at: $URL"
        return 0
    fi

    mkdir -p "$LOCAL_PATH"
    cd "$LOCAL_PATH" || return 1

    for ENTRY in $ENTRIES; do
        if [[ "$ENTRY" == */ ]]; then
            # It's a directory: recurse
            local DIR_NAME="${ENTRY%/}"
            echo "Entering directory: $DIR_NAME"
            download_dir "${URL}${ENTRY}" "$DIR_NAME"
            cd .. || return 1
        else
            # It's a file: download
            echo "Downloading: $ENTRY"
            curl -s -L -O "${URL}${ENTRY}"
        fi
    done

    return 0
}

# Check if URL is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <artifactory-url>"
    exit 1
fi

BASE_URL="$1"
# Ensure the URL ends with a slash
[[ "$BASE_URL" != */ ]] && BASE_URL="$BASE_URL/"
# Ensure the URL ends with a "artifacts/"
[[ "$BASE_URL" != *artifacts/ ]] && BASE_URL="$BASE_URL/artifacts/"
# Ensure "ui/native" is replaced with "artifactory"
BASE_URL=${BASE_URL/ui\/native/artifactory}

echo "Starting recursive download from: $BASE_URL"

# Create a root directory based on the last path component to keep things tidy
TARGET_DIR=$(echo "$BASE_URL" | rev | cut -d'/' -f2 | rev)
mkdir -p "$TARGET_DIR"
cd "$TARGET_DIR" || exit 1

download_dir "$BASE_URL" "."

echo "Done! Files saved in: $(pwd)"
