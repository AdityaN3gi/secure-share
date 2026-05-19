#!/bin/bash=
# send.sh - Secure File Sharing Tool (Sender Side)

# checking for valid input
if [ "$#" -ne 3 ]; then
    echo "error: missing arguments."
    echo "Usage: ./send.sh <file to be sent> <recipient_public_key.pub> <user@hostname:destination_path>"
    echo "Example: ./send.sh report.pdf bob_PublicKey.pub bob@192.168.1.10:~/documents"
    exit 1
fi

FILE_PATH="$1"
PUB_KEY="$2"
DESTINATION="$3"
LOG_FILE="transfer.log"
TIMESTAMP=$(date +"%Y-%m-%dT%H:%M:%S")
FILENAME=$(basename "$FILE_PATH")

# checking if the files actually exist
if [ ! -f "$FILE_PATH" ]; then
    echo "Error: The file '$FILE_PATH' does not exist."
    echo "$TIMESTAMP | $USER | $DESTINATION | $FILENAME | N/A | FAILED (missing file)" >> "$LOG_FILE"
    exit 1
fi

if [ ! -f "$PUB_KEY" ]; then
    echo "Error: The public key file '$PUB_KEY' does not exist."
    echo "$TIMESTAMP | $USER | $DESTINATION | $FILENAME | N/A | FAILED (missing key)" >> "$LOG_FILE"
    exit 1
fi

echo "Initiating secure transfer for: $FILENAME"

# getting checksum
echo "Generating SHA-256 checksum :"
CHECKSUM=$(sha256sum "$FILE_PATH" | awk '{print $1}')
echo "$CHECKSUM  $FILENAME" > "${FILE_PATH}.sha256"

# Encrypt file using recipient's public key by using age
echo "Encrypting file with age..."
ENC_FILE="${FILE_PATH}.age"
age -R "$PUB_KEY" -o "$ENC_FILE" "$FILE_PATH"

# Check if age encryption was successful
if [ $? -ne 0 ]; then
    echo "Error: Encryption failed. Check the public key format."
    echo "$TIMESTAMP | $USER | $DESTINATION | $FILENAME | sha256:$CHECKSUM | FAILED (encryption error)" >> "$LOG_FILE"
    rm -f "${FILE_PATH}.sha256" "$ENC_FILE" # Cleanup
    exit 1
fi

 Secure Transfer using SCP
echo "Transferring encrypted file and checksum using SCP"
scp "$ENC_FILE" "${FILE_PATH}.sha256" "$DESTINATION"

# Check if SCP transfer was successful
if [ $? -eq 0 ]; then
    STATUS="sucess"
    echo "Transfer completed"
else
    STATUS="failed (scp transfer error)"
    echo "Error: Transfer failed. Please check your SSH connection and destination path."
fi


# Log the operation
echo "$TIMESTAMP | $USER | $DESTINATION | $FILENAME | sha256:$CHECKSUM | $STATUS" >> "$LOG_FILE"

# Clean up local temporary files
rm -f "$ENC_FILE" "${FILE_PATH}.sha256"

echo "Process finished. Logged to $LOG_FILE."
