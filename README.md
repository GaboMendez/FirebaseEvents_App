# Flutter Firebase Events App

A Flutter application built on top of the [Get to Know Firebase with Flutter](https://firebase.google.com/codelabs/firebase-get-to-know-flutter) codelab, extended with a full **Events** feature including per-event guestbooks and attendance tracking.

## Features

- **Authentication** — Email/password sign-in and registration via `firebase_ui_auth`
- **Event Management** — Create, edit, and delete events with title, date, and description
- **Search & Filter** — Real-time search across event title, date, and description
- **List / Grid View** — Toggle between list and responsive 2-column grid layout
- **Event Detail Page** — Per-event guestbook discussion and attendance (Yes/No/Not answered)
- **Firestore Subcollections** — Each event has isolated `guestbook` and `attendees` subcollections
- **Real-time Updates** — All data synced live via Firestore `StreamSubscription`

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3 / Dart |
| Backend | Firebase (Firestore, Firebase Auth) |
| State Management | `ChangeNotifier` + `Provider` |
| Navigation | `go_router` |
| UI | Material 3, `google_fonts` |

## Project Structure

```
lib/
├── main.dart                 # App entry point, GoRouter config, Firebase init
├── app_state.dart            # Central state: auth, events, subscriptions
├── home_page.dart            # Event list with search, grid/list toggle, FAB
├── event_detail_page.dart    # Per-event detail: guestbook + attendance
├── event.dart                # Event model
├── event_list.dart           # EventList widget (list & grid)
├── guest_book.dart           # Guestbook widget
├── guest_book_message.dart   # Guestbook message model
├── yes_no_selection.dart     # Attendance selection widget
├── firebase_options.dart     # Firebase config (not tracked in git)
└── src/
    ├── authentication.dart   # Auth UI widget
    └── widgets.dart          # Shared UI components
```

## Firestore Data Model

```
events/{eventId}
  ├── title: string
  ├── date: string
  └── description: string

events/{eventId}/guestbook/{entryId}
  ├── userId: string
  ├── name: string
  ├── text: string
  └── timestamp: timestamp

events/{eventId}/attendees/{userId}
  └── attending: string  // "yes" | "no"
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK ^3.10.7)
- [Firebase CLI](https://firebase.google.com/docs/cli)
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/)

### Setup

1. **Clone the repository**
   ```sh
   git clone <repository-url>
   cd step_02
   ```

2. **Install dependencies**
   ```sh
   flutter pub get
   ```

3. **Configure Firebase**

   Create a Firebase project and run:
   ```sh
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` and `android/app/google-services.json` (not included in this repo for security reasons).

4. **Deploy Firestore security rules**

   Copy the rules from `firestore.rules` into your Firebase project's Firestore Rules tab, or deploy with:
   ```sh
   firebase deploy --only firestore:rules
   ```

5. **Run the app**
   ```sh
   flutter run
   ```

## Security

Firebase configuration files containing API keys are excluded from version control:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `macos/Runner/GoogleService-Info.plist`

Each collaborator must run `flutterfire configure` to generate these files locally.

## License

This project is for educational purposes as part of a Master's degree program.
