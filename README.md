# Flutter Rewards

A telecom loyalty rewards dashboard built in Flutter. Tracks points, daily spins, streaks, and redemptions with full local persistence.

## Features
- Animated points counter with tier progress ring (Bronze → Platinum)
- Daily spin wheel — 3 spins per day, weighted prize pool
- Real point balance that updates on spin and redemption
- Day streak tracker persisted across sessions
- Transaction history with timestamps
- Reward cards with tilt interaction and affordability state
- `shared_preferences` persistence — survives app restarts

## Tech
Flutter · Dart · shared_preferences

## Run
```bash
flutter pub get
flutter run -d chrome
```

Requires Flutter SDK 3.3+.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
