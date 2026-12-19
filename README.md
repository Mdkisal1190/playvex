# PLAYVEX

**PLAY MORE. DISCOVER MORE.**

A Flutter media discovery and playback app in active development.

## Implemented so far
- Premium dark mobile UI with PLAYVEX red/yellow accents
- Home, Explore, Downloads, Library and Profile navigation
- In-app WebView browser with address/search, back, forward, reload and loading/error states
- Android share-intent intake for shared text and URLs
- Shared-link review screen that can open a received web link in the PLAYVEX browser
- About screen with app version
- Android debug APK build through GitHub Actions

## Not implemented yet
- Working media catalogue/search results (current Explore cards are placeholders)
- Video and audio playback
- Authorized media-source resolver and source-provided format/size detection
- Combined video-quality + audio-format selection sheet
- Real download engine and download manager (progress, pause/resume/cancel/history)
- Sign-in, favourites persistence and cloud sync
- Licensed movie/TV catalogue and authorized Live TV provider integration
- iOS build and device testing

## Next milestones
1. Test Android browser and share-sheet behaviour on a real phone
2. Build the authorized direct-download resolver and combined format selector
3. Add download engine and manager
4. Add local media playback, then supported streaming playback
5. Add account, favourites and cloud sync
6. Integrate only licensed/authorized entertainment and Live TV sources
7. Run Android QA, then prepare and test iOS

## Download and rights policy
PLAYVEX will only save media when the source or rights holder permits it, or when the source explicitly provides a downloadable file. It will not bypass DRM, paywalls, access controls, or platform restrictions. Unsupported links should open in the built-in browser.

## Run locally
Install Flutter, then:
```sh
flutter pub get
flutter run
```

The current Android workflow creates a **debug APK** for testing. It is not a signed production release.
