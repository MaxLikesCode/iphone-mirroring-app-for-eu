#!/bin/zsh

# Ask for admin rights
sudo -v

PAM_FILE="/etc/pam.d/sudo"
LINE="auth       sufficient     pam_tid.so"

# Check if the line already exists
if sudo grep -Fxq "$LINE" "$PAM_FILE"; then
    osascript -e 'display dialog "✅ Touch ID is already enabled for sudo." buttons {"OK"} default button "OK"'
else
    # Create a temporary copy
    TMP_FILE=$(mktemp)
    sudo cp "$PAM_FILE" "$TMP_FILE"

    # Insert the line right after any comment header
    if grep -q "^#" "$TMP_FILE"; then
        sudo awk -v line="$LINE" 'NR==1{print;next} /^#/ {print;next} {print line;line="";print}' "$TMP_FILE" | sudo tee "$PAM_FILE" >/dev/null
    else
        echo "$LINE" | sudo tee -a "$PAM_FILE" >/dev/null
    fi

    # Cleanup
    sudo rm "$TMP_FILE"

    osascript -e 'display dialog "✅ Touch ID successfully enabled for sudo!\n\nYou can now use your fingerprint for sudo commands." buttons {"OK"} default button "OK"'
fi