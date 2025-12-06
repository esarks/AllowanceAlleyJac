#!/bin/bash

# GitHub Repository Setup for AllowanceAlleyJac iOS App
# Run this script from the AllowanceAlleyJac folder

# Initialize git repository
git init

# Add all files
git add .

# Create initial commit
git commit -m "Initial commit: AllowanceAlleyJac iOS app

Native SwiftUI front-end for AllowanceAlley.com
- Authentication (parent email/password, child PIN)
- Effective date testing feature
- API client with JWT Bearer token support
- Keychain storage for secure token persistence"

# Set main branch
git branch -M main

# Add remote origin (replace YOUR_GITHUB_USERNAME with your actual username)
# Option 1: Using HTTPS
git remote add origin https://github.com/paulmarshall/AllowanceAlleyJac.git

# Option 2: Using SSH (uncomment if you prefer SSH)
# git remote add origin git@github.com:paulmarshall/AllowanceAlleyJac.git

# Push to GitHub
git push -u origin main

echo ""
echo "=== IMPORTANT ==="
echo "Before running this script, create the repository on GitHub first:"
echo "1. Go to https://github.com/new"
echo "2. Repository name: AllowanceAlleyJac"
echo "3. Description: Native SwiftUI iOS app for AllowanceAlley.com"
echo "4. Keep it Private or Public as desired"
echo "5. Do NOT initialize with README, .gitignore, or license"
echo "6. Click 'Create repository'"
echo "7. Then run this script"
echo ""
