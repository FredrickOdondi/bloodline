# Donation Drives Feature - Implementation Guide

## Overview
A complete blood donation drives feature has been implemented with Firebase Firestore integration, matching the design from the HTML reference.

## Files Created/Modified

### New Files Created:
1. **`lib/models/donation_drive.dart`** - DonationDrive model class
2. **`lib/screens/donation_drives_screen.dart`** - Main UI screen for donation drives
3. **`lib/helpers/sample_data_helper.dart`** - Helper to populate sample data

### Modified Files:
1. **`lib/database/database_helper.dart`** - Added donation drives methods
2. **`lib/main.dart`** - Added navigation and debug populate button

## Database Structure (Firestore)

### Collection: `donation_drives`
```javascript
{
  title: string,
  hospital_name: string,
  location: string,
  date: string (format: "YYYY-MM-DD"),
  start_time: string (format: "HH:MM AM/PM"),
  end_time: string,
  distance: number,
  is_urgent: boolean,
  image_url: string (optional),
  map_image_url: string (optional),
  registered_donors: number,
  target_donors: number,
  description: string,
  status: string (upcoming, ongoing, completed),
  blood_type_needed: string (optional),
  contact_phone: string,
  contact_email: string,
  created_at: timestamp
}
```

### Collection: `drive_registrations` (subcollection of donation_drives)
```javascript
{
  user_id: string,
  user_name: string,
  user_email: string,
  user_blood_type: string,
  user_phone: string,
  registered_at: timestamp,
  status: string
}
```

## Features Implemented

### 1. Donation Drives Screen
- **Search**: Search by hospital name, location, or title
- **Filters**:
  - Distance filter (UI ready)
  - Date filter (UI ready)
  - Blood type filter (functional)
- **Real-time updates**: Uses Firestore streams
- **Urgent indicators**: Highlighted urgent drives

### 2. Event Cards
- Hospital name and event title
- Date and time display
- Distance indicator
- Registration progress bar (if target set)
- Urgent need badge
- Map thumbnail
- Register button

### 3. Registration System
- User registration for donation drives
- Duplicate registration prevention
- Real-time donor count updates
- Confirmation dialog before registration

### 4. Database Methods
```dart
// Get all donation drives (stream)
getDonationDrivesStream()

// Get drives by blood type
getDonationDrivesByBloodType(String bloodType)

// Search drives
searchDonationDrives(String query)

// Register for a drive
registerForDonationDrive({...})

// Check if user is registered
isUserRegisteredForDrive(String driveId, String userId)

// Get user's registered drives
getUserRegisteredDrives(String userId)

// Cancel registration
cancelDriveRegistration({...})

// Create a new drive (admin)
createDonationDrive({...})

// Update drive status
updateDonationDriveStatus({...})
```

## How to Use

### 1. Navigate to Donation Drives
- From the dashboard, tap the "Drives" icon in the bottom navigation
- Or navigate programmatically:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const DonationDrivesScreen(),
  ),
);
```

### 2. Populate Sample Data
1. On the dashboard, you'll see a "Populate Sample Data" button
2. Tap it and confirm
3. Sample drives will be added to Firestore
4. Navigate to Drives screen to see them

### 3. Filter by Blood Type
1. Tap the "Blood Type" filter button
2. Select a specific blood type from the dropdown
3. Only drives needing that blood type will be shown

### 4. Search
1. Type in the search bar
2. Results filter in real-time by hospital name, location, or title

### 5. Register for a Drive
1. Find a drive you're interested in
2. Tap "Register Now"
3. Confirm the details in the dialog
4. Your registration is saved and donor count increases

## Firestore Security Rules (Recommended)

Add these rules to your Firestore security rules:

```javascript
match /donation_drives/{driveId} {
  allow read: if request.auth != null;
  allow write: if request.auth != null && request.resource.data.created_at == request.time;

  match /drive_registrations/{registrationId} {
    allow read: if request.auth != null;
    allow create: if request.auth != null && request.resource.data.user_id == request.auth.uid;
    allow delete: if request.auth != null && resource.data.user_id == request.auth.uid;
  }
}
```

## Future Enhancements

- [ ] Implement distance filtering with actual geolocation
- [ ] Add date range filtering
- [ ] Push notifications for upcoming drives
- [ ] QR code generation for registered donors
- [ ] Admin panel to create/edit drives
- [ ] Calendar integration
- [ ] Map view with all drive locations

## Troubleshooting

### No drives showing
1. Check if data is populated in Firestore
2. Use the "Populate Sample Data" button
3. Check Firebase console for the `donation_drives` collection

### Registration errors
1. Ensure user is logged in
2. Check Firestore security rules
3. Verify user data exists in the `users` collection

### Network errors
- The app shows a warning if Firestore is unreachable
- The app operates in offline mode and syncs when connection is restored
