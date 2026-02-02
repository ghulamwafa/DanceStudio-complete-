# DanceStudio

A SwiftUI iOS app for browsing dance classes, booking sessions, and managing studio operations.

Author: Ghulam Abbas Wafa

## Overview
DanceStudio is a demo-ready mobile app focused on the full booking flow:
- Students browse classes, filter by level/city/trainer, and book a time slot.
- Bookings are created as **pending** and reviewed by an admin.
- Admin can confirm, reject, or delete requests and manage classes, trainers, and time slots.

## Roles
The app uses one **Admin** role and one **Student** role. If your teacher wants “Main Admin” vs “Studio Admin,” note that the current code treats them the same:
- **Main Admin / Studio Admin (Admin role)**: Full access to the Admin Panel (manage trainers, classes, time slots, students, and booking approvals).
- **Users (Students)**: Browse classes, book sessions, and manage their own bookings.

## Pages (Screens)
- **Home**: Class discovery, search, filters (level, city, trainer), favorites, and quick stats.
- **Class Details**: Class info, price, capacity, instructor, and booking entry point.
- **Pick Time**: Choose date + time slot and confirm booking (creates pending request).
- **My Bookings**: List and cancel bookings; sorted by status.
- **Profile**: Account info, About, Contact, and logout.
- **Admin Panel**: Pending requests, request history, manage classes, trainers, time slots, and students.
- **Auth**: Login / Register with role selection and interests.
- **About / Contact**: App info and studio support details.

## Key Features
- Login/Register with role selection
- Search, filters, and favorites for classes
- Pending booking workflow with admin approval
- Student bookings list with cancel flow
- Admin management: classes, trainers, time slots, and students
- Clean SwiftUI navigation and tab structure

## Demo Credentials
- **Admin demo login**: `admin@demo.com` / `admin`

## Tech Stack
- SwiftUI
- Local in-memory stores and mock data (no external backend required)
- Clean feature folders (Auth, Home, Booking, Profile/Admin)

## Requirements
- macOS with Xcode 15+ (or compatible for SwiftUI)
- iOS Simulator (comes with Xcode)

> Note on Docker: iOS apps require Xcode and the Apple SDKs, which only run on macOS. Docker is not suitable for building or running iOS apps.

## Scripts (Setup / Build / Run)
There are **no external libraries** to install. Use these scripts (commands) from the project root:

### Install / Verify Requirements
```bash
# Check Xcode is installed
xcodebuild -version
```

### Build (Simulator)
```bash
xcodebuild \
  -project DanceStudio.xcodeproj \
  -scheme DanceStudio \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  build
```

### Run (Recommended)
```bash
open DanceStudio.xcodeproj
# Then press Run in Xcode
```

## Data & Storage
- Uses local in-memory stores and mock data for demo
- No external backend required for basic demo flows
- Networking layer is structured for future API integration

## Architecture Notes
- Feature-first folder structure
- `App/` for root navigation and tabs
- `Features/` for screen-specific UI and logic
- `Core/` for storage, networking, and services
- `Models/` for app data types

## Project Structure
```
DanceStudio/
  App/               # Root navigation and tabs
  Features/          # UI screens by feature
  Models/            # App models
  Core/              # Storage and networking helpers
  Resources/         # Mock data
```

## Booking Flow (Short)
1. Student selects a class
2. Student picks date/time and confirms
3. Booking is created as **PENDING**
4. Admin reviews and confirms/rejects

## Screenshots
Add screenshots here for final submission:
- Home
- Class Details
- Pick Time
- My Bookings
- Admin Panel

## Future Improvements (Optional)
- Real backend with authentication and persistence
- Push notifications for booking status
- Payments integration
- Admin role hierarchy (Main Admin vs Studio Admin)

## License
This project is for educational/demo use.
