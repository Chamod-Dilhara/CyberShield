# CyberShield 🛡️
**Enterprise-Grade Password Intelligence & Dark Web Scanner**

CyberShield is a modern, security-focused mobile application built with Flutter. It bridges the gap between everyday users and advanced cybersecurity concepts by providing real-time vulnerability analysis, data breach detection, and cryptographic password generation.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Security](https://img.shields.io/badge/Security-K--Anonymity-success?style=for-the-badge)

---

## ✨ Key Features

* 🇱🇰 **Localized Threat Detection:** An advanced algorithm specifically designed to detect common and predictable local patterns (e.g., Singlish terms) that standard validators often miss.
* 🔐 **k-Anonymity Breach Scanner:** Checks passwords against known data breaches using the *Have I Been Pwned* API. It locally hashes the password using SHA-1 and only sends the first 5 prefix characters, ensuring absolute zero-knowledge security.
* ⏱️ **Entropy & Crack Time Estimator:** Mathematically calculates the estimated time a brute-force attack would take to crack the password based on character sets and length.
* 🎲 **Cryptographic Password Generator:** Generates highly secure, unguessable passwords on the fly using `Random.secure()`.
* 📧 **Dark Web Email Scan:** A built-in module designed to scan and alert users if their email address has been compromised in any known databases.
* 🎨 **Modern Glassmorphism UI:** A sleek, dark-themed user interface utilizing blur effects and cyber-cyan aesthetics for a premium user experience.

---

## 🛠️ Tech Stack & Architecture

* **Frontend:** Flutter & Dart
* **UI/UX:** Custom Glassmorphism, Google Fonts (`Outfit`)
* **Cryptography:** `crypto` package (SHA-1 Hashing)
* **API Integration:** `http` package (RESTful APIs)
* **Architecture:** Component-based UI with decoupled business logic (Analyzer & PwnedChecker modules).

---

## 🚀 How to Run the Project

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/](https://github.com/)[Chamod-Dilhara]/CyberShield.git