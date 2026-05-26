# CareNova — Premium Medical Appointment & Consultation Hub

CareNova is an elegant, modern, and high-performance cross-platform medical appointment booking and healthcare management application built using **Flutter** and **Firebase**. 

This project was designed and developed by **Abdelali Saadali** as a final module project.

---

## 🌟 Project Overview

CareNova addresses the need for seamless doctor-patient interactions. Rather than utilizing generic Material design components, CareNova adopts a bespoke, premium design language featuring a clean ivory color palette, custom glassmorphic cards, smooth micro-animations, and the elegant **Public Sans** typography.

The application implements a robust **Role-Based Shell architecture**, creating distinct app experiences for patients and doctors:
* **Patients** can search for specialists, view clinic locations on an interactive custom map, request appointments, and track their history.
* **Doctors** receive their own specialized medical dashboard to manage incoming appointment requests, reschedule visits, track their schedule, and view patient records.

---

## ✨ Features

### 🔐 Authentication & Onboarding
* **Interactive Onboarding**: A 3-screen slider introducing CareNova's key benefits, saved locally using `SharedPreferences` to ensure it only runs on the first launch.
* **Google Sign-In**: Integration for secure, single-tap authentication.
* **Email & Password Authentication**: Full validation, password-reset workflows, and instant creation of role-specific documents in Firestore (`patients` or `doctors`).
* **Offline Resiliency**: Uses local `SharedPreferences` caching to permit offline entry for returning users if Firebase services are temporarily unavailable.

### 🏥 Patient Portal
* **Dashboard / Home**: Personalized welcome greeting, quick navigation slots, and recommendations for top medical specialties (Cardiology, Pediatrics, Neurology, etc.).
* **Doctor Discovery**: Interactive search, filtering by specialty, and comprehensive details screens showing biographies, reviews, slot selectors, and pricing.
* **Appointment Booking**: Clean validation fields (reason for visit, optional doctor notes) that automatically populate schemas with `clinicName`, `address`, and push-notification triggers.
* **Notifications Center**: Real-time alerts keeping patients updated when their appointment is accepted, rescheduled, or cancelled.

### 🩺 Doctor Workspace (`DoctorShell`)
* **Live Workspace Analytics**: Quick glance metrics showing the total number of patients, pending requests, and upcoming consultations.
* **Appointment Requests Queue**: Segregated tabs for **Pending**, **Accepted**, **Completed**, and **Cancelled** requests allowing the doctor to:
  * **Accept** or **Decline** (declining updates the status to `"cancelled"`).
  * **Reschedule** (opens a date/time picker dialog).
  * **Mark Completed** (updates status to `"completed"`).
* **Schedule Tracker**: View calendar of upcoming confirmed slots.
* **Patient List**: Access records of all patients who have scheduled appointments with the doctor.
* **Profile Settings**: Edit biography, clinic address, and medical specialty settings.

### 🗺️ Interactive Casablanca Map Locator
* **Custom Mock Map Canvas**: Uses custom paths and coordinate mappings to render Casablanca's boulevards (Bd Anfa, Bd Zerktouni) and clinic markers without heavy, paid Google Maps SDK APIs.
* **Zoom & Pan**: Wrapped in `InteractiveViewer` supporting dynamic pinch-to-zoom and drag gestures (`minScale: 0.8`, `maxScale: 2.5`).
* **Get Directions**: Integrates native browser launches via `url_launcher` to redirect to Google Maps coordinates externally when navigating to a clinic.

---

## 🛠️ Tech Stack & Architecture

* **Framework**: Flutter (Dart SDK)
* **Backend Services**: Firebase Core, Firebase Auth, Cloud Firestore
* **Storage & Caching**: SharedPreferences
* **Typography**: Google Fonts (Public Sans)
* **Icons**: Lucide Icons
* **Navigation**: Declarative routing with custom shell configurations (`PatientShell`, `DoctorShell`)

---

## 🚀 Getting Started

### Prerequisites
Make sure you have the Flutter SDK installed on your system. 

```bash
flutter --version
```

### Installation

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd Projet_de_fin_de_module
   ```

2. **Retrieve dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**:
   * Add your `google-services.json` file inside the `android/app/` directory.
   * Verify/configure your Firebase options inside `lib/firebase_options.dart`.

4. **Verify Lints & Tests**:
   ```bash
   flutter analyze
   flutter test
   ```

5. **Run the Application**:
   ```bash
   flutter run
   ```

6. **Build Release APK**:
   ```bash
   flutter build apk --release
   ```

---

## 👨‍💻 Author

Created with care and dedication by **Abdelali Saadali**.
