#!/bin/bash
# RTO Backend Startup Script (Inside Backend Folder)
cd /d/dbms/backend
echo "Activating virtual environment..."
source venv/Scripts/activate
echo "Starting FastAPI server on port 8000..."
uvicorn main:app --reload --port 8000 --host 127.0.0.1
