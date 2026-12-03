<h1 align="center">
  <img src="assets/images/logo.png" width="45" height="45" alt="MovieVerse Logo" />
  MovieVerse
</h1>

### Discover. Explore. Save.

MovieVerse is a cross-platform movie and TV show discovery application built with **Flutter**. It
provides a unified experience for exploring movies and TV shows, discovering people, viewing
detailed content information, and organizing a personal entertainment library.

The application integrates with **The Movie Database (TMDB) API** for entertainment data and *
*Firebase Authentication** for user authentication.

---

## 📥 Download APK

Try MovieVerse on your Android device.

[**Download MovieVerse APK
**](https://drive.google.com/file/d/1JxhuU6UoZGmTnn3p2cMSW9ycatk8QPoV/view?usp=sharing)

> Note: This APK is provided for testing and demonstration purposes.

---

## ✨ Features

- **Movie & TV Discovery** — Explore trending, popular, top-rated, upcoming movies, and TV shows.
- **Search** — Search for movies, TV shows, and people.
- **Content Details** — View information about movies and TV shows, including ratings, genres,
  overviews, and cast details.
- **Cast Details** — Explore information about actors and other people.
- **Personal Library** — Organize your entertainment content into:
  - Watchlist
  - Favorites
  - History
- **Library Filters** — Filter saved content by All, Movies, and TV Shows.
- **User Authentication** — Register and log in using Firebase Authentication.
- **Reminders & Notifications** — Set reminders for movies and TV shows, with reminders scoped to
  individual user accounts.
- **Localization** — English and Arabic language support.
- **Theme Customization** — Light and dark mode.
- **Local Data Persistence** — Keep supported library data and preferences stored locally.
- **Responsive UI** — Consistent layouts across different screen sizes.

---

## 🛠️ Tech Stack

| Technology                  | Purpose                           |
|-----------------------------|-----------------------------------|
| Flutter                     | Cross-platform UI development     |
| Dart                        | Programming language              |
| BLoC / Cubit                | State management                  |
| MVVM                        | Presentation architecture         |
| Clean Architecture          | Separation of application layers  |
| Repository Pattern          | Data access abstraction           |
| Dio                         | HTTP networking                   |
| TMDB API                    | Movie and TV show data            |
| Firebase Authentication     | User authentication               |
| Drift / SQLite              | Local database                    |
| SharedPreferences           | Local preferences                 |
| Easy Localization           | Arabic and English localization   |
| Flutter Local Notifications | Local reminders and notifications |
| Git & GitHub                | Version control                   |

---

## 🏗️ Architecture

MovieVerse follows a feature-based structure with three main architectural layers: Presentation,
Domain, and Data.

### Project Structure

```text
lib/
├── core/
│   ├── database/
│   ├── di/
│   ├── errors/
│   ├── network/
│   ├── routes/
│   ├── services/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── about/
│   ├── account_settings/
│   ├── auth/
│   ├── cast_details/
│   ├── discover/
│   ├── home/
│   ├── library/
│   ├── movie_details/
│   ├── notifications/
│   ├── onboarding/
│   ├── profile/
│   ├── search/
│   └── splash/
│
└── main.dart
```

### Architecture Principles

- **Clean Architecture:** Separation of Presentation, Domain, and Data layers.
- **MVVM:** Organizing presentation responsibilities.
- **Cubit:** Managing application state and UI transitions.
- **Repository Pattern:** Abstracting data sources and operations.
- **Dependency Injection:** Managing dependencies across the application.
- **Feature-Based Structure:** Keeping related functionality organized and maintainable.
- **Reusable Components:** Building consistent UI elements across screens.

---

## 📱 Screenshots

|             Home              |               Discover                |               Library               |               Profile               |
|:-----------------------------:|:-------------------------------------:|:-----------------------------------:|:-----------------------------------:|
| ![Home](screenshots/home.png) | ![Discover](screenshots/discover.png) | ![Library](screenshots/library.png) | ![Profile](screenshots/profile.png) |

|                  Movie Details                  |                 Cast Details                  |              Search               |
|:-----------------------------------------------:|:---------------------------------------------:|:---------------------------------:|
| ![Movie Details](screenshots/movie_details.png) | ![Cast Details](screenshots/cast_details.png) | ![Search](screenshots/search.png) |

---

## 🚀 Getting Started

Follow these steps to run MovieVerse locally.

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- A Firebase project
- A TMDB account with API access

### 1. Clone the Repository

```bash
git clone https://github.com/nhahub/NHA-5-042.git
```

```bash
cd movie_discovery_app
```

> Update the directory name if your cloned repository uses a different folder name.

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure TMDB

Create a `.env` file in the project root directory:

```env
TMDB_ACCESS_TOKEN=your_tmdb_access_token
```

Make sure `.env` is included in the Flutter assets configuration and added to `.gitignore`.

### 4. Configure Firebase

1. Create or select a project in the Firebase Console.
2. Register your Android application using its package name.
3. Download `google-services.json` and place it inside `android/app/`.
4. Configure Firebase Authentication and enable the sign-in methods used by the application.
5. Configure `firebase_options.dart` using FlutterFire CLI if required.

**Important:** Do not commit private credentials or local configuration files to a public
repository.

### 5. Run the Application

```bash
flutter run
```

---

## 🔐 Configuration & Security

- Keep your local `.env` file out of version control.
- Provide a `.env.example` file containing the required variable names without real credentials.
- Firebase configuration files may contain public project identifiers and API keys; secure Firebase
  access through appropriate Firebase security rules and provider restrictions.
- A TMDB token bundled inside a client application can potentially be extracted. Environment
  variables help separate configuration from source code, but do not make a client-side token
  secret.

---

## 👥 Team

Developed as part of the **Digital Egypt Pioneers Initiative (DEPI)**.

**Team Members:**

- Ali Emad Ali Elsayed
- Ahmed Ashraf Khatab
- Ahmed Mohamed Elsayed Khamis

---

## 🙏 Acknowledgements

- [The Movie Database (TMDB)](https://www.themoviedb.org/) for providing movie and TV show data.
- [Firebase](https://firebase.google.com/) for authentication services.
- [Flutter](https://flutter.dev/) for the cross-platform development framework.
- Digital Egypt Pioneers Initiative (DEPI) for the training and project experience.

---

## 📄 Disclaimer

MovieVerse is an educational project developed as part of the DEPI training program.

This product uses the TMDB API but is not endorsed or certified by TMDB.

Movie data, images, and related content belong to their respective owners and are provided through
TMDB.

---

<p align="center">
  Made with ❤️ using Flutter
</p>
