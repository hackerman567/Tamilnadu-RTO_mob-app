import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/gradient_button.dart';

class RoadTaxScreen extends StatefulWidget {
  const RoadTaxScreen({Key? key}) : super(key: key);

  @override
  State<RoadTaxScreen> createState() => _RoadTaxScreenState();
}

class _RoadTaxScreenState extends State<RoadTaxScreen> {
  final _regController = TextEditingController(text: "TN-01-AB-1234");
  bool _isFetched = false;
  bool _isLoading = false;

  void _fetchDetails() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() {
        _isFetched = true;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Road Tax Payment")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Pay Vehicle Tax", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Enter your vehicle registration number to calculate tax", style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            
            TextField(
              controller: _regController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: "TN-01-XX-0000",
                suffixIcon: IconButton(
                  onPressed: _fetchDetails,
                  icon: const Icon(Icons.search_rounded, color: AppColors.emerald),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_isFetched)
              _buildTaxDetails()
            else
              _buildPlaceholder(),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return GlassCard(
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.textMuted),
          SizedBox(width: 16),
          Expanded(child: Text("Fetch details to see tax breakdown", style: TextStyle(color: AppColors.textMuted))),
        ],
      ),
    );
  }

  Widget _buildTaxDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildDetailRow("Owner", "Aravind Kumar"),
              _buildDetailRow("Vehicle", "Yamaha R15 V4"),
              _buildDetailRow("Category", "Two Wheeler"),
              _buildDetailRow("Last Paid", "27 Apr 2023"),
            ],
          ),
        ).animate().fadeIn().slideY(begin: 0.1, end: 0),
        
        const SizedBox(height: 32),
        const Text("Tax Breakdown", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 16),
        
        GlassCard(
          child: Column(
            children: [
              _buildTaxRow("Annual Road Tax", "₹2,400"),
              _buildTaxRow("Green Cess", "200"),
              _buildTaxRow("Infrastructure Cess", "150"),
              const Divider(height: 32, color: AppColors.glassBorder),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Payable", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Text("₹2,750", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppColors.emerald)),
                ],
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms),
        
        const SizedBox(height: 40),
        GradientButton(text: "Pay Now", onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Text("Payment Successful"),
              content: const Text("Your road tax for TN-01-AB-1234 has been paid successfully. Receipt sent to email."),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Done")),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDetailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTaxRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textPrimary)),
          Text(val, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
