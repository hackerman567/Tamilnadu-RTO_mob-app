import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/gradient_button.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Controllers for Sign In
  final _loginEmailController = TextEditingController(text: "aravind@example.com");
  final _loginPasswordController = TextEditingController(text: "password123");

  // Controllers for Register
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPhoneController = TextEditingController();
  final _regPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Section
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset("assets/icons/app_icon.png", width: 60, height: 60),
                ).animate().fadeIn().scale(begin: const Offset(0.8, 0.8)),
                const SizedBox(height: 24),
                const Text(
                  "RTO Booking",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1),
                ).animate().fadeIn(delay: 100.ms),
                const SizedBox(height: 8),
                const Text(
                  "Tamil Nadu Digital Portal",
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                ).animate().fadeIn(delay: 200.ms),
                
                const SizedBox(height: 48),
                
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TabBar(
                        controller: _tabController,
                        indicatorColor: AppColors.emerald,
                        labelColor: AppColors.emerald,
                        unselectedLabelColor: AppColors.textSecondary,
                        tabs: const [
                          Tab(text: "Sign In"),
                          Tab(text: "Register"),
                        ],
                      ),
                      SizedBox(
                        height: 420, // Reduced height to prevent overflow
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildSignInForm(),
                            _buildRegisterForm(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.9, 0.9)),
                
                const SizedBox(height: 32),
                const Text(
                  "— or continue with —",
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 24),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildSocialButton(Icons.g_mobiledata_rounded, "Google", Colors.blue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSocialButton(Icons.apple_rounded, "Apple", Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(IconData icon, String label, Color iconColor) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
      icon: Icon(icon, color: iconColor, size: 24),
      label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.glassBorder),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildSignInForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Welcome Back", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: _loginEmailController,
            decoration: const InputDecoration(
              hintText: "Email Address",
              prefixIcon: Icon(Icons.email_outlined, size: 20),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _loginPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: "Password",
              prefixIcon: Icon(Icons.lock_outline, size: 20),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: const Text("Forgot Password?", style: TextStyle(color: AppColors.teal, fontSize: 12)),
            ),
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: "Sign In",
            onPressed: () async {
              if (_loginEmailController.text.isNotEmpty) {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                await auth.login(_loginEmailController.text, _loginPasswordController.text);
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: _regNameController,
              decoration: const InputDecoration(
                hintText: "Full Name",
                prefixIcon: Icon(Icons.person_outline, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regEmailController,
              decoration: const InputDecoration(
                hintText: "Email Address",
                prefixIcon: Icon(Icons.email_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regPhoneController,
              decoration: const InputDecoration(
                hintText: "Mobile Number",
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _regPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: "Password",
                prefixIcon: Icon(Icons.lock_outline, size: 20),
              ),
            ),
            const SizedBox(height: 24),
            GradientButton(
              text: "Register",
              onPressed: () async {
                if (_regNameController.text.isNotEmpty && _regEmailController.text.isNotEmpty) {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  await auth.register(
                    _regNameController.text, 
                    _regEmailController.text, 
                    _regPhoneController.text
                  );
                  if (mounted) {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
