import sys
import os
from datetime import date, time, timedelta, datetime
from sqlalchemy.orm import Session
import json
import hashlib

# Add parent directory to path to import models, database, etc.
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from database import SessionLocal, engine
import models, auth

def get_sha256(text: str):
    return hashlib.sha256(text.encode()).hexdigest()

def seed_db():
    db = SessionLocal()
    
    # Clean existing data to avoid duplicates
    models.Base.metadata.drop_all(bind=engine)
    models.Base.metadata.create_all(bind=engine)

    # 1. Seed Services
    services = [
        {
            "name": "Learner's License (LLR)",
            "desc": "First step towards a driving license. Required for practice.",
            "cat": "License",
            "fee": 230.0,
            "docs": ["Aadhaar", "Age Proof", "Address Proof", "Photo"],
            "steps": ["Online Application", "Fee Payment", "LLR Test at RTO", "Digital Issuance"]
        },
        {
            "name": "Permanent Driving License",
            "desc": "Official document permitting to operate a motor vehicle.",
            "cat": "License",
            "fee": 800.0,
            "docs": ["LLR", "Vehicle for Test", "Aadhaar", "Medical Cert"],
            "steps": ["Apply after 30 days of LLR", "Book Test Slot", "Driving Test", "License Dispatch"]
        },
        {
            "name": "Vehicle Registration (New)",
            "desc": "Registering a new motor vehicle with state authorities.",
            "cat": "Registration",
            "fee": 1500.0,
            "docs": ["Sale Certificate", "Insurance", "Address Proof", "PAN"],
            "steps": ["Dealer Submission", "Temp Registration", "RTO Inspection", "Smart Card Issue"]
        },
        {
            "name": "Transfer of Ownership",
            "desc": "Transferring vehicle registration from seller to buyer.",
            "cat": "Registration",
            "fee": 500.0,
            "docs": ["RC Original", "Form 29 & 30", "Insurance", "PUC"],
            "steps": ["Form Submission", "Verification", "Fee Payment", "New RC Issuance"]
        },
        {
            "name": "Fitness Certificate Renewal",
            "desc": "Ensuring transport vehicles meet safety and emission standards.",
            "cat": "Certificate",
            "fee": 600.0,
            "docs": ["RC Original", "Tax Proof", "Permit", "Old FC"],
            "steps": ["Online Apply", "Inspection at RTO", "Certificate Issue"]
        },
        {
            "name": "Road Tax Payment",
            "desc": "Annual or Lifetime tax for using road infrastructure.",
            "cat": "Tax",
            "fee": 0.0, # Calculated dynamically
            "docs": ["RC Book", "Previous Tax Receipt"],
            "steps": ["Enter Vehicle No", "Fetch Amount", "Secure Pay", "Download Receipt"]
        },
        {
            "name": "NOC Issuance",
            "desc": "No Objection Certificate for moving vehicle to another state.",
            "cat": "Others",
            "fee": 300.0,
            "docs": ["RC Original", "Insurance", "PUC", "Chassis Pencil Print"],
            "steps": ["Police Verification", "RTO Apply", "NOC Issuance"]
        },
        {
            "name": "Address Change in RC",
            "desc": "Updating new residential address in vehicle records.",
            "cat": "Registration",
            "fee": 400.0,
            "docs": ["RC Original", "New Address Proof", "Insurance"],
            "steps": ["Apply Online", "Verification", "New RC Dispatch"]
        },
        {
            "name": "Duplicate DL Issuance",
            "desc": "Issue a replacement license if original is lost or damaged.",
            "cat": "License",
            "fee": 500.0,
            "docs": ["FIR Copy", "Affidavit", "LLR/DL copy if avail"],
            "steps": ["FIR File", "Online Apply", "Verification", "License Dispatch"]
        },
        {
            "name": "International Driving Permit",
            "desc": "License valid for driving in foreign countries.",
            "cat": "License",
            "fee": 1000.0,
            "docs": ["Valid DL", "Passport", "Visa", "Flight Ticket"],
            "steps": ["Apply at Home RTO", "Document Verification", "Instant Issuance"]
        }
    ]

    for s in services:
        if not db.query(models.RTOService).filter(models.RTOService.service_name == s["name"]).first():
            db_service = models.RTOService(
                service_name=s["name"],
                description=s["desc"],
                category=s["cat"],
                fees=s["fee"],
                required_documents=json.dumps(s["docs"]),
                steps_json=json.dumps(s["steps"]),
                processing_time="7-10 Days",
                duration_minutes=30
            )
            db.add(db_service)
    
    db.commit()

    # 2. Seed RTO Offices
    offices = [
        {"name": "Chennai Central (Vepery)", "dist": "Chennai", "addr": "New No. 1, Old No. 12, Purasawalkam, Chennai - 600007"},
        {"name": "Chennai South (Adyar)", "dist": "Chennai", "addr": "4th Cross St, Rajah Annamalai Puram, Chennai - 600028"},
        {"name": "Coimbatore North", "dist": "Coimbatore", "addr": "Mettupalayam Rd, Coimbatore - 641043"},
        {"name": "Madurai South", "dist": "Madurai", "addr": "Ellis Nagar, Madurai - 625010"},
        {"name": "Salem East", "dist": "Salem", "addr": "Collectorate Campus, Salem - 636001"},
        {"name": "Trichy West", "dist": "Tiruchirappalli", "addr": "Pudukkottai Main Rd, Tiruchirappalli - 620020"},
        {"name": "Vellore RTO", "dist": "Vellore", "addr": "Katpadi Rd, Vellore - 632001"},
        {"name": "Erode West", "dist": "Erode", "addr": "Perundurai Rd, Erode - 638011"}
    ]

    for o in offices:
        if not db.query(models.RTOOffice).filter(models.RTOOffice.name == o["name"]).first():
            db_office = models.RTOOffice(
                name=o["name"],
                district=o["dist"],
                address=o["addr"],
                latitude=13.0827, # Sample
                longitude=80.2707,
                operating_hours=json.dumps({"mon-fri": "09:00 - 17:00", "sat": "09:00 - 13:00"})
            )
            db.add(db_office)
    
    db.commit()

    # 3. Seed Time Slots (for the next 30 days)
    all_services = db.query(models.RTOService).all()
    all_offices = db.query(models.RTOOffice).all()
    
    if db.query(models.TimeSlot).count() == 0:
        for office in all_offices:
            for service in all_services:
                for day in range(30):
                    slot_date = date.today() + timedelta(days=day)
                    if slot_date.weekday() == 6: continue # Skip Sunday
                    
                    # 9 AM to 5 PM, 1 hour intervals
                    for h in range(9, 17):
                        db_slot = models.TimeSlot(
                            office_id=office.office_id,
                            service_id=service.service_id,
                            slot_date=slot_date,
                            start_time=time(h, 0),
                            end_time=time(h + 1, 0),
                            max_capacity=10,
                            booked_count=0
                        )
                        db.add(db_slot)
    
    db.commit()

    # 4. Seed a Sample User
    if not db.query(models.User).filter(models.User.email == "aravind@example.com").first():
        hashed_password = auth.get_password_hash("password123")
        user = models.User(
            name="Aravind Kumar",
            email="aravind@example.com",
            password=hashed_password,
            phone="9876543210",
            aadhaar_hash=get_sha256("123412341234"),
            address=json.dumps({"door": "42", "street": "Gandhi St", "city": "Chennai", "district": "Chennai", "pincode": "600001"}),
            is_verified=True
        )
        db.add(user)
        db.commit()
        db.refresh(user)
        
        # Add a vehicle for him
        vehicle = models.Vehicle(
            user_id=user.user_id,
            reg_number="TN-01-AB-1234",
            make="Yamaha",
            model="R15 V4",
            year=2023,
            fuel_type="Petrol",
            category="Two Wheeler",
            tax_expiry=date(2025, 4, 27)
        )
        db.add(vehicle)
        
        # Add a document
        doc = models.Document(
            user_id=user.user_id,
            doc_type="Driving License",
            doc_number="TN01 20230001234",
            file_url="https://example.com/dl.jpg",
            issue_date=date(2023, 1, 1),
            expiry_date=date(2033, 1, 1),
            is_verified=True
        )
        db.add(doc)
        db.commit()

    print("Database seeded successfully!")
    db.close()

if __name__ == "__main__":
    seed_db()
