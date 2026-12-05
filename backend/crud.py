from sqlalchemy.orm import Session
from sqlalchemy import func
import models, schemas, auth
from datetime import date, datetime
import random
import string

# --- User CRUD ---

def get_user_by_email(db: Session, email: str):
    return db.query(models.User).filter(models.User.email == email).first()

def get_user_by_phone(db: Session, phone: str):
    return db.query(models.User).filter(models.User.phone == phone).first()

def create_user(db: Session, user: schemas.UserCreate):
    hashed_password = auth.get_password_hash(user.password)
    # Mask aadhaar for hashing simulation
    aadhaar_hash = None
    if user.aadhaar_number:
        aadhaar_hash = auth.get_password_hash(user.aadhaar_number) # Simple simulation
    
    db_user = models.User(
        name=user.name,
        email=user.email,
        password=hashed_password,
        phone=user.phone,
        address=user.address,
        aadhaar_hash=aadhaar_hash,
        profile_photo_url=user.profile_photo_url
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user

def get_user_stats(db: Session, user_id: int):
    completed = db.query(models.Appointment).filter(
        models.Appointment.user_id == user_id, 
        models.Appointment.status == "Completed"
    ).count()
    pending = db.query(models.Appointment).filter(
        models.Appointment.user_id == user_id, 
        models.Appointment.status.in_(["Scheduled", "Pending"])
    ).count()
    upcoming = db.query(models.Appointment).filter(
        models.Appointment.user_id == user_id, 
        models.Appointment.status == "Scheduled"
    ).count()
    total = db.query(models.Appointment).filter(models.Appointment.user_id == user_id).count()
    
    return schemas.UserStats(
        completed=completed,
        pending=pending,
        upcoming=upcoming,
        total=total
    )

# --- Service & Office CRUD ---

def get_services(db: Session):
    return db.query(models.RTOService).all()

def get_offices(db: Session, district: str = None):
    query = db.query(models.RTOOffice)
    if district:
        query = query.filter(models.RTOOffice.district == district)
    return query.all()

def get_slots(db: Session, office_id: int, service_id: int, slot_date: date):
    return db.query(models.TimeSlot).filter(
        models.TimeSlot.office_id == office_id,
        models.TimeSlot.service_id == service_id,
        models.TimeSlot.slot_date == slot_date,
        models.TimeSlot.is_active == True
    ).all()

# --- Appointment CRUD ---

def generate_application_id():
    chars = string.ascii_uppercase + string.digits
    rand = ''.join(random.choice(chars) for _ in range(6))
    return f"TN-{date.today().year}-{rand}"

def create_appointment(db: Session, appointment: schemas.AppointmentCreate, user_id: int):
    # Check slot capacity
    slot = db.query(models.TimeSlot).filter(models.TimeSlot.slot_id == appointment.slot_id).first()
    if not slot or slot.booked_count >= slot.max_capacity:
        return None
    
    db_appointment = models.Appointment(
        application_id=generate_application_id(),
        user_id=user_id,
        service_id=appointment.service_id,
        office_id=appointment.office_id,
        slot_id=appointment.slot_id,
        notes=appointment.notes,
        documents_json=appointment.documents_json,
        status="Scheduled"
    )
    
    # Update slot count
    slot.booked_count += 1
    
    db.add(db_appointment)
    db.commit()
    db.refresh(db_appointment)
    
    # Add initial tracking event
    create_tracking_event(db, db_appointment.appointment_id, "Application Submitted", "Your application has been successfully submitted.")
    
    return db_appointment

def get_user_appointments(db: Session, user_id: int):
    return db.query(models.Appointment).filter(models.Appointment.user_id == user_id).all()

# --- Tracking CRUD ---

def create_tracking_event(db: Session, appointment_id: int, status: str, description: str = None, officer: str = "System"):
    db_event = models.TrackingEvent(
        appointment_id=appointment_id,
        status=status,
        description=description,
        officer_name=officer
    )
    db.add(db_event)
    db.commit()
    return db_event

def get_tracking(db: Session, application_id: str):
    appointment = db.query(models.Appointment).filter(models.Appointment.application_id == application_id).first()
    if not appointment:
        return []
    return db.query(models.TrackingEvent).filter(models.TrackingEvent.appointment_id == appointment.appointment_id).order_by(models.TrackingEvent.timestamp.desc()).all()

# --- Document CRUD ---

def get_user_documents(db: Session, user_id: int):
    return db.query(models.Document).filter(models.Document.user_id == user_id).all()

def create_document(db: Session, document: schemas.DocumentCreate, user_id: int):
    db_doc = models.Document(**document.dict(), user_id=user_id)
    db.add(db_doc)
    db.commit()
    db.refresh(db_doc)
    return db_doc

# --- Vehicle CRUD ---

def get_user_vehicles(db: Session, user_id: int):
    return db.query(models.Vehicle).filter(models.Vehicle.user_id == user_id).all()

# --- Payment CRUD ---

def create_payment(db: Session, payment: schemas.PaymentCreate, user_id: int):
    db_payment = models.Payment(
        user_id=user_id,
        appointment_id=payment.appointment_id,
        amount=payment.amount,
        method=payment.method,
        status="Paid", # Simulated success
        gateway_ref=f"REF-{random.randint(100000, 999999)}"
    )
    
    # Update appointment payment status
    appointment = db.query(models.Appointment).filter(models.Appointment.appointment_id == payment.appointment_id).first()
    if appointment:
        appointment.payment_status = "Paid"
        appointment.payment_ref = db_payment.gateway_ref
    
    db.add(db_payment)
    db.commit()
    db.refresh(db_payment)
    return db_payment
