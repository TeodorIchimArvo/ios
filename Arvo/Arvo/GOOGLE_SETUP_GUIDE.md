# Google Sign-In Setup Guide

## ✅ What You Have:

- **CLIENT_ID**: `911828004175-o1plvbs53jmj7f76evdp482vcunk35v7.apps.googleusercontent.com`
- **REVERSED_CLIENT_ID**: `com.googleusercontent.apps.911828004175-o1plvbs53jmj7f76evdp482vcunk35v7`

## ❌ What You Still Need:

### 1. **API_KEY** (Required)

- Go to [Google Cloud Console](https://console.cloud.google.com/)
- Navigate to **APIs & Services** → **Credentials**
- Look for **API Keys** section
- Copy the API key (starts with `AIza...`)

### 2. **GCM_SENDER_ID** (Required for push notifications)

- In the same Google Cloud Console
- Go to **Project Settings** (gear icon)
- Copy the **Project Number** (numeric value like `123456789`)

### 3. **PROJECT_ID** (Required)

- In Google Cloud Console
- Go to **Project Settings**
- Copy the **Project ID** (alphanumeric like `my-project-123`)

### 4. **STORAGE_BUCKET** (Optional - for Firebase Storage)

- Go to **Firebase Console** → **Storage**
- Copy the bucket name (like `my-project-123.appspot.com`)

### 5. **GOOGLE_APP_ID** (Required)

- Go to [Firebase Console](https://console.firebase.google.com/)
- Select your project
- Go to **Project Settings** → **General**
- Under **Your apps**, find the iOS app
- Copy the **App ID** (like `1:123456789:ios:abcdef123456`)

## 🔧 How to Get Missing Values:

### Step 1: Get API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project
3. Go to **APIs & Services** → **Credentials**
4. Click **Create Credentials** → **API Key**
5. Copy the generated API key

### Step 2: Get Project Number (GCM_SENDER_ID)

1. In Google Cloud Console
2. Click the **Project Settings** (gear icon) in the top bar
3. Copy the **Project Number** (numeric value)

### Step 3: Get Project ID

1. In the same Project Settings page
2. Copy the **Project ID** (alphanumeric value)

### Step 4: Get Google App ID

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to **Project Settings** → **General**
4. Under **Your apps**, find your iOS app
5. Copy the **App ID**

## 📱 Update GoogleService-Info.plist:

Replace the placeholder values in `/Arvo/Arvo/SupportingFiles/GoogleService-Info.plist`:

```xml
<key>API_KEY</key>
<string>AIza...your-api-key-here</string>
<key>GCM_SENDER_ID</key>
<string>123456789</string>
<key>PROJECT_ID</key>
<string>your-project-id</string>
<key>STORAGE_BUCKET</key>
<string>your-project-id.appspot.com</string>
<key>GOOGLE_APP_ID</key>
<string>1:123456789:ios:abcdef123456</string>
```

## 🔗 URL Scheme Configuration:

You also need to add the URL scheme to your app's Info.plist. In Xcode:

1. Select your project
2. Go to **Info** tab
3. Add **URL Types**:
   - **Identifier**: `GoogleSignIn`
   - **URL Schemes**: `com.googleusercontent.apps.911828004175-o1plvbs53jmj7f76evdp482vcunk35v7`

## 🧪 Test Google Sign-In:

Once you have all the values:

1. **Build and run** your app
2. **Go to Accounts tab** → **Enable debug mode** (eye icon)
3. **Tap "Test Country Picker"** → **Test Google Sign-In**
4. **Verify** that Google Sign-In works

## 🚨 Common Issues:

1. **"GoogleService-Info.plist not found"**

   - Make sure the file is added to your Xcode project target

2. **"Invalid client ID"**

   - Verify the CLIENT_ID matches your Google Cloud Console

3. **"URL scheme not configured"**

   - Add the REVERSED_CLIENT_ID to your app's URL schemes

4. **"API key not valid"**
   - Make sure the API key is correct and enabled

## 📋 Quick Checklist:

- [ ] API_KEY added to GoogleService-Info.plist
- [ ] GCM_SENDER_ID added to GoogleService-Info.plist
- [ ] PROJECT_ID added to GoogleService-Info.plist
- [ ] GOOGLE_APP_ID added to GoogleService-Info.plist
- [ ] URL scheme added to Info.plist
- [ ] GoogleService-Info.plist added to Xcode project
- [ ] Test Google Sign-In functionality

## 🆘 Need Help?

If you can't find any of these values, you can:

1. **Create a new Firebase project** and download a fresh GoogleService-Info.plist
2. **Use the Firebase Assistant** in Xcode to automatically configure everything
3. **Check the Google Cloud Console** for all your project details

The most critical values are: **API_KEY**, **GCM_SENDER_ID**, **PROJECT_ID**, and **GOOGLE_APP_ID**.
