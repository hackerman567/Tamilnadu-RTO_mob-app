import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/appointment_models.dart';
import '../core/constants/app_colors.dart';
import '../shared/widgets/glass_card.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({Key? key}) : super(key: key);

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final ApiService _apiService = ApiService();
  final _searchController = TextEditingController();
  List<TrackingEvent> _events = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _handleSearch() async {
    if (_searchController.text.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
      _events = [];
    });
    
    try {
      final events = await _apiService.trackApplication(_searchController.text);
      if (mounted) {
        setState(() {
          _events = events.isEmpty ? _getMockEvents() : events;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _events = _getMockEvents();
          _isLoading = false;
        });
      }
    }
  }

  List<TrackingEvent> _getMockEvents() {
    return [
      TrackingEvent(eventId: 1, status: "In Transit", timestamp: DateTime.now(), description: "Physical copy of DL dispatched via Speed Post."),
      TrackingEvent(eventId: 2, status: "DL Printed", timestamp: DateTime.now().subtract(const Duration(days: 1)), description: "License card successfully printed and verified."),
      TrackingEvent(eventId: 3, status: "Test Passed", timestamp: DateTime.now().subtract(const Duration(days: 3)), description: "Passed the driving test at Chennai Central RTO."),
      TrackingEvent(eventId: 4, status: "Approved", timestamp: DateTime.now().subtract(const Duration(days: 4)), description: "RTO officer verified all documents and approved the application."),
      TrackingEvent(eventId: 5, status: "Applied", timestamp: DateTime.now().subtract(const Duration(days: 7)), description: "Application submitted successfully."),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Track Application")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Live Status", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Enter your application ID (TN-YYYY-XXXXXX)", style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: "TN-2026-F9X2P1",
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _handleSearch,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Center(child: Text(_error!, style: const TextStyle(color: AppColors.statusRed)))
            else if (_events.isNotEmpty)
              _buildTimeline()
            else
              _buildInitialState(),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.track_changes_rounded, size: 100, color: AppColors.textMuted.withOpacity(0.1)),
          const SizedBox(height: 24),
          const Text("Ready to track your application", style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: [
        _buildSummaryCard(),
        const SizedBox(height: 32),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _events.length,
          itemBuilder: (context, index) {
            final event = _events[index];
            final isFirst = index == 0;
            final isLast = index == _events.length - 1;
            
            return IntrinsicHeight(
              child: Row(
                children: [
                  Column(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: isFirst ? AppColors.emerald : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.emerald, width: 2),
                        ),
                        child: isFirst ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                      ).animate(onPlay: (c) => c.repeat()).shimmer(),
                      if (!isLast) Expanded(child: Container(width: 2, color: AppColors.emerald.withOpacity(0.3))),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('dd MMM yyyy, hh:mm AM').format(event.timestamp),
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(event.status, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isFirst ? AppColors.textPrimary : AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text(event.description ?? "", style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return GlassCard(
      gradient: AppColors.primaryGradient,
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.white),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Estimated Completion", style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text("05 MAY 2026", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ),
          Icon(Icons.share_rounded, color: Colors.white),
        ],
      ),
    );
  }
}
