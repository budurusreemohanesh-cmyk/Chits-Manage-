# 🪙 Chits-Manage- (Chit Fund Management)

A production-ready, offline-first Flutter application for managing chit fund groups, bidding draws, and contribution tracking.

Flutter Dart Riverpod Architecture

## 📖 Overview
Chits-Manage- is designed to digitize and simplify traditional chit fund operations. Built with a strong focus on secure local storage and offline reliability, it empowers group administrators and members to manage chit groups, run bidding draws, distribute dividends, and track payment schedules transparently without relying on a central cloud server.

## ✨ Key Features
- 👥 **Group Management**: Easily create and manage multiple chit fund groups with customizable member counts, total values, and durations.
- 🎲 **Bidding Draws**: Run monthly bidding draws with automated bid entries, minimum/maximum discount limits, and winner tracking.
- 💰 **Dividend Distribution**: Automatically calculate and distribute monthly dividends to all non-winning members based on winning bid values.
- 📴 **Offline-First by Design**: Built with secure local persistence (SharedPreferences), keeping all financial transactions completely private and accessible offline.
- 📊 **Financial Reports & Insights**: Generate clean dividend summaries, payment histories, and outstanding dues tables for clear oversight.
- 🔔 **Smart Schedules**: Auto-calculate upcoming installment dates and display payment statuses (Paid, Pending, Overdue).

## 🏗️ Architecture & Tech Stack
This project strictly adheres to Clean Architecture principles, cleanly separating concerns across the Domain, Data, and Presentation layers. This ensures the app is highly decoupled, testable, and scalable.

- **Framework**: Flutter & Dart
- **State Management**: Riverpod (AsyncNotifier / Notifier patterns)
- **Routing**: GoRouter
- **Persistence**: SharedPreferences & Memory Map
- **Design Pattern**: Repository Pattern (The data source is abstracted, allowing a frictionless transition to Firebase/PostgreSQL as event scale demands).

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x)
- Any IDE (VS Code, Android Studio, IntelliJ)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/budurusreemohanesh-cmyk/Chits-Manage-.git
   ```
2. Navigate into the directory:
   ```bash
   cd Chits-Manage-
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## 🤝 Contributing
Contributions, issues, and feature requests are welcome!

## 📜 License
Distributed under the MIT License. See LICENSE for more information.
