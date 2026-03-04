# Volt.AI Testing Guide

## Debug Logging Implementation

This guide outlines how to test the recently implemented debug logging features to diagnose issues with blueprint re-analysis and Firebase authentication.

---

## 1. Blueprint Re-Analysis Testing

### What Was Fixed:
- Added comprehensive debug logging to Re-analyze button
- Enhanced Cloud Function logging with detailed path information
- Added error stack trace capture

### How to Test:

1. **Launch the app** and navigate to a project with blueprint scans
2. **Open a blueprint scan** detail sheet
3. **Click the "Re-analyze" button**
4. **Check the debug console** for the following logs:

```
Re-analyze button pressed
Scan ID: [scan_id]
Project ID: [project_id]
Diagram URL: [url]
File Name: [filename]
```

5. **Check Firebase Functions logs** for:
```
parseUnifilarDiagramV2 called
  UID: [user_id]
  Project ID: [project_id]
  Scan ID: [scan_id]
  Scan path: users/[uid]/projects/[project_id]/diagram_scans/[scan_id]
```

### Expected Outcomes:
- ✅ **Success**: "Re-analyzing blueprint..." snackbar appears
- ❌ **Failure**: Error message with specific path information

### Common Issues to Look For:
- **Scan document not found**: Check if scanId matches Firestore document ID
- **Path mismatch**: Verify UID, projectId, and scanId are correct
- **Authentication error**: Ensure user is properly authenticated

---

## 2. Firebase Auth Persistence Testing

### What Was Fixed:
- Added debug logging to AuthProvider initialization
- Added auth state change tracking
- Added splash screen navigation logging
- Enhanced Google Sign-In flow logging

### How to Test:

#### Test A: Google Sign-In Flow
1. **Launch the app** (logged out state)
2. **Click "Sign in with Google"**
3. **Check debug console** for:
```
Starting Google Sign-In...
Getting Google authentication...
Creating Firebase credential...
Signing in with Firebase credential...
Google Sign-In successful: [email]
Auth state changed: [email]
```

#### Test B: Session Persistence
1. **Sign in successfully**
2. **Close the app completely** (force stop)
3. **Reopen the app**
4. **Check debug console** for:
```
AuthProvider initialized with user: [email] or none
Splash: Auth logged in: true/false
Splash: User email: [email] or null
Splash: Disclaimer accepted: true/false
Splash: Navigating to [screen_name]
```

### Expected Outcomes:
- ✅ **Session persists**: User stays logged in after app restart
- ✅ **Navigates correctly**: Goes to TaskSelectionScreen if logged in
- ❌ **Session lost**: User redirected to WelcomeScreen (needs investigation)

### Common Issues to Look For:
- **Auth state not firing**: Check if authStateChanges stream is working
- **Persistence.LOCAL not working**: Platform-specific issue
- **User null on restart**: Firebase Auth not restoring session

---

## 3. App Icon Verification

### What to Check:
- App icon displays correctly on device home screen
- Icon matches the design in `assets/icon/icon.png`
- Icon appears on all density variants (mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi)

### How to Test:
1. **Uninstall the app** completely from device
2. **Clean build**: `flutter clean && flutter pub get`
3. **Rebuild and install**: `flutter run`
4. **Check home screen** for correct icon display

---

## 4. Cloud Functions Deployment

### Before Testing Re-Analysis:
The Cloud Functions need to be deployed with the new logging:

```bash
cd functions
firebase deploy --only functions:parseUnifilarDiagramV2
```

### Verify Deployment:
```bash
firebase functions:log --only parseUnifilarDiagramV2
```

---

## 5. End-to-End Testing Checklist

- [ ] Google Sign-In works and shows debug logs
- [ ] Session persists after app restart
- [ ] Re-analyze button triggers Cloud Function
- [ ] Cloud Function logs show correct paths
- [ ] Error messages are descriptive
- [ ] App icon displays correctly
- [ ] Gear menu opens and functions work
- [ ] PDF manuals open correctly (after GitHub push)

---

## Debug Log Collection

### Flutter Console Logs:
```bash
flutter run --verbose
```

### Firebase Functions Logs:
```bash
firebase functions:log --limit 50
```

### Android Logcat:
```bash
adb logcat | grep -i "flutter\|firebase\|volt"
```

### iOS Console:
Use Xcode Console or:
```bash
xcrun simctl spawn booted log stream --predicate 'processImagePath contains "Runner"'
```

---

## Next Steps After Testing

1. **Collect all debug logs** from failed operations
2. **Identify root causes** based on log output
3. **Implement targeted fixes** for specific issues
4. **Re-test** to verify fixes work
5. **Deploy to production** once stable

---

## Known Issues Being Investigated

1. **Blueprint Re-Analysis**: "Scan document not found" error
   - Likely cause: Path mismatch or missing document
   - Debug logs will reveal exact path being queried

2. **Auth Persistence**: Session not persisting on app restart
   - Likely cause: Platform-specific persistence issue
   - Debug logs will show if user is null on restart

3. **Google Sign-In**: Intermittent failures
   - Likely cause: Configuration or credential issues
   - Debug logs will show exact step where it fails
