import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';

class DocumentsVaultScreen extends StatefulWidget {
  const DocumentsVaultScreen({Key? key}) : super(key: key);

  @override
  State<DocumentsVaultScreen> createState() => _DocumentsVaultScreenState();
}

class _DocumentsVaultScreenState extends State<DocumentsVaultScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDocs();
  }

  Future<void> _fetchDocs() async {
    await Future.delayed(const Duration(milliseconds: 200)); // Mock delay
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Digital Vault")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildVaultHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    _buildDocCard("Driving License", "TN01 20230001234", "01 Jan 2033", Icons.badge_rounded, AppColors.statusGreen),
                    _buildDocCard("Vehicle RC", "TN-01-AB-1234", "15 Aug 2038", Icons.directions_car_rounded, AppColors.statusGreen),
                    _buildDocCard("Vehicle Insurance", "POL-99887766", "27 Apr 2024", Icons.security_rounded, AppColors.statusAmber),
                    _buildDocCard("Pollution (PUC)", "PUC-554433", "10 Jan 2024", Icons.cloud_done_rounded, AppColors.statusRed),
                  ],
                ),
              ),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: AppColors.surface,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            builder: (context) => Container(
              padding: const EdgeInsets.all(24),
              height: 250,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Upload Document", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.document_scanner_outlined, color: AppColors.teal),
                    title: const Text("Scan Document"),
                    onTap: () async {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(child: CircularProgressIndicator()),
                      );
                      await Future.delayed(const Duration(seconds: 1));
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: AppColors.emerald),
                              SizedBox(width: 12),
                              Text("Scan Successful"),
                            ],
                          ),
                          content: const Text("Document scanned and processed successfully. All details have been extracted and verified."),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Done")),
                          ],
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.file_upload_outlined, color: AppColors.teal),
                    title: const Text("Choose from Files"),
                    onTap: () async {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const Center(child: CircularProgressIndicator()),
                      );
                      await Future.delayed(const Duration(seconds: 1));
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Row(
                            children: [
                              Icon(Icons.check_circle_rounded, color: AppColors.emerald),
                              SizedBox(width: 12),
                              Text("Upload Successful"),
                            ],
                          ),
                          content: const Text("Your document has been securely uploaded to the digital vault and verified by RTO authorities."),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Done")),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
        backgroundColor: AppColors.emerald,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Upload New", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildVaultHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(color: AppColors.surface),
      child: Row(
        children: [
          _buildStat("4", "Total Docs"),
          _buildDivider(),
          _buildStat("1", "Expiring Soon"),
          _buildDivider(),
          _buildStat("1", "Expired"),
        ],
      ),
    );
  }

  Widget _buildStat(String val, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(val, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildDivider() => Container(width: 1, height: 30, color: AppColors.glassBorder);

  Widget _buildDocCard(String title, String num, String expiry, IconData icon, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.surface,
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.file_present_rounded, size: 80, color: AppColors.teal),
                  const SizedBox(height: 16),
                  Text("Document No: $num"),
                  Text("Expiry: $expiry", style: TextStyle(color: statusColor)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
              ],
            ),
          );
        },
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: statusColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(num, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.event_note_rounded, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text("Expires: $expiry", style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Options for $title")));
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 12),
                  IconButton(
                    icon: const Icon(Icons.share_rounded, size: 16, color: AppColors.teal),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sharing $title...")));
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1, end: 0);
  }
}
