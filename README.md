# postcard_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

Realtime Database is used for presence because it supports real-time status updates, while Cloud Firestore stores user profiles as structured documents.

The Firestore rule `request.auth.uid == userId` prevents User A from creating or updating User B's profile. Without this rule, an authenticated user could modify another user's profile data.
The chat security rule checks that the authenticated user's UID is one of the two UIDs in the conversation ID, preventing a third traveler from reading or sending messages in that conversation.