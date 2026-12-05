import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import './slot_booking_screen.dart';
import '../services/api_service.dart';
import '../models/appointment_models.dart';
import '../models/service_models.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';
import '../shared/widgets/status_chip.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  List<AppointmentModel> _appointments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _isLoading = true);
    try {
      final appointments = await _apiService.getMyAppointments();
      setState(() {
        _appointments = appointments.isEmpty ? _getMockAppointments() : appointments;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _appointments = _getMockAppointments();
        _isLoading = false;
      });
    }
  }

  List<AppointmentModel> _getMockAppointments() {
    return [
      AppointmentModel(
        appointmentId: 101,
        applicationId: "RTO-TN01-2024-001",
        status: "Scheduled",
        paymentStatus: "Paid",
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        service: RTOService(
          serviceId: 2,
          serviceName: "Permanent DL Test",
          category: "License",
          description: "",
          fees: 0,
          processingTime: "",
          durationMinutes: 30,
          requiredDocuments: [],
          steps: [],
        ),
        office: RTOOffice(
          officeId: 1, 
          name: "Chennai Central RTO", 
          district: "Chennai", 
          address: "",
          operatingHours: {},
        ),
        slot: TimeSlot(
          slotId: 10, 
          slotDate: "2024-04-27", 
          startTime: "10:30", 
          endTime: "11:00", 
          maxCapacity: 10,
          bookedCount: 5,
        ),
      ),
      AppointmentModel(
        appointmentId: 102,
        applicationId: "RTO-TN01-2023-999",
        status: "Completed",
        paymentStatus: "Paid",
        createdAt: DateTime.now().subtract(const Duration(days: 120)),
        service: RTOService(
          serviceId: 1,
          serviceName: "Learner's License",
          category: "License",
          description: "",
          fees: 0,
          processingTime: "",
          durationMinutes: 15,
          requiredDocuments: [],
          steps: [],
        ),
        office: RTOOffice(
          officeId: 1, 
          name: "Chennai Central RTO", 
          district: "Chennai", 
          address: "",
          operatingHours: {},
        ),
        slot: TimeSlot(
          slotId: 5, 
          slotDate: "2023-12-15", 
          startTime: "14:00", 
          endTime: "14:30", 
          maxCapacity: 10,
          bookedCount: 10,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Appointments"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.emerald,
          labelColor: AppColors.emerald,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: "Upcoming"),
            Tab(text: "Completed"),
            Tab(text: "Cancelled"),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _buildAppointmentList("Scheduled"),
              _buildAppointmentList("Completed"),
              _buildAppointmentList("Cancelled"),
            ],
          ),
    );
  }

  Widget _buildAppointmentList(String filterStatus) {
    final filtered = _appointments.where((a) => a.status == filterStatus).toList();
    
    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_outlined, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text("No $filterStatus appointments", style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final appointment = filtered[index];
        return _buildAppointmentCard(appointment, index);
      },
    );
  }

  Widget _buildAppointmentCard(AppointmentModel appointment, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusChip(status: appointment.status),
                Text(
                  appointment.applicationId ?? "NO-ID",
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10, letterSpacing: 1),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(appointment.service.serviceName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(appointment.office.name, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
            const Divider(height: 32, color: AppColors.glassBorder),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.emerald),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('dd MMM yyyy').format(DateTime.parse(appointment.slot.slotDate)),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 18, color: AppColors.emerald),
                    const SizedBox(width: 8),
                    Text(
                      appointment.slot.startTime.substring(0, 5),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            if (appointment.status == "Scheduled") ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SlotBookingScreen(service: appointment.service),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.glassBorder)),
                      child: const Text("Reschedule", style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _showQRModal(appointment),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.surface, side: const BorderSide(color: AppColors.emerald)),
                      child: const Text("Show QR", style: TextStyle(color: AppColors.emerald, fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.1, end: 0);
  }

  void _showQRModal(AppointmentModel appointment) {
    showDialog(
      context: context,
      builder: (context) => Center(
        child: GlassCard(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Appointment QR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.qr_code_2_rounded, size: 150, color: Colors.black), // Placeholder for real QR
              ),
              const SizedBox(height: 20),
              Text(appointment.applicationId ?? "", style: const TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text("Present this at the RTO counter", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 24),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
            ],
          ),
        ),
      ),
    );
  }
}
