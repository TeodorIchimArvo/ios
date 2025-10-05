# Add Google Sign-In URL Scheme

## 🚨 IMPORTANT: You need to add the URL scheme to your Xcode project!

### Step 1: Open Xcode Project

1. Open `Arvo.xcodeproj` in Xcode
2. Select the **Arvo** target (not the project)

### Step 2: Add URL Scheme

1. Go to **Info** tab
2. Expand **URL Types** section
3. Click the **+** button to add a new URL Type
4. Fill in the following values:

```
Identifier: GoogleSignIn
URL Schemes: com.googleusercontent.apps.911828004175-o1plvbs53jmj7f76evdp482vcunk35v7
```

### Step 3: Verify Configuration

Your URL Types should look like this:

```
URL Types:
  - Identifier: GoogleSignIn
    URL Schemes: com.googleusercontent.apps.911828004175-o1plvbs53jmj7f76evdp482vcunk35v7
```

### Alternative: Add via Info.plist

If you prefer to edit the Info.plist directly, add this:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>GoogleSignIn</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.googleusercontent.apps.911828004175-o1plvbs53jmj7f76evdp482vcunk35v7</string>
        </array>
    </dict>
</array>
```

## ✅ After Adding URL Scheme:

1. **Clean and rebuild** your project
2. **Test Google Sign-In** in the debug country picker
3. **Verify** that the Google OAuth flow works

## 🚨 Without This URL Scheme:

- Google Sign-In will fail with "URL scheme not configured" error
- The OAuth redirect won't work properly
- Users won't be able to sign in with Google

**This is a critical step for Google Sign-In to work!**
