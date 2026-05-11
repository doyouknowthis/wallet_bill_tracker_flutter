# Wallet Bill Tracker

A Flutter application designed to track expenses efficiently using AI-powered extraction from receipts and natural language conversation.

## Features

- **AI-Powered Expense Extraction**: 
  - **Receipt Scanning**: Capture or select images of receipts. The app uses Google ML Kit OCR and Gemini AI to extract store names, total amounts, line items, and payment details.
  - **Conversational Logging**: Chat with an AI assistant to describe your purchases, and it will automatically structure them into expense records.
- **Cross-Platform CSV Export**:
  - Export daily expense groups to CSV files formatted for accounting tools (like BudgetBakers Wallet).
  - Supports **Web** (direct download) and **Mobile** (native share sheet).
  - Dynamic filename generation based on the payment method used (e.g., BBVA, BCP, Salary).
- **Advanced Data Entry**:
  - **Flexible Editing**: Manually adjust store names, dates, items, and prices.
  - **Item Labels**: Add optional metadata labels to individual items for granular tracking.
  - **Quick-Select Payment Methods**: Modern dropdown selection for frequently used card digits or custom manual input.
- **Local & Web Persistence**: 
  - All data is stored locally using **Drift**.
  - Supports **Web** persistence using SQLite via WebAssembly and shared workers.
- **Organized View**: Expenses are automatically grouped by date for easy review.
- **Modern UI**: Built with Material 3, using **FlexColorScheme** for beautiful, customizable themes and **Google Fonts** for clear typography.
- **State Management**: Robust state handling using **Flutter Riverpod**.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (Supports Android, iOS, and Web)
- **State Management**: [Riverpod](https://riverpod.dev)
- **Database**: [Drift](https://drift.simonbinder.eu/) (SQLite / Wasm for Web)
- **AI Services**: 
  - [Google Generative AI (Gemini)](https://ai.google.dev/)
  - [Google ML Kit Text Recognition](https://developers.google.com/ml-kit/vision/text-recognition)
- **Sharing & Export**: [share_plus](https://pub.dev/packages/share_plus), [csv](https://pub.dev/packages/csv)
- **Theming**: [FlexColorScheme](https://pub.dev/packages/flex_color_scheme)
- **Utilities**: `path_provider`, `flutter_dotenv`, `image_picker`, `intl`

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

## TODO / Pending

- **Test Coverage**: Increase unit, widget, and integration test coverage across all features.
- **Enhanced AI Parsing**: Improve the Gemini prompts to handle highly complex or multi-page receipts.
- **Direct Wallet Integration**: Explore automated API sync with popular accounting tools.
- **UI Polish**: Add micro-animations for expense transitions and loading states.
- **Analytics**: Basic dashboard for spending trends and category breakdowns.

