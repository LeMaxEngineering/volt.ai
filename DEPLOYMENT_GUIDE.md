# Volt.AI Deployment Guide

## Cloud Functions Deployment

### Prerequisites
- Firebase CLI installed: `npm install -g firebase-tools`
- Logged in to Firebase: `firebase login`
- Project selected: `firebase use [project-id]`

### Deploy Enhanced Cloud Functions

The Cloud Functions have been updated with enhanced logging for debugging. Deploy them with:

```bash
cd functions
firebase deploy --only functions:parseUnifilarDiagramV2
```

### Verify Deployment

Check if the function deployed successfully:

```bash
firebase functions:list
```

View recent logs:

```bash
firebase functions:log --only parseUnifilarDiagramV2 --limit 50
```

---

## App Icon Configuration

### Current Configuration
- **Source**: `assets/images/icon.png`
- **Platforms**: Android, iOS, macOS, Windows, Linux, Web
- **Configuration**: `pubspec.yaml` lines 137-155

### Generate Icons

If you need to regenerate icons after updating the source image:

```bash
flutter pub run flutter_launcher_icons
```

### Verify Icon Generation

**Android**: Check `android/app/src/main/res/mipmap-*/ic_launcher.png`
**iOS**: Check `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

---

## Testing Deployment

### 1. Deploy Cloud Functions
```bash
cd functions
firebase deploy --only functions
```

### 2. Test Re-Analysis
- Open app
- Navigate to a blueprint scan
- Click "Re-analyze"
- Check Firebase Functions logs for detailed output

### 3. Monitor Logs
```bash
# Real-time function logs
firebase functions:log --follow

# Specific function logs
firebase functions:log --only parseUnifilarDiagramV2 --limit 100
```

---

## Rollback Procedure

If the new Cloud Function causes issues:

```bash
# List previous deployments
firebase functions:list

# Rollback to previous version (if needed)
# Note: Firebase doesn't have direct rollback, redeploy previous code
```

---

## Production Checklist

Before deploying to production:

- [ ] Test Re-analyze button locally
- [ ] Verify auth persistence works
- [ ] Test Google Sign-In flow
- [ ] Check app icon displays correctly
- [ ] Review Firebase Functions logs
- [ ] Test on both Android and iOS
- [ ] Verify PDF manuals are accessible (after GitHub push)
- [ ] Check gear menu functionality

---

## Post-Deployment Monitoring

### Key Metrics to Watch

1. **Cloud Function Errors**
   ```bash
   firebase functions:log --only parseUnifilarDiagramV2 | grep ERROR
   ```

2. **Auth State Changes**
   - Monitor user login/logout patterns
   - Check session persistence rate

3. **Re-Analysis Success Rate**
   - Track successful vs failed re-analysis attempts
   - Monitor "Scan document not found" errors

### Alert Thresholds

- **Function Error Rate**: > 5% requires investigation
- **Auth Failures**: > 10% requires immediate attention
- **Re-Analysis Failures**: > 15% needs debugging

---

## Troubleshooting

### Cloud Function Not Deploying

```bash
# Check Node version (should be 20)
node --version

# Reinstall dependencies
cd functions
rm -rf node_modules package-lock.json
npm install

# Try deploying again
firebase deploy --only functions
```

### Icons Not Updating

```bash
# Clean and regenerate
flutter clean
flutter pub get
flutter pub run flutter_launcher_icons

# Rebuild app
flutter run
```

### Auth Issues Persist

1. Check Firebase Console > Authentication settings
2. Verify Google Sign-In is enabled
3. Check OAuth client IDs are configured
4. Review SHA-1/SHA-256 fingerprints for Android

---

## GitHub Push (When Ready)

Once you have access to push to GitHub:

```bash
git add -A
git commit -m "Complete debug logging and fixes for Re-analyze and Auth"
git push origin main
```

This will make the PDF manuals accessible at:
- `https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_EN.pdf`
- `https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_ES.pdf`
- `https://raw.githubusercontent.com/LeMaxEngineering/Volt.AI/main/docs/usermanual/User_Manual_FR.pdf`
