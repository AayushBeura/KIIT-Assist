# KIIT Assist 🎓

A comprehensive complaint management and announcement system for KIIT University built with Flutter and Supabase.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)
![Supabase](https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase)
![License](https://img.shields.io/badge/License-MIT-green)

## 📱 Features

### For Students
- **File Complaints**: Submit academic, hostel, or general complaints with file attachments
- **Mentor Assignment**: Automatically route complaints to assigned mentors
- **Track Status**: Monitor complaint resolution progress in real-time
- **Announcements**: View academic and hostel announcements
- **Profile Management**: Update personal information and view details

### For Faculty
- **Complaint Management**: View and respond to assigned student complaints
- **Create Announcements**: Post academic announcements for students
- **Mentorship**: Manage mentee complaints
- **Resolution Tracking**: Update complaint status and add notes

### For Wardens
- **Hostel Complaint Management**: Handle hostel-specific issues
- **Hostel Announcements**: Post announcements for hostel residents
- **Status Updates**: Track and resolve hostel complaints

### Security Features
- **Location-Based Access**: Login restricted to KIIT Township area
- **Real-Time Monitoring**: Automatic logout if user leaves campus boundaries
- **Email Verification**: Faculty/Warden registration with OTP verification
- **Role-Based Access Control**: Separate dashboards for students, faculty, and wardens

## 🛠️ Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL)
- **Authentication**: Supabase Auth
- **Storage**: Supabase Storage
- **Email Service**: Brevo API
- **Location Services**: Geolocator
- **State Management**: setState (StatefulWidget)

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0 or higher)
- [Dart SDK](https://dart.dev/get-dart) (3.0 or higher)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- [Git](https://git-scm.com/downloads)

Check your Flutter installation:
```bash
flutter doctor
```

## 🚀 Installation

### 1. Clone the Repository
```bash
git clone https://github.com/yourusername/kiitassist.git
cd kiitassist
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Configure Environment Variables

Create a `config.json` file in the project root:

```json
{
  "BREVO_API_KEY": "your-brevo-api-key",
  "SUPABASE_URL": "your-supabase-project-url",
  "SUPABASE_ANON_KEY": "your-supabase-anon-key",
  "SENDER_EMAIL": "your-sender-email@gmail.com",
  "SENDER_NAME": "KIIT Assist"
}
```

**Important**: Never commit `config.json` to Git. It's already in `.gitignore`.

### 4. Supabase Setup

#### Database Schema
Run the following SQL in your Supabase SQL Editor:

```sql
-- Users table
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('student', 'faculty', 'warden')),
  fullname TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Students table
CREATE TABLE students (
  id UUID PRIMARY KEY REFERENCES users(id),
  rollnumber INTEGER UNIQUE NOT NULL,
  year INTEGER NOT NULL,
  semester INTEGER NOT NULL,
  section TEXT NOT NULL,
  hostel_id UUID REFERENCES hostels(id),
  mentor_id UUID REFERENCES faculty(id),
  fullname TEXT NOT NULL
);

-- Faculty table
CREATE TABLE faculty (
  id UUID PRIMARY KEY REFERENCES users(id),
  faculty_id TEXT UNIQUE NOT NULL,
  fullname TEXT NOT NULL,
  department TEXT NOT NULL,
  assigned_section TEXT
);

-- Wardens table
CREATE TABLE wardens (
  id UUID PRIMARY KEY REFERENCES users(id),
  warden_id TEXT UNIQUE NOT NULL,
  fullname TEXT NOT NULL,
  assigned_hostel_id UUID REFERENCES hostels(id)
);

-- Hostels table
CREATE TABLE hostels (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  hostel_name TEXT UNIQUE NOT NULL,
  superintendent_id UUID REFERENCES faculty(id)
);

-- Complaints table
CREATE TABLE complaints (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  student_id UUID REFERENCES students(id) NOT NULL,
  complaint_type TEXT NOT NULL,
  title TEXT NOT NULL,
  details TEXT NOT NULL,
  status TEXT DEFAULT 'Pending',
  assigned_to_faculty_id UUID REFERENCES faculty(id),
  assigned_to_warden_id UUID REFERENCES wardens(id),
  access_token TEXT,
  file_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Announcements tables
CREATE TABLE academic_announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  author_id UUID REFERENCES faculty(id) NOT NULL,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE hostel_announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  author_id UUID REFERENCES wardens(id) NOT NULL,
  hostel_id UUID REFERENCES hostels(id) NOT NULL,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### Enable Row Level Security (RLS)
Enable RLS on all tables in Supabase dashboard under Authentication > Policies.

### 5. Android Permissions

Ensure `android/app/src/main/AndroidManifest.xml` has:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    
    <application ...>
    ...
    </application>
</manifest>
```

## 🏃‍♂️ Running the App

### Development Mode
```bash
flutter run --dart-define-from-file=config.json
```

### Release Build (APK)

**Single Universal APK (~50-60MB):**
```bash
flutter build apk --release --dart-define-from-file=config.json
```

**Split APKs by CPU architecture (~20MB each):**
```bash
flutter build apk --release --split-per-abi --dart-define-from-file=config.json
```

**App Bundle (for Play Store):**
```bash
flutter build appbundle --release --dart-define-from-file=config.json
```

APK location: `build/app/outputs/flutter-apk/`

## 📱 Usage

### Student Login
1. Use your KIIT email (`*@kiit.ac.in`)
2. Must be within KIIT Township boundaries
3. Create profile with hostel and mentor details
4. File and track complaints
5. View announcements

### Faculty/Warden Registration
1. Use KIIT faculty email (no numbers in username)
2. Receive OTP via email
3. Complete profile with department/hostel details
4. Manage assigned complaints
5. Create announcements

## 🗺️ Location Boundaries

KIIT Township GPS coordinates (for location-based access):
- **Top-Left**: 20.370939°N, 85.810667°E
- **Top-Right**: 20.370939°N, 85.826611°E
- **Bottom-Left**: 20.347583°N, 85.810667°E
- **Bottom-Right**: 20.347583°N, 85.826611°E

Login is restricted to users within these boundaries.

## 🏗️ Project Structure

```
lib/
└── main.dart              # Single-file Flutter app with all screens
android/
├── app/
│   └── src/
│       └── main/
│           └── AndroidManifest.xml
config.json                # Environment variables (not in Git)
pubspec.yaml               # Flutter dependencies
```

## 📦 Dependencies

Key packages used:
- `supabase_flutter`: Backend services
- `geolocator`: GPS location tracking
- `file_picker`: File attachment uploads
- `url_launcher`: External link handling
- `http`: API requests

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Authors

- **Your Name** - *Initial work* - [YourGitHub](https://github.com/yourusername)

## 🙏 Acknowledgments

- KIIT University for project inspiration
- Supabase for backend infrastructure
- Flutter team for amazing framework
- Brevo for email services

## 📞 Support

For support, email kiit.assist@gmail.com or open an issue in the repository.

## 🐛 Known Issues

- Location check requires GPS to be enabled
- First-time location permission request may take time
- Email OTP delivery can take up to 2 minutes
- Release builds require INTERNET permission in AndroidManifest.xml

## 🔮 Future Enhancements

- [ ] Push notifications for complaint updates
- [ ] In-app chat between students and faculty
- [ ] Analytics dashboard for admins
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Complaint priority system
- [ ] File attachment preview
- [ ] Complaint comment threads

## 🔒 Security Notes

- All API keys must be kept in `config.json`
- Never commit `config.json` to version control
- Location tracking is enforced for student login
- Email validation prevents unauthorized registrations
- OTP verification for faculty/warden accounts

## 📊 Database Tables

- **users**: Core user authentication
- **students**: Student profiles and hostel assignments
- **faculty**: Faculty profiles and mentorship
- **wardens**: Warden profiles and hostel management
- **hostels**: Hostel information
- **complaints**: Complaint tracking system
- **academic_announcements**: Faculty announcements
- **hostel_announcements**: Warden announcements

---

Made with ❤️ for KIIT University

**Note**: This is a single-file Flutter application. All screens, widgets, and logic are contained in `lib/main.dart` for simplicity and ease of deployment.
