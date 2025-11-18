import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loggedInUsername;
  String? _profileImagePath;
  static const Color orangeFocusColor = Color(0xFFFF6600);

  String _getProfileImageKey(String username) {
    return 'profileImagePath_$username'; // Kunci unik per user
  }

  Widget profileItem(String label, String value) {
    Icon leadingIcon;
    switch (label) {
      case 'Name':
        leadingIcon = const Icon(Icons.person);
        break;
      case 'NIM':
        leadingIcon = const Icon(Icons.badge);
        break;
      default:
        leadingIcon = const Icon(Icons.alternate_email);
    }

    return ListTile(
      leading: leadingIcon,
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
      subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authService = context.read<AuthService>();
    final prefs = await SharedPreferences.getInstance();
    final username = await authService.getSession();

    if (username != null) {
      final key = _getProfileImageKey(username);
      final imagePath = prefs.getString(key);
      setState(() {
        _loggedInUsername = username;
        _profileImagePath = imagePath;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null && _loggedInUsername != null) {
      final prefs = await SharedPreferences.getInstance();
      final key = _getProfileImageKey(_loggedInUsername!);
      await prefs.setString(key, pickedFile.path);

      setState(() {
        _profileImagePath = pickedFile.path;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui!')),
      );
    }
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galery'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _logout() async {
    final authService = context.read<AuthService>();
    await authService.logout();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  Widget _buildProfileImage() {
    if (_profileImagePath != null && File(_profileImagePath!).existsSync()) {
      return ClipOval(
        child: Image.file(
          File(_profileImagePath!),
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return const CircleAvatar(
        radius: 60,
        child: Icon(Icons.person, size: 60),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Stack(
                children: [
                  _buildProfileImage(),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () => _showImageSourceActionSheet(context),
                      child: Container(
                        decoration: BoxDecoration(
                          color: orangeFocusColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        padding: const EdgeInsets.all(5),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      profileItem('Name', 'Meisya Eka Putri Yoanti'),
                      const Divider(),
                      profileItem('NIM', '124230048'),
                      const Divider(),
                      FutureBuilder<String?>(
                        future: context.read<AuthService>().getSession(),
                        builder: (context, snapshot) {
                          final usernameStr = snapshot.hasData && snapshot.data != null
                              ? snapshot.data.toString()
                              : 'Tidak login';
                          return profileItem('Username', usernameStr);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}