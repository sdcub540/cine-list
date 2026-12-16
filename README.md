# CineList

iOS app that recommends movies. Based on [MyNextMovie](https://github.com/sdcub540/my-next-movie), rebranded and restyled.

- **Movie list:** TMDB popular movies in a 2-column grid.
- **Saved (❤️):** favorites stored on device via SwiftData, synced to Supabase.
- **Cinemas:** Wrocław cinemas on a map with directions.
- **Search:** text + AI-powered "wish" search via Supabase Edge Function or local LLM.

## Setup

1. Open `CineList.xcodeproj` in Xcode 16.2+.
2. Copy `Config/Secrets.xcconfig.example` → `Secrets.xcconfig` and fill in `TMDB_API_KEY`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`.
3. ⌘R to run on iPhone 16 simulator.

## Design

- Coral accent `#FF6B6B`
- Fixed 2-column movie grid
- Heart icon for favorites (instead of bookmark)
- Ticket icon for cinemas

## Stack

SwiftUI, SwiftData, Swift Concurrency, Supabase, TMDB API.
