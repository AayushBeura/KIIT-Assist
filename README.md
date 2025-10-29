
<img width="3328" height="635" alt="KITAssist_banner" src="https://github.com/user-attachments/assets/a4315b9f-200d-4c63-ac6f-b13447849883" />

# KIIT Assist 🎓

A comprehensive, real-time complaint management and announcement system specifically designed for KIIT University's campus ecosystem. Built with Flutter and Supabase, this mobile application streamlines the grievance redressal process for students, faculty, and hostel administration while ensuring location-based security, intelligent complaint routing to mentors and wardens, and transparent resolution tracking with automated email notifications.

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
git clone https://github.com/AayushBeura/KIIT-Assist.git
cd KIIT-Assist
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
CREATE TABLE public.academic_announcements (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  author_id uuid NOT NULL,
  title text NOT NULL,
  content text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT academic_announcements_pkey PRIMARY KEY (id),
  CONSTRAINT academic_announcements_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.faculty(id)
);

CREATE TABLE public.authorized_devices (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  user_type USER-DEFINED NOT NULL,
  device_id text NOT NULL UNIQUE,
  device_name text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT authorized_devices_pkey PRIMARY KEY (id),
  CONSTRAINT authorized_devices_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);

CREATE TABLE public.complaint_attachments (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  complaint_id uuid NOT NULL,
  file_url text NOT NULL,
  file_name text,
  uploaded_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT complaint_attachments_pkey PRIMARY KEY (id),
  CONSTRAINT complaint_attachments_complaint_id_fkey FOREIGN KEY (complaint_id) REFERENCES public.complaints(id)
);

CREATE TABLE public.complaint_comments (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  complaint_id uuid NOT NULL,
  user_id uuid NOT NULL,
  comment_text text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT complaint_comments_pkey PRIMARY KEY (id),
  CONSTRAINT complaint_comments_complaint_id_fkey FOREIGN KEY (complaint_id) REFERENCES public.complaints(id),
  CONSTRAINT complaint_comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id)
);

CREATE TABLE public.complaints (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  student_id uuid NOT NULL,
  assigned_to_faculty_id uuid,
  assigned_to_warden_id uuid,
  complaint_type text NOT NULL CHECK (complaint_type = ANY (ARRAY['Academic'::text, 'Hostel'::text, 'Other'::text])),
  title text NOT NULL,
  details text NOT NULL,
  status text NOT NULL DEFAULT 'Pending'::text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone,
  CONSTRAINT complaints_pkey PRIMARY KEY (id),
  CONSTRAINT complaints_student_id_fkey FOREIGN KEY (student_id) REFERENCES public.students(id),
  CONSTRAINT complaints_assigned_to_faculty_id_fkey FOREIGN KEY (assigned_to_faculty_id) REFERENCES public.faculty(id),
  CONSTRAINT complaints_assigned_to_warden_id_fkey FOREIGN KEY (assigned_to_warden_id) REFERENCES public.wardens(id)
);

CREATE TABLE public.faculty (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  faculty_id text NOT NULL UNIQUE,
  full_name text NOT NULL,
  department text NOT NULL,
  assigned_section text,
  CONSTRAINT faculty_pkey PRIMARY KEY (id),
  CONSTRAINT faculty_id_fkey FOREIGN KEY (id) REFERENCES public.users(id)
);

CREATE TABLE public.hostel_announcements (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  hostel_id uuid NOT NULL,
  author_id uuid,
  title text NOT NULL,
  content text NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT hostel_announcements_pkey PRIMARY KEY (id),
  CONSTRAINT hostel_announcements_hostel_id_fkey FOREIGN KEY (hostel_id) REFERENCES public.hostels(id),
  CONSTRAINT hostel_announcements_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id)
);

CREATE TABLE public.hostels (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  hostel_name text NOT NULL UNIQUE,
  superintendent_id uuid,
  CONSTRAINT hostels_pkey PRIMARY KEY (id),
  CONSTRAINT hostels_superintendent_id_fkey FOREIGN KEY (superintendent_id) REFERENCES public.faculty(id),
  CONSTRAINT fk_hostel_superintendent FOREIGN KEY (superintendent_id) REFERENCES public.faculty(id)
);

CREATE TABLE public.students (
  id uuid NOT NULL,
  roll_number bigint NOT NULL UNIQUE,
  full_name text NOT NULL,
  year integer NOT NULL,
  semester integer NOT NULL,
  section text NOT NULL,
  hostel_id uuid,
  mentor_id uuid,
  CONSTRAINT students_pkey PRIMARY KEY (id),
  CONSTRAINT students_id_fkey FOREIGN KEY (id) REFERENCES public.users(id),
  CONSTRAINT students_hostel_id_fkey FOREIGN KEY (hostel_id) REFERENCES public.hostels(id),
  CONSTRAINT fk_mentor FOREIGN KEY (mentor_id) REFERENCES public.faculty(id)
);

CREATE TABLE public.users (
  id uuid NOT NULL,
  email text UNIQUE,
  role text NOT NULL DEFAULT 'student'::text,
  full_name text,
  CONSTRAINT users_pkey PRIMARY KEY (id),
  CONSTRAINT users_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id)
);

CREATE TABLE public.wardens (
  id uuid NOT NULL,
  warden_id text NOT NULL UNIQUE,
  full_name text NOT NULL,
  assigned_hostel_id uuid,
  CONSTRAINT wardens_pkey PRIMARY KEY (id),
  CONSTRAINT wardens_id_fkey FOREIGN KEY (id) REFERENCES public.users(id),
  CONSTRAINT wardens_assigned_hostel_id_fkey FOREIGN KEY (assigned_hostel_id) REFERENCES public.hostels(id)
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
