# Going Live with Firebase 🔥

Kotha BD ships in **demo mode** (on-device data + simulated replies).
This guide turns it into a real multi-user messenger with
**Firebase Auth + Cloud Firestore**. Voice/video calling additionally
needs WebRTC or Agora — see the last section.

## 1. Create the Firebase project

1. Go to the [Firebase console](https://console.firebase.google.com)
   and create a project (e.g. `kotha-bd`).
2. Add an Android app with package name **`com.rayhanappdev.kothabd`**
   (already set in `android/app/build.gradle.kts`).
3. Download `google-services.json` into `android/app/`.
4. Enable **Authentication → Phone** (or Email/Password) and create a
   **Cloud Firestore** database in production mode.

## 2. Add the packages

```yaml
dependencies:
  firebase_core: ^3.0.0
  firebase_auth: ^5.0.0
  cloud_firestore: ^5.0.0
  firebase_messaging: ^15.0.0   # push notifications (optional)
```

Then run `flutter pub get` and initialise in `main()`:

```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp();
```

## 3. Firestore data model

```
users/{uid}                  name, about, phone, isOnline, lastSeen
conversations/{id}           memberIds[], lastMessage, lastActivity,
                             unread: { uid: count }, isGroup, name
conversations/{id}/messages/{mid}
                             senderId, text, sentAt, status,
                             reaction, replyToText
stories/{id}                 authorId, text, postedAt (TTL 24h)
calls/{id}                   callerId, calleeId, type, startedAt, duration
```

The model classes in `lib/models/` already serialise to exactly these
shapes via `toJson()` / `fromJson()`.

## 4. Security rules (starter)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid;
    }
    match /conversations/{id} {
      allow read, write: if request.auth.uid in resource.data.memberIds;
      match /messages/{mid} {
        allow read, create: if request.auth != null;
        allow update, delete: if request.auth.uid == resource.data.senderId;
      }
    }
  }
}
```

Tighten these before a public launch (validate fields, message length,
rate limits via Cloud Functions).

## 5. Swap the repository

Implement `ChatRepository` (`lib/services/chat_repository.dart`) with
Firestore streams, then change one line in `lib/main.dart`:

```dart
// Demo:
ChatProvider(LocalChatRepository())
// Live:
ChatProvider(FirebaseChatRepository())
```

Remove the simulated-reply call in `ChatProvider.sendMessage` when
real messages arrive from Firestore, and drive the typing indicator
from a `typing: { uid: timestamp }` field on the conversation document.

## 6. Voice & video calling

Calling is **not** included in demo mode. Options:

- **Agora** — fastest to integrate (`agora_rtc_engine`), needs an
  Agora App ID + token server.
- **WebRTC** (`flutter_webrtc`) — free, but you must run signalling
  (Firestore can carry the SDP/ICE exchange) and TURN servers.

Either way you will need camera/microphone permissions in
`AndroidManifest.xml` and a physical device to test properly.
