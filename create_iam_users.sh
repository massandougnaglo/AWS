#!/bin/bash

# Path to your input file
USER_FILE="users.txt"

# Check if AWS CLI is configured
if ! aws sts get-caller-identity &>/dev/null; then
  echo "❌ AWS CLI not configured. Please run 'aws configure' first."
  exit 1
fi

# Read file line by line
while IFS=',' read -r username group password; do
  # Skip empty lines
  [[ -z "$username" ]] && continue

  echo "🔹 Creating user: $username in group: $group"

  # Create IAM user
  aws iam create-user --user-name "$username" >/dev/null 2>&1

  # Create group if it doesn’t exist
  if ! aws iam get-group --group-name "$group" >/dev/null 2>&1; then
    echo "  ➜ Group $group doesn’t exist. Creating..."
    aws iam create-group --group-name "$group"
  fi

  # Add user to group
  aws iam add-user-to-group --user-name "$username" --group-name "$group"

  # Create login profile (password for AWS Console)
  aws iam create-login-profile \
    --user-name "$username" \
    --password "$password" \
    --password-reset-required >/dev/null 2>&1

  echo "✅ User $username created and added to group $group"
done < "$USER_FILE"

echo "🎉 All users processed successfully!"
