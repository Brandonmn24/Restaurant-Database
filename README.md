# Restaurant Management System UI

A simple Tkinter-based UI for managing a restaurant database system.

## Requirements

- Python 3.x
- PostgreSQL database
- Required Python packages (install via `pip install -r requirements.txt`):
  - psycopg2-binary
  - tk

## Setup

1. Ensure you have Python 3.x installed
2. Install required packages:
   ```bash
   pip install -r requirements.txt
   ```
3. Make sure you have access to a PostgreSQL database with the restaurant schema

## Running the Application

1. Run the application:
   ```bash
   python restaurant_ui.py
   ```
2. Enter your PostgreSQL connection details when prompted:
   - Host
   - Database name
   - User
   - Password

## Features

The application provides three main screens:

1. **CRUD Operations**
   - Insert, Update, and Delete operations for:
     - Customers
     - Employees
     - Reservations

2. **Table View**
   - View contents of any selected table
   - Data displayed in a scrollable grid

3. **Supervisor Hours View**
   - Display total hours worked under each supervisor 