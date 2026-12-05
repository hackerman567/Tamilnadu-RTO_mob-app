import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../services/api_service.dart';
import '../models/app_models.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/custom_app_bar.dart';
import '../shared/widgets/shimmer_loader.dart';
import '../services/navigation_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  UserStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final stats = await _apiService.getUserStats();
      if (mounted) {
        setState(() {
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _stats = UserStats(
            completed: 12,
            pending: 3,
            upcoming: 1,
            total: 16,
          );
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        showLogo: true,
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.surface,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                builder: (context) => _buildNotificationsSheet(),
              );
            },
            icon: const Badge(label: Text("2"), child: Icon(Icons.notifications_none_rounded)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final user = auth.user;
          return RefreshIndicator(
            onRefresh: _fetchData,
            color: AppColors.emerald,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGreeting(user),
                  const SizedBox(height: 24),
                  _buildIdentityCard(user),
                  const SizedBox(height: 32),
                  _buildQuickActions(),
                  const SizedBox(height: 32),
                  _buildSectionHeader("Popular Services", () {
                    final nav = Provider.of<NavigationProvider>(context, listen: false);
                    nav.setIndex(1);
                  }),
                  const SizedBox(height: 16),
                  _buildServicesGrid(),
                  const SizedBox(height: 32),
                  _buildSectionHeader("Upcoming Appointments", () {
                    final nav = Provider.of<NavigationProvider>(context, listen: false);
                    nav.setIndex(2);
                  }),
                  const SizedBox(height: 16),
                  _buildUpcomingAppointments(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGreeting(UserModel? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Good Morning, ${user?.name.split(' ')[0] ?? 'Aravind'} 👋",
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const Text("Welcome to your digital RTO portal", style: TextStyle(color: AppColors.textSecondary)),
      ],
    ).animate().fadeIn().slideX(begin: -0.2, end: 0);
  }

  Widget _buildIdentityCard(UserModel? user) {
    if (_isLoading) return const ShimmerLoader(width: double.infinity, height: 180, borderRadius: 20);
    
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                key: ValueKey(user?.profilePhotoUrl),
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 2),
                  image: DecorationImage(
                    image: NetworkImage(user?.profilePhotoUrl ?? "https://i.pravatar.cc/150?u=aravind"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? "Aravind Kumar", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, color: AppColors.gold, size: 12),
                          SizedBox(width: 4),
                          Text("Verified Citizen", style: TextStyle(color: AppColors.emerald, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatChip("✅ Done", _stats?.completed.toString() ?? "0"),
              _buildStatChip("⏳ Pending", _stats?.pending.toString() ?? "0"),
              _buildStatChip("📅 Next", _stats?.upcoming.toString() ?? "0"),
              _buildStatChip("📋 Total", _stats?.total.toString() ?? "0"),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatChip(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(label.split(' ')[1], style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildQuickActions() {
    final nav = Provider.of<NavigationProvider>(context, listen: false);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildActionPill(Icons.calendar_month_rounded, "Book Slot", onTap: () => nav.setIndex(1)),
          _buildActionPill(Icons.track_changes_rounded, "Track", onTap: () => nav.setIndex(3)),
          _buildActionPill(Icons.payments_rounded, "Pay Tax", route: '/road-tax'),
          _buildActionPill(Icons.file_download_rounded, "Vault", route: '/vault'),
          _buildActionPill(Icons.emergency_share_rounded, "SOS", color: AppColors.statusRed, onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: AppColors.surface,
                title: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.statusRed),
                    SizedBox(width: 8),
                    Text("Emergency SOS"),
                  ],
                ),
                content: const Text("Are you sure you want to trigger an emergency alert to RTO authorities and your emergency contacts?"),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Emergency alert triggered! Help is on the way."), backgroundColor: AppColors.statusRed),
                      );
                    },
                    child: const Text("Trigger SOS", style: TextStyle(color: AppColors.statusRed, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionPill(IconData icon, String label, {Color? color, String? route, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: color ?? AppColors.emerald),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.glassBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onPressed: () {
          if (onTap != null) {
            onTap();
          } else if (route != null) {
            Navigator.pushNamed(context, route);
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextButton(
          onPressed: onTap,
          child: const Text("View All →", style: TextStyle(color: AppColors.teal, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildServicesGrid() {
    final services = [
      {"name": "LLR Test", "icon": Icons.assignment_ind_rounded},
      {"name": "Perm. DL", "icon": Icons.badge_rounded},
      {"name": "RC Transfer", "icon": Icons.swap_horiz_rounded},
      {"name": "Fitness", "icon": Icons.fact_check_rounded},
      {"name": "Road Tax", "icon": Icons.payments_rounded},
      {"name": "NOC", "icon": Icons.description_rounded},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            final nav = Provider.of<NavigationProvider>(context, listen: false);
            nav.setIndex(1);
          },
          child: GlassCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(services[index]["icon"] as IconData, size: 24, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  services[index]["name"] as String,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ).animate().fadeIn(delay: (100 * index).ms).scale(begin: const Offset(0.8, 0.8)),
        );
      },
    );
  }

  Widget _buildUpcomingAppointments() {
    return GestureDetector(
      onTap: () {
        final nav = Provider.of<NavigationProvider>(context, listen: false);
        nav.setIndex(2);
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.emerald.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.access_time_rounded, color: AppColors.emerald),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Permanent DL Test", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("Chennai Central RTO", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("27 APR", style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.gold, fontSize: 13)),
                Text("10:30 AM", style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsSheet() {
    return Container(
      padding: const EdgeInsets.all(24),
      height: 350,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Notifications", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildNotificationItem(Icons.warning_amber_rounded, "RC Expiring Soon", "Your vehicle TN-01-AB-1234 RC is expiring next month.", Colors.orange),
                const SizedBox(height: 12),
                _buildNotificationItem(Icons.check_circle_outline, "Payment Successful", "Road tax of ₹15,000 paid for TN-01-AB-1234.", AppColors.emerald),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationItem(IconData icon, String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
