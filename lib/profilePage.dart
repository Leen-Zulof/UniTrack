import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart'; 
import 'language_provider.dart';
import 'app_string.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
  }

  String _displayName() {
    if (_user == null) return 'No name';
    final name = _user?.displayName;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    final email = _user?.email;
    if (email != null && email.contains('@')) return email.split('@')[0];
    return 'No name';
  }

  String _initials() {
    if (_user == null) return '?';
    final name = _user?.displayName;
    if (name != null && name.trim().isNotEmpty) {
      final parts = name.trim().split(RegExp(r'\s+'));
      return parts.map((p) => p[0].toUpperCase()).take(2).join();
    }
    final email = _user?.email;
    if (email != null && email.isNotEmpty) return email[0].toUpperCase();
    return '?';
  }

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('signIn', (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign out failed: $e')),
      );
      setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr(context, 'profile_title')),
      ),
      body: SafeArea(
        // SingleChildScrollView prevents the UI from freezing due to layout constraints
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // User Info Section
              _buildHeader(),

              const SizedBox(height: 150),

              // Language Setting
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(AppStrings.tr(context, 'language')),
                trailing: Consumer<LanguageProvider>(
                  builder: (context, langProv, child) {
                    return DropdownButton<String>(
                      value: langProv.currentLocale.languageCode,
                      isDense: true, // Makes the dropdown more compact
                      underline: const SizedBox(), // Removes the default underline
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'ar', child: Text('العربية')),
                      ],
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          langProv.setLocale(Locale(newValue));
                        }
                      },
                    );
                  },
                ),
              ),

              // Theme Setting
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: Text(AppStrings.tr(context, 'dark_mode')),
                trailing: Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (val) => themeProvider.toggleTheme(val),
                ),
              ),

              // Navigation Options
              ListTile(
                leading: const Icon(Icons.calculate),
                title: Text(AppStrings.tr(context, 'calculate_gpa')),
                onTap: () => Navigator.of(context).pushNamed('gpaCalculator'),
              ),

              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(AppStrings.tr(context, 'about_app')),
                onTap: _showAboutDialog,
              ),

              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: Text(AppStrings.tr(context, 'delete_account')),
                onTap: _showDeleteDialog,
              ),

              const Divider(),

              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  _isSigningOut ? AppStrings.tr(context, 'signing_out') : AppStrings.tr(context, 'sign_out'),
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                onTap: _isSigningOut ? null : _signOut,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Center(
          child: CircleAvatar(
            radius: 60,
            backgroundColor: Colors.blueAccent.withOpacity(0.1),
            child: Text(
              _initials(),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _displayName(),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        const SizedBox(height: 6),
        Text(_user?.email ?? AppStrings.tr(context, 'no_email')),
      ],
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: "UniTrack",
      applicationVersion: "1.0.0",
      applicationIcon: const Icon(Icons.calendar_month, size: 40, color: Colors.blueAccent),
      children: [
        Text(AppStrings.tr(context, 'about_desc')),
        SizedBox(height: 10),
        Text(AppStrings.tr(context, 'developed_by')),
      ],
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.tr(context, 'delete_account')),
        content: Text(AppStrings.tr(context, 'delete_confirm_msg')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.tr(context, 'cancel'))),
          TextButton(
            onPressed: () async {
              try {
                await FirebaseAuth.instance.currentUser?.delete();
                if (!mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil('signIn', (route) => false);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.tr(context, 'err_occured') + ': $e')),
                );
              }
            },
            child: Text(AppStrings.tr(context, 'delete'), style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}