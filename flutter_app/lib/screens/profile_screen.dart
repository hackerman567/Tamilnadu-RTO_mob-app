import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _biometricEnabled = true;

  void _changeProfilePic(AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Update Profile Picture", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.teal),
                title: const Text("Take a photo"),
                onTap: () {
                  Navigator.pop(context);
                  _updateImageMock(auth);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.teal),
                title: const Text("Choose from gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _updateImageMock(auth);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateImageMock(AuthProvider auth) async {
    // Show uploading state
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.emerald)),
    );

    await Future.delayed(const Duration(milliseconds: 800)); // Mock upload time
    
    // Use a completely different seed to ensure it's not cached
    final randomId = DateTime.now().millisecondsSinceEpoch % 1000;
    final mockUrl = "https://i.pravatar.cc/150?u=user$randomId";
    
    await auth.updateProfile(photoUrl: mockUrl);
    
    if (mounted) {
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile picture updated successfully!"),
          backgroundColor: AppColors.emerald,
        ),
      );
    }
  }

  void _editField(String title, String currentVal, Function(String) onSave) {
    final controller = TextEditingController(text: currentVal);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text("Edit $title"),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter new $title",
            hintStyle: const TextStyle(color: AppColors.textMuted),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("$title updated to ${controller.text}")),
              );
            },
            child: const Text("Save", style: TextStyle(color: AppColors.emerald)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text("My Profile")),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildProfileHeader(auth),
              const SizedBox(height: 32),
              _buildSection("Personal Information", [
                _buildListTile(Icons.person_outline, "Name", user?.name ?? "Aravind Kumar", onEdit: () => _editField("Name", user?.name ?? "Aravind Kumar", (val) => auth.updateProfile(name: val))),
                _buildListTile(Icons.email_outlined, "Email", user?.email ?? "aravind@example.com"),
                _buildListTile(Icons.phone_outlined, "Mobile", user?.phone ?? "9876543210", onEdit: () => _editField("Mobile", user?.phone ?? "9876543210", (val) => auth.updateProfile(phone: val))),
                _buildListTile(Icons.location_on_outlined, "City", user?.address ?? "Chennai", onEdit: () => _editField("City", user?.address ?? "Chennai", (val) => auth.updateProfile(address: val))),
              ]),
              const SizedBox(height: 24),
              _buildSection("Security & Account", [
                _buildListTile(Icons.fingerprint_rounded, "Biometric Login", _biometricEnabled ? "Enabled" : "Disabled", isToggle: true),
                _buildListTile(Icons.verified_user_outlined, "Aadhaar Linked", "XXXX-XXXX-1234"),
              ]),
              const SizedBox(height: 24),
              _buildSection("App Settings", [
                _buildListTile(Icons.language_rounded, "Language", "English", onEdit: () => _showMockSettingsDialog("Language", ["English", "Tamil", "Hindi"])),
                _buildListTile(Icons.notifications_none_rounded, "Notifications", "On", onEdit: () => _showMockSettingsDialog("Notifications", ["On", "Off"])),
              ]),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    auth.logout();
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  },
                  icon: const Icon(Icons.logout_rounded, color: AppColors.statusRed),
                  label: const Text("Logout", style: TextStyle(color: AppColors.statusRed, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(padding: const EdgeInsets.all(16)),
                ),
              ),
              const SizedBox(height: 40),
              const Center(child: Text("App Version 1.0.0 (Production)", style: TextStyle(color: AppColors.textMuted, fontSize: 10))),
            ],
          ),
        );
      },
    );
  }

  void _showMockSettingsDialog(String title, List<String> options) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text("Select $title"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((opt) => ListTile(
            title: Text(opt, style: const TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$title changed to $opt")));
            },
          )).toList(),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AuthProvider auth) {
    final user = auth.user;
    return Column(
      children: [
        Stack(
          children: [
            Container(
              key: ValueKey(user?.profilePhotoUrl),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 3),
                image: DecorationImage(
                  image: NetworkImage(user?.profilePhotoUrl ?? "https://i.pravatar.cc/150?u=aravind"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => _changeProfilePic(auth),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: AppColors.emerald, shape: BoxShape.circle),
                  child: const Icon(Icons.edit, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(user?.name ?? "Aravind Kumar", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_rounded, color: AppColors.gold, size: 14),
            SizedBox(width: 4),
            Text("Verified Profile", style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
        const SizedBox(height: 12),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildListTile(IconData icon, String title, String subtitle, {bool isToggle = false, VoidCallback? onEdit}) {
    return ListTile(
      leading: Icon(icon, size: 20, color: AppColors.teal),
      title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.white)),
      trailing: isToggle 
        ? Switch(
            value: _biometricEnabled, 
            onChanged: (val) => setState(() => _biometricEnabled = val), 
            activeColor: AppColors.emerald
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              if (onEdit != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.textMuted),
                  onPressed: onEdit,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ]
            ],
          ),
    );
  }
}
