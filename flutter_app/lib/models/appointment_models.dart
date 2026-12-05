import 'service_models.dart';

class AppointmentModel {
  final int appointmentId;
  final String? applicationId;
  final String status;
  final String paymentStatus;
  final String? paymentRef;
  final DateTime createdAt;
  final RTOService service;
  final RTOOffice office;
  final TimeSlot slot;
  final String? notes;

  AppointmentModel({
    required this.appointmentId,
    this.applicationId,
    required this.status,
    required this.paymentStatus,
    this.paymentRef,
    required this.createdAt,
    required this.service,
    required this.office,
    required this.slot,
    this.notes,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      appointmentId: json['appointment_id'],
      applicationId: json['application_id'],
      status: json['status'],
      paymentStatus: json['payment_status'],
      paymentRef: json['payment_ref'],
      createdAt: DateTime.parse(json['created_at']),
      service: RTOService.fromJson(json['service']),
      office: RTOOffice.fromJson(json['office']),
      slot: TimeSlot.fromJson(json['slot']),
      notes: json['notes'],
    );
  }
}

class TrackingEvent {
  final int eventId;
  final String status;
  final String? description;
  final String? officerName;
  final DateTime timestamp;

  TrackingEvent({
    required this.eventId,
    required this.status,
    this.description,
    this.officerName,
    required this.timestamp,
  });

  factory TrackingEvent.fromJson(Map<String, dynamic> json) {
    return TrackingEvent(
      eventId: json['event_id'],
      status: json['status'],
      description: json['description'],
      officerName: json['officer_name'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
