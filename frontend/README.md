# Frontend (Flutter) - BussApp

Consumer-facing Flutter app for searching buses, selecting seats, booking tickets, and managing trips.

## Stack

- Flutter + Dart
- State management: Provider
- Navigation: GoRouter
- Networking: Dio via app service layer
- Maps/Tracking: Google Maps + socket updates
- Auth integrations: OTP, Google Sign-In, password
- Local secure state: flutter_secure_storage

## App Entry and Routing

- Entry point: `lib/main.dart`
- Global app state utility: `lib/core/services/app_session.dart`
- Protected-action login gating: `lib/core/widgets/auth_gate.dart`

Main routes include:

- `/splash`, `/home`, `/city-search`, `/bus-list`, `/bus-details`
- `/seat-selection`, `/boarding-selection`, `/passenger-details`
- `/payment`, `/booking-confirmation`, `/ticket/:bookingId`
- `/bookings`, `/wallet`, `/help`, `/account`, `/account-section`, `/tracking`

## Feature Modules

`lib/features/` currently includes:

- auth
- home
- city_search
- bus_list
- bus_details
- seat_selection
- boarding
- passenger
- payment
- confirmation
- ticket
- bookings
- tracking
- wallet
- help
- account
- admin (supporting screens)

## Implemented UX and Functional Highlights

- Search flow from home to bus list with source/destination/date
- Dynamic bus-type chips derived from API response
- Bus details uses selected source/destination context, not static placeholders
- Boarding and dropping point selection with:
	- stop search
	- timeline-aware ordering
	- destination options constrained to stops after selected boarding
- Seat layout improved to resemble real bus context (driver marker + window hints)
- Login resume: if auth required mid-flow, user returns to pending route after success
- Passenger details and ticket metadata tied to selected bus/session state
- Bookings screen with improved empty state and manual refresh
- Help screen with recent trips and recent issues data
- Account section items open in dedicated detail screens

## Project Structure

- `lib/core/` theme, session, auth gate, secure storage, API primitives
- `lib/providers/` auth, booking, search, seat, tracking, wallet providers
- `lib/services/` API service façade
- `lib/features/` feature-first UI modules

## Setup

### Prerequisites

- Flutter SDK 3.22+
- Dart SDK compatible with `pubspec.yaml`
- Running backend API (default on port 5050)

### Install and Run

```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8103
```

Alternative for smoother debug cycle:

```bash
flutter run -d chrome
```

## Build Commands

```bash
flutter analyze
flutter test
flutter build apk
flutter build web
```

## Config Notes

- Firebase initialization is attempted at startup and safely guarded in code for local demo runs.
- Ensure backend base URL matches your runtime target in networking layer.
- Google Maps and Firebase Messaging require platform-specific configuration for production.

## Current Gaps / Remaining Work

### Reliability and quality

- Expand widget and integration tests for full booking journey
- Add robust offline/error fallback states across feature screens
- Tighten input validation and edge-case handling in all forms

### UX and parity polish

- Continue visual parity refinements for all reference-inspired screens
- Improve loading states consistency and animation performance
- Add full accessibility pass (screen readers, contrast, tap targets)

### Production readiness

- Add environment flavoring (dev/stage/prod)
- Add crash/analytics instrumentation
- Add deep links and notification-driven navigation flows

## Troubleshooting

- If web-server hot reload times out, restart run session or use Chrome device.
- Run `flutter clean && flutter pub get` if generated files or plugins become inconsistent.
