# Maaddaa Harashii — Project Specification & Development Roadmap

**Repository:** `https://github.com/bone193/maaddaa_harashii_app`  
**Platform:** Flutter (Android, iOS, Web)  
**Domain:** Accessible, Offline-First Islamic Education  
**Primary Languages:** Arabic, Afaan Oromo (with extensibility for Amharic & English)

---

## 1. Project Overview
**Maaddaa Harashii** (*"Wellspring of Knowledge"*) is an open-source Flutter mobile application dedicated to making structured, authentic Islamic education accessible to students and communities. Built with an **offline-first architecture**, the app ensures learners can read lessons, listen to downloaded audio lectures (*Darsii*), practice daily supplications (*Duas*), and test their knowledge even in low-connectivity environments.

### GitHub Repository Summary (About Section)
> An open-source Flutter mobile application providing accessible Islamic education, structured lessons, and learning resources for students and the community.

**Recommended GitHub Topics:** `flutter`, `dart`, `islamic-education`, `mobile-app`, `open-source`, `afaan-oromo`, `offline-first`

---

## 2. Core & Recommended Features

### A. Structured Learning & Curriculum
* **Categorized Madrasa Modules:** Organized learning paths by difficulty level (Beginner, Intermediate, Advanced) covering:
  * **Aqeedah** (Islamic Creed)
  * **Fiqh** (Jurisprudence & Daily Worship)
  * **Seerah** (Prophetic Biography)
  * **Akhlaq** (Character & Manners)
* **Bilingual Side-by-Side Reader:** Displays crisp **Arabic script** paired with **Afaan Oromo** translations and phonetic transliteration for beginners.
* **Audio Lectures (*Darsii*) & Recitations:** Embedded scholar audio lectures and Quran recitations with background playback and offline download support.
* **Quran & Tajweed Basics:** Juz Amma reader with verse-by-verse audio, color-coded Tajweed rules, and Arabic alphabet (*Qaida*) pronunciation guides.

### B. Daily Practice & Active Engagement
* **Categorized Daily Duas & Adhkar:** Authentic supplications (Morning/Evening, Prayer, Studying, Travel) with audio pronunciation, translation, and a built-in **Digital Tasbih** counter.
* **Hadith Collections:** Curated authentic Hadiths (e.g., *An-Nawawi's 40 Hadith*) with source citations and concise explanations.
* **Interactive Quizzes & Flashcards:** End-of-lesson multiple-choice quizzes to reinforce retention and track student progress locally.
* **Offline Bookmarks & Progress Tracking:** Local bookmarking, verse/note highlighting, and module completion tracking without requiring user accounts.

### C. Technical & Accessibility Standards
* **Offline-First Storage:** Bundles core text lessons, Duas, and quizzes locally so the app works immediately upon installation without internet access.
* **Arabic Typography & RTL Support:** Proper right-to-left (RTL) layout handling, adjustable font scaling, and Uthmani/Amiri fonts for clear diacritics (*Harakat*).
* **Reading Themes:** Light, Dark, and Eye-Friendly Sepia modes for comfortable study at any time of day.
* **Offline Prayer Times & Qibla Compass:** Astronomical calculation of local prayer times and Qibla direction without network dependency.

---

## 3. Technical Architecture & Packages

### Recommended Dependencies (`pubspec.yaml`)

| Feature Area | Package | Purpose |
| :--- | :--- | :--- |
| **Local Database** | `hive_ce` or `sqflite` | Offline storage for lessons, bookmarks, and quiz progress |
| **Audio Playback** | `just_audio` + `audio_service` | Lecture & Quran audio playback with background controls |
| **Prayer & Qibla** | `adhan` + `flutter_compass` | Offline astronomical prayer times and Qibla direction |
| **Typography** | `google_fonts` (or local `.ttf`) | High-legibility Arabic (`Amiri` / `Scheherazade`) & Latin fonts |
| **State Management** | `flutter_riverpod` or `provider` | Clean separation between UI, audio state, and settings |

### Recommended `lib/` Directory Structure
```text
lib/
├── core/
│   ├── theme/          # Light, Dark, and Sepia reading themes
│   ├── constants/      # Typography, Arabic RTL helpers, app strings
│   └── database/       # Local SQLite/Hive initialization & JSON loader
├── features/
│   ├── lessons/        # Aqeedah, Fiqh, Seerah, & Akhlaq structured modules
│   ├── quran_dua/      # Daily Duas, Adhkar, Digital Tasbih, & Tajweed
│   ├── audio_darsii/   # Offline/downloadable scholar audio lectures
│   ├── quizzes/        # End-of-lesson quizzes & flashcards
│   └── prayer_qibla/   # Offline local prayer times & Qibla compass
└── main.dart
```

### Content Accuracy & Contribution Guidelines
* **Mandatory Source Citations:** Every Hadith, Dua, and Fiqh ruling in the data layer must include a `reference` field (e.g., *Sahih al-Bukhari*, *Hisn al-Muslim*).
* **Decoupled Content Files:** Educational texts are stored in `assets/data/*.json` so scholars and community contributors can review or expand Afaan Oromo translations without modifying Dart code.

---

## 4. Phased Development Roadmap

* **Phase 1 — Core Foundation:**
  * Resolve GitHub Actions Dart CI checks (`flutter analyze` & `flutter test`).
  * Implement offline JSON/local database loader.
  * Build Bilingual Lesson Reader (Arabic + Afaan Oromo) with font scaler and Dark/Sepia themes.
* **Phase 2 — Audio & Active Practice:**
  * Build Categorized Daily Duas screen with Digital Tasbih counter.
  * Integrate `just_audio` for lesson recitations and *Darsii* playback.
  * Add end-of-lesson multiple-choice quizzes and local progress tracking.
* **Phase 3 — Utilities & Community Scale:**
  * Add offline Prayer Times and Qibla Compass.
  * Implement downloadable audio caching for offline study.
  * Publish contributor guidelines for adding verified lessons and translations.

---

## 5. AI Coding Workflow (OpenAI Codex + VS Code)

1. **Setup:** Install **Codex – OpenAI's coding agent** in VS Code on Windows, open `maaddaa_harashii_app`, and sign in with your OpenAI account.
2. **Initialize Context:** Run `/init` in Codex to generate an `AGENTS.md` file reflecting this architecture.
3. **Standard Task Prompts:**
   * **CI & Health Check:** *"Inspect `.github/workflows` and `pubspec.yaml`, run `flutter analyze` and `flutter test`, and fix any failing CI checks."*
   * **Lesson Module:** *"Create a `Lesson` model and `assets/data/lessons.json` with Arabic text, Afaan Oromo translation, and source references, plus a responsive Lesson Reader with font scaling and Dark/Sepia themes."*
   * **Duas & Tasbih:** *"Build `lib/features/quran_dua/` with categorized Daily Duas (RTL Arabic, transliteration, Afaan Oromo meaning) and an interactive Tasbih counter."*
   * **Quizzes:** *"Build `lib/features/quizzes/` to load 5 multiple-choice questions per lesson, save scores locally, and display answer explanations."*

---

## 6. Open-Source Program Application Reference

* **Program:** OpenAI Codex for Open Source (`https://developers.openai.com/community/codex-for-oss`)
* **GitHub Username:** `bone193`
* **Repository URL:** `https://github.com/bone193/maaddaa_harashii_app`
* **Project Summary Pitch:**
  > I am the creator and primary maintainer of **Maaddaa Harashii**, an open-source Flutter mobile application dedicated to making Islamic education accessible to students and learners. The app offers structured Islamic lessons, bilingual Arabic and Afaan Oromo study materials, daily supplications, and audio lectures in an intuitive mobile interface built to work smoothly offline.
* **Grant & Credit Usage Pitch:**
  > I plan to use Codex and the API credits to accelerate feature development, write automated widget and integration tests for our Flutter CI pipeline, optimize app performance and offline storage for low-end mobile devices, and maintain clear documentation so open-source contributors can easily add verified educational modules.
