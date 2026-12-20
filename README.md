# Kotha BD — Flutter Messenger App 💬

A beautiful, full-featured messenger app built with **Flutter** and **Material 3**, with a Bangladesh-inspired teal/red design, Bengali + English chats, and a **Firebase-ready architecture**.

> **Demo mode:** the app runs instantly with zero setup — chats are stored on-device and friends reply with simulated Bengali messages (typing indicator included!). To go live with real users, follow [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).

## ✨ Features

- **Chats tab** — stories strip with gradient rings, live search (name *or* message text), All / Unread / Groups filters, pinned chats, mute, archive, unread badges, draft preview
- **Conversation** — grouped message bubbles with tails, day dividers, reply quotes, emoji reactions, star messages, delete, delivery ticks (sending → sent → delivered → read), animated typing indicator, emoji picker, mic/send button swap
- **Simulated replies** — context-aware Bengali replies (greetings, thanks, questions, adda plans) so the demo feels alive
- **Status tab** — 24-hour stories, unseen/seen sections, post your own story
- **Calls tab** — voice/video call history with missed-call highlighting
- **Profile & settings** — edit name/about, light/dark/system theme, read receipts, notifications — all persisted
- **Contact info** — about, phone, presence (online / last seen), starred count, mute/pin/archive switches
- **Persistence** — conversations, reactions, pins, drafts and settings survive restarts (JSON on device)
- **Firebase-ready** — clean `ChatRepository` interface; swap the local repository for Firestore in one line

## 📱 Screenshots

| Chats | Conversation | Status | Profile |
|---|---|---|---|
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

## 🛠 Tech Stack

- Flutter (Material 3) + Dart
- `provider` for state management
- `path_provider` for on-device JSON persistence
- `intl` for date/time formatting

## 📂 Project Structure

```
lib/
├── main.dart                  # Entry point, providers wiring
├── app.dart                   # MaterialApp + bottom tab shell
├── theme/
│   ├── app_theme.dart         # Material 3 light/dark themes
│   └── chat_colors.dart       # Avatar gradients, story ring
├── models/
│   ├── user_profile.dart      # Contact / group
│   ├── message.dart           # Message + delivery status
│   ├── conversation.dart      # Chat thread
│   ├── story.dart             # 24h status update
│   └── call_record.dart       # Call history entry
├── services/
│   ├── chat_repository.dart   # Backend interface (Firebase-ready)
│   ├── local_chat_repository.dart  # On-device demo implementation
│   ├── seed_data.dart         # Demo contacts & conversations
│   └── reply_engine.dart      # Simulated Bengali replies
├── providers/
│   ├── chat_provider.dart     # Chat state, typing, reactions
│   └── settings_provider.dart # Theme & preferences
├── screens/
│   ├── chats_screen.dart
│   ├── conversation_screen.dart
│   ├── new_chat_screen.dart
│   ├── status_screen.dart
│   ├── calls_screen.dart
│   ├── contact_info_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── avatar.dart
│   ├── conversation_tile.dart
│   ├── message_bubble.dart
│   ├── chat_input_bar.dart
│   ├── typing_indicator.dart
│   ├── story_row.dart
│   └── empty_state.dart
└── utils/
    └── time_format.dart       # Chat timestamps & presence labels
```

## 🚀 How to Run

```bash
git clone https://github.com/rayhanappdev/flutter-messenger-app.git
cd flutter-messenger-app
flutter pub get
flutter run
```

Run the tests:

```bash
flutter test
```

## 🔥 Going Live with Firebase

Real-time chat needs a backend. The full step-by-step guide — Firebase project setup, Firestore data model, security rules, and the repository swap — is in [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md). Voice/video calling additionally needs WebRTC or Agora keys (noted in the same guide).

## 👤 Author

**Md Rabbi Rayhan** — Flutter developer from Bangladesh 🇧🇩
GitHub: [@rayhanappdev](https://github.com/rayhanappdev)

## 📄 License

MIT — see [LICENSE](LICENSE).
