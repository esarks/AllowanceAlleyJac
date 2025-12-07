# AllowanceAlley Web App - iOS WebView Integration Guide

**Last Updated:** December 7, 2025
**Purpose:** Document all web app UI patterns that require iOS WebView handling

This document must be reviewed whenever changes are made to the backend web app UI in:
`ArchitectsCompanion/jac2024/app/com/allowancealley/server/AllowanceAlleyRouter.script`

---

## Overview

The iOS app uses WKWebView to display the AllowanceAlley web app after login. The WebView actively intercepts and modifies web interactions, which means backend UI changes can break iOS functionality.

**Key iOS Interventions:**
1. Navigation interception (adds effectiveDate to URLs)
2. Click event capture (handles logout, confirm dialogs)
3. Form modification (adds hidden effectiveDate fields)
4. Confirm dialog replacement (native iOS alerts)
5. Cookie/token injection (auth_token cookie)

---

## Form Submissions (POST Requests)

All forms use standard `<form method='POST' action='/path'>` pattern.

| Endpoint | Form ID | Special Handling Required |
|----------|---------|--------------------------|
| `/add-child` | `addChildForm` | 4-field PIN input with JS coordination |
| `/edit-child` | - | Optional PIN field |
| `/add-chore` | - | Standard form |
| `/edit-chore` | - | Hidden choreId field |
| `/add-reward` | - | Standard form |
| `/edit-reward` | - | Hidden rewardId field |
| `/add-assignment` | `assignmentForm` | Complex validation, conditional fields |
| `/complete-chore-form` | `completeForm` | **CRITICAL:** multipart/form-data, photo upload |
| `/redeem-reward` | - | Inline form with single button |
| `/login` | - | Standard form |
| `/verify-email` | - | 6-digit code input |

### iOS WebView Concerns for Forms:
- POST requests must be allowed without modification
- Form validation using `addEventListener('submit')` with `e.preventDefault()` must work
- Hidden `effectiveDate` field should be injected by iOS JS

---

## Button Patterns

### Submit Buttons (type='submit')
Standard HTML submit buttons - should work without intervention.

### onclick Handler Buttons (Navigation)
```html
<button onclick="window.location.href='/path'">Label</button>
```

**Used for:**
- Sign Out (`/logout`) - **Must be intercepted by iOS**
- Dashboard navigation (`/dashboard`, `/child-dashboard`)
- Mark Done buttons with query params

**iOS Handling:** Click handler intercepts and manually navigates.

---

## Link Patterns with confirm() Dialogs

**Pattern:**
```html
<a href='/delete-path?id=xxx' onclick="return confirm('Message?')">Delete</a>
```

**Used for:**
| Action | Endpoint | Confirm Message |
|--------|----------|-----------------|
| Delete Chore | `/delete-chore?id=` | "Delete this chore?" |
| Delete Reward | `/delete-reward?id=` | "Delete this reward?" |
| Delete Child | `/delete-child?id=` | "Delete [name]?" |
| Delete Assignments | `/delete-chore-assignments?choreId=` | "Delete all assignments?" |
| Approve Completion | `/approve-completion?id=` | "Approve and award X points?" |
| Reject Completion | `/reject-completion?id=` | "Reject this submission?" |
| Approve Redemption | `/approve-redemption?id=` | "Approve? X points deducted." |
| Reject Redemption | `/reject-redemption?id=` | "Reject this request?" |

**iOS Handling:**
- Click handler intercepts anchor tags with `onclick` containing `confirm(`
- Shows native confirm dialog
- If confirmed, navigates to href

---

## JavaScript Interactions

### Date Picker (Effective Date)
```javascript
function changeEffectiveDate(newDate) {
  fetch('/set-effective-date', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: 'effectiveDate=' + encodeURIComponent(newDate)
  })
  .then(response => response.json())
  .then(data => {
    if (data.success) window.location.reload();
  });
}
```
**iOS Concern:** `showPicker()` method may not work; fetch() must be allowed.

### PIN Input (Add Child)
```javascript
// 4 separate password fields with auto-focus
pinInputs.forEach((input, index) => {
  input.addEventListener('input', (e) => {
    e.target.value = e.target.value.replace(/[^0-9]/g, '');
    if (e.target.value && index < pinInputs.length - 1) {
      pinInputs[index + 1].focus();
    }
    updatePin();
  });
});
```
**iOS Concern:** Complex focus management and keyboard handling.

### Assignment Form Validation
```javascript
document.getElementById('assignmentForm').addEventListener('submit', function(e) {
  if (selectedChildren.length === 0) {
    e.preventDefault();
    return false;
  }
});
```
**iOS Concern:** `preventDefault()` must work to block invalid submissions.

### Photo Upload (Complete Chore)
```javascript
photoInput.addEventListener('change', function(e) {
  const reader = new FileReader();
  reader.readAsDataURL(file);
  // Preview handling
});
```
**iOS Concern:**
- `accept='image/*'` and `capture='environment'` attributes
- FileReader API required for preview
- `enctype='multipart/form-data'` required

---

## Redirects (response.sendRedirect)

All redirects use relative paths. After successful operations:

| Operation | Redirect To |
|-----------|-------------|
| Add/Edit Chore | `/chores` |
| Add/Edit Reward | `/rewards` |
| Add/Edit Child | `/family-members` |
| Add Assignment | `/assignments` |
| Complete Chore | `/child-dashboard?success=submitted` |
| Redeem Reward | `/child-rewards` |
| Login (Parent) | `/dashboard` |
| Login (Child) | `/child-dashboard` |
| Logout | `/` |

**Error redirects use query params:** `/child-dashboard?error=missing-assignment`

---

## Input Types

### Date Inputs (type='date')
- Effective date picker (dashboard)
- Birthdate (add/edit child)
- Due date (assignments)
- Ledger date filters

**iOS Concern:** Native date picker behavior differs from browser.

### PIN Input (4-digit)
- Add Child: 4 separate `type='password'` fields with `maxlength='1'`
- Edit Child: Single `type='password'` field with `pattern='[0-9]{4}'`

### File Input (Photo)
```html
<input type='file' name='photo' accept='image/*' capture='environment'/>
```
**iOS Concern:** May need native camera integration.

---

## Authentication Flow

### JWT Token
- Stored in HTTP-only cookie: `auth_token`
- Duration: 24 hours
- Contains: userId, familyId, role, (memberId, childName for children)

### iOS WebView Must:
1. Inject auth_token cookie before loading dashboard
2. Store token in localStorage/sessionStorage after page load
3. Intercept `/logout` navigation to clear native auth state

---

## Session/State Management

### Effective Date
- Stored per family in APP_SETTINGS table
- Passed via:
  - Query parameter: `?effectiveDate=2025-12-07`
  - Hidden form field: `<input type='hidden' name='effectiveDate'>`
  - Session attribute

**iOS Must:** Add effectiveDate to all navigation URLs and form submissions.

---

## High Priority WebView Compatibility Issues

### Will Block Functionality
1. **Form POST submissions** - Must allow without modification
2. **confirm() dialogs** - Must intercept and show native alerts
3. **PIN input (4 fields)** - Complex JS coordination
4. **Photo upload** - FileReader API, multipart form
5. **fetch() API** - Date picker operations
6. **Form validation preventDefault()** - Must not break

### May Degrade UX
1. **alert() dialogs** - Error messages
2. **window.location.reload()** - After date change
3. **date input showPicker()** - May not be supported
4. **inputmode='numeric'** - Support varies

---

## When Backend Changes Are Made

### Check These Files:
- `AllowanceAlleyRouter.script` - All UI patterns

### Review These Patterns:
1. New forms - Need POST handling?
2. New buttons with onclick - Need navigation interception?
3. New confirm() dialogs - Need native alert support?
4. New JavaScript - Uses fetch(), FileReader, or DOM events?
5. New redirects - Need effectiveDate appended?
6. New input types - Special iOS handling needed?

### Update iOS App If:
- New form endpoint added
- New confirmation pattern used
- New JavaScript interaction added
- Authentication flow changed
- New special input types used

---

## Current iOS WebView Implementation

**File:** `AllowanceAlleyJac/Views/Main/MainWebView.swift`

### Key Components:
1. **WKUserScript** - Injected JS at document end
2. **WKNavigationDelegate** - Intercepts navigation
3. **WKUIDelegate** - Handles confirm/alert dialogs
4. **WKScriptMessageHandler** - Receives logout messages

### Injected JavaScript:
- Adds effectiveDate hidden fields to forms
- Captures clicks for logout and confirm patterns
- Intercepts `window.location.href` buttons

### Navigation Delegate:
- Allows POST requests without modification
- Adds effectiveDate to GET requests
- Intercepts `/logout` to trigger native logout
