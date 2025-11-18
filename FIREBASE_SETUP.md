# Firebase Setup Instructions

This guide will help you set up Firebase for the Family Rewards app.

## Prerequisites

- A Google account
- Flutter SDK installed
- This project cloned locally

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `family-rewards` (or your preferred name)
4. Disable Google Analytics (optional for this project)
5. Click "Create project"

## Step 2: Register Your Apps

### For Android:

1. In Firebase Console, click the Android icon
2. Register app with package name: `com.family.rewards.family_rewards`
3. Download `google-services.json`
4. Place it in `android/app/` directory

### For iOS:

1. In Firebase Console, click the iOS icon
2. Register app with bundle ID: `com.family.rewards.familyRewards`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/` directory

## Step 3: Enable Authentication

1. In Firebase Console, go to "Authentication"
2. Click "Get Started"
3. Enable "Email/Password" sign-in method
4. Click "Save"

## Step 4: Create Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Start in "Production mode"
4. Choose a location close to your users
5. Click "Enable"

## Step 5: Set Up Security Rules

1. In Firestore Database, go to "Rules" tab
2. Copy the contents from `firestore.rules` in this project
3. Paste into the Firebase Console rules editor
4. Click "Publish"

## Step 6: Configure Flutter App

### Install FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

### Run FlutterFire Configure:

```bash
flutterfire configure
```

Select your Firebase project when prompted. This will generate `lib/firebase_options.dart`.

### Update main.dart:

In `lib/main.dart`, uncomment the Firebase initialization lines:

```dart
import 'firebase_options.dart';

// In main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## Step 7: Create Initial Parent Account

Since we're using Firebase Auth for parents, you need to create a parent account manually:

### Option 1: Using Firebase Console

1. Go to Authentication > Users
2. Click "Add user"
3. Enter email and password
4. Note the User UID

Then create a user document in Firestore:

1. Go to Firestore Database
2. Create collection: `users`
3. Add document with ID = User UID from step 3
4. Add fields:
   - `name`: (string) "Parent Name"
   - `role`: (string) "parent"
   - `email`: (string) "parent@example.com"
   - `createdAt`: (timestamp) Current time

### Option 2: Using Firebase Auth REST API

You can also use a script or admin SDK to create users programmatically.

## Step 8: Create Test Children

Children are created through the app, but you can also create them manually:

1. Create a user document in `users` collection:
   - `name`: (string) "Child Name"
   - `role`: (string) "child"
   - `pinHash`: (string) Hash of the PIN (use crypto.sha256)
   - `createdAt`: (timestamp) Current time

2. Create a corresponding child document in `children` collection:
   - `name`: (string) "Child Name"
   - `userId`: (string) Reference to user document ID
   - `points`: (number) 0
   - `createdAt`: (timestamp) Current time

## Step 9: Create Sample Rewards

1. Go to Firestore Database
2. Create collection: `rewards`
3. Add sample rewards:
   - `name`: (string) "Ice Cream"
   - `description`: (string) "A delicious ice cream treat"
   - `pointCost`: (number) 50
   - `isActive`: (boolean) true
   - `createdAt`: (timestamp) Current time

Repeat for multiple rewards with different point costs.

## Step 10: Run the App

```bash
flutter pub get
flutter run
```

## Testing Checklist

- [ ] Parent can log in with email/password
- [ ] Child can log in with PIN
- [ ] Parent can add points to child
- [ ] Parent can subtract points from child
- [ ] Child can see their points update in real-time
- [ ] Security rules prevent unauthorized access

## Troubleshooting

### "Firebase not initialized" error
- Make sure you've run `flutterfire configure`
- Uncomment the Firebase initialization in main.dart
- Add `firebase_options.dart` to your project

### "Permission denied" errors
- Check that security rules are published
- Verify user is authenticated
- Check that user role is set correctly in Firestore

### PIN hash mismatch
- Use the crypto package to hash PINs
- Ensure you're using SHA-256
- PIN should be exactly 4 digits

## Security Considerations

1. **Never commit Firebase config files to public repositories**
2. **Use environment variables for sensitive data**
3. **Regularly review security rules**
4. **Enable App Check for production**
5. **Set up proper backup policies**

## Next Steps

- Add more features (rewards management, transaction history)
- Implement push notifications
- Add profile pictures for children
- Create data export functionality
- Set up analytics
