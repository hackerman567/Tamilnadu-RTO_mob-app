from sqlalchemy import Column, Integer, String, Boolean, ForeignKey, Float, Date, Time, Text, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime, date
from database import Base

class User(Base):
    __tablename__ = "USER"

    user_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    name = Column(String(150), nullable=False)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password = Column(String(255), nullable=False)
    phone = Column(String(15), unique=True, index=True)
    aadhaar_hash = Column(String(64), unique=True, index=True) # SHA-256 hash
    address = Column(Text) # JSON string for structured address
    profile_photo_url = Column(String(500))
    is_verified = Column(Boolean, default=False)
    registration_date = Column(DateTime, default=datetime.utcnow)

    appointments = relationship("Appointment", back_populates="user")
    feedbacks = relationship("Feedback", back_populates="user")
    notifications = relationship("Notification", back_populates="user")
    documents = relationship("Document", back_populates="user")
    vehicles = relationship("Vehicle", back_populates="user")

class RTOService(Base):
    __tablename__ = "RTO_SERVICE"

    service_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    service_name = Column(String(150), nullable=False)
    description = Column(Text)
    category = Column(String(100)) # License, Registration, Tax, etc.
    required_documents = Column(Text) # JSON list
    fees = Column(Float, nullable=False)
    processing_time = Column(String(100))
    duration_minutes = Column(Integer, default=30)
    steps_json = Column(Text) # JSON list of steps

    time_slots = relationship("TimeSlot", back_populates="service")
    appointments = relationship("Appointment", back_populates="service")

class RTOOffice(Base):
    __tablename__ = "RTO_OFFICE"

    office_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    name = Column(String(150), nullable=False)
    district = Column(String(100), nullable=False)
    address = Column(Text, nullable=False)
    latitude = Column(Float)
    longitude = Column(Float)
    operating_hours = Column(Text) # JSON string

    time_slots = relationship("TimeSlot", back_populates="office")
    appointments = relationship("Appointment", back_populates="office")

class TimeSlot(Base):
    __tablename__ = "TIME_SLOT"

    slot_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    office_id = Column(Integer, ForeignKey("RTO_OFFICE.office_id"), nullable=False)
    service_id = Column(Integer, ForeignKey("RTO_SERVICE.service_id"), nullable=False)
    slot_date = Column(Date, nullable=False)
    start_time = Column(Time, nullable=False)
    end_time = Column(Time, nullable=False)
    max_capacity = Column(Integer, nullable=False)
    booked_count = Column(Integer, default=0)
    is_active = Column(Boolean, default=True)

    office = relationship("RTOOffice", back_populates="time_slots")
    service = relationship("RTOService", back_populates="time_slots")
    appointments = relationship("Appointment", back_populates="slot")

class Appointment(Base):
    __tablename__ = "APPOINTMENT"

    appointment_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    application_id = Column(String(50), unique=True, index=True) # TN-XXXX-XXXXXX
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)
    service_id = Column(Integer, ForeignKey("RTO_SERVICE.service_id"), nullable=False)
    office_id = Column(Integer, ForeignKey("RTO_OFFICE.office_id"), nullable=False)
    slot_id = Column(Integer, ForeignKey("TIME_SLOT.slot_id"), nullable=False)
    status = Column(String(50), default="Scheduled") # Scheduled, Completed, Cancelled, Pending
    payment_status = Column(String(50), default="Unpaid") # Unpaid, Paid, Refunded
    payment_ref = Column(String(100))
    documents_json = Column(Text) # JSON of uploaded docs
    notes = Column(Text)
    created_at = Column(DateTime, default=datetime.utcnow)

    user = relationship("User", back_populates="appointments")
    service = relationship("RTOService", back_populates="appointments")
    office = relationship("RTOOffice", back_populates="appointments")
    slot = relationship("TimeSlot", back_populates="appointments")
    payment = relationship("Payment", back_populates="appointment", uselist=False)
    tracking_events = relationship("TrackingEvent", back_populates="appointment")

class Vehicle(Base):
    __tablename__ = "VEHICLE"

    vehicle_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)
    reg_number = Column(String(20), unique=True, index=True, nullable=False)
    make = Column(String(100))
    model = Column(String(100))
    year = Column(Integer)
    fuel_type = Column(String(50))
    category = Column(String(100)) # Two Wheeler, LMV, etc.
    tax_expiry = Column(Date)

    user = relationship("User", back_populates="vehicles")

class Document(Base):
    __tablename__ = "DOCUMENT"

    doc_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)
    doc_type = Column(String(100), nullable=False) # License, RC, Insurance, etc.
    doc_number = Column(String(100))
    file_url = Column(String(500), nullable=False)
    issue_date = Column(Date)
    expiry_date = Column(Date)
    is_verified = Column(Boolean, default=False)

    user = relationship("User", back_populates="documents")

class TrackingEvent(Base):
    __tablename__ = "TRACKING_EVENT"

    event_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    appointment_id = Column(Integer, ForeignKey("APPOINTMENT.appointment_id"), nullable=False)
    status = Column(String(100), nullable=False)
    description = Column(Text)
    officer_name = Column(String(150))
    timestamp = Column(DateTime, default=datetime.utcnow)

    appointment = relationship("Appointment", back_populates="tracking_events")

class Payment(Base):
    __tablename__ = "PAYMENT"

    payment_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)
    appointment_id = Column(Integer, ForeignKey("APPOINTMENT.appointment_id"), nullable=False)
    amount = Column(Float, nullable=False)
    method = Column(String(50))
    status = Column(String(50), default="Pending")
    gateway_ref = Column(String(100))
    created_at = Column(DateTime, default=datetime.utcnow)

    appointment = relationship("Appointment", back_populates="payment")

class Feedback(Base):
    __tablename__ = "FEEDBACK"

    feedback_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    comments = Column(Text)
    rating = Column(Integer)
    feedback_date = Column(Date, default=date.today)
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)

    user = relationship("User", back_populates="feedbacks")

class Notification(Base):
    __tablename__ = "NOTIFICATION"

    notification_id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("USER.user_id"), nullable=False)
    title = Column(String(200), nullable=False)
    body = Column(Text, nullable=False)
    type = Column(String(50))
    is_read = Column(Boolean, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    user = relationship("User", back_populates="notifications")
