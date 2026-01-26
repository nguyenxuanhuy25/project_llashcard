# Flashcard Pro

Flashcard Pro - A premium flashcard learning app. Built with Flutter, this project provides a comprehensive and engaging way to manage and study flashcards for classroom or personal use.

## Table of Contents

- [Getting Started](#getting-started)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Running the Project](#running-the-project)
- [Testing](#testing)
- [Development Tools](#development-tools)

## Getting Started

These instructions will get you a copy of the project up and running on your local machine for development and testing purposes.

## Prerequisites

Before you begin, ensure you have met the following requirements:

- **Flutter**:
  - [Install Flutter](https://flutter.dev/docs/get-started/install)
  - Version: `3.27.1`
  - Dart: `3.6.0`

- **Android Studio**:
  - [Download Android Studio](https://developer.android.com/studio)
  - Recommended Version: `2024.2.1` (Ladybug) or newer

- **Xcode (for iOS development)**:
  - [Download Xcode](https://developer.apple.com/xcode/)
  - Version: `16.2`

- **Device or Emulator**:
  - A physical device or an emulator/simulator to run the application.

## Installation

1. Clone the repository to your local machine:

   ```bash
   git clone https://github.com/nguyenxuanhuy25/project_flashcard.git
   cd mobile
   ```

2. Install the dependencies:

   ```bash
   flutter pub get
   ```

## Running the Project

1. Connect a device or start an emulator.

2. Run the project:

   ```bash
   flutter run
   ```

3. To run the project on a specific device, use:

   ```bash
   flutter run -d <device_id>
   ```

   You can list all connected devices using:

   ```bash
   flutter devices
   ```

## Testing

This project uses Flutter's built-in testing framework. To run tests, use the following command:

```bash
flutter test
```

## Development Tools

### Run Code Generation (Models, Database)

This project uses `build_runner` for generating code for Drift, Freezed, and JSON Serialization.

```bash
# Run one-time build
flutter pub run build_runner build

# Run build with deleting conflicting outputs
flutter pub run build_runner build --delete-conflicting-outputs

