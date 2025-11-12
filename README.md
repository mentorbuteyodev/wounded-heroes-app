# 🕊️ Wounded Heroes App - Program & Progress Tracker

A cross-platform mobile application built with **Flutter** and **Firebase** dedicated to supporting **Veterans and Emergency Services Personnel**. The app provides secure authentication, personalized progress tracking, program browsing, and administrative user management.

## 📸 App Screenshots

| Authentication & Splash | Home Dashboard & Progress | Programs & Details | Admin & Settings |
| :---: | :---: | :---: | :---: |
| ![Splash Screen](./screenshots/splash_screen.jpg) | ![Home Screen](./screenshots/home_screen.jpg) | ![Programs Screen](./screenshots/programs_screen.jpg) | ![Admin Screen](./screenshots/admin_screen.jpg) |
| Splash, Sign In, and Sign Up Views | Personalized Dashboard with Milestones | Program List and Detail Views | Administrator and User Settings Screens |

---

## ✨ Features

* **Secure Authentication:** Full **Firebase Authentication** flow including **Sign Up**, **Sign In**, and **Forgot Password**.
* **Mandatory Profile Creation:** Users must complete their profile (Full Name, Service Type: **Veteran** or **Emergency Services Personnel**) immediately after sign-up, enforced by the `go_router` redirect logic.
* **Personalized Home Screen:** Dashboard displays a personalized welcome, upcoming sessions/bookings, and a **Milestone Progress Bar Chart** (using `fl_chart`).
* **Program Management:** Users can browse programs, view detailed information, and track their progression against a program's timeline.
* **Role-Based Access Control (RBAC):** Uses `go_router` redirects to restrict **Admin** routes (like User Management) to only users with the 'admin' role.
* **Admin User Management:** Administrators can view all users and update their roles between **'admin'** and **'participant'**.
* **User Profile Management:** Users can view and update their profile details.

---

## ⚙️ Tech Stack

* **Framework:** Flutter
* **Backend:** Firebase (Authentication and Firestore/Database for user and program data).
* **State Management/Dependency Injection:** GetX (Used for `GetMaterialApp.router` and likely state).
* **Routing:** `go_router` (for declarative and robust flow control).
* **Data Visualization:** `fl_chart` (used on the Home Screen for milestone tracking).
* **Utility:** `intl` and `async` packages are also used.
* **Data Access:** Modularized using Repositories (`AuthRepository`, `UserRepository`, `ProgramRepository`).

---

## 🚀 Getting Started

### Prerequisites

* Flutter SDK installed.
* A stable IDE (VS Code or Android Studio).
* A Firebase project configured with authentication and a database (required for `DefaultFirebaseOptions.currentPlatform`).

### Installation

1.  **Clone the repository:**
    ```bash
    git clone [[https://github.com/mentorbuteyodev/wounded-heroes-app.git](https://github.com/YourUsername/wounded-heroes-app.git)]
    cd wounded-heroes-app
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the app:**
    ```bash
    flutter run
    ```

---

## 🙏 Acknowledgments

This project benefited from the guidance and mentorship of:

* **Programmer Mentor Buteyo**

---

## 🤝 Contribution

Contributions are welcome! Feel free to open an issue or submit a pull request.

## 📜 License

This project is licensed under the MIT License - see the `LICENSE` file for details.