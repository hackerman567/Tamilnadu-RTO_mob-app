import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/service_models.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/gradient_button.dart';

class SlotBookingScreen extends StatefulWidget {
  final RTOService service;
  const SlotBookingScreen({Key? key, required this.service}) : super(key: key);

  @override
  State<SlotBookingScreen> createState() => _SlotBookingScreenState();
}

class _SlotBookingScreenState extends State<SlotBookingScreen> {
  final PageController _pageController = PageController();
  final ApiService _apiService = ApiService();
  
  int _currentStep = 0;
  List<RTOOffice> _offices = [];
  RTOOffice? _selectedOffice;
  DateTime? _selectedDate;
  TimeSlot? _selectedSlot;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchOffices();
  }

  Future<void> _fetchOffices() async {
    setState(() => _isLoading = true);
    try {
      final offices = await _apiService.getOffices();
      setState(() {
        _offices = offices;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Booking: ${widget.service.serviceName}"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 5,
            backgroundColor: AppColors.surface,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.emerald),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildStepSelectOffice(),
          _buildStepSelectDate(),
          _buildStepSelectTime(),
          _buildStepReview(),
          _buildStepConfirm(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildStepSelectOffice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text("Step 1: Select RTO Office", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _offices.length,
                itemBuilder: (context, index) {
                  final office = _offices[index];
                  final isSelected = _selectedOffice?.officeId == office.officeId;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => setState(() => _selectedOffice = office),
                      child: GlassCard(
                        border: Border.all(color: isSelected ? AppColors.emerald : AppColors.glassBorder, width: isSelected ? 2 : 1),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: AppColors.emerald),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(office.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Row(
                                    children: [
                                      Text(office.district, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                      const SizedBox(width: 8),
                                      if (index == 0)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: AppColors.emerald.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                          child: const Text("Nearby • 2.5 km", style: TextStyle(color: AppColors.emerald, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected) const Icon(Icons.check_circle, color: AppColors.emerald),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _buildStepSelectDate() {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(20.0),
          child: Text("Step 2: Choose Date", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 30,
            itemBuilder: (context, index) {
              final date = now.add(Duration(days: index));
              if (date.weekday == DateTime.sunday) return const SizedBox();
              final isSelected = _selectedDate?.day == date.day && _selectedDate?.month == date.month;
              
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: () => setState(() {
                    _selectedDate = date;
                    _selectedSlot = null; // Reset slot
                  }),
                  child: GlassCard(
                    width: 70,
                    padding: EdgeInsets.zero,
                    gradient: isSelected ? AppColors.primaryGradient : null,
                    border: Border.all(color: isSelected ? AppColors.emerald : AppColors.glassBorder),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat('EEE').format(date).toUpperCase(), style: TextStyle(fontSize: 10, color: isSelected ? Colors.white : AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text(date.day.toString(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepSelectTime() {
    return FutureBuilder<List<TimeSlot>>(
      future: _selectedDate != null 
        ? _apiService.getSlots(_selectedOffice!.officeId, widget.service.serviceId, DateFormat('yyyy-MM-dd').format(_selectedDate!))
        : null,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final slots = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text("Step 3: Pick Time Slot", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 2),
                itemCount: slots.length,
                itemBuilder: (context, index) {
                  final slot = slots[index];
                  final isSelected = _selectedSlot?.slotId == slot.slotId;
                  final isAvailable = slot.availableSlots > 0;
                  
                  return InkWell(
                    onTap: isAvailable ? () => setState(() => _selectedSlot = slot) : null,
                    child: GlassCard(
                      padding: EdgeInsets.zero,
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      border: Border.all(color: isAvailable ? (isSelected ? AppColors.emerald : AppColors.glassBorder) : Colors.transparent),
                      child: Center(
                        child: Text(
                          slot.startTime.substring(0, 5),
                          style: TextStyle(
                            color: isAvailable ? (isSelected ? Colors.white : AppColors.textPrimary) : AppColors.textMuted,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildStepReview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Step 4: Review Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildReviewRow("Service", widget.service.serviceName),
          _buildReviewRow("RTO Office", _selectedOffice?.name ?? ""),
          _buildReviewRow("Date", _selectedDate != null ? DateFormat('dd MMM yyyy').format(_selectedDate!) : ""),
          _buildReviewRow("Time", _selectedSlot?.startTime.substring(0, 5) ?? ""),
          const Divider(height: 40, color: AppColors.glassBorder),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Booking Fee", style: TextStyle(color: AppColors.textSecondary)),
              Text("₹${widget.service.fees}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.emerald)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepConfirm() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline_rounded, size: 100, color: AppColors.emerald).animate().scale(duration: 500.ms).shake(),
          const SizedBox(height: 24),
          const Text("Booking Confirmed!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text("Your application ID is TN-2026-F9X2P1", style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: GradientButton(text: "Go to Home", onPressed: () => Navigator.pushReplacementNamed(context, '/home')),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    if (_currentStep == 4) return const SizedBox();
    
    bool canProceed = false;
    if (_currentStep == 0 && _selectedOffice != null) canProceed = true;
    if (_currentStep == 1 && _selectedDate != null) canProceed = true;
    if (_currentStep == 2 && _selectedSlot != null) canProceed = true;
    if (_currentStep == 3) canProceed = true;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: const BoxDecoration(color: AppColors.surface),
        child: Row(
          children: [
            if (_currentStep > 0) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _pageController.previousPage(duration: 300.ms, curve: Curves.easeIn);
                    setState(() => _currentStep--);
                  },
                  child: const Text("Back"),
                ),
              ),
              const SizedBox(width: 16),
            ],
            Expanded(
              child: GradientButton(
                text: _currentStep == 3 ? "Confirm & Pay" : "Next",
                onPressed: canProceed ? () {
                  if (_currentStep == 3) {
                    _handleBooking();
                  } else {
                    _pageController.nextPage(duration: 300.ms, curve: Curves.easeIn);
                    setState(() => _currentStep++);
                  }
                } : () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBooking() async {
    setState(() => _isLoading = true);
    
    // Mock Payment Processing
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.emerald),
            const SizedBox(height: 24),
            const Text("Processing Payment...", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Securely communicating with bank portal", style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );

    try {
      await _apiService.bookAppointment(_selectedOffice!.officeId, widget.service.serviceId, _selectedSlot!.slotId);
      await Future.delayed(const Duration(milliseconds: 500)); // Artificial delay for payment
      
      if (mounted) {
        Navigator.pop(context); // Close payment dialog
        setState(() {
          _isLoading = false;
          _currentStep = 4;
          _pageController.jumpToPage(4);
        });
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      setState(() => _isLoading = false);
    }
  }
}
