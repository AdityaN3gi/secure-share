#!/bin/bash
# receive.sh - Secure File Sharing Tool (Receiver Side)

# input validation
if [ "$#" -ne 2 ]; then
    echo "error: missing arguments."
    echo "Usage: ./receive.sh <encrypted_file.age> <private_key_path>"
    echo "Example: ./receive.sh report.pdf.age ~/.ssh/hr_investigation_key"
    exit 1
fi

ENC_FILE="$1"
PRIV_KEY="$2"

# Derive the expected original filename and checksum filename by stripping '.age'
ORIG_FILE="${ENC_FILE%.age}"
CHECKSUM_FILE="${ORIG_FILE}.sha256"

# check if required files exist locally
if [ ! -f "$ENC_FILE" ]; then
    echo "Error: Encrypted file '$ENC_FILE' not found."
    exit 1
fi

if [ ! -f "$PRIV_KEY" ]; then
    echo "Error: Private key '$PRIV_KEY' not found. Cannot decrypt."
    exit 1
fi

echo "Starting decryption process for: $ENC_FILE"

#  Decrypt the file using age
echo "Decrypting using private key..."
age -d -i "$PRIV_KEY" -o "$ORIG_FILE" "$ENC_FILE"

# Check if age decryption was successful
if [ $? -ne 0 ]; then
    echo "Error: Decryption failed."
    echo "Possible reasons:"
    echo " - The wrong private key was provided."
    echo " - The file was corrupted during transfer."
    echo " - The file was not encrypted for this specific key."
    rm -f "$ORIG_FILE" # Clean up any partial/failed decryption output
    exit 1
fi

echo "Decryption successful!"

# Verify File Integrity
echo "file verification: "

if [ ! -f "$CHECKSUM_FILE" ]; then
    echo "Warning: Checksum file '$CHECKSUM_FILE' not found."
    echo "The file was decrypted, but its integrity cannot be verified."
    exit 0
fi

# Use --status to hide the default sha256sum output so we can print custom, clear messages
if sha256sum --status -c "$CHECKSUM_FILE"; then
    echo "=================================================="
    echo " SUCCESS: Integrity Check Passed!"
    echo " The file '$ORIG_FILE' exactly matches the original."
    echo "=================================================="
else
    echo "=================================================="
    echo " CRITICAL ERROR: Integrity Check Failed!"
    echo " The file has been altered or corrupted in transit."
    echo " DO NOT trust the contents of '$ORIG_FILE'."
    echo "=================================================="
    exit 1
fi

