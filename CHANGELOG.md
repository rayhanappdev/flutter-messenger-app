# Changelog

## 1.0.0 — 2026-12-20

First release of **Kotha BD**, a Flutter messenger app.

### Added
- Chats tab with stories strip, search, All/Unread/Groups filters,
  pin/mute/archive and unread badges
- Conversation screen with grouped bubbles, day dividers, reply quotes,
  emoji reactions, starred messages, delivery ticks and an animated
  typing indicator
- Simulated context-aware Bengali replies for demo mode
- Status (24-hour stories) and Calls history tabs
- Profile/settings with light/dark/system theme, persisted on device
- Contact info screen with presence, about and chat actions
- On-device JSON persistence for chats and settings
- `ChatRepository` interface + `docs/FIREBASE_SETUP.md` for going live
  with Firebase Auth + Cloud Firestore
- Unit tests for models, time formatting, reply engine and chat state
