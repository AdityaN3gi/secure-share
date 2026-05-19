#!/bin/bash
# setup_keys.sh - Key Generation for Secure File Sharing

KEY_PATH="$HOME/.ssh/hr_investigation_key"

echo "========================================"
echo " SSH Key Setup for Human Rights Project"
echo "========================================"

# 1. Safety check: prevent accidental overwrites
if [ -f "$KEY_PATH" ]; then
    echo "Warning: A key already exists at $KEY_PATH."
    read -p "Do you want to overwrite it? (y/N): " confirm
    if [[ "$confirm" != [yY] && "$confirm" != [yY][eE][sS] ]]; then
        echo "Key generation aborted. Using existing keys."
        exit 0
    fi
    # If they said yes, remove the old ones so ssh-keygen doesn't prompt again
    rm -f "$KEY_PATH" "${KEY_PATH}.pub"
fi

echo "Generating new ed25519 SSH key pair..."

# 2. Generate the key
# -t ed25519: Uses the required algorithm
# -f $KEY_PATH: Saves it to our specific file
# -N "": Sets an empty passphrase so the script can run automatically without prompting
# -q: Quiet mode to keep terminal output clean
ssh-keygen -t ed25519 -f "$KEY_PATH" -N "" -q

# 3. Verify and display instructions
if [ $? -eq 0 ]; then
    echo " Keys generated."
    echo "----------------------------------------"
    echo "Private Key (RECEIVER KEEP SECRET): $KEY_PATH"
    echo "Public Key (GIVE TO SENDER):        ${KEY_PATH}.pub"
    echo "----------------------------------------"
else
    echo "Error: Failed to generate SSH keys."
    exit 1
fi
