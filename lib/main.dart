import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:geolocator/geolocator.dart';

// Supabase and URL Launcher imports
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';

String formatDate(String? dateString) {
  if (dateString == null) return '';
  try {
    // Parse UTC and convert to IST (+5:30)
    final utcDate = DateTime.parse(dateString).toUtc();
    final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
    return '${istDate.day}/${istDate.month}/${istDate.year} ${istDate.hour.toString().padLeft(2, '0')}:${istDate.minute.toString().padLeft(2, '0')}';
  } catch (e) {
    return 'Invalid date';
  }
}

// Enhanced OTP Service with Brevo Email Integration
class OTPService {
  static String? _storedOTP;
  static String? _storedEmail;
  static DateTime? _otpExpiry;

  // Brevo API Key (hardcoded)
  static const String _brevoApiKey = String.fromEnvironment('BREVO_API_KEY');
  static const String _senderEmail = String.fromEnvironment(
    'SENDER_EMAIL',
    defaultValue: 'conductor.ai004@gmail.com',
  );
  static const String _senderName = 'KIIT Assist';

  static String generateOTP() {
    final random = Random();
    return List.generate(4, (index) => random.nextInt(10)).join();
  }

  static bool validateEmail(String email) {
    // Check if email ends with @kiit.ac.in and doesn't contain numbers
    if (!email.endsWith('@kiit.ac.in')) return false;

    final localPart = email.split('@')[0];
    return !RegExp(r'\d').hasMatch(localPart);
  }

  static Future<bool> sendOTP(String email) async {
    if (!validateEmail(email)) {
      print('❌ Invalid email format for faculty registration');
      return false;
    }

    _storedOTP = generateOTP();
    _storedEmail = email;
    _otpExpiry = DateTime.now().add(const Duration(minutes: 5));

    try {
      final url = Uri.parse('https://api.brevo.com/v3/smtp/email');

      final response = await http.post(
        url,
        headers: {
          'accept': 'application/json',
          'api-key': _brevoApiKey,
          'content-type': 'application/json',
        },
        body: jsonEncode({
          'sender': {'name': _senderName, 'email': _senderEmail},
          'to': [
            {'email': email, 'name': 'Faculty Member'},
          ],
          'subject': 'KIIT Assist - Faculty Registration OTP',
          'htmlContent': _buildOTPEmailHTML(_storedOTP!),
        }),
      );

      if (response.statusCode == 201) {
        print('✅ OTP email sent successfully to $email');
        print('📧 OTP: $_storedOTP (Valid for 5 minutes)');
        return true;
      } else {
        print('❌ Failed to send email: ${response.statusCode}');
        print('Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error sending OTP email: $e');
      return false;
    }
  }

  static String _buildOTPEmailHTML(String otp) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
      background-color: #f5f5f5;
      margin: 0;
      padding: 0;
      line-height: 1.6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background-color: #ffffff;
      border-radius: 16px;
      overflow: hidden;
      box-shadow: 0 8px 24px rgba(0,0,0,0.12);
    }
    .header {
      background: linear-gradient(135deg, #4CAF50 0%, #009688 100%);
      color: white;
      padding: 40px 30px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 32px;
      font-weight: 700;
      letter-spacing: -0.5px;
    }
    .header p {
      margin: 10px 0 0 0;
      font-size: 16px;
      opacity: 0.95;
    }
    .content {
      padding: 40px 30px;
      text-align: center;
    }
    .content h2 {
      color: #333;
      font-size: 24px;
      margin: 0 0 15px 0;
    }
    .content p {
      color: #666;
      font-size: 15px;
      margin: 0 0 25px 0;
    }
    .otp-box {
      background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
      border: 3px dashed #4CAF50;
      border-radius: 12px;
      padding: 30px 20px;
      margin: 30px 0;
      font-size: 48px;
      font-weight: 800;
      letter-spacing: 12px;
      color: #2e7d32;
      text-shadow: 1px 1px 2px rgba(0,0,0,0.1);
    }
    .expiry-info {
      background-color: #e3f2fd;
      border-left: 4px solid #2196F3;
      padding: 15px 20px;
      margin: 25px 0;
      text-align: left;
      border-radius: 4px;
    }
    .expiry-info strong {
      color: #1976D2;
      font-size: 16px;
    }
    .warning {
      background-color: #fff3cd;
      border-left: 4px solid #ffc107;
      padding: 15px 20px;
      margin: 25px 0;
      text-align: left;
      border-radius: 4px;
    }
    .warning strong {
      color: #856404;
      display: block;
      margin-bottom: 5px;
      font-size: 16px;
    }
    .warning p {
      color: #856404;
      margin: 0;
      font-size: 14px;
    }
    .footer {
      background-color: #f8f9fa;
      padding: 30px 20px;
      text-align: center;
      color: #6c757d;
      font-size: 13px;
      border-top: 1px solid #e9ecef;
    }
    .footer p {
      margin: 5px 0;
    }
    @media only screen and (max-width: 600px) {
      .container {
        margin: 20px;
        border-radius: 12px;
      }
      .otp-box {
        font-size: 36px;
        letter-spacing: 8px;
        padding: 20px 10px;
      }
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🎓 KIIT Assist</h1>
      <p>Faculty Registration Verification</p>
    </div>
    <div class="content">
      <h2>Welcome to KIIT Assist!</h2>
      <p>You're registering as a faculty member. Please use the verification code below to complete your registration.</p>
      
      <div class="otp-box">$otp</div>
      
      <div class="expiry-info">
        <strong>⏱️ Time Sensitive</strong>
        <p style="margin: 5px 0 0 0; color: #555;">This OTP is valid for <strong>5 minutes</strong> and can only be used once.</p>
      </div>
      
      <div class="warning">
        <strong>🔒 Security Notice</strong>
        <p>Never share this OTP with anyone. KIIT Assist staff will never ask for your OTP via phone, email, or any other communication channel.</p>
      </div>
      
      <p style="color: #999; font-size: 14px; margin-top: 35px; line-height: 1.5;">
        If you didn't request this verification code, please ignore this email.<br>
        Your account security is important to us.
      </p>
    </div>
    <div class="footer">
      <p style="font-weight: 600; color: #495057;">&copy; 2025 KIIT Assist. All rights reserved.</p>
      <p>Kalinga Institute of Industrial Technology</p>
      <p style="margin-top: 10px; font-size: 12px;">Bhubaneswar, Odisha, India</p>
    </div>
  </div>
</body>
</html>
    ''';
  }

  static bool verifyOTP(String email, String otp) {
    if (_storedEmail != email) {
      print('❌ Email mismatch: Expected $_storedEmail, got $email');
      return false;
    }
    if (_otpExpiry == null || DateTime.now().isAfter(_otpExpiry!)) {
      print('❌ OTP expired at $_otpExpiry');
      return false;
    }
    if (_storedOTP != otp) {
      print('❌ Invalid OTP: Expected $_storedOTP, got $otp');
      return false;
    }

    print('✅ OTP verified successfully for $email');
    return true;
  }

  static void clearOTP() {
    _storedOTP = null;
    _storedEmail = null;
    _otpExpiry = null;
    print('🧹 OTP session cleared');
  }

  // Helper to check if OTP is still valid
  static bool isOTPValid() {
    if (_otpExpiry == null) return false;
    return DateTime.now().isBefore(_otpExpiry!);
  }

  // Get remaining time for OTP validity
  static Duration? getRemainingTime() {
    if (_otpExpiry == null) return null;
    final remaining = _otpExpiry!.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }
}

// Location Service for KIIT Township boundary checking
class LocationService {
  // KIIT Township boundary coordinates (converted from DMS to decimal)
  static final List<Map<String, double>> _boundaryPoints = [
    {'lat': 20.347583, 'lng': 85.810667}, // Left bottom
    {'lat': 20.370939, 'lng': 85.810667}, // Left top
    {'lat': 20.370939, 'lng': 85.826611}, // Right top
    {'lat': 20.347583, 'lng': 85.826611}, // Right bottom
  ];

  static Future<bool> checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  static Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  static bool isPointInPolygon(double latitude, double longitude) {
    int intersectCount = 0;
    for (int j = 0; j < _boundaryPoints.length; j++) {
      int i = (j + _boundaryPoints.length - 1) % _boundaryPoints.length;

      double lat1 = _boundaryPoints[i]['lat']!;
      double lng1 = _boundaryPoints[i]['lng']!;
      double lat2 = _boundaryPoints[j]['lat']!;
      double lng2 = _boundaryPoints[j]['lng']!;

      if (((lng2 <= longitude && longitude < lng1) ||
              (lng1 <= longitude && longitude < lng2)) &&
          (latitude <
              (lat1 - lat2) * (longitude - lng2) / (lng1 - lng2) + lat2)) {
        intersectCount++;
      }
    }

    return (intersectCount % 2) == 1;
  }

  static bool isInKiitTownship(Position position) {
    return isPointInPolygon(position.latitude, position.longitude);
  }

  static Stream<Position> getLocationStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  runApp(const KiitAssistApp());
}

final supabase = Supabase.instance.client;

class KiitAssistApp extends StatelessWidget {
  const KiitAssistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KIIT Assist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthGate(),
    );
  }
}

// UPDATED: AuthGate with profile existence check
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }

        final session = snapshot.data?.session;

        if (session != null) {
          // User is logged in - CHECK LOCATION FIRST
          return FutureBuilder<bool>(
            future: _checkLocationOnStartup(),
            builder: (context, locationSnapshot) {
              if (locationSnapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              }

              // If location check failed, show login and logout
              if (locationSnapshot.data == false) {
                // Schedule logout for next frame
                Future.microtask(() async {
                  await AuthService.signOut();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Location services are disabled or you\'re outside KIIT Township. Please enable location and try again from within campus.',
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 5),
                      ),
                    );
                  }
                });
                return const LoginScreen();
              }

              // Location check passed, proceed to dashboard
              return FutureBuilder<Map<String, dynamic>?>(
                future: _getUserData(session.user.id),
                builder: (context, userSnapshot) {
                  if (userSnapshot.connectionState == ConnectionState.waiting) {
                    return const SplashScreen();
                  }

                  final userData = userSnapshot.data;
                  if (userData != null) {
                    final role = userData['role'] as String;

                    // Check if profile exists before navigating
                    return FutureBuilder<bool>(
                      future: _checkIfProfileExists(role, session.user.id),
                      builder: (context, profileSnapshot) {
                        if (profileSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SplashScreen();
                        }

                        if (!profileSnapshot.data!) {
                          return CreateProfileScreen(role: role);
                        }

                        // Navigate to appropriate dashboard
                        switch (role) {
                          case 'student':
                            return const StudentDashboard();
                          case 'faculty':
                            return const FacultyDashboard();
                          case 'warden':
                            return const WardenDashboard();
                          default:
                            return const StudentDashboard();
                        }
                      },
                    );
                  }
                  return const LoginScreen();
                },
              );
            },
          );
        } else {
          return const LoginScreen();
        }
      },
    );
  }

  // Check location on app startup
  Future<bool> _checkLocationOnStartup() async {
    try {
      // Check if location services are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }

      // Get current location with timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      // Check if within KIIT Township
      return LocationService.isInKiitTownship(position);
    } catch (e) {
      print('Error checking location: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> _getUserData(String userId) async {
    try {
      final response = await supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<bool> _checkIfProfileExists(String role, String userId) async {
    try {
      String tableName;
      switch (role) {
        case 'student':
          tableName = 'students';
          break;
        case 'faculty':
          tableName = 'faculty';
          break;
        case 'warden':
          tableName = 'wardens';
          break;
        default:
          tableName = 'students';
      }

      final response = await supabase
          .from(tableName)
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}

// NEW: Create Profile Screen for onboarding
class CreateProfileScreen extends StatefulWidget {
  final String role;

  const CreateProfileScreen({super.key, required this.role});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _yearController = TextEditingController();
  final _semesterController = TextEditingController();
  final _sectionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _facultyIdController = TextEditingController();
  final _wardenIdController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _hostels = [];
  List<Map<String, dynamic>> _mentors = []; // NEW: For student mentor selection
  String? _selectedHostelId;
  String? _selectedMentorId; // NEW: Selected mentor

  @override
  void initState() {
    super.initState();
    if (widget.role == 'student') {
      _loadHostels();
      _loadMentors(); // NEW: Load mentors for students
    } else if (widget.role == 'warden') {
      _loadHostels();
    } else if (widget.role == 'faculty') {
      _loadHostels(); // NEW: Faculty can optionally select hostel
    }
  }

  Future<void> _loadHostels() async {
    try {
      final response = await supabase.from('hostels').select();
      setState(() {
        _hostels = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error loading hostels: $e');
    }
  }

  // NEW: Load mentors for student selection
  Future<void> _loadMentors() async {
    try {
      final response = await supabase
          .from('faculty')
          .select('id, full_name, department');
      setState(() {
        _mentors = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error loading mentors: $e');
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // First, update the users table with the full name
      await supabase
          .from('users')
          .update({'full_name': _nameController.text.trim()})
          .eq('id', user.id);

      switch (widget.role) {
        case 'student':
          await supabase.from('students').insert({
            'id': user.id,
            'full_name': _nameController.text.trim(),
            'roll_number': int.parse(_rollController.text.trim()),
            'year': int.parse(_yearController.text.trim()),
            'semester': int.parse(_semesterController.text.trim()),
            'section': _sectionController.text.trim(),
            'hostel_id': _selectedHostelId,
            'mentor_id': _selectedMentorId, // NEW: Save selected mentor
          });
          break;

        case 'faculty':
          await supabase.from('faculty').insert({
            'id': user.id,
            'faculty_id': _facultyIdController.text.trim(),
            'full_name': _nameController.text.trim(),
            'department': _departmentController.text.trim(),
            'assigned_section': _sectionController.text.trim().isEmpty
                ? null
                : _sectionController.text.trim(),
          });

          // NEW: If faculty selected a hostel, update as superintendent
          if (_selectedHostelId != null) {
            await supabase
                .from('hostels')
                .update({'superintendent_id': user.id})
                .eq('id', _selectedHostelId!);
          }
          break;

        case 'warden':
          await supabase.from('wardens').insert({
            'id': user.id,
            'warden_id': _wardenIdController.text.trim(),
            'full_name': _nameController.text.trim(),
            'assigned_hostel_id': _selectedHostelId,
          });
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile created successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // FIXED: Navigate properly to prevent freeze
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthGate()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete Your ${widget.role.toUpperCase()} Profile'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome! Please complete your profile to continue.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                if (widget.role == 'student') ...[
                  TextFormField(
                    controller: _rollController,
                    decoration: const InputDecoration(
                      labelText: 'Roll Number',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your roll number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _yearController,
                    decoration: const InputDecoration(
                      labelText: 'Year (1-4)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your year';
                      }
                      final year = int.tryParse(value);
                      if (year == null || year < 1 || year > 4) {
                        return 'Please enter a valid year (1-4)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _semesterController,
                    decoration: const InputDecoration(
                      labelText: 'Semester (1-8)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your semester';
                      }
                      final sem = int.tryParse(value);
                      if (sem == null || sem < 1 || sem > 8) {
                        return 'Please enter a valid semester (1-8)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _sectionController,
                    decoration: const InputDecoration(
                      labelText: 'Section',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your section';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedHostelId,
                    decoration: const InputDecoration(
                      labelText: 'Hostel',
                      border: OutlineInputBorder(),
                    ),
                    items: _hostels.map((hostel) {
                      return DropdownMenuItem<String>(
                        value: hostel['id'],
                        child: Text(hostel['hostel_name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedHostelId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select your hostel';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // NEW: Mentor Selection Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedMentorId,
                    decoration: const InputDecoration(
                      labelText: 'Select Mentor',
                      border: OutlineInputBorder(),
                      helperText: 'Choose your faculty mentor',
                    ),
                    items: _mentors.map((mentor) {
                      return DropdownMenuItem<String>(
                        value: mentor['id'],
                        child: Text(
                          '${mentor['full_name']} (${mentor['department']})',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedMentorId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select your mentor';
                      }
                      return null;
                    },
                  ),
                ],

                if (widget.role == 'faculty') ...[
                  TextFormField(
                    controller: _facultyIdController,
                    decoration: const InputDecoration(
                      labelText: 'Faculty ID',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your faculty ID';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _departmentController,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your department';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _sectionController,
                    decoration: const InputDecoration(
                      labelText: 'Assigned Section (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // NEW: Optional hostel selection for faculty
                  DropdownButtonFormField<String>(
                    value: _selectedHostelId,
                    decoration: const InputDecoration(
                      labelText:
                          'Assigned Hostel (Optional - as Superintendent)',
                      border: OutlineInputBorder(),
                      helperText: 'Leave blank if not a hostel superintendent',
                    ),
                    items: _hostels.map((hostel) {
                      return DropdownMenuItem<String>(
                        value: hostel['id'],
                        child: Text(hostel['hostel_name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedHostelId = value);
                    },
                  ),
                ],

                if (widget.role == 'warden') ...[
                  TextFormField(
                    controller: _wardenIdController,
                    decoration: const InputDecoration(
                      labelText: 'Warden ID',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your warden ID';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedHostelId,
                    decoration: const InputDecoration(
                      labelText: 'Assigned Hostel',
                      border: OutlineInputBorder(),
                    ),
                    items: _hostels.map((hostel) {
                      return DropdownMenuItem<String>(
                        value: hostel['id'],
                        child: Text(hostel['hostel_name']),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedHostelId = value);
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select your assigned hostel';
                      }
                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Complete Profile',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _yearController.dispose();
    _semesterController.dispose();
    _sectionController.dispose();
    _departmentController.dispose();
    _facultyIdController.dispose();
    _wardenIdController.dispose();
    super.dispose();
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _animation,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green, Colors.teal],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 100, color: Colors.white),
                SizedBox(height: 20),
                Text(
                  'KIIT ASSIST',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 20),
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Authentication Service
class AuthService {
  static Future<Map<String, dynamic>> signIn(
    String email,
    String password,
  ) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return {'success': true, 'message': 'Login successful'};
      } else {
        return {'success': false, 'message': 'Login failed'};
      }
    } on AuthException catch (e) {
      String message = 'Authentication error';
      switch (e.message.toLowerCase()) {
        case 'invalid login credentials':
          message = 'Invalid email or password';
          break;
        case 'email not confirmed':
          message = 'Please confirm your email first';
          break;
        default:
          message = e.message;
      }
      return {'success': false, 'message': message};
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  static Future<Map<String, dynamic>> signUp(
    String email,
    String password,
  ) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        return {
          'success': true,
          'message':
              'Registration successful. Please check your email for verification.',
        };
      } else {
        return {'success': false, 'message': 'Registration failed'};
      }
    } on AuthException catch (e) {
      return {'success': false, 'message': e.message};
    } catch (e) {
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  static Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  static User? getCurrentUser() {
    return supabase.auth.currentUser;
  }

  static bool isUserSignedIn() {
    return supabase.auth.currentSession != null;
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSignUp = false;

  bool _isValidKiitEmail(String email) {
    return RegExp(r'@kiit\.ac\.in$').hasMatch(email);
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    // Check if this is a faculty email (for sign-up)
    if (_isSignUp && OTPService.validateEmail(_emailController.text.trim())) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FacultyOTPRegistrationScreen(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          ),
        ),
      );
      return;
    }

    // NEW: Location check for login (not sign-up)
    if (!_isSignUp) {
      setState(() => _isLoading = true);

      final position = await LocationService.getCurrentLocation();

      if (position == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location access required. Please enable location services.',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }

      bool isInBoundary = LocationService.isInKiitTownship(position);

      if (!isInBoundary) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You cannot log in since you\'re not in KIIT Township',
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> result;

      if (_isSignUp) {
        result = await AuthService.signUp(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        result = await AuthService.signIn(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      }

      if (mounted) {
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: result['success'] ? Colors.green : Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );

        if (_isSignUp && result['success']) {
          _emailController.clear();
          _passwordController.clear();
          setState(() => _isSignUp = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep existing UI, just update the submit handler
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green, Colors.teal],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxWidth: 380, minWidth: 300),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isSignUp ? 'SIGN UP' : 'LOGIN',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          color: Colors.green,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailController,
                        style: const TextStyle(fontSize: 16),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          hintText: 'Enter your KIIT Mail ID',
                          hintStyle: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.green,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!_isValidKiitEmail(value)) {
                            return 'Please enter a valid KIIT email (@kiit.ac.in)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        style: const TextStyle(fontSize: 16),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleSubmit(),
                        decoration: InputDecoration(
                          hintText: 'Enter your Password',
                          hintStyle: TextStyle(color: Colors.grey[600]),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Colors.green,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (_isSignUp && value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 2,
                          ),
                          onPressed: _isLoading
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();
                                  _handleSubmit();
                                },
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  _isSignUp ? 'SIGN UP' : 'LOGIN',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isSignUp
                                ? 'Already have an account? '
                                : 'Don\'t have an account? ',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() => _isSignUp = !_isSignUp);
                              _formKey.currentState?.reset();
                            },
                            child: Text(
                              _isSignUp ? 'Login' : 'Sign Up',
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FacultyOTPRegistrationScreen extends StatefulWidget {
  final String email;
  final String password;

  const FacultyOTPRegistrationScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  State<FacultyOTPRegistrationScreen> createState() =>
      _FacultyOTPRegistrationScreenState();
}

class _FacultyOTPRegistrationScreenState
    extends State<FacultyOTPRegistrationScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _otpSent = false;
  bool isWarden = false; // Toggle for Faculty/Warden selection
  Timer? _countdownTimer;
  int _remainingSeconds = 300; // 5 minutes

  @override
  void dispose() {
    _otpController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _remainingSeconds = 300;
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _sendOTP() async {
    setState(() => _isLoading = true);

    try {
      final success = await OTPService.sendOTP(widget.email);

      if (mounted) {
        setState(() => _isLoading = false);

        if (success) {
          setState(() => _otpSent = true);
          _startCountdown();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '✅ OTP sent to ${widget.email}\nCheck your inbox!',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '❌ Failed to send OTP. Please try again.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Network error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> verifyAndRegister() async {
    final otp = _otpController.text.trim();

    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a 4-digit OTP'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_remainingSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP has expired. Please request a new one.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    if (OTPService.verifyOTP(widget.email, otp)) {
      // OTP verified, proceed with registration
      try {
        final result = await AuthService.signUp(widget.email, widget.password);

        if (result['success']) {
          // Wait for user to be available and set role BEFORE any navigation
          final user = supabase.auth.currentUser;
          if (user != null) {
            // Set role based on isWarden toggle (faculty or warden)
            final role = isWarden ? 'warden' : 'faculty';
            await supabase
                .from('users')
                .update({'role': role})
                .eq('id', user.id);

            int attempts = 0;
            while (attempts < 10) {
              final userCheck = await supabase
                  .from('users')
                  .select('role')
                  .eq('id', user.id)
                  .single();

              if (userCheck['role'] == role) {
                break; // Role successfully updated
              }

              await Future.delayed(const Duration(milliseconds: 200));
              attempts++;
            }

            OTPService.clearOTP();
            _countdownTimer?.cancel();

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${isWarden ? "Warden" : "Faculty"} registration successful! Please complete your profile.',
                  ),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 3),
                ),
              );

              // Navigate back to login screen
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          }
        } else {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid or expired OTP. Please try again.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isWarden ? 'Warden Registration' : 'Faculty Registration'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.green.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.email_outlined,
                        size: 64,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Center(
                    child: Text(
                      'Email Verification',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Registering with:',
                      style: TextStyle(color: Colors.grey[600], fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Text(
                        widget.email,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // NEW: Faculty/Warden Toggle
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'Select Registration Type',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isWarden = false;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: !isWarden
                                            ? Colors.green
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Faculty',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: !isWarden
                                                ? Colors.white
                                                : Colors.black54,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isWarden = true;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isWarden
                                            ? Colors.green
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Warden',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isWarden
                                                ? Colors.white
                                                : Colors.black54,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isWarden
                                ? 'Registering as a hostel warden'
                                : 'Registering as a faculty member',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  if (!_otpSent) ...[
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.security,
                              size: 48,
                              color: Colors.green.shade600,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'We need to verify your ${isWarden ? "warden" : "faculty"} email address before completing registration.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _sendOTP,
                                icon: _isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.send),
                                label: Text(
                                  _isLoading ? 'Sending...' : 'Send OTP',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green.shade600,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'OTP Sent Successfully!',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Enter the 4-digit code sent to your email:',
                              style: TextStyle(fontSize: 15),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 16,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: '○ ○ ○ ○',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(width: 2),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.green,
                                    width: 2,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _remainingSeconds > 60
                                    ? Colors.blue.shade50
                                    : Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _remainingSeconds > 60
                                      ? Colors.blue.shade200
                                      : Colors.orange.shade300,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.timer,
                                    color: _remainingSeconds > 60
                                        ? Colors.blue.shade700
                                        : Colors.orange.shade700,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Expires in: ${_formatTime(_remainingSeconds)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _remainingSeconds > 60
                                          ? Colors.blue.shade900
                                          : Colors.orange.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : verifyAndRegister,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Verify & Complete Registration',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: TextButton.icon(
                                onPressed: _remainingSeconds <= 0
                                    ? _sendOTP
                                    : null,
                                icon: const Icon(Icons.refresh),
                                label: Text(
                                  _remainingSeconds > 0
                                      ? 'Resend in ${_formatTime(_remainingSeconds)}'
                                      : 'Resend OTP',
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: _remainingSeconds > 0
                                      ? Colors.grey
                                      : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                  Card(
                    color: Colors.yellow.shade50,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.yellow.shade700),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.yellow.shade900,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Important Notes:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.yellow.shade900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildInfoPoint('OTP is valid for 5 minutes'),
                          _buildInfoPoint('Check your spam/junk folder'),
                          _buildInfoPoint('Never share your OTP with anyone'),
                          _buildInfoPoint('Request new OTP if expired'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              color: Colors.yellow.shade900,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.yellow.shade900, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// NEW: Anonymous Portal Screen
class AnonymousPortalScreen extends StatefulWidget {
  const AnonymousPortalScreen({super.key});

  @override
  State<AnonymousPortalScreen> createState() => _AnonymousPortalScreenState();
}

class _AnonymousPortalScreenState extends State<AnonymousPortalScreen> {
  final TextEditingController _tokenController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _accessComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await supabase
          .from('complaints')
          .select('*, students(*)')
          .eq('access_token', _tokenController.text.trim())
          .maybeSingle();

      setState(() => _isLoading = false);

      if (response != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                ComplaintDetailsScreen(complaint: response, isAnonymous: true),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid access token. Please check and try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error accessing complaint: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Anonymous Portal'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your anonymous access token to view your complaint.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _tokenController,
                decoration: const InputDecoration(
                  labelText: 'Access Token',
                  border: OutlineInputBorder(),
                  hintText: 'Paste your access token here',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your access token';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _accessComplaint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Access Complaint'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }
}

// Dashboard Base Class
abstract class DashboardScreenBase extends StatefulWidget {
  const DashboardScreenBase({super.key});
}

abstract class DashboardScreenBaseState<T extends DashboardScreenBase>
    extends State<T> {
  int _selectedIndex = 0;
  // ignore: unused_field
  String _userRole = '';
  // ignore: unused_field
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      try {
        final response = await supabase
            .from('users')
            .select()
            .eq('id', user.id)
            .single();

        setState(() {
          _userData = response;
          _userRole = response['role'] ?? '';
        });
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  Widget buildAppBar(String title) {
    return AppBar(
      title: Text(title),
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () async {
            await AuthService.signOut();
          },
        ),
      ],
    );
  }

  Widget buildBottomNavBar(List<BottomNavigationBarItem> items) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) => setState(() => _selectedIndex = index),
      backgroundColor: Colors.green,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
      items: items,
    );
  }

  List<Widget> getScreens();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(getTitle()) as PreferredSizeWidget,
      body: IndexedStack(index: _selectedIndex, children: getScreens()),
      bottomNavigationBar: buildBottomNavBar(getBottomNavItems()),
    );
  }

  String getTitle();
  List<BottomNavigationBarItem> getBottomNavItems();
}

// Student Dashboard
class StudentDashboard extends DashboardScreenBase {
  const StudentDashboard({super.key});

  @override
  StudentDashboardState createState() => StudentDashboardState();
}

class StudentDashboardState extends DashboardScreenBaseState<StudentDashboard> {
  @override
  String getTitle() => 'Student Dashboard';

  @override
  List<BottomNavigationBarItem> getBottomNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(
        icon: Icon(Icons.add_box),
        label: 'File Complaint',
      ),
      BottomNavigationBarItem(icon: Icon(Icons.list), label: 'My Complaints'),
      BottomNavigationBarItem(
        icon: Icon(Icons.campaign),
        label: 'Announcements',
      ), // NEW
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
    ];
  }

  @override
  List<Widget> getScreens() {
    return [
      const StudentHomeScreen(),
      const FileComplaintScreen(),
      const StudentComplaintsScreen(),
      const StudentAnnouncementsScreen(), // NEW
      const StudentProfileScreen(),
    ];
  }
}

// Faculty Dashboard
class FacultyDashboard extends DashboardScreenBase {
  const FacultyDashboard({super.key});

  @override
  FacultyDashboardState createState() => FacultyDashboardState();
}

class FacultyDashboardState extends DashboardScreenBaseState<FacultyDashboard> {
  @override
  String getTitle() => 'Faculty Dashboard';

  @override
  List<BottomNavigationBarItem> getBottomNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Assigned'),
      BottomNavigationBarItem(
        icon: Icon(Icons.check_circle),
        label: 'Resolved',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.campaign),
        label: 'Announcements',
      ),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
    ];
  }

  @override
  List<Widget> getScreens() {
    return [
      const FacultyHomeScreen(),
      const FacultyAssignedComplaintsScreen(),
      const FacultyResolvedComplaintsScreen(),
      const FacultyAnnouncementsScreen(),
      const FacultyProfileScreen(),
    ];
  }
}

// Warden Dashboard
class WardenDashboard extends DashboardScreenBase {
  const WardenDashboard({super.key});

  @override
  WardenDashboardState createState() => WardenDashboardState();
}

class WardenDashboardState extends DashboardScreenBaseState<WardenDashboard> {
  @override
  String getTitle() => 'Warden Dashboard';

  @override
  List<BottomNavigationBarItem> getBottomNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(
        icon: Icon(Icons.assignment),
        label: 'Hostel Complaints',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.check_circle),
        label: 'Resolved',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.campaign),
        label: 'Announcements',
      ),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
    ];
  }

  @override
  List<Widget> getScreens() {
    return [
      const WardenHomeScreen(),
      const WardenHostelComplaintsScreen(),
      const WardenResolvedComplaintsScreen(),
      const WardenAnnouncementsScreen(),
      const WardenProfileScreen(),
    ];
  }
}

// NEW: Enhanced Student Home Screen with Statistics
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  Map<String, dynamic>? _studentData;
  Map<String, int> _stats = {};
  bool _isLoading = true;
  // Location tracking
  StreamSubscription<Position>? _locationSubscription;
  bool _hasShownLogoutDialog = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startLocationMonitoring(); // START location monitoring
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel(); // CLEANUP
    super.dispose();
  }

  // Monitor location
  void _startLocationMonitoring() async {
    final hasPermission = await LocationService.checkLocationPermission();
    if (!hasPermission) return;

    _locationSubscription = LocationService.getLocationStream().listen((
      position,
    ) {
      bool isInBoundary = LocationService.isInKiitTownship(position);

      if (!isInBoundary && !_hasShownLogoutDialog) {
        _hasShownLogoutDialog = true;
        _showLogoutDialog();
      }
    });
  }

  // Logout dialog
  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Logged Out'),
        content: const Text(
          'You\'ve been logged out because you\'re not in KIIT Township.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService.signOut();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Load student profile
      final studentProfile = await supabase
          .from('students')
          .select('*, hostels(hostel_name)')
          .eq('id', user.id)
          .single();

      // Load complaint statistics
      final openComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('student_id', user.id)
          .not('status', 'in', '("Resolved","Closed")');

      final resolvedComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('student_id', user.id)
          .inFilter('status', ['Resolved', 'Closed']);

      setState(() {
        _studentData = studentProfile;
        _stats = {
          'open': openComplaints.length,
          'resolved': resolvedComplaints.length,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading student data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${_studentData?['full_name'] ?? 'Student'}!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Open Complaints',
                      count: _stats['open'] ?? 0,
                      icon: Icons.assignment,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Resolved Complaints',
                      count: _stats['resolved'] ?? 0,
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Profile Summary Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Roll Number: ${_studentData?['roll_number'] ?? 'N/A'}',
                      ),
                      Text('Year: ${_studentData?['year'] ?? 'N/A'}'),
                      Text('Section: ${_studentData?['section'] ?? 'N/A'}'),
                      Text(
                        'Hostel: ${_studentData?['hostels']?['hostel_name'] ?? 'N/A'}',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Quick Actions
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to file complaint tab
                    final dashboard = context
                        .findAncestorStateOfType<StudentDashboardState>();
                    dashboard?.setState(() {
                      dashboard._selectedIndex = 1;
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('File New Complaint'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Navigate to complaints tab
                    final dashboard = context
                        .findAncestorStateOfType<StudentDashboardState>();
                    dashboard?.setState(() {
                      dashboard._selectedIndex = 2;
                    });
                  },
                  icon: const Icon(Icons.list),
                  label: const Text('View My Complaints'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced File Complaint Screen with Anonymous Option
class FileComplaintScreen extends StatefulWidget {
  const FileComplaintScreen({super.key});

  @override
  FileComplaintScreenState createState() => FileComplaintScreenState();
}

class FileComplaintScreenState extends State<FileComplaintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  String _complaintType = 'Academic';
  bool _isLoading = false;
  // bool _isAnonymous = false;
  List<File> _attachments = [];

  // NEW: Assignment fields
  String _assignmentType = 'Mentor'; // Mentor/Warden/Superintendent
  List<Map<String, dynamic>> _assignees = [];
  String? _selectedAssigneeId;
  Map<String, dynamic>? _studentData;

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final studentProfile = await supabase
          .from('students')
          .select('*, hostels(id, hostel_name)')
          .eq('id', user.id)
          .single();

      setState(() {
        _studentData = studentProfile;
      });

      await _loadAssignees();
    } catch (e) {
      print('Error loading student data: $e');
    }
  }

  Future<void> _loadAssignees() async {
    if (_studentData == null) return;

    try {
      List<Map<String, dynamic>> assignees = [];

      switch (_assignmentType) {
        case 'Mentor':
          // Get mentor (n:1 relationship - already assigned)
          if (_studentData!['mentor_id'] != null) {
            final mentor = await supabase
                .from('faculty')
                .select('id, full_name, department')
                .eq('id', _studentData!['mentor_id'])
                .single();
            assignees = [mentor];
            _selectedAssigneeId = mentor['id'];
          }
          break;

        case 'Warden':
          // Get all wardens for student's hostel
          if (_studentData!['hostel_id'] != null) {
            final wardens = await supabase
                .from('wardens')
                .select('id, full_name, warden_id')
                .eq('assigned_hostel_id', _studentData!['hostel_id']);
            assignees = List<Map<String, dynamic>>.from(wardens);
          }
          break;

        case 'Superintendent':
          // Get superintendent for student's hostel
          if (_studentData!['hostels'] != null &&
              _studentData!['hostels']['id'] != null) {
            // First get the hostel with superintendent ID
            final hostel = await supabase
                .from('hostels')
                .select('superintendent_id')
                .eq('id', _studentData!['hostels']['id'])
                .single();

            if (hostel['superintendent_id'] != null) {
              // Then fetch the faculty details separately
              final superintendent = await supabase
                  .from('faculty')
                  .select('id, full_name, department')
                  .eq('id', hostel['superintendent_id'])
                  .single();

              assignees = [superintendent];
              _selectedAssigneeId = superintendent['id'];
            }
          }
          break;
      }

      setState(() {
        _assignees = assignees;
        if (assignees.isEmpty) {
          _selectedAssigneeId = null;
        } else if (_assignmentType == 'Mentor' ||
            _assignmentType == 'Superintendent') {
          _selectedAssigneeId = assignees.first['id'];
        }
      });
    } catch (e) {
      print('Error loading assignees: $e');
    }
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        _attachments = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  Future<void> submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate assignee selection for warden assignments
    if (_assignmentType == 'Warden' && _selectedAssigneeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a warden'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final complaintData = {
        'complaint_type': _complaintType,
        'title': _titleController.text.trim(),
        'details': _detailsController.text.trim(),
        'status': 'Pending',
        'student_id': user.id,
      };

      // Assignment logic
      switch (_assignmentType) {
        case 'Mentor':
          complaintData['assigned_to_faculty_id'] = _selectedAssigneeId!;
          break;
        case 'Warden':
          complaintData['assigned_to_warden_id'] = _selectedAssigneeId!;
          break;
        case 'Superintendent':
          complaintData['assigned_to_faculty_id'] = _selectedAssigneeId!;
          break;
      }

      final complaintResponse = await supabase
          .from('complaints')
          .insert(complaintData)
          .select()
          .single();

      // Upload attachments if any
      for (File file in _attachments) {
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
        await supabase.storage
            .from('complaint-attachments')
            .upload(fileName, file);

        final fileUrl = supabase.storage
            .from('complaint-attachments')
            .getPublicUrl(fileName);

        await supabase.from('complaint_attachments').insert({
          'complaint_id': complaintResponse['id'],
          'file_url': fileUrl,
          'file_name': file.path.split('/').last,
        });
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Complaint submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        _titleController.clear();
        _detailsController.clear();
        setState(() {
          _attachments.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error submitting complaint: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'File a Complaint',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // Assignment Type Selection
              const Text(
                'Send To:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'Mentor',
                    label: Text('Mentor'),
                    icon: Icon(Icons.person),
                  ),
                  ButtonSegment(
                    value: 'Warden',
                    label: Text('Warden'),
                    icon: Icon(Icons.home),
                  ),
                  ButtonSegment(
                    value: 'Superintendent',
                    label: Text('Super'),
                    icon: Icon(Icons.admin_panel_settings),
                  ),
                ],
                selected: {_assignmentType},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _assignmentType = newSelection.first;
                    _selectedAssigneeId = null;
                    _assignees.clear();
                  });
                  _loadAssignees();
                },
              ),
              const SizedBox(height: 16),

              // Assignee Information/Selection
              if (_assignmentType == 'Mentor') ...[
                Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _assignees.isNotEmpty
                                ? 'Assigned to: ${_assignees.first['full_name']} (${_assignees.first['department']})'
                                : 'Loading mentor information...',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (_assignmentType == 'Superintendent') ...[
                Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _assignees.isNotEmpty
                                ? 'Assigned to: ${_assignees.first['full_name']} (Superintendent)'
                                : 'Loading superintendent information...',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else if (_assignmentType == 'Warden') ...[
                if (_assignees.isEmpty)
                  Card(
                    color: Colors.orange[50],
                    child: const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Text('Loading wardens...'),
                        ],
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    value: _selectedAssigneeId,
                    decoration: const InputDecoration(
                      labelText: 'Select Warden',
                      border: OutlineInputBorder(),
                      helperText: 'Choose a warden from your hostel',
                    ),
                    items: _assignees.map((warden) {
                      return DropdownMenuItem<String>(
                        value: warden['id'],
                        child: Text(
                          '${warden['full_name']} (ID: ${warden['warden_id']})',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedAssigneeId = value);
                    },
                    validator: (value) {
                      if (_assignees.isEmpty) {
                        return 'No wardens available for your hostel';
                      }
                      if (value == null) {
                        return 'Please select a warden';
                      }
                      return null;
                    },
                  ),
              ],
              const SizedBox(height: 16),

              // Complaint Type
              DropdownButtonFormField<String>(
                value: _complaintType,
                decoration: const InputDecoration(
                  labelText: 'Complaint Type',
                  border: OutlineInputBorder(),
                ),
                items: ['Academic', 'Hostel', 'Other']
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _complaintType = value!),
              ),
              const SizedBox(height: 16),

              // Complaint Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Complaint Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Complaint Details
              TextFormField(
                controller: _detailsController,
                decoration: const InputDecoration(
                  labelText: 'Complaint Details',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter complaint details';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // File Attachments
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickFiles,
                    icon: const Icon(Icons.attach_file),
                    label: const Text('Attach Files'),
                  ),
                  const SizedBox(width: 10),
                  Text('${_attachments.length} file(s) selected'),
                ],
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : submitComplaint,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Complaint'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentComplaintsScreen extends StatefulWidget {
  const StudentComplaintsScreen({super.key});

  @override
  StudentComplaintsScreenState createState() => StudentComplaintsScreenState();
}

class StudentComplaintsScreenState extends State<StudentComplaintsScreen> {
  List<Map<String, dynamic>> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('complaints')
          .select()
          .eq('student_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        _complaints = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading complaints: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadComplaints,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'My Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadComplaints,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _complaints.isEmpty
                  ? const Center(child: Text('No complaints found'))
                  : ListView.builder(
                      itemCount: _complaints.length,
                      itemBuilder: (context, index) {
                        final complaint = _complaints[index];
                        return StudentComplaintCard(
                          complaint: complaint,
                          onRefresh:
                              _loadComplaints, // ADDED: Pass refresh callback
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentComplaintCard extends StatelessWidget {
  final Map<String, dynamic> complaint;
  final VoidCallback? onRefresh; // ADDED

  const StudentComplaintCard({
    super.key,
    required this.complaint,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    complaint['title'] ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(complaint['status']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    complaint['status'] ?? 'Pending',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Type: ${complaint['complaint_type']}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              complaint['details'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filed: ${_formatDate(complaint['created_at'])}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                TextButton(
                  onPressed: () async {
                    // CHANGED: Wait for result
                    final result = await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            ComplaintDetailsScreen(complaint: complaint),
                      ),
                    );

                    if (result == true && onRefresh != null) {
                      onRefresh!(); // Refresh parent list
                    }
                  },
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'closed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      // Parse UTC and convert to IST (+5:30)
      final utcDate = DateTime.parse(dateString).toUtc();
      final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
      return '${istDate.day}/${istDate.month}/${istDate.year} ${istDate.hour.toString().padLeft(2, '0')}:${istDate.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Invalid date';
    }
  }
}

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  Map<String, dynamic>? _studentData;
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _sectionController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  Future<void> _loadStudentProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('students')
          .select('*, hostels(hostel_name)')
          .eq('id', user.id)
          .single();

      setState(() {
        _studentData = profile;
        _nameController.text = profile['full_name'] ?? '';
        _sectionController.text = profile['section'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    }
  }

  Future<void> _updateProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      setState(() => _isLoading = true);

      // Update both tables
      await supabase
          .from('users')
          .update({'full_name': _nameController.text.trim()})
          .eq('id', user.id);

      await supabase
          .from('students')
          .update({
            'full_name': _nameController.text.trim(),
            'section': _sectionController.text.trim(),
          })
          .eq('id', user.id);

      setState(() {
        _isEditing = false;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadStudentProfile();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing)
                    Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _sectionController,
                          decoration: const InputDecoration(
                            labelText: 'Section',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _updateProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Save Changes'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => _isEditing = false),
                                child: const Text('Cancel'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildInfoRow('Name', _studentData?['full_name']),
                        _buildInfoRow(
                          'Roll Number',
                          _studentData?['roll_number']?.toString(),
                        ),
                        _buildInfoRow(
                          'Year',
                          _studentData?['year']?.toString(),
                        ),
                        _buildInfoRow(
                          'Semester',
                          _studentData?['semester']?.toString(),
                        ),
                        _buildInfoRow('Section', _studentData?['section']),
                        _buildInfoRow(
                          'Hostel',
                          _studentData?['hostels']?['hostel_name'],
                        ),
                        _buildInfoRow(
                          'Email',
                          supabase.auth.currentUser?.email,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _isEditing = true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Edit Profile'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await AuthService.signOut();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Sign Out'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value ?? 'Not set')),
        ],
      ),
    );
  }
}

// NEW: Enhanced Faculty Home Screen with Statistics
class FacultyHomeScreen extends StatefulWidget {
  const FacultyHomeScreen({super.key});

  @override
  State<FacultyHomeScreen> createState() => _FacultyHomeScreenState();
}

class _FacultyHomeScreenState extends State<FacultyHomeScreen> {
  Map<String, dynamic>? _facultyData;
  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _recentComplaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Load faculty profile
      final facultyProfile = await supabase
          .from('faculty')
          .select()
          .eq('id', user.id)
          .single();

      // Load complaint statistics
      final pendingComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('assigned_to_faculty_id', user.id)
          .eq('status', 'Pending');

      final activeComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('assigned_to_faculty_id', user.id)
          .eq('status', 'In Progress');

      // Load recent complaints
      final recentComplaintsResponse = await supabase
          .from('complaints')
          .select('*, students(full_name, roll_number)')
          .eq('assigned_to_faculty_id', user.id)
          .not('status', 'in', '("Resolved","Closed")')
          .order('created_at', ascending: false)
          .limit(5);

      setState(() {
        _facultyData = facultyProfile;
        _stats = {
          'pending': pendingComplaints.length,
          'active': activeComplaints.length,
        };
        _recentComplaints = List<Map<String, dynamic>>.from(
          recentComplaintsResponse,
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading faculty data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${_facultyData?['full_name'] ?? 'Faculty'}!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Pending',
                      count: _stats['pending'] ?? 0,
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: 'In Progress',
                      count: _stats['active'] ?? 0,
                      icon: Icons.work,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ✅ NEW: Create Announcement Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final needsRefresh = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateAnnouncementScreen(),
                      ),
                    );

                    if (needsRefresh == true && mounted) {
                      _loadData(); // Refresh if needed
                    }
                  },
                  icon: const Icon(Icons.campaign),
                  label: const Text('Create Announcement'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Recent Complaints
              const Text(
                'Recent Complaints',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (_recentComplaints.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No recent complaints assigned to you.'),
                  ),
                )
              else
                ..._recentComplaints.map(
                  (complaint) => _buildComplaintTile(complaint),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintTile(Map<String, dynamic> complaint) {
    final isAnonymous = complaint['access_token'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: isAnonymous
            ? const Icon(Icons.visibility_off, color: Colors.orange)
            : null,
        title: Text(
          complaint['title'] ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          isAnonymous
              ? 'Anonymous Student'
              : 'From: ${complaint['students']?['full_name'] ?? 'Unknown'} (${complaint['students']?['roll_number'] ?? 'N/A'})',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(complaint['status']),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            complaint['status'] ?? 'Pending',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        onTap: () async {
          final needsRefresh = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  AdminComplaintDetailsScreen(complaint: complaint),
            ),
          );

          if (needsRefresh == true && mounted) {
            _loadData();
          }
        },
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}

class FacultyAssignedComplaintsScreen extends StatefulWidget {
  const FacultyAssignedComplaintsScreen({super.key});

  @override
  FacultyAssignedComplaintsScreenState createState() =>
      FacultyAssignedComplaintsScreenState();
}

class FacultyAssignedComplaintsScreenState
    extends State<FacultyAssignedComplaintsScreen> {
  List<Map<String, dynamic>> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAssignedComplaints();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAssignedComplaints();
  }

  Future<void> _loadAssignedComplaints() async {
    setState(() => _isLoading = true); // ADDED: Show loading on refresh

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('complaints')
          .select('*, students!inner(*)')
          .eq('assigned_to_faculty_id', user.id)
          .neq('status', 'Resolved')
          .neq('status', 'Closed')
          .order('created_at', ascending: false);

      setState(() {
        _complaints = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading complaints: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      // ADDED: Pull-to-refresh
      onRefresh: _loadAssignedComplaints,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Assigned Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadAssignedComplaints,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _complaints.isEmpty
                  ? const Center(child: Text('No assigned complaints'))
                  : ListView.builder(
                      itemCount: _complaints.length,
                      itemBuilder: (context, index) {
                        final complaint = _complaints[index];
                        return FacultyComplaintCard(
                          complaint: complaint,
                          onTap: () async {
                            // CHANGED: Wait for result and refresh if needed
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    AdminComplaintDetailsScreen(
                                      complaint: complaint,
                                    ),
                              ),
                            );

                            if (result == true) {
                              _loadAssignedComplaints(); // Refresh list
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class FacultyResolvedComplaintsScreen extends StatefulWidget {
  const FacultyResolvedComplaintsScreen({super.key});

  @override
  FacultyResolvedComplaintsScreenState createState() =>
      FacultyResolvedComplaintsScreenState();
}

class FacultyResolvedComplaintsScreenState
    extends State<FacultyResolvedComplaintsScreen> {
  List<Map<String, dynamic>> complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadResolvedComplaints();
  }

  // ADD THIS: Auto-refresh when page is visited
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadResolvedComplaints();
  }

  Future<void> loadResolvedComplaints() async {
    setState(() {
      isLoading = true; // Show loading on refresh
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('complaints')
          .select(
            '*, students(id, full_name, roll_number, year, semester, section)',
          )
          .eq('assigned_to_faculty_id', user.id)
          .inFilter('status', ['Resolved', 'Closed'])
          .order('updated_at', ascending: false);

      setState(() {
        complaints = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      // Pull-to-refresh
      onRefresh: loadResolvedComplaints,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resolved Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  // Manual refresh button
                  icon: const Icon(Icons.refresh),
                  onPressed: loadResolvedComplaints,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: complaints.isEmpty
                  ? const Center(child: Text('No resolved complaints'))
                  : ListView.builder(
                      itemCount: complaints.length,
                      itemBuilder: (context, idx) {
                        final complaint = complaints[idx];
                        return FacultyComplaintCard(
                          complaint: complaint,
                          isReadOnly: true,
                          onTap: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    AdminComplaintDetailsScreen(
                                      complaint: complaint,
                                      isReadOnly: true,
                                    ),
                              ),
                            );
                            if (result == true) {
                              loadResolvedComplaints();
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Faculty Announcements Screen - Shows announcements created by this faculty
class FacultyAnnouncementsScreen extends StatefulWidget {
  const FacultyAnnouncementsScreen({super.key});

  @override
  State<FacultyAnnouncementsScreen> createState() =>
      _FacultyAnnouncementsScreenState();
}

class _FacultyAnnouncementsScreenState
    extends State<FacultyAnnouncementsScreen> {
  List<Map<String, dynamic>> announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('academic_announcements')
          .select()
          .eq('author_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        announcements = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading announcements: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnnouncements,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'My Announcements',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: _loadAnnouncements,
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const CreateAnnouncementScreen(),
                                  ),
                                );
                                if (result == true) _loadAnnouncements();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: announcements.isEmpty
                          ? const Center(
                              child: Text('No announcements created yet'),
                            )
                          : ListView.builder(
                              itemCount: announcements.length,
                              itemBuilder: (context, index) {
                                final announcement = announcements[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          announcement['title'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          announcement['content'] ?? '',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Posted: ${formatDate(announcement['created_at'])}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class FacultyComplaintCard extends StatelessWidget {
  final Map<String, dynamic> complaint;
  final VoidCallback? onTap;
  final bool isReadOnly;

  const FacultyComplaintCard({
    super.key,
    required this.complaint,
    this.onTap,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    // Check if complaint is anonymous
    final isAnonymous = complaint['access_token'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      complaint['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor(complaint['status']),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      complaint['status'] ?? 'Pending',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Show "Anonymous" instead of student details if anonymous
              if (isAnonymous) ...[
                const Row(
                  children: [
                    Icon(Icons.visibility_off, size: 16, color: Colors.orange),
                    SizedBox(width: 4),
                    Text(
                      'Anonymous Student',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  'Student: ${complaint['students']?['full_name'] ?? 'Unknown'}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Roll: ${complaint['students']?['roll_number'] ?? 'N/A'}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],

              Text(
                'Type: ${complaint['complaint_type']}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                complaint['details'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filed: ${formatDate(complaint['created_at'])}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  if (!isReadOnly)
                    const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'closed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}

class FacultyProfileScreen extends StatefulWidget {
  const FacultyProfileScreen({super.key});

  @override
  State<FacultyProfileScreen> createState() => _FacultyProfileScreenState();
}

class _FacultyProfileScreenState extends State<FacultyProfileScreen> {
  Map<String, dynamic>? _facultyData;
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _departmentController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFacultyProfile();
  }

  Future<void> _loadFacultyProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('faculty')
          .select()
          .eq('id', user.id)
          .single();

      setState(() {
        _facultyData = profile;
        _nameController.text = profile['full_name'] ?? '';
        _departmentController.text = profile['department'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    }
  }

  Future<void> _updateProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      setState(() => _isLoading = true);

      // Update both tables
      await supabase
          .from('users')
          .update({'full_name': _nameController.text.trim()})
          .eq('id', user.id);

      await supabase
          .from('faculty')
          .update({
            'full_name': _nameController.text.trim(),
            'department': _departmentController.text.trim(),
          })
          .eq('id', user.id);

      setState(() {
        _isEditing = false;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadFacultyProfile();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Faculty Profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing)
                    Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _departmentController,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _updateProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Save Changes'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => _isEditing = false),
                                child: const Text('Cancel'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildInfoRow('Name', _facultyData?['full_name']),
                        _buildInfoRow(
                          'Faculty ID',
                          _facultyData?['faculty_id'],
                        ),
                        _buildInfoRow(
                          'Department',
                          _facultyData?['department'],
                        ),
                        _buildInfoRow(
                          'Assigned Section',
                          _facultyData?['assigned_section'],
                        ),
                        _buildInfoRow(
                          'Email',
                          supabase.auth.currentUser?.email,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _isEditing = true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Edit Profile'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await AuthService.signOut();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Sign Out'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value ?? 'Not set')),
        ],
      ),
    );
  }
}

// FIXED: Enhanced Warden Home Screen with Statistics (Fixed Database Queries)
class WardenHomeScreen extends StatefulWidget {
  const WardenHomeScreen({super.key});

  @override
  State<WardenHomeScreen> createState() => _WardenHomeScreenState();
}

class _WardenHomeScreenState extends State<WardenHomeScreen> {
  Map<String, dynamic>? _wardenData;
  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _recentComplaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Load warden profile
      final wardenProfile = await supabase
          .from('wardens')
          .select('*, hostels(hostel_name)')
          .eq('id', user.id)
          .single();

      // Load complaint statistics with correct column name
      final pendingComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('assigned_to_warden_id', user.id)
          .eq('status', 'Pending');

      final activeComplaints = await supabase
          .from('complaints')
          .select('id')
          .eq('assigned_to_warden_id', user.id)
          .eq('status', 'In Progress');

      // Load recent complaints with correct column name
      final recentComplaintsResponse = await supabase
          .from('complaints')
          .select('*, students(full_name, roll_number)')
          .eq('assigned_to_warden_id', user.id)
          .not('status', 'in', '("Resolved","Closed")')
          .order('created_at', ascending: false)
          .limit(5);

      setState(() {
        _wardenData = wardenProfile;
        _stats = {
          'pending': pendingComplaints.length,
          'active': activeComplaints.length,
        };
        _recentComplaints = List<Map<String, dynamic>>.from(
          recentComplaintsResponse,
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading warden data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${_wardenData?['full_name'] ?? 'Warden'}!',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Hostel: ${_wardenData?['hostels']?['hostel_name'] ?? 'N/A'}',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Pending',
                      count: _stats['pending'] ?? 0,
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      title: 'In Progress',
                      count: _stats['active'] ?? 0,
                      icon: Icons.work,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ✅ NEW: Create Announcement Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final needsRefresh = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CreateAnnouncementScreen(),
                      ),
                    );

                    if (needsRefresh == true && mounted) {
                      _loadData(); // Refresh if needed
                    }
                  },
                  icon: const Icon(Icons.campaign),
                  label: const Text('Create Announcement'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Recent Complaints
              const Text(
                'Recent Hostel Complaints',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (_recentComplaints.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No recent hostel complaints assigned to you.'),
                  ),
                )
              else
                ..._recentComplaints.map(
                  (complaint) => _buildComplaintTile(complaint),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintTile(Map<String, dynamic> complaint) {
    final isAnonymous = complaint['access_token'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: isAnonymous
            ? const Icon(Icons.visibility_off, color: Colors.orange)
            : null,
        title: Text(
          complaint['title'] ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          isAnonymous
              ? 'Anonymous Student'
              : 'From: ${complaint['students']?['full_name'] ?? 'Unknown'} (${complaint['students']?['roll_number'] ?? 'N/A'})',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(complaint['status']),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            complaint['status'] ?? 'Pending',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        onTap: () async {
          final needsRefresh = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  AdminComplaintDetailsScreen(complaint: complaint),
            ),
          );

          if (needsRefresh == true && mounted) {
            _loadData();
          }
        },
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      case 'closed':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }
}

class WardenHostelComplaintsScreen extends StatefulWidget {
  const WardenHostelComplaintsScreen({super.key});

  @override
  WardenHostelComplaintsScreenState createState() =>
      WardenHostelComplaintsScreenState();
}

class WardenHostelComplaintsScreenState
    extends State<WardenHostelComplaintsScreen> {
  List<Map<String, dynamic>> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHostelComplaints();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHostelComplaints();
  }

  Future<void> _loadHostelComplaints() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('complaints')
          .select('*, students!inner(*)')
          .eq('assigned_to_warden_id', user.id)
          .neq('status', 'Resolved')
          .neq('status', 'Closed')
          .order('created_at', ascending: false);

      setState(() {
        _complaints = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hostel Complaints',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _complaints.isEmpty
                ? const Center(child: Text('No hostel complaints'))
                : ListView.builder(
                    itemCount: _complaints.length,
                    itemBuilder: (context, idx) {
                      final complaint = _complaints[idx];
                      return WardenComplaintCard(
                        complaint: complaint,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AdminComplaintDetailsScreen(
                                complaint: complaint,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class WardenResolvedComplaintsScreen extends StatefulWidget {
  const WardenResolvedComplaintsScreen({super.key});

  @override
  WardenResolvedComplaintsScreenState createState() =>
      WardenResolvedComplaintsScreenState();
}

class WardenResolvedComplaintsScreenState
    extends State<WardenResolvedComplaintsScreen> {
  List<Map<String, dynamic>> complaints = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadResolvedHostelComplaints();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadResolvedHostelComplaints();
  }

  Future<void> loadResolvedHostelComplaints() async {
    setState(() {
      isLoading = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('complaints')
          .select(
            '*, students(id, full_name, roll_number, year, semester, section)',
          )
          .eq('assigned_to_warden_id', user.id)
          .inFilter('status', ['Resolved', 'Closed'])
          .order('updated_at', ascending: false);

      setState(() {
        complaints = List<Map<String, dynamic>>.from(response);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: loadResolvedHostelComplaints,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resolved Hostel Complaints',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: loadResolvedHostelComplaints,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: complaints.isEmpty
                  ? const Center(child: Text('No resolved hostel complaints'))
                  : ListView.builder(
                      itemCount: complaints.length,
                      itemBuilder: (context, idx) {
                        final complaint = complaints[idx];
                        return WardenComplaintCard(
                          complaint: complaint,
                          isReadOnly: true,
                          onTap: () async {
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    AdminComplaintDetailsScreen(
                                      complaint: complaint,
                                      isReadOnly: true,
                                    ),
                              ),
                            );
                            if (result == true) {
                              loadResolvedHostelComplaints();
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Warden Announcements Screen - Shows announcements created by this warden
class WardenAnnouncementsScreen extends StatefulWidget {
  const WardenAnnouncementsScreen({super.key});

  @override
  State<WardenAnnouncementsScreen> createState() =>
      _WardenAnnouncementsScreenState();
}

class _WardenAnnouncementsScreenState extends State<WardenAnnouncementsScreen> {
  List<Map<String, dynamic>> announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('hostel_announcements')
          .select('*, hostels(hostel_name)')
          .eq('author_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        announcements = List<Map<String, dynamic>>.from(response);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading announcements: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnnouncements,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'My Hostel Announcements',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.refresh),
                              onPressed: _loadAnnouncements,
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const CreateAnnouncementScreen(),
                                  ),
                                );
                                if (result == true) _loadAnnouncements();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: announcements.isEmpty
                          ? const Center(
                              child: Text(
                                'No hostel announcements created yet',
                              ),
                            )
                          : ListView.builder(
                              itemCount: announcements.length,
                              itemBuilder: (context, index) {
                                final announcement = announcements[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          announcement['title'] ?? '',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withOpacity(
                                              0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                            border: Border.all(
                                              color: Colors.orange,
                                            ),
                                          ),
                                          child: Text(
                                            announcement['hostels']?['hostel_name'] ??
                                                'Unknown Hostel',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.orange,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          announcement['content'] ?? '',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Posted: ${formatDate(announcement['created_at'])}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class WardenComplaintCard extends StatelessWidget {
  final Map<String, dynamic> complaint;
  final VoidCallback? onTap;
  final bool isReadOnly;

  const WardenComplaintCard({
    super.key,
    required this.complaint,
    this.onTap,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    // Check if complaint is anonymous
    final isAnonymous = complaint['access_token'] != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      complaint['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor(complaint['status']),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      complaint['status'] ?? 'Pending',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Show "Anonymous" instead of student details
              if (isAnonymous) ...[
                const Row(
                  children: [
                    Icon(Icons.visibility_off, size: 16, color: Colors.orange),
                    SizedBox(width: 4),
                    Text(
                      'Anonymous Student',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  'Student: ${complaint['students']?['full_name'] ?? 'Unknown'}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Roll: ${complaint['students']?['roll_number'] ?? 'N/A'}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],

              Text(
                'Type: ${complaint['complaint_type']}',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                complaint['details'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filed: ${formatDate(complaint['created_at'])}',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  if (!isReadOnly)
                    const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'closed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}

class WardenProfileScreen extends StatefulWidget {
  const WardenProfileScreen({super.key});

  @override
  State<WardenProfileScreen> createState() => _WardenProfileScreenState();
}

class _WardenProfileScreenState extends State<WardenProfileScreen> {
  Map<String, dynamic>? _wardenData;
  bool _isEditing = false;
  final _nameController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWardenProfile();
  }

  Future<void> _loadWardenProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from('wardens')
          .select('*, hostels(hostel_name)')
          .eq('id', user.id)
          .single();

      setState(() {
        _wardenData = profile;
        _nameController.text = profile['full_name'] ?? '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
    }
  }

  Future<void> _updateProfile() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      setState(() => _isLoading = true);

      // Update both tables
      await supabase
          .from('users')
          .update({'full_name': _nameController.text.trim()})
          .eq('id', user.id);

      await supabase
          .from('wardens')
          .update({'full_name': _nameController.text.trim()})
          .eq('id', user.id);

      setState(() {
        _isEditing = false;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      _loadWardenProfile();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Warden Profile',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing)
                    Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _updateProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Save Changes'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => _isEditing = false),
                                child: const Text('Cancel'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildInfoRow('Name', _wardenData?['full_name']),
                        _buildInfoRow('Warden ID', _wardenData?['warden_id']),
                        _buildInfoRow(
                          'Assigned Hostel',
                          _wardenData?['hostels']?['hostel_name'],
                        ),
                        _buildInfoRow(
                          'Email',
                          supabase.auth.currentUser?.email,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => setState(() => _isEditing = true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Edit Profile'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await AuthService.signOut();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Sign Out'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value ?? 'Not set')),
        ],
      ),
    );
  }
}

// NEW: Admin Complaint Details Screen (Core Feature) with Enhanced Comments
class AdminComplaintDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> complaint;
  final bool isReadOnly;

  const AdminComplaintDetailsScreen({
    super.key,
    required this.complaint,
    this.isReadOnly = false,
  });

  @override
  AdminComplaintDetailsScreenState createState() =>
      AdminComplaintDetailsScreenState();
}

class AdminComplaintDetailsScreenState
    extends State<AdminComplaintDetailsScreen> {
  List<Map<String, dynamic>> _comments = [];
  List<Map<String, dynamic>> _attachments = [];
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _resolutionController = TextEditingController();
  bool _isLoading = true;
  String _selectedStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.complaint['status'] ?? 'Pending';
    _resolutionController.text = widget.complaint['resolution_details'] ?? '';
    _loadComplaintDetails();
  }

  Future<void> _loadComplaintDetails() async {
    try {
      // FIXED: Load comments with correct user relationship
      final commentsResponse = await supabase
          .from('complaint_comments')
          .select('*, users!inner(id, full_name, role)')
          .eq('complaint_id', widget.complaint['id'])
          .order('created_at', ascending: true);

      // Load attachments
      final attachmentsResponse = await supabase
          .from('complaint_attachments')
          .select()
          .eq('complaint_id', widget.complaint['id']);

      setState(() {
        _comments = List<Map<String, dynamic>>.from(commentsResponse);
        _attachments = List<Map<String, dynamic>>.from(attachmentsResponse);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading details: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> updateStatus() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase
          .from('complaints')
          .update({
            'status': _selectedStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', widget.complaint['id']);

      if (_selectedStatus == 'Resolved' &&
          _resolutionController.text.trim().isNotEmpty) {
        await supabase.from('complaint_comments').insert({
          'complaint_id': widget.complaint['id'],
          'user_id': user.id,
          'comment_text': 'Resolution: ${_resolutionController.text.trim()}',
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $_selectedStatus'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.of(context).pop(true); // Return true to signal refresh
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase.from('complaint_comments').insert({
        'complaint_id': widget.complaint['id'],
        'user_id': user.id,
        'comment_text': _commentController.text.trim(),
      });

      _commentController.clear();
      _loadComplaintDetails(); // Refresh comments
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error adding comment: $e')));
    }
  }

  Future<void> _openAttachment(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open attachment')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening attachment: $e')));
    }
  }

  String _getCommentAuthor(Map<String, dynamic> comment) {
    // Check if anonymous comment (no user_id)
    if (comment['user_id'] == null) return 'Anonymous';

    // Get user data from the joined users table
    if (comment['users'] != null) {
      final fullName = comment['users']['full_name'] ?? 'User';
      final role = comment['users']['role'] ?? '';

      // Capitalize first letter of role
      final formattedRole = role.isEmpty
          ? ''
          : role[0].toUpperCase() + role.substring(1);

      return formattedRole.isEmpty ? fullName : '$fullName ($formattedRole)';
    }

    // Fallback
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (!didPop) {
          Navigator.pop(context, true); // Signal parent to refresh
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Complaint Details'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Complaint Info
                    // Complaint Info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.complaint['title'] ?? '',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              'Type:',
                              widget.complaint['complaint_type'],
                            ),
                            _buildInfoRow(
                              'Status:',
                              widget.complaint['status'],
                            ),
                            _buildInfoRow(
                              'Filed:',
                              _formatDate(widget.complaint['created_at']),
                            ),
                            if (widget.complaint['updated_at'] !=
                                widget.complaint['created_at'])
                              _buildInfoRow(
                                'Last Updated:',
                                _formatDate(widget.complaint['updated_at']),
                              ),
                            const SizedBox(height: 12),
                            const Text(
                              'Details:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(widget.complaint['details'] ?? ''),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ADD THIS STUDENT INFO SECTION HERE:
                    // Student Info - Show "Anonymous" if access_token exists
                    if (widget.complaint['access_token'] != null)
                      Card(
                        color: Colors.orange[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.visibility_off,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Anonymous Complaint',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Student identity is hidden for this complaint.',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (widget.complaint['students'] != null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Student Information',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                'Name:',
                                widget.complaint['students']['full_name'],
                              ),
                              _buildInfoRow(
                                'Roll Number:',
                                widget.complaint['students']['roll_number']
                                    ?.toString(),
                              ),
                              _buildInfoRow(
                                'Year:',
                                widget.complaint['students']['year']
                                    ?.toString(),
                              ),
                              _buildInfoRow(
                                'Section:',
                                widget.complaint['students']['section'],
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Status Update Section continues here...

                    // Status Update Section
                    if (!widget.isReadOnly)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Update Status',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),

                              DropdownButtonFormField<String>(
                                value: _selectedStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Status',
                                  border: OutlineInputBorder(),
                                ),
                                items: ['Pending', 'In Progress', 'Resolved']
                                    .map(
                                      (status) => DropdownMenuItem(
                                        value: status,
                                        child: Text(status),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  setState(() => _selectedStatus = value!);
                                },
                              ),
                              const SizedBox(height: 16),

                              // Resolution comment (only shown when Resolved is selected)
                              if (_selectedStatus == 'Resolved')
                                Column(
                                  children: [
                                    TextFormField(
                                      controller: _resolutionController,
                                      decoration: const InputDecoration(
                                        labelText:
                                            'Resolution Comment (Optional)',
                                        border: OutlineInputBorder(),
                                        hintText:
                                            'Describe how the issue was resolved...',
                                        prefixIcon: Icon(
                                          Icons.check_circle_outline,
                                          color: Colors.green,
                                        ),
                                      ),
                                      maxLines: 3,
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.green.shade200,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.info,
                                            size: 16,
                                            color: Colors.green.shade700,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Your resolution comment will be added to the conversation thread.',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                ),

                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: updateStatus,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  child: const Text('Update Status'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Attachments
                    if (_attachments.isNotEmpty) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Attachments',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ..._attachments.map(
                                (attachment) => ListTile(
                                  leading: const Icon(Icons.attach_file),
                                  title: Text(
                                    attachment['file_name'] ?? 'Attachment',
                                  ),
                                  trailing: const Icon(Icons.open_in_new),
                                  onTap: () =>
                                      _openAttachment(attachment['file_url']),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Comments Section
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Communication Thread',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Comments List
                            if (_comments.isEmpty)
                              const Text('No comments yet.')
                            else
                              ..._comments.map(
                                (comment) => Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    title: Text(comment['comment_text'] ?? ''),
                                    subtitle: Text(
                                      'By: ${_getCommentAuthor(comment)} - ${_formatDate(comment['created_at'])}',
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 16),

                            // Add Comment
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    decoration: const InputDecoration(
                                      hintText: 'Add a comment...',
                                      border: OutlineInputBorder(),
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _addComment,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                  ),
                                  child: const Text('Send'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value ?? 'N/A')),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      // Parse UTC and convert to IST (+5:30)
      final utcDate = DateTime.parse(dateString).toUtc();
      final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
      return '${istDate.day}/${istDate.month}/${istDate.year} ${istDate.hour.toString().padLeft(2, '0')}:${istDate.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Invalid date';
    }
  }
}

// Enhanced Complaint Details Screen for Students (with Anonymous Support and Enhanced Comments)
class ComplaintDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> complaint;
  final bool isAnonymous;

  const ComplaintDetailsScreen({
    super.key,
    required this.complaint,
    this.isAnonymous = false,
  });

  @override
  ComplaintDetailsScreenState createState() => ComplaintDetailsScreenState();
}

class ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
  List<Map<String, dynamic>> _comments = [];
  List<Map<String, dynamic>> _attachments = [];
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaintDetails();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadComplaintDetails() async {
    try {
      // FIXED: Load comments with correct user relationship
      final commentsResponse = await supabase
          .from('complaint_comments')
          .select('*, users!inner(id, full_name, role)')
          .eq('complaint_id', widget.complaint['id'])
          .order('created_at', ascending: true);

      // Load attachments
      final attachmentsResponse = await supabase
          .from('complaint_attachments')
          .select()
          .eq('complaint_id', widget.complaint['id']);

      setState(() {
        _comments = List<Map<String, dynamic>>.from(commentsResponse);
        _attachments = List<Map<String, dynamic>>.from(attachmentsResponse);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading details: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null && !widget.isAnonymous) return;

      await supabase.from('complaint_comments').insert({
        'complaint_id': widget.complaint['id'],
        'user_id': widget.isAnonymous ? null : user!.id,
        'comment_text': _commentController.text.trim(),
      });

      _commentController.clear();
      await _loadComplaintDetails(); // FIXED: Await refresh

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Comment added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding comment: $e')));
      }
    }
  }

  Future<void> _openAttachment(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open attachment')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error opening attachment: $e')));
    }
  }

  String _getCommentAuthor(Map<String, dynamic> comment) {
    // Check if anonymous comment (no user_id)
    if (comment['user_id'] == null) return 'Anonymous';

    // Get user data from the joined users table
    if (comment['users'] != null) {
      final fullName = comment['users']['full_name'] ?? 'User';
      final role = comment['users']['role'] ?? '';

      // Capitalize first letter of role
      final formattedRole = role.isEmpty
          ? ''
          : role[0].toUpperCase() + role.substring(1);

      return formattedRole.isEmpty ? fullName : '$fullName ($formattedRole)';
    }

    // Fallback
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    // FIXED: Wrapped with WillPopScope to signal refresh on back navigation
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true); // Return true to signal parent to refresh
        return false; // Prevent default pop since we're handling it manually
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Complaint Details'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Complaint Info
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.isAnonymous)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.orange[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.visibility_off,
                                      color: Colors.orange,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Anonymous Complaint',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Text(
                              widget.complaint['title'] ?? '',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Type: ${widget.complaint['complaint_type']}'),
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  widget.complaint['status'],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Status: ${widget.complaint['status']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Filed: ${_formatDate(widget.complaint['created_at'])}',
                            ),
                            if (widget.complaint['resolution_details'] !=
                                null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  border: Border.all(color: Colors.green),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Resolution Details:',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      widget.complaint['resolution_details'],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            const Text(
                              'Details:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(widget.complaint['details'] ?? ''),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Attachments
                    if (_attachments.isNotEmpty) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Attachments:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._attachments.map(
                                (attachment) => ListTile(
                                  leading: const Icon(Icons.attach_file),
                                  title: Text(
                                    attachment['file_name'] ?? 'Attachment',
                                  ),
                                  trailing: const Icon(Icons.open_in_new),
                                  onTap: () =>
                                      _openAttachment(attachment['file_url']),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Comments
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Comments:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (_comments.isEmpty)
                              const Text('No comments yet.')
                            else
                              ..._comments.map(
                                (comment) => Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: ListTile(
                                    title: Text(comment['comment_text'] ?? ''),
                                    subtitle: Text(
                                      'By: ${_getCommentAuthor(comment)} - ${_formatDate(comment['created_at'])}',
                                    ),
                                  ),
                                ),
                              ),

                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    decoration: const InputDecoration(
                                      hintText: 'Add a comment...',
                                      border: OutlineInputBorder(),
                                    ),
                                    maxLines: 2,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _addComment,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                  ),
                                  child: const Text('Send'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'closed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      // Parse UTC and convert to IST (+5:30)
      final utcDate = DateTime.parse(dateString).toUtc();
      final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
      return '${istDate.day}/${istDate.month}/${istDate.year} ${istDate.hour.toString().padLeft(2, '0')}:${istDate.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Invalid date';
    }
  }
}

// Extension to capitalize strings
extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}

class CreateAnnouncementScreen extends StatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  State<CreateAnnouncementScreen> createState() =>
      _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  String? _userRole;
  String _sendToType = 'mentees';
  List<Map<String, dynamic>> _hostels = [];
  String? _selectedHostelId;
  String? _assignedHostelId;
  bool _isLoading = false;
  bool _isFacultySuperintendent = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final userData = await supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .single();

      setState(() {
        _userRole = userData['role'];
      });

      if (_userRole == 'faculty') {
        // Check if faculty is a superintendent
        final hostelResponse = await supabase
            .from('hostels')
            .select('id, hostel_name')
            .eq('superintendent_id', user.id);

        if (hostelResponse.isNotEmpty) {
          setState(() {
            _isFacultySuperintendent = true;
            _hostels = List<Map<String, dynamic>>.from(hostelResponse);
          });
        }
      } else if (_userRole == 'warden') {
        final wardenData = await supabase
            .from('wardens')
            .select('assigned_hostel_id')
            .eq('id', user.id)
            .single();

        setState(() {
          _assignedHostelId = wardenData['assigned_hostel_id'];
          _sendToType = 'hostel';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _createAnnouncement() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Not authenticated');

      if (_sendToType == 'mentees') {
        // Academic announcement
        await supabase.from('academic_announcements').insert({
          'author_id': user.id,
          'title': _titleController.text.trim(),
          'content': _contentController.text.trim(),
        });
      } else {
        // Hostel announcement
        final hostelId = _userRole == 'warden'
            ? _assignedHostelId
            : _selectedHostelId;

        if (hostelId == null) throw Exception('No hostel selected');

        await supabase.from('hostel_announcements').insert({
          'hostel_id': hostelId,
          'author_id': user.id,
          'title': _titleController.text.trim(),
          'content': _contentController.text.trim(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Announcement created!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Announcement'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _userRole == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Send To Selection (faculty only)
                      if (_userRole == 'faculty') ...[
                        const Text(
                          'Send To',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: [
                            const ButtonSegment(
                              value: 'mentees',
                              label: Text('Mentees'),
                              icon: Icon(Icons.people),
                            ),
                            if (_isFacultySuperintendent)
                              const ButtonSegment(
                                value: 'hostel',
                                label: Text('Hostel'),
                                icon: Icon(Icons.home),
                              ),
                          ],
                          selected: {_sendToType},
                          onSelectionChanged: (Set<String> newSelection) {
                            setState(() => _sendToType = newSelection.first);
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Hostel Selection (faculty superintendent)
                      if (_userRole == 'faculty' &&
                          _sendToType == 'hostel' &&
                          _isFacultySuperintendent) ...[
                        DropdownButtonFormField<String>(
                          value: _selectedHostelId,
                          decoration: const InputDecoration(
                            labelText: 'Select Hostel',
                            border: OutlineInputBorder(),
                          ),
                          items: _hostels.map((hostel) {
                            return DropdownMenuItem<String>(
                              value: hostel['id'],
                              child: Text(hostel['hostel_name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedHostelId = value);
                          },
                          validator: (value) {
                            if (_sendToType == 'hostel' && value == null) {
                              return 'Please select a hostel';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Warden info card
                      if (_userRole == 'warden')
                        Card(
                          color: Colors.blue.shade50,
                          child: const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                Icon(Icons.info, color: Colors.blue),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'This will be sent to your hostel',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      const SizedBox(height: 16),

                      // Title
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Content
                      TextFormField(
                        controller: _contentController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 6,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _createAnnouncement,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text('Create Announcement'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }
}

class StudentAnnouncementsScreen extends StatefulWidget {
  const StudentAnnouncementsScreen({super.key});

  @override
  State<StudentAnnouncementsScreen> createState() =>
      _StudentAnnouncementsScreenState();
}

class _StudentAnnouncementsScreenState
    extends State<StudentAnnouncementsScreen> {
  List<Map<String, dynamic>> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final studentData = await supabase
          .from('students')
          .select('mentor_id, hostel_id')
          .eq('id', user.id)
          .single();

      List<Map<String, dynamic>> allAnnouncements = [];

      // Get academic announcements from mentor
      if (studentData['mentor_id'] != null) {
        final academicAnnouncements = await supabase
            .from('academic_announcements')
            .select('*, faculty(full_name)')
            .eq('author_id', studentData['mentor_id'])
            .order('created_at', ascending: false);

        for (var announcement in academicAnnouncements) {
          allAnnouncements.add({
            ...announcement,
            'category': 'Mentee',
            'author_name': announcement['faculty']?['full_name'] ?? 'Unknown',
          });
        }
      }

      // Get hostel announcements
      if (studentData['hostel_id'] != null) {
        final hostelAnnouncements = await supabase
            .from('hostel_announcements')
            .select('*, users(full_name)')
            .eq('hostel_id', studentData['hostel_id'])
            .order('created_at', ascending: false);

        for (var announcement in hostelAnnouncements) {
          allAnnouncements.add({
            ...announcement,
            'category': 'Hostel',
            'author_name': announcement['users']?['full_name'] ?? 'Unknown',
          });
        }
      }

      // Sort by created_at (latest first)
      allAnnouncements.sort((a, b) {
        final dateA = DateTime.parse(a['created_at']);
        final dateB = DateTime.parse(b['created_at']);
        return dateB.compareTo(dateA);
      });

      setState(() {
        _announcements = allAnnouncements;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnnouncements,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnnouncements,
              child: _announcements.isEmpty
                  ? const Center(child: Text('No announcements yet'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _announcements.length,
                      itemBuilder: (context, index) {
                        return AnnouncementCard(
                          announcement: _announcements[index],
                        );
                      },
                    ),
            ),
    );
  }
}

class AnnouncementCard extends StatelessWidget {
  final Map<String, dynamic> announcement;

  const AnnouncementCard({super.key, required this.announcement});

  @override
  Widget build(BuildContext context) {
    final category = announcement['category'] ?? 'General';
    final categoryColor = category == 'Mentee' ? Colors.blue : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: categoryColor),
                  ),
                  child: Text(
                    'From: $category',
                    style: TextStyle(
                      color: categoryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(announcement['created_at']),
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              announcement['title'] ?? '',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              announcement['content'] ?? '',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  announcement['author_name'] ?? 'Unknown',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final utcDate = DateTime.parse(dateString).toUtc();
      final istDate = utcDate.add(const Duration(hours: 5, minutes: 30));

      // FIXED: Added parentheses
      final nowUtc = DateTime.now().toUtc();
      final nowIst = nowUtc.add(const Duration(hours: 5, minutes: 30));

      final difference = nowIst.difference(istDate);

      if (difference.inDays == 0) {
        if (difference.inHours == 0) {
          return '${difference.inMinutes}m ago';
        }
        return '${difference.inHours}h ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${istDate.day}/${istDate.month}/${istDate.year}';
      }
    } catch (e) {
      return 'Invalid date';
    }
  }
}
