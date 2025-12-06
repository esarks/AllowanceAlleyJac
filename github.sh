#!/bin/bash

# GitHub Repository Setup for AllowanceAlleyJac iOS App
# Connects local folder to existing GitHub repo

cd /Users/paulmarshall/Documents/GitHub/AllowanceAlleyJac

# Initialize git repository
git init

# Add remote origin
git remote add origin https://github.com/paulmarshall/AllowanceAlleyJac.git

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

# Push to GitHub (use --force if repo was initialized with README)
git push -u origin main

echo "Done!"
