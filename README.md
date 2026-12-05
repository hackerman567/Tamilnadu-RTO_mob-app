# 🚗 Tamil Nadu RTO Slot Optimization App

A complete mobile application for booking and managing RTO service appointments in Tamil Nadu.

---

## 📁 Project Structure

```
rto-app/
├── backend/              ← FastAPI Python backend
│   ├── main.py           ← All REST API endpoints
│   ├── models.py         ← SQLAlchemy ORM models
│   ├── schemas.py        ← Pydantic request/response models
│   ├── auth.py           ← JWT authentication
│   ├── crud.py           ← Database CRUD operations
│   ├── database.py       ← SQLite connection setup
│   └── requirements.txt
│
└── flutter_app/          ← Flutter mobile frontend
    └── lib/
        ├── main.dart               ← App entry, routing, theme
        ├── models/                 ← Data models
        ├── services/               ← API, Auth, Notification services
        ├── screens/                ← All UI screens
        └── widgets/                ← Reusable UI components
```

---

## ⚙️ Backend Setup (FastAPI)

```bash
cd backend

# Create virtual environment
python -m venv venv
.\venv\Scripts\activate        # Windows
# source venv/bin/activate     # Mac/Linux

# Install dependencies
pip install -r requirements.txt

# Start the server
uvicorn main:app --reload --port 8000
```

- API runs at: **http://localhost:8000**
- Swagger docs: **http://localhost:8000/docs**
- ReDoc: **http://localhost:8000/redoc**

### API Endpoints Summary

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /auth/register | Register new user |
| POST | /auth/login | Login (returns JWT) |
| GET | /services | List all RTO services |
| GET | /services/{id} | Service details |
| GET | /slots?service_id=&date= | Available slots by date |
| GET | /slots/{id} | Slot details |
| POST | /appointments | Create appointment |
| GET | /appointments | User's appointments |
| PUT | /appointments/{id} | Reschedule |
| DELETE | /appointments/{id} | Cancel |
| POST | /payments/initiate | Create payment |
| POST | /payments/verify | Verify payment |
| GET | /payments/{appointment_id} | Payment status |
| POST | /notifications/send-sms | Send SMS (simulated) |
| GET | /notifications | User notifications |
| POST | /feedback | Submit feedback |

---

## 📱 Flutter App Setup

```bash
cd flutter_app

# Install Flutter dependencies
flutter pub get

# Run on connected device or emulator
flutter run

# Build APK for Android
flutter build apk --release
```

### Screens

| Screen | Description |
|--------|-------------|
| Login / Register | JWT auth with offline demo fallback |
| Home | Service grid, stats, pull-to-refresh |
| Services | Searchable list of all RTO services |
| Service Detail | Fees, docs, queue status, cancellation policy |
| Document Checklist | Interactive checklist with progress bar |
| Slot Selection | Calendar + real-time slot capacity |
| Booking Confirmation | Summary, payment simulation |
| My Appointments | Upcoming/Past tabs, cancel, reschedule |
| Profile | Stats, feedback, logout |
| Notifications | SMS/reminder history |
| Admin Dashboard | Stats, service bars, bookings table |

---

## 🗄️ Database (SQLite → PostgreSQL ready)

The app uses **SQLite** by default (zero setup). To switch to PostgreSQL:

1. Open `backend/database.py`
2. Change:
   ```python
   SQLALCHEMY_DATABASE_URL = "sqlite:///./rtoapp.db"
   ```
   to:
   ```python
   SQLALCHEMY_DATABASE_URL = "postgresql://user:password@localhost/rtoapp"
   ```
3. Add `psycopg2-binary` to `requirements.txt` and reinstall.

---

## 🔑 Key Features

- ✅ JWT User Authentication
- ✅ Real-time Slot Availability with capacity bar
- ✅ Interactive Document Checklist
- ✅ Cancellation Policy (48-hr rule)
- ✅ Payment Flow (Simulated Razorpay)
- ✅ SMS Notifications (Twilio-ready via backend)
- ✅ Queue Status Display
- ✅ Admin Analytics Dashboard
- ✅ Feedback & Star Rating System
- ✅ Pull-to-refresh, IndexedStack navigation
- ✅ Offline / demo-mode fallback

---

## 📊 Database Schema

8 tables with full referential integrity:

`USER` → `APPOINTMENT` ← `RTO_SERVICE` ← `TIME_SLOT`  
`APPOINTMENT` → `PAYMENT`  
`USER` → `FEEDBACK`  
`USER` → `NOTIFICATION`

---

## 🚀 Quick Demo

1. Start backend: `uvicorn main:app --reload` in `/backend`
2. Run app: `flutter run` in `/flutter_app`
3. Register → Login → Browse Services → Select Slot → Book → Pay
