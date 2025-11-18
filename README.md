# Family Rewards - Family Points Tracking System

A cross-platform mobile app (iOS/Android) built with Flutter and Firebase that allows parents to award points to their children for completing chores, and allows children to view their points and redeem them for rewards.

## Features

### For Parents
- **Dashboard**: View all children with current point totals
- **Point Management**: Quick-add or subtract points with notes
- **Rewards Catalog**: Manage available rewards (add/edit/remove items)
- **Redemption Approval**: Approve or deny children's redemption requests
- **Transaction History**: View all point transactions across the family

### For Children
- **Personal Dashboard**: Large, prominent display of current points
- **Rewards Browser**: View available rewards and their costs
- **Redemption Requests**: Request rewards with one tap
- **Transaction History**: See personal point earning and spending history
- **Real-time Updates**: Points update instantly when parents make changes

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase
  - Firebase Authentication (Email/Password for parents)
  - Cloud Firestore (Database)
  - Security Rules (Role-based access control)
- **State Management**: Provider
- **Platforms**: iOS and Android

## Project Structure

```
lib/
├── models/              # Data models
│   ├── app_user.dart
│   ├── child.dart
│   ├── reward.dart
│   ├── transaction.dart
│   └── redemption_request.dart
├── services/            # Firebase services
│   ├── auth_service.dart
│   └── firestore_service.dart
├── providers/           # State management
│   └── auth_provider.dart
├── screens/             # UI screens
│   ├── auth/
│   │   ├── role_selection_screen.dart
│   │   ├── parent_login_screen.dart
│   │   └── child_login_screen.dart
│   ├── parent/
│   │   └── parent_home_screen.dart
│   └── child/
│       └── child_home_screen.dart
├── widgets/             # Reusable widgets
├── utils/               # Helpers and constants
│   ├── constants.dart
│   └── helpers.dart
└── main.dart            # App entry point
```

## Prerequisites

Before you begin, ensure you have:

- Flutter SDK (3.10.0 or higher)
- Dart SDK (3.10.0 or higher)
- Android Studio / Xcode (for mobile development)
- A Firebase account
- Git

## Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd home-rewards-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Set Up Firebase

Follow the detailed instructions in [FIREBASE_SETUP.md](FIREBASE_SETUP.md) to:

- Create a Firebase project
- Register your apps (Android/iOS)
- Enable Authentication
- Create Firestore database
- Set up security rules
- Configure FlutterFire

### 4. Run the App

```bash
# Check for any issues
flutter doctor

# Run on connected device or emulator
flutter run

# Or specify a platform
flutter run -d android
flutter run -d ios
```

## Firebase Data Model

### Collections

#### `users/`
- `id`: User ID
- `name`: Full name
- `role`: "parent" | "child"
- `email`: Email (parents only)
- `pinHash`: Hashed PIN (children only)
- `createdAt`: Timestamp

#### `children/`
- `id`: Child ID
- `name`: Child's name
- `userId`: Reference to user document
- `points`: Current point balance
- `avatarUrl`: Optional avatar image
- `createdAt`: Timestamp

#### `rewards/`
- `id`: Reward ID
- `name`: Reward name
- `description`: Description
- `pointCost`: Points required
- `imageUrl`: Optional image
- `isActive`: Boolean
- `createdAt`: Timestamp

#### `transactions/`
- `id`: Transaction ID
- `childId`: Reference to child
- `type`: "earned" | "redeemed" | "adjusted"
- `points`: Point amount (positive or negative)
- `note`: Transaction description
- `parentId`: Parent who made the change
- `timestamp`: Timestamp

#### `redemptionRequests/`
- `id`: Request ID
- `childId`: Reference to child
- `rewardId`: Reference to reward
- `status`: "pending" | "approved" | "denied"
- `requestedAt`: Timestamp
- `resolvedAt`: Timestamp (nullable)
- `resolvedBy`: Parent ID (nullable)

## Usage

### Parent Workflow

1. **Login**: Use email and password
2. **Dashboard**: View all children and their points
3. **Add Points**: Tap on a child, enter points and note (e.g., "Cleaned room")
4. **Manage Rewards**: Add, edit, or deactivate rewards
5. **Approve Requests**: Review and approve/deny redemption requests
6. **View History**: See all transactions

### Child Workflow

1. **Login**: Select name and enter 4-digit PIN
2. **View Points**: See current balance on dashboard
3. **Browse Rewards**: View available rewards and costs
4. **Request Reward**: Submit redemption request
5. **Wait for Approval**: Parent reviews and approves/denies
6. **Track History**: View personal transactions

## Security

The app implements role-based security through Firestore Security Rules:

- **Parents**: Full read/write access to all data
- **Children**:
  - Read their own data and rewards catalog
  - Create redemption requests
  - Cannot modify their own points directly

See `firestore.rules` for complete security configuration.

## Testing

### Manual Testing

1. Create a parent account via Firebase Console
2. Create 2-3 child accounts through the app
3. Add sample rewards in Firestore
4. Test point transactions
5. Test redemption flow

### Test Data

Sample rewards to add:

- Ice Cream (50 points)
- Extra Screen Time (100 points)
- Choose Dinner (150 points)
- Stay Up Late (200 points)
- Special Outing (500 points)

## Known Limitations (MVP)

This initial version includes core functionality. Future enhancements may include:

- Rewards management UI for parents
- Redemption request queue UI
- Complete transaction history views
- Push notifications
- Recurring chores
- Photo uploads for completed tasks
- Point goals and progress tracking
- Family leaderboard

## Troubleshooting

### Build Errors

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Firebase Connection Issues

- Verify `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are in correct locations
- Check that Firebase project is active
- Ensure internet connectivity

### Authentication Issues

- Verify Firebase Authentication is enabled
- Check security rules are published
- Ensure user documents exist in Firestore

## Development

### Adding New Features

1. Create models in `lib/models/`
2. Add service methods in `lib/services/`
3. Create providers if needed in `lib/providers/`
4. Build UI screens in `lib/screens/`
5. Update security rules in `firestore.rules`

### Code Style

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues and questions:
- Check [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for setup help
- Review Firestore security rules
- Check Flutter and Firebase documentation

## Acknowledgments

- Built with Flutter and Firebase
- Material Design 3 components
- Provider for state management

---

**Happy Rewarding! 🌟**
