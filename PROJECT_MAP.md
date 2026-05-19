# PROJECT MAP - Quran App

## TECH_STACK
- **Framework**: Flutter 3.44.0 (Dart 3.12.0)
- **State Management**: Provider
- **Local Storage**: JSON files + SharedPreferences
- **API**: alquran.cloud/v1 (offline-first caching)
- **Language**: Arabic (RTL) with English fallback
- **UI**: Dark theme, Glassmorphism (frosted glass) design

## ARCHITECTURE
```
lib/
├── main.dart                          # App entry point
├── app.dart                           # MaterialApp configuration
├── core/
│   ├── constants/
│   │   ├── api_constants.dart         # API URLs & timeouts
│   │   └── db_constants.dart          # Storage keys & filenames
│   ├── models/
│   │   ├── surah.dart                 # Surah data model
│   │   ├── verse.dart                 # Verse data model
│   │   └── bookmark.dart              # Bookmark data model
│   ├── services/
│   │   ├── quran_api_service.dart     # API fetch service
│   │   └── local_storage_service.dart # Local JSON + SharedPrefs service
│   └── theme/
│       └── app_theme.dart             # Dark theme & glassmorphism decorators
├── providers/
│   └── quran_provider.dart            # State management provider
├── features/
│   ├── home/
│   │   └── home_screen.dart           # Home: continue reading, quick access
│   ├── surah_list/
│   │   └── surah_list_screen.dart     # Surah list with search
│   ├── reading/
│   │   └── reading_screen.dart        # PageView-based Mushaf reader
│   ├── bookmarks/
│   │   └── bookmarks_screen.dart      # Bookmarks management
│   └── widgets/
│       ├── glass_menu.dart            # Glassmorphism floating menu
│       ├── mushaf_page.dart           # Full Mushaf page with verses
│       └── surah_card.dart            # Surah list card
└── l10n/
    ├── app_ar.arb                     # Arabic strings
    └── app_en.arb                     # English strings
```

## SYSTEM_FLOW
1. App starts → `QuranProvider.init()` initializes local storage
2. Check for cached data → load from local if available
3. Background fetch from API → cache for offline use
4. Home screen shows Bismillah, continue reading card, surah quick access
5. User taps surah → ReadingScreen loads verses grouped by Quran page number
6. Swipe left/right to turn pages like a real Mushaf
7. Floating glass menu for bookmark, share, tafsir, and page picker
8. User can bookmark verses, search surahs
9. Progress (last read page) auto-saved on swipe

## ORPHANS & PENDING
- [ ] Audio recitation playback
- [ ] Tafsir/interpretation display integration
- [ ] Juz/Part navigation
- [ ] Search within verses
- [ ] Font size adjustment
- [ ] Settings screen
- [ ] Page curl 3D animation enhancement
