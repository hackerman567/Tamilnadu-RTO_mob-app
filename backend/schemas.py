from pydantic import BaseModel, EmailStr, Field
from typing import List, Optional, Any
from datetime import datetime, date, time

# --- Base Schemas ---

class UserBase(BaseModel):
    name: str
    email: EmailStr
    phone: Optional[str] = None
    address: Optional[str] = None
    profile_photo_url: Optional[str] = None

class UserCreate(UserBase):
    password: str
    aadhaar_number: Optional[str] = None # Masked on input, hashed on storage

class User(UserBase):
    user_id: int
    is_verified: bool
    registration_date: datetime

    class Config:
        from_attributes = True

# --- RTO Service Schemas ---

class RTOServiceBase(BaseModel):
    service_name: str
    description: Optional[str] = None
    category: Optional[str] = None
    required_documents: Optional[str] = None
    fees: float
    processing_time: Optional[str] = None
    duration_minutes: int
    steps_json: Optional[str] = None

class RTOService(RTOServiceBase):
    service_id: int

    class Config:
        from_attributes = True

# --- RTO Office Schemas ---

class RTOOfficeBase(BaseModel):
    name: str
    district: str
    address: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    operating_hours: Optional[str] = None

class RTOOffice(RTOOfficeBase):
    office_id: int

    class Config:
        from_attributes = True

# --- Time Slot Schemas ---

class TimeSlotBase(BaseModel):
    office_id: int
    service_id: int
    slot_date: date
    start_time: time
    end_time: time
    max_capacity: int
    booked_count: int
    is_active: bool

class TimeSlot(TimeSlotBase):
    slot_id: int

    class Config:
        from_attributes = True

# --- Appointment Schemas ---

class AppointmentBase(BaseModel):
    service_id: int
    office_id: int
    slot_id: int
    notes: Optional[str] = None
    documents_json: Optional[str] = None

class AppointmentCreate(AppointmentBase):
    pass

class Appointment(AppointmentBase):
    appointment_id: int
    application_id: Optional[str]
    user_id: int
    status: str
    payment_status: str
    payment_ref: Optional[str]
    created_at: datetime
    service: RTOService
    office: RTOOffice
    slot: TimeSlot

    class Config:
        from_attributes = True

# --- Tracking Schemas ---

class TrackingEventBase(BaseModel):
    status: str
    description: Optional[str] = None
    officer_name: Optional[str] = None
    timestamp: datetime

class TrackingEvent(TrackingEventBase):
    event_id: int
    appointment_id: int

    class Config:
        from_attributes = True

# --- Document Schemas ---

class DocumentBase(BaseModel):
    doc_type: str
    doc_number: Optional[str] = None
    issue_date: Optional[date] = None
    expiry_date: Optional[date] = None

class DocumentCreate(DocumentBase):
    file_url: str

class Document(DocumentBase):
    doc_id: int
    user_id: int
    file_url: str
    is_verified: bool

    class Config:
        from_attributes = True

# --- Vehicle Schemas ---

class VehicleBase(BaseModel):
    reg_number: str
    make: Optional[str] = None
    model: Optional[str] = None
    year: Optional[int] = None
    fuel_type: Optional[str] = None
    category: Optional[str] = None
    tax_expiry: Optional[date] = None

class Vehicle(VehicleBase):
    vehicle_id: int
    user_id: int

    class Config:
        from_attributes = True

# --- Payment Schemas ---

class PaymentBase(BaseModel):
    amount: float
    method: Optional[str] = None

class PaymentCreate(PaymentBase):
    appointment_id: int

class Payment(PaymentBase):
    payment_id: int
    user_id: int
    appointment_id: int
    status: str
    gateway_ref: Optional[str]
    created_at: datetime

    class Config:
        from_attributes = True

# --- Auth Schemas ---

class Token(BaseModel):
    access_token: str
    token_type: str

class TokenData(BaseModel):
    email: Optional[str] = None

class OTPRequest(BaseModel):
    phone: str

class OTPVerify(BaseModel):
    phone: str
    otp: str

# --- Dashboard Schemas ---

class UserStats(BaseModel):
    completed: int
    pending: int
    upcoming: int
    total: int

# --- Notification Schemas ---

class NotificationBase(BaseModel):
    title: str
    body: str
    type: Optional[str] = None

class Notification(NotificationBase):
    notification_id: int
    user_id: int
    is_read: bool
    created_at: datetime

    class Config:
        from_attributes = True
