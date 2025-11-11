# Supabase Integration Setup Guide

This guide will help you set up Supabase authentication with email, Google, and Apple Sign-In for your Arvo iOS app.

## Required API Keys and Configuration

### 1. Supabase Configuration

You need to create a Supabase project and get the following keys:

#### Where to get Supabase keys:

1. Go to [https://supabase.com](https://supabase.com)
2. Create a new project or use an existing one
3. Go to **Settings** → **API**
4. Copy the following values:
   - **Project URL** (e.g., `https://your-project.supabase.co`)
   - **anon/public key** (starts with `eyJ...`)

#### Configuration file:

Update `/Arvo/Arvo/SupportingFiles/SupabaseConfig.plist` with both development and production environments:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<!-- Development Environment (DEBUG builds) -->
	<key>DEV_SUPABASE_URL</key>
	<string>https://your-dev-project.supabase.co</string>
	<key>DEV_SUPABASE_ANON_KEY</key>
	<string>eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...</string>

	<!-- Production Environment (RELEASE builds) -->
	<key>PROD_SUPABASE_URL</key>
	<string>https://your-prod-project.supabase.co</string>
	<key>PROD_SUPABASE_ANON_KEY</key>
	<string>eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...</string>
</dict>
</plist>
```

**Environment Selection:**

- **DEBUG builds** automatically use `DEV_*` keys
- **RELEASE builds** automatically use `PROD_*` keys
- The app will log which environment is being used on startup

**Current Environment Setup:**

- **Development**: `pkvkyfrlohttdebicbfl.supabase.co` (for testing and development)
- **Production**: `bqyeksqohrtyhvjinxor.supabase.co` (for live app)

### 2. Google Sign-In Configuration

#### Where to get Google keys:

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the **Google Sign-In API**
4. Go to **Credentials** → **Create Credentials** → **OAuth 2.0 Client IDs**
5. Select **iOS** as the application type
6. Enter your bundle identifier: `com.arvo.app`
7. Download the `GoogleService-Info.plist` file

#### Configuration file:

Replace `/Arvo/Arvo/SupportingFiles/GoogleService-Info.plist` with the downloaded file from Google Cloud Console.

#### Required values in GoogleService-Info.plist:

- `CLIENT_ID` - Your OAuth 2.0 client ID
- `REVERSED_CLIENT_ID` - Used for URL schemes
- `API_KEY` - Your API key
- `GCM_SENDER_ID` - For push notifications
- `PROJECT_ID` - Your Google Cloud project ID
- `STORAGE_BUCKET` - Your Firebase storage bucket
- `GOOGLE_APP_ID` - Your Google app ID

### 3. Apple Sign-In Configuration

Apple Sign-In doesn't require additional API keys, but you need to:

1. **Enable Sign in with Apple** in your Apple Developer account:

   - Go to [Apple Developer Console](https://developer.apple.com/account/)
   - Select your app identifier
   - Enable "Sign in with Apple" capability

2. **Add the capability in Xcode**:
   - Open your project in Xcode
   - Select your target
   - Go to **Signing & Capabilities**
   - Click **+ Capability**
   - Add **Sign in with Apple**

### 4. Supabase Auth Configuration

In your Supabase dashboard, configure the following:

#### Email Authentication:

1. Go to **Authentication** → **Settings**
2. Enable **Email** provider
3. Configure email templates if needed

#### Google OAuth:

1. Go to **Authentication** → **Providers**
2. Enable **Google** provider
3. Add your Google OAuth credentials:
   - **Client ID**: From your Google Cloud Console
   - **Client Secret**: From your Google Cloud Console

#### Apple OAuth:

**Important for Native iOS Apps:**

For native iOS apps using Sign in with Apple, you need to use your **Services ID** (not the App ID) as the Client ID in Supabase.

1. Go to **Authentication** → **Providers**
2. Enable **Apple** provider
3. Add your Apple OAuth credentials:
   - **Client ID**: Your **Services ID** (e.g., `www.arvo.co.dev` or `com.arvo.app.web` - NOT the bundle identifier)
     - This should match the Services ID you configured in Apple Developer Console
     - The Services ID is what Apple uses as the audience in the ID token for native apps
   - **Client Secret**: Generate this in your Apple Developer account using your Services ID
4. **Additional Configuration** (if using OAuth flow):
   - If you're also using web OAuth, you may need to configure:
     - **Services ID** for web: The Services ID used for web authentication
     - **Signing Key**: The `.p8` file from Apple Developer Console
     - **Key ID**: The Key ID associated with your signing key
     - **Team ID**: Your Apple Developer Team ID

**Troubleshooting "Unacceptable audience" error:**
- Make sure the Client ID in Supabase matches the Services ID that Apple is using in the token
- Check your Apple Developer Console to see which Services ID is configured for your App ID
- The token audience will be the Services ID, not the App ID (bundle identifier)

### 5. URL Schemes Configuration

Add the following URL schemes to your app's Info.plist (or in Xcode project settings):

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>GoogleSignIn</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>YOUR_REVERSED_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

Replace `YOUR_REVERSED_CLIENT_ID` with the value from your `GoogleService-Info.plist`.

### 6. Bundle Identifier

Make sure your app's bundle identifier matches:

- **iOS App**: `com.arvo.app`
- **Google OAuth**: Same as above
- **Apple Sign-In**: Same as above
- **Supabase**: Can be any identifier, but recommended to use the same

## Testing the Integration

1. **Build and run** your app
2. **Test email sign-up**:

   - Enter email and password
   - Check your email for verification code
   - Enter the code to complete sign-up

3. **Test Google Sign-In**:

   - Tap "Sign in with Google"
   - Complete the Google OAuth flow
   - Should automatically sign in

4. **Test Apple Sign-In**:
   - Tap "Sign in with Apple"
   - Complete the Apple ID flow
   - Should automatically sign in

## Troubleshooting

### Common Issues:

1. **"GoogleService-Info.plist not found"**

   - Make sure the file is added to your Xcode project
   - Check that it's included in the app target

2. **"SupabaseConfig.plist not found"**

   - Make sure the file exists in `SupportingFiles/`
   - Check that the keys are properly set

3. **Google Sign-In fails**

   - Verify your bundle identifier matches in Google Cloud Console
   - Check that the URL scheme is properly configured
   - Ensure the CLIENT_ID is correct

4. **Apple Sign-In fails**

   - Make sure "Sign in with Apple" capability is enabled
   - Verify your Apple Developer account has the capability enabled
   - Check that the bundle identifier matches
   - **"Unacceptable audience in id_token" error**: 
     - This means the Client ID in Supabase doesn't match the Services ID in your Apple token
     - Go to Apple Developer Console → Identifiers → Services IDs
     - Find the Services ID that's configured for your App ID
     - Update Supabase Apple provider Client ID to match this Services ID (e.g., `www.arvo.co.dev`)
     - Make sure you're using the Services ID, NOT the App ID (bundle identifier)

5. **Supabase connection fails**
   - Verify your Supabase URL and anon key
   - Check that your Supabase project is active
   - Ensure the auth providers are properly configured

## Security Notes

- **Never commit** your actual API keys to version control
- Use environment variables or secure configuration for production
- The `anon` key is safe to use in client-side code
- Keep your `service_role` key secret and server-side only

## Next Steps

After completing the setup:

1. Test all authentication flows
2. Implement user profile management
3. Add database operations using Supabase
4. Set up real-time subscriptions if needed
5. Configure push notifications
6. Add proper error handling and user feedback

## Support

If you encounter issues:

1. Check the Supabase documentation: [https://supabase.com/docs](https://supabase.com/docs)
2. Check the Supabase Swift documentation: [https://supabase.com/docs/reference/swift](https://supabase.com/docs/reference/swift)
3. Review the Google Sign-In iOS documentation: [https://developers.google.com/identity/sign-in/ios](https://developers.google.com/identity/sign-in/ios)
4. Review Apple Sign-In documentation: [https://developer.apple.com/sign-in-with-apple/](https://developer.apple.com/sign-in-with-apple/)
