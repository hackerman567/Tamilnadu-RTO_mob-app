import os
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from typing import List
from datetime import timedelta, date

import models, schemas, crud, auth
from database import SessionLocal, engine

models.Base.metadata.create_all(bind=engine)

app = FastAPI(title="Tamil Nadu Digital RTO Portal API")

cors_origins = os.getenv("CORS_ORIGINS", "*").split(",")
app.add_middleware(
    CORSMiddleware,
    allow_origins=[origin.strip() for origin in cors_origins],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def root():
    return {"message": "Tamil Nadu Digital RTO Portal API", "docs": "/docs"}

@app.get("/health")
def health_check():
    return {"status": "ok"}

# Dependency
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="auth/login")

async def get_current_user(db: Session = Depends(get_db), token: str = Depends(oauth2_scheme)):
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    email = auth.verify_token(token, credentials_exception)
    user = crud.get_user_by_email(db, email=email)
    if user is None:
        raise credentials_exception
    return user

# --- AUTH ENDPOINTS ---

@app.post("/auth/register", response_model=schemas.User)
def register(user: schemas.UserCreate, db: Session = Depends(get_db)):
    db_user = crud.get_user_by_email(db, email=user.email)
    if db_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    return crud.create_user(db=db, user=user)

@app.post("/auth/login", response_model=schemas.Token)
def login(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = auth.authenticate_user(db, form_data.username, form_data.password)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token_expires = timedelta(minutes=auth.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = auth.create_access_token(
        data={"sub": user.email}, expires_delta=access_token_expires
    )
    return {"access_token": access_token, "token_type": "bearer"}

@app.get("/auth/profile", response_model=schemas.User)
def get_profile(current_user: models.User = Depends(get_current_user)):
    return current_user

# --- SERVICE & OFFICE ENDPOINTS ---

@app.get("/services", response_model=List[schemas.RTOService])
def read_services(db: Session = Depends(get_db)):
    return crud.get_services(db)

@app.get("/offices", response_model=List[schemas.RTOOffice])
def read_offices(district: str = None, db: Session = Depends(get_db)):
    return crud.get_offices(db, district)

@app.get("/slots", response_model=List[schemas.TimeSlot])
def read_slots(office_id: int, service_id: int, date_str: str, db: Session = Depends(get_db)):
    slot_date = date.fromisoformat(date_str)
    return crud.get_slots(db, office_id, service_id, slot_date)

# --- APPOINTMENT ENDPOINTS ---

@app.post("/appointments/book", response_model=schemas.Appointment)
def book_appointment(appointment: schemas.AppointmentCreate, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    db_appointment = crud.create_appointment(db, appointment, current_user.user_id)
    if not db_appointment:
        raise HTTPException(status_code=400, detail="Slot is full or unavailable")
    return db_appointment

@app.get("/appointments/my", response_model=List[schemas.Appointment])
def read_user_appointments(db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.get_user_appointments(db, current_user.user_id)

# --- TRACKING ENDPOINTS ---

@app.get("/track/{application_id}", response_model=List[schemas.TrackingEvent])
def track_application(application_id: str, db: Session = Depends(get_db)):
    return crud.get_tracking(db, application_id)

# --- USER STATS ---

@app.get("/user/stats", response_model=schemas.UserStats)
def read_user_stats(db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.get_user_stats(db, current_user.user_id)

# --- DOCUMENT VAULT ---

@app.get("/documents/my", response_model=List[schemas.Document])
def read_user_documents(db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.get_user_documents(db, current_user.user_id)

@app.post("/documents/upload", response_model=schemas.Document)
def upload_document(document: schemas.DocumentCreate, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.create_document(db, document, current_user.user_id)

# --- VEHICLE & TAX ---

@app.get("/vehicles/my", response_model=List[schemas.Vehicle])
def read_user_vehicles(db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.get_user_vehicles(db, current_user.user_id)

# --- PAYMENTS ---

@app.post("/payments/pay", response_model=schemas.Payment)
def make_payment(payment: schemas.PaymentCreate, db: Session = Depends(get_db), current_user: models.User = Depends(get_current_user)):
    return crud.create_payment(db, payment, current_user.user_id)

# --- STARTUP SEEDING ---

@app.on_event("startup")
def startup_event():
    # Seeding logic will be handled by a separate script seed_data.py for more control
    # But we ensure tables are created
    models.Base.metadata.create_all(bind=engine)
