import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../models/app_models.dart';
import '../models/service_models.dart';
import '../models/appointment_models.dart';

class ApiService {
  final ApiClient _client = ApiClient();
  
  // Singleton-like state for demo persistence
  static UserModel? _mockUser;

  static Future<void> updateMockUser(UserModel user) async {
    _mockUser = user;
    // Persist to local storage for demo stability
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('demo_user_profile', jsonEncode(user.toJson()));
  }

  // --- Auth ---

  Future<Response> login(String email, String password) async {
    return Response(
      requestOptions: RequestOptions(path: ''),
      data: {'access_token': 'demo_token', 'token_type': 'bearer'},
      statusCode: 200,
    );
  }

  Future<UserModel> getProfile() async {
    if (_mockUser != null) return _mockUser!;
    
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('demo_user_profile');
    
    if (saved != null) {
      _mockUser = UserModel.fromJson(jsonDecode(saved));
      return _mockUser!;
    }

    _mockUser = UserModel(
      userId: 1,
      name: "Aravind Kumar",
      email: "aravind@example.com",
      phone: "9876543210",
      address: "Chennai, Tamil Nadu",
      isVerified: true,
      registrationDate: DateTime.now(),
      profilePhotoUrl: "https://i.pravatar.cc/150?u=aravind",
    );
    return _mockUser!;
  }

  // --- Dashboard ---

  Future<UserStats> getUserStats() async {
    try {
      return await _client.dio.get('/user/stats')
          .then((res) => UserStats.fromJson(res.data))
          .timeout(const Duration(milliseconds: 500));
    } catch (e) {
      return UserStats(completed: 12, pending: 3, upcoming: 1, total: 16);
    }
  }

  // --- Services & Offices ---

  Future<List<RTOService>> getServices() async {
    try {
      final response = await _client.dio.get('/services').timeout(const Duration(milliseconds: 500));
      final list = (response.data as List).map((e) => RTOService.fromJson(e)).toList();
      return list.isEmpty ? _getMockServices() : list;
    } catch (e) {
      return _getMockServices();
    }
  }

  Future<List<RTOOffice>> getOffices({String? district}) async {
    try {
      final response = await _client.dio.get('/offices', queryParameters: {'district': district}).timeout(const Duration(milliseconds: 500));
      return (response.data as List).map((e) => RTOOffice.fromJson(e)).toList();
    } catch (e) {
      return [
        RTOOffice(officeId: 1, name: "Chennai Central RTO", district: "Chennai", address: "Anna Salai", operatingHours: {}),
        RTOOffice(officeId: 2, name: "Chennai South RTO", district: "Chennai", address: "Thiruvanmiyur", operatingHours: {}),
        RTOOffice(officeId: 3, name: "Madurai North RTO", district: "Madurai", address: "Race Course Road", operatingHours: {}),
      ];
    }
  }

  Future<List<TimeSlot>> getSlots(int officeId, int serviceId, String date) async {
    try {
      final response = await _client.dio.get('/slots', queryParameters: {
        'office_id': officeId,
        'service_id': serviceId,
        'date_str': date,
      }).timeout(const Duration(milliseconds: 500));
      return (response.data as List).map((e) => TimeSlot.fromJson(e)).toList();
    } catch (e) {
      return [
        TimeSlot(slotId: 1, slotDate: date, startTime: "10:00:00", endTime: "10:30:00", maxCapacity: 10, bookedCount: 2),
        TimeSlot(slotId: 2, slotDate: date, startTime: "11:00:00", endTime: "11:30:00", maxCapacity: 10, bookedCount: 5),
        TimeSlot(slotId: 3, slotDate: date, startTime: "14:00:00", endTime: "14:30:00", maxCapacity: 10, bookedCount: 8),
        TimeSlot(slotId: 4, slotDate: date, startTime: "15:30:00", endTime: "16:00:00", maxCapacity: 10, bookedCount: 1),
      ];
    }
  }

  // --- Appointments ---

  Future<AppointmentModel> bookAppointment(int officeId, int serviceId, int slotId, {String? notes}) async {
    try {
      final response = await _client.dio.post('/appointments/book', data: {
        'office_id': officeId,
        'service_id': serviceId,
        'slot_id': slotId,
        'notes': notes,
      }).timeout(const Duration(milliseconds: 800));
      return AppointmentModel.fromJson(response.data);
    } catch (e) {
      return AppointmentModel(
        appointmentId: 999,
        applicationId: "TN-2026-F9X2P1",
        status: "Scheduled",
        paymentStatus: "Paid",
        createdAt: DateTime.now(),
        service: _getMockServices().first,
        office: RTOOffice(officeId: 1, name: "Chennai Central RTO", district: "Chennai", address: "", operatingHours: {}),
        slot: TimeSlot(slotId: 1, slotDate: "2026-05-01", startTime: "10:00", endTime: "10:30", maxCapacity: 10, bookedCount: 2),
      );
    }
  }

  Future<List<AppointmentModel>> getMyAppointments() async {
    try {
      final response = await _client.dio.get('/appointments/my').timeout(const Duration(milliseconds: 500));
      return (response.data as List).map((e) => AppointmentModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // --- Tracking ---

  Future<List<TrackingEvent>> trackApplication(String applicationId) async {
    try {
      final response = await _client.dio.get('/track/$applicationId').timeout(const Duration(milliseconds: 500));
      return (response.data as List).map((e) => TrackingEvent.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  List<RTOService> _getMockServices() {
    return [
      RTOService(
        serviceId: 1,
        serviceName: "Learner's License (LLR)",
        category: "License",
        description: "Apply for a new Learner's License for two-wheelers and light motor vehicles.",
        fees: 2100,
        processingTime: "Instant",
        durationMinutes: 30,
        requiredDocuments: ["Aadhaar Card", "Age Proof", "Address Proof"],
        steps: ["Submit Application", "Pay Fees", "Online LLR Test", "Issue License"],
      ),
      RTOService(
        serviceId: 2,
        serviceName: "Permanent Driving License",
        category: "License",
        description: "Upgrade your Learner's License to a Permanent DL after 30 days.",
        fees: 3200,
        processingTime: "7 Days",
        durationMinutes: 45,
        requiredDocuments: ["LLR Number", "Form 1", "Self Declaration"],
        steps: ["Submit Application", "Book Slot", "Driving Test", "Issue DL"],
      ),
      RTOService(
        serviceId: 3,
        serviceName: "Vehicle RC Transfer",
        category: "Registration",
        description: "Transfer vehicle ownership to another person with all legal documents.",
        fees: 3500,
        processingTime: "15 Days",
        durationMinutes: 60,
        requiredDocuments: ["Original RC", "Form 29 & 30", "Insurance"],
        steps: ["Submit Forms", "Verification", "Approval", "New RC Print"],
      ),
      RTOService(
        serviceId: 4,
        serviceName: "Fitness Certificate (FC)",
        category: "Certification",
        description: "Periodic vehicle inspection and fitness certification for transport vehicles.",
        fees: 2800,
        processingTime: "Same Day",
        durationMinutes: 30,
        requiredDocuments: ["RC", "Insurance", "Permit", "Tax Token"],
        steps: ["Vehicle Inspection", "Officer Verification", "FC Issue"],
      ),
      RTOService(
        serviceId: 5,
        serviceName: "Road Tax Payment",
        category: "Tax",
        description: "Annual or Life-time road tax payment for your vehicle.",
        fees: 3800, 
        processingTime: "Instant",
        durationMinutes: 10,
        requiredDocuments: ["Registration Number", "Chassis Number"],
        steps: ["Enter Details", "Calculate Tax", "Pay Online", "Receipt"],
      ),
      RTOService(
        serviceId: 6,
        serviceName: "Extract of DL/RC",
        category: "Extracts",
        description: "Official extract of your license or registration records from RTO database.",
        fees: 2050,
        processingTime: "1 Day",
        durationMinutes: 15,
        requiredDocuments: ["DL/RC Number"],
        steps: ["Apply", "Pay Fee", "Download Extract"],
      ),
    ];
  }
}
