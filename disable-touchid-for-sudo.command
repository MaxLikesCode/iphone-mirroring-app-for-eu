#!/bin/zsh

# Ask for admin rights
sudo -v

PAM_FILE="/etc/pam.d/sudo"
LINE="auth       sufficient     pam_tid.so"

# Check if the line exists
if sudo grep -Fxq "$LINE" "$PAM_FILE"; then
    # Create a temporary file for editing
    TMP_FILE=$(mktemp)
    sudo cp "$PAM_FILE" "$TMP_FILE"

    # Make a backup
    BACKUP_FILE="${PAM_FILE}.bak.$(date +%Y%m%d-%H%M%S)"
    sudo cp "$PAM_FILE" "$BACKUP_FILE"

    # Remove the line from the file
    sudo awk -v line="$LINE" '$0 != line' "$TMP_FILE" | sudo tee "$PAM_FILE" >/dev/null

    # Cleanup
    sudo rm "$TMP_FILE"

    osascript -e 'display dialog "🧩 Touch ID has been disabled for sudo.\n\nA backup of the old file was created for safety." buttons {"OK"} default button "OK"'
else
    osascript -e 'display dialog "ℹ️ Touch ID was not enabled for sudo.\n\nNo changes were made." buttons {"OK"} default button "OK"'
fi