# Doodh-Khata Flutter App – Claude AI Instructions

## Objective

Build a production-ready Flutter mobile app called "Doodh-Khata" to track daily milk consumption and monthly billing.

---

## Tech Stack

- Flutter (latest stable)
- State Management: Getx (recommended)
- Architecture: Clean Architecture (MVC)
- Folder structure (Bindings, controllers, constants, helper, model, view, widgets, services and etc)

---

## Core Features to Implement

## LOGIN screen

- Login user with google only
- Save the data to the database

### 1. Home Screen

- Show list of months
- Each month displays:
  - Total liters
  - Total amount

- Tap → navigate to Month Details screen

---

### 2. Month Details Screen

- List all daily milk records
- Show:
  - Date
  - Liters
  - Price per liter
  - Total amount

- Show summary at top:
  - Total liters
  - Total amount

---

### 3. Add/Edit Record Screen

Fields:

- Date picker (default today)
- Milk in liters (decimal input) (pre available options from 0 1, 1.5 , 2 and so on up to 5)
- Provide a text field to add custom value in liter
- Price per liter

Logic:

- Auto calculate total = liters × price

---

### 4. Features

- Add record
- Edit record
- Delete record
- Auto-create month when adding entry
- Prefill last used price

---

### 5. Data Models

MilkEntry:

- id (String)
- date (DateTime)
- liters (double)
- pricePerLiter (double)
- total (double)
- monthId (String)

Month:

- id (String)
- year (int)
- month (int)
- totalLiters (double)
- totalAmount (double)

---

### 6. Database

- Use Firebase

---

### 7. UI Guidelines

- Simple and clean UI
- Large touch targets
- Minimal text
- Use Material Design

---

### 8. Extra Features

- Settings screen:
  - Default price per liter

- Export monthly report as PDF
- Share report

---

### 9. Code Quality

- Use modular structure
- Separate UI, logic, and data
- Write reusable widgets
- Follow null safety

---

## Deliverables

- Complete Flutter project
- Well-structured folders
- Working UI and logic
- Clean, readable code
