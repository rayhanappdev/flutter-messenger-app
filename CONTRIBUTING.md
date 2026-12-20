# Contributing

Thanks for your interest in **Kotha BD**!

## Getting started

```bash
git clone https://github.com/rayhanappdev/flutter-messenger-app.git
cd flutter-messenger-app
flutter pub get
flutter test
```

## Guidelines

- Keep the layered structure: `models` → `services` → `providers` →
  `screens`/`widgets`. UI code should not talk to storage directly —
  go through `ChatRepository`.
- Run `flutter analyze` and `flutter test` before opening a pull
  request; both must pass clean.
- Use conventional commit messages (`feat:`, `fix:`, `docs:`,
  `style:`, `test:`, `chore:`).
- New features should come with tests where practical.

## Ideas welcome

- Firebase implementation of `ChatRepository`
- Voice messages, image sharing, message search highlighting
- Bengali (bn) localisation
