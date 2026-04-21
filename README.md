# Wallet Bill Tracker

A Flutter application designed to track expenses efficiently using AI-powered extraction from receipts and natural language conversation.

## Features

- **AI-Powered Expense Extraction**: 
  - **Receipt Scanning**: Capture or select images of receipts. The app uses Google ML Kit OCR and Gemini AI to extract store names, total amounts, line items, and payment details.
  - **Conversational Logging**: Chat with an AI assistant to describe your purchases, and it will automatically structure them into expense records.
- **Local Persistence**: All data is stored locally on the device using a high-performance SQLite database powered by **Drift**.
- **Organized View**: Expenses are automatically grouped by date for easy review.
- **Modern UI**: Built with Material 3, using **FlexColorScheme** for beautiful, customizable themes and **Google Fonts** for clear typography.
- **State Management**: Robust state handling using **Flutter Riverpod**.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Database**: [Drift](https://drift.simonbinder.eu/) (SQLite)
- **AI Services**: 
  - [Google Generative AI (Gemini)](https://ai.google.dev/)
  - [Google ML Kit Text Recognition](https://developers.google.com/ml-kit/vision/text-recognition)
- **Theming**: [FlexColorScheme](https://pub.dev/packages/flex_color_scheme)
- **Utilities**: `flutter_dotenv`, `image_picker`, `intl`

## Getting Started

### Prerequisites

- Flutter SDK
- A Google AI (Gemini) API Key

### Configuration

1.  Create a `.env` file in the root directory.
2.  Add your Gemini API key:
    ```env
    GEMINI_API_KEY=YOUR_API_KEY_HERE
    ```

### Running the App

```bash
flutter pub get
flutter run
```

## Project Structure

- `lib/database`: Database schema and Drift configuration.
- `lib/features`: Feature-based modules (Expenses list, Add expense, Chat assistant).
- `lib/models`: Data models for expenses and AI responses.
- `lib/providers`: Riverpod providers for state and dependency injection.
- `lib/services`: AI and external service implementations.
