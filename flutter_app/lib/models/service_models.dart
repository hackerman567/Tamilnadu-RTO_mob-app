import 'dart:convert';

class RTOService {
  final int serviceId;
  final String serviceName;
  final String description;
  final String category;
  final List<String> requiredDocuments;
  final double fees;
  final String processingTime;
  final int durationMinutes;
  final List<String> steps;

  RTOService({
    required this.serviceId,
    required this.serviceName,
    required this.description,
    required this.category,
    required this.requiredDocuments,
    required this.fees,
    required this.processingTime,
    required this.durationMinutes,
    required this.steps,
  });

  factory RTOService.fromJson(Map<String, dynamic> json) {
    return RTOService(
      serviceId: json['service_id'],
      serviceName: json['service_name'],
      description: json['description'] ?? '',
      category: json['category'] ?? 'Others',
      requiredDocuments: json['required_documents'] != null 
          ? List<String>.from(jsonDecode(json['required_documents'])) 
          : [],
      fees: (json['fees'] ?? 0).toDouble(),
      processingTime: json['processing_time'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 30,
      steps: json['steps_json'] != null 
          ? List<String>.from(jsonDecode(json['steps_json'])) 
          : [],
    );
  }
}

class RTOOffice {
  final int officeId;
  final String name;
  final String district;
  final String address;
  final double? latitude;
  final double? longitude;
  final Map<String, dynamic> operatingHours;

  RTOOffice({
    required this.officeId,
    required this.name,
    required this.district,
    required this.address,
    this.latitude,
    this.longitude,
    required this.operatingHours,
  });

  factory RTOOffice.fromJson(Map<String, dynamic> json) {
    return RTOOffice(
      officeId: json['office_id'],
      name: json['name'],
      district: json['district'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      operatingHours: json['operating_hours'] != null 
          ? jsonDecode(json['operating_hours']) 
          : {},
    );
  }
}

class TimeSlot {
  final int slotId;
  final String slotDate;
  final String startTime;
  final String endTime;
  final int maxCapacity;
  final int bookedCount;

  TimeSlot({
    required this.slotId,
    required this.slotDate,
    required this.startTime,
    required this.endTime,
    required this.maxCapacity,
    required this.bookedCount,
  });

  int get availableSlots => maxCapacity - bookedCount;

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      slotId: json['slot_id'],
      slotDate: json['slot_date'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      maxCapacity: json['max_capacity'],
      bookedCount: json['booked_count'] ?? 0,
    );
  }
}
