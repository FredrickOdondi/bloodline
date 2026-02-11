# Bloodline

A blood donation management mobile application built with Flutter.

## Features

- User registration and profile management
- Blood donation drives listing and management
- Firebase integration for data storage
- Real-time donation tracking

## Getting Started

### Prerequisites

- Flutter SDK (3.x or higher)
- Dart SDK
- Android Studio / Xcode for mobile development
- Firebase account

### Installation

1. Clone the repository:
```bash
git clone https://github.com/FredrickOdondi/bloodline.git
cd bloodline
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
   - Follow the setup instructions in `FIREBASE_INDEX_SETUP.md`
   - Add your `google-services.json` file to `android/app/`

4. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── database/
│   └── database_helper.dart      # SQLite database helper
├── helpers/
│   └── sample_data_helper.dart   # Sample data generation
├── models/
│   └── donation_drive.dart      # Donation drive model
├── screens/
│   ├── donation_drives_screen.dart
│   ├── profile_screen.dart
│   └── registration_confirmation_screen.dart
└── main.dart                     # App entry point
```

## Setup Guides

- [Firebase Index Setup](FIREBASE_INDEX_SETUP.md)
- [Donation Drives Setup](DONATION_DRIVES_SETUP.md)

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## License

MIT License
