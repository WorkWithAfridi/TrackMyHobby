# Contributing

Open an issue to report a bug or propose a feature. Include the app version,
device or platform, and steps to reproduce a bug. Use sample data in screenshots
and reports to keep personal hobby logs private.

For code changes, fork the repository, create a branch, and follow the
[local setup instructions](README.md#getting-started). Android development
uses JDK 21 and works with Flutter's debug signing.

```sh
flutter pub get
flutter analyze
flutter test
```

Run the affected flow on a device or emulator before opening a pull request.
Describe what you changed and how you verified it. For changes to stored data,
check migrations and both JSON and Excel backups. For changes to logging or
reminders, check that completing a hobby still reschedules its reminder.
