import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/api_service.dart';
import '../models/service_models.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/custom_app_bar.dart';
import '../shared/widgets/shimmer_loader.dart';
import '../shared/widgets/empty_state.dart';

class ServicesCatalogScreen extends StatefulWidget {
  const ServicesCatalogScreen({Key? key}) : super(key: key);

  @override
  State<ServicesCatalogScreen> createState() => _ServicesCatalogScreenState();
}

class _ServicesCatalogScreenState extends State<ServicesCatalogScreen> {
  final ApiService _apiService = ApiService();
  List<RTOService> _allServices = [];
  List<RTOService> _filteredServices = [];
  bool _isLoading = true;
  String _selectedCategory = "All";

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    try {
      final services = await _apiService.getServices();
      if (mounted) {
        setState(() {
          _allServices = services.isEmpty ? _getMockServices() : services;
          _filteredServices = _allServices;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _allServices = _getMockServices();
          _filteredServices = _allServices;
          _isLoading = false;
        });
      }
    }
  }

  List<RTOService> _getMockServices() {
    return [
      RTOService(
        serviceId: 1,
        serviceName: "Learner's License",
        category: "License",
        description: "Apply for a new Learner's License for two-wheelers and light motor vehicles.",
        fees: 500,
        processingTime: "Instant",
        durationMinutes: 30,
        requiredDocuments: ["Aadhaar Card", "Age Proof", "Address Proof"],
        steps: ["Submit Application", "Pay Fees", "Online LLR Test", "Issue License"],
      ),
      RTOService(
        serviceId: 2,
        serviceName: "Permanent DL",
        category: "License",
        description: "Apply for a permanent Driving License after completing the 30-day learner period.",
        fees: 1500,
        processingTime: "7 Days",
        durationMinutes: 30,
        requiredDocuments: ["LLR Number", "Form 1", "Self Declaration"],
        steps: ["Submit Application", "Book Slot", "Driving Test", "Issue DL"],
      ),
      RTOService(
        serviceId: 3,
        serviceName: "Vehicle RC Transfer",
        category: "Registration",
        description: "Transfer vehicle ownership to a different person with all legal documents.",
        fees: 2500,
        processingTime: "15 Days",
        durationMinutes: 30,
        requiredDocuments: ["Original RC", "Form 29", "Form 30", "Insurance"],
        steps: ["Submit Forms", "Verification", "Approval", "New RC Print"],
      ),
      RTOService(
        serviceId: 4,
        serviceName: "Road Tax Payment",
        category: "Tax",
        description: "Pay your annual or life-time road tax for your vehicle online.",
        fees: 0, 
        processingTime: "Instant",
        durationMinutes: 10,
        requiredDocuments: ["Registration Number", "Chassis Number"],
        steps: ["Enter Vehicle Details", "Calculate Tax", "Pay Online", "Download Receipt"],
      ),
    ];
  }

  void _filterByCategory(String cat) {
    setState(() {
      _selectedCategory = cat;
      if (cat == "All") {
        _filteredServices = _allServices;
      } else {
        _filteredServices = _allServices.where((s) => s.category == cat).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: "Service Catalog",
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: _isLoading 
              ? ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: 6,
                  itemBuilder: (context, index) => const ServiceCardSkeleton(),
                )
              : _filteredServices.isEmpty
                ? const EmptyState(
                    title: "No Services Found",
                    message: "We couldn't find any services in this category. Try selecting another filter.",
                    icon: Icons.search_off_rounded,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _filteredServices.length,
                    itemBuilder: (context, index) {
                      final service = _filteredServices[index];
                      return _buildServiceCard(service, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final categories = ["All", "License", "Registration", "Tax", "Certificate"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (_) => _filterByCategory(cat),
              selectedColor: AppColors.emerald,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textSecondary, fontSize: 12),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildServiceCard(RTOService service, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _showServiceDetails(service),
        borderRadius: BorderRadius.circular(20),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.description_outlined, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.serviceName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(service.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1, end: 0);
  }

  void _showServiceDetails(RTOService service) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ServiceDetailSheet(service: service),
    );
  }
}

class _ServiceDetailSheet extends StatelessWidget {
  final RTOService service;
  const _ServiceDetailSheet({required this.service});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => GlassCard(
        borderRadius: 30,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted.withOpacity(0.5), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                children: [
                  Text(service.serviceName, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 12),
                  _buildTagRow(),
                  const SizedBox(height: 32),
                  const Text("Description", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(service.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
                  const SizedBox(height: 32),
                  _buildChecklistSection("Required Documents", service.requiredDocuments),
                  const SizedBox(height: 32),
                  _buildTimelineSection("Process Flow", service.steps),
                  const SizedBox(height: 100),
                ],
              ),
            ),
            _buildStickyFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTagRow() {
    return Row(
      children: [
        _buildDetailTag(Icons.payments_outlined, "₹${service.fees.toStringAsFixed(0)}", AppColors.gold),
        const SizedBox(width: 12),
        _buildDetailTag(Icons.timer_outlined, service.processingTime, AppColors.teal),
      ],
    );
  }

  Widget _buildDetailTag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildChecklistSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 18),
              const SizedBox(width: 12),
              Text(item, style: const TextStyle(color: AppColors.textPrimary)),
            ],
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildTimelineSection(String title, List<String> steps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        ...steps.asMap().entries.map((entry) {
          final isLast = entry.key == steps.length - 1;
          return IntrinsicHeight(
            child: Row(
              children: [
                Column(
                  children: [
                    Container(width: 12, height: 12, decoration: const BoxDecoration(color: AppColors.emerald, shape: BoxShape.circle)),
                    if (!isLast) Expanded(child: Container(width: 2, color: AppColors.emerald.withOpacity(0.3))),
                  ],
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(entry.value, style: const TextStyle(color: AppColors.textPrimary)),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildStickyFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20)],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/booking', arguments: service),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: const Text("Proceed to Book Slot", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }
}
