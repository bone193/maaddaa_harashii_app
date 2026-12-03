# Maaddaa Harashii

An open-source Flutter mobile application providing accessible, offline-first Islamic education, structured lessons, daily supplications, and learning resources for students and the community.

## Key Features
* **Structured Islamic Lessons:** Organized modules covering *Aqeedah*, *Fiqh*, *Seerah*, and *Akhlaq* across beginner to advanced levels.
* **Bilingual Support:** Side-by-side **Arabic** script, phonetic transliteration, and **Afaan Oromo** translations with proper right-to-left (RTL) typography.
* **Daily Duas & Digital Tasbih:** Categorized authentic supplications (Morning/Evening, Prayer, Studying, Travel) with source citations and an interactive Tasbih counter.
* **Audio Lectures (*Darsii*) & Quran:** Offline-friendly audio playback for recitations and scholar lectures.
* **Interactive Quizzes:** End-of-lesson multiple-choice quizzes with local progress tracking.
* **Offline-First & Accessible:** Works without an internet connection, featuring adjustable Arabic font sizes and Light, Dark, and Sepia reading themes.

## Tech Stack
* **Framework:** Flutter & Dart
* **Local Storage:** Hive / SQLite & bundled JSON assets
* **Audio:** `just_audio` & `audio_service`
* **Utilities:** `adhan` & `flutter_compass` (offline prayer times and Qibla direction)

## Getting Started

1. **Clone the repository:**
   ```bash
   git clone https://github.com/bone193/maaddaa_harashii_app.git
   cd maaddaa_harashii_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## Project Roadmap
See [PROJECT_ROADMAP.md](PROJECT_ROADMAP.md) for the full feature specification, folder architecture, and phased development plan.

## Contributing
Contributions from Flutter developers, translators, and Islamic educators are welcome! When adding lessons, Hadiths, or Duas to `assets/data/`, please include verified source citations in the `reference` field.
