# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
* Settings: "Preselect Last Used Project" (off by default) selects the
  project of the last timer for the next one, instead of "(no project)" (#50).
* Dutch as a language (machine-translated) (#25).

### Changed
* CSV and PDF exports are named after the period they cover, such as
  `timecop_2026-07-01_to_2026-07-31.csv`, or `timecop_2026-07-01.csv` for a
  single day (#49).
* Database exports have the date and time in their name, such as
  `timecop_2026-12-07_1313.db` instead of `timecop.db` (#49).
* Updated the remaining dependencies to their current major versions (#15).
* Replaced the discontinued Markdown package with its successor (#14).
* Web links in timer notes open in the browser.

### Fixed
* Timer notes and the "Default Filter Period (Days)" picker follow the app's
  theme and font; they were barely readable in the dark themes (#14, #15).
* Added the texts that were missing in the translations. Screens showed
  internal names such as "nagAboutMissingTimer" there (#25).
* Indonesian: a date filter with a start and an end shows both dates (#25).
* PDF exports have English labels and dates in Arabic, Chinese, Hindi,
  Japanese, Korean and Russian. The PDF's font lacks these letters and showed
  boxes instead (#25).
* PDF exports have the start and end times in local time, like the dates and
  the app. They were in UTC (#57).
* Timer editor: "Start Time" and "End Time" no longer break inside a word in
  Arabic, Danish, Russian and Spanish, or with a large system font (#26).

## [1.1.0] - 2026-11-20
New opt-in privacy setting. Updating from 1.0.2 keeps your data.

### Added
* Settings: "Block Screenshots" (Android, off by default) blocks screenshots
  and screen recordings of the app and hides its content in the list of
  recent apps (#44).

## [1.0.2] - 2026-11-20
The app itself is unchanged from 1.0.1. This release adds new ways to
install it and to check downloads: the Two Hard Things F-Droid repo,
the signing fingerprint in the release notes and, when the scan
succeeds, VirusTotal reports.
Updating from 1.0.1 keeps your data.

### Added
* README: F-Droid badge and "With F-Droid" install steps for the Two Hard
  Things F-Droid repo.
* Releases start the publish workflow of the Two Hard Things F-Droid repo
  (twohardthings/fdroid), so a new version is there within minutes. Needs
  the FDROID_DISPATCH_TOKEN secret; without it, the F-Droid repo picks the
  release up with its daily run.
* README: how to install and update the app with Obtainium, straight from
  the GitHub releases.
* README badges for the build status, latest release, minimum Android
  version, license and downloads.
* Releases are scanned with VirusTotal: CI uploads the APKs and adds each
  result, with a link to its report, to the release notes. If the scan is
  skipped or fails, the release is still published. README badge and note
  in "Verify the download".
* README and every release's notes show the signing certificate's SHA-256
  fingerprint, for checking downloads (e.g. with AppVerifier). CI reads it
  from the built APKs and stops a release signed with a different key.

## [1.0.1] - 2026-11-15
Downloads now come as one APK per processor type. Most phones need
`timecopfork-1.0.1-arm64-v8a.apk`; older 32-bit devices need
`armeabi-v7a`. Updating from 1.0.0 keeps your data.

### Added
* Unit, screen and golden tests for the whole app, run by CI with a coverage
  summary.

### Changed
* Releases have one APK per processor type (arm64-v8a, armeabi-v7a, x86_64)
  instead of one universal APK, which was about 70 MB. Most devices need
  `arm64-v8a`.
* The APKs no longer contain Google's encrypted "dependency metadata" block,
  which alternative app stores such as IzzyOnDroid don't accept.
* Store listing (Fastlane metadata) describes the fork: name, description
  in all 8 languages, purple icon and feature graphic, and a changelog for
  version code 1.
* New store and README screenshots of the fork (light and dark), generated
  by a test so they can be updated with one command.
* Store feature graphic ("Time Cop Fork" banner) in all 8 store languages,
  rendered by the same test.

### Removed
* The original app's screenshots (`screenshots/`), Google Play graphics
  (`store assets/`) and its screenshot tooling (`integration_test/`,
  `test_driver/`, `screenshots.*.yaml`, and the `flutter_driver` and
  `integration_test` dev dependencies). The store listing and screenshots
  now live in `fastlane/metadata/`.
* `TODO.md`, a finished checklist from the original app. The README's
  "Todo" section now points to the GitHub issues.

### Fixed
* Reports: the Weekly Hours chart had stray number axes on the top and
  right, repeated dates and wrapped labels when there were only a few weeks.
* Settings: the Language row shows the chosen language instead of always
  "Automatic" (#27).
* Reports and Export: "Select All" in the project list now updates the
  charts and check boxes right away.
* Settings: closing the language list without choosing a language no longer
  resets the language to "Automatic".

## [1.0.0] - 2026-11-14
First release of **Time Cop Fork**, a fork of Time Cop 1.8.1. Version numbers
restart at 1.0.0 (version code 1).

### Added
* Release APK built by CI for every change on `master`, and GitHub Releases
  with the signed APK for every version tag
* App name "Time Cop Fork", with "Fork" translated in every supported language

### Changed
* New Android application ID (`io.github.twohardthings.timecopfork`): installs
  alongside the original Time Cop instead of replacing it
* Purple app icon, to tell the fork apart from the original (cyan) app
* Updated to Flutter 3.50 and current dependencies, Gradle 9.5, Android Gradle
  Plugin 9.3 and Kotlin 2.4
* Requires Android 7.0 (API 24) or newer
* Rebuilt the About screen

### Fixed
* Database import on Android 13 and newer: the file dialog no longer needs a
  storage permission, which the original app asked for but Android no longer
  grants (hamaluik/timecop#169, #120)
* Black screen on startup in release builds
* Start Time, End Time and Duration pickers not opening
* About screen not showing
* Licenses page failing to load the Public Sans font license
* Badge counts not requesting notification permission on iOS
* File import and export on macOS

---

The entries below are from the original Time Cop project. Its version numbers
are unrelated to Time Cop Fork's.

## [1.8.1] - 2022-11-22
### Added
* Danish translation

### Changed
* Desugaring-related bugfix for Android 12L and Android 13

## [1.8.0] - 2022-11-15
Thanks to all the Hacktoberfest participants, translators, and other volunteers for helping out!

### Added
* Turkish translation
* Null safety
* Tooltips for better accessibility
* On-hover timer resume buttons
* Directly visible timer stop button
* Project action menu for discoverability
* Filter indicator
* Press enter to start timer
* Support for Android 13 per-app localization
* Monochrome launcher icon

### Changed
* Translations
* Updated dependencies
* Refactored, fixed up a lot of code
* Increased Android compile SDK
* Clearer import/export labels
* Settings Icon
* Numerals font
* Replaced gesture-based date removal with an icon
* Move "set to current time" to menu in timer editor
* Low contrasts on labels and icons

### Fixed
* Fixed automated screenshot tests
* Swiper
* Storage access permissions
* CastError
* Archived project
* Theme dropdown contrast
* URL launching
* firstDate bug

## [1.7.2] - 2022-05-09
### Fixed
* Fixed bugs for Android 12 users

## [1.7.1] - 2022-05-02
### Added
* F-Droid release

## [1.7.0] - 2022-03-22
### Added
* Linux support!
* Norwegian translations
* Czech translations
* Markdown notes for timers
* Notifications
* Setting for allowing a single timer at a time

### Changed
* Updated dependencies
* Code cleaned up

### Fixed
* Various translation fixes

## [1.6.0] - 2021-01-07
### Added
* Added setting to automatically filter out timers older than the last Monday
* Added setting to only allow a single active timer at once (when creating new ones)
* Added ability to archive projects & their respective timers
* Added app badge notifications on iOS and Android launchers which support the feature to indicate running timers
* Added notifications when timers are running in the background
* Added ability to import records from a database
* Added ability to record markdown-formatted notes for individual timers

### Changed
* Search bar now gets focus immediately upon tapping the search button
* No more "default project" setting (it was buggy and I didn't like it in practice)

### Fixed
* Always delimit fields when exporting CSV files
* Fixed dashboard top bar search text & icon colour
* Fixed some translations (thanks @SeaPants, @danielpetrica)

## [1.5.0] - 2020-04-07
### Added
* Added ability to search for timers in the dashboard
* Added ability to filter timers by time and project in the dashboard
* Added a settings screen
* Added ability to change the theme manually
* Added ability to change the language manually
* Added autocomplete on timer description fields
* Added ability to collapse days
* Added settings to control autocomplete, day collapsing, timer grouping
* Added a time table report, listing per-project time sums

### Changed
* Moved the menu button to be under the Time Cop logo on the left side, to make room for the search and filter buttons
* Fixed some Russian translations thanks to @4name
* Marked hand-translated translations as such so the automatic translator doesn't touch them
* Normalized order of translations across all languages

### Fixed
* Fixed negative duration timers by adjusting timer ends accordingly

## [1.4.0+23] - 2020-03-02
### Added
* Italian translation thanks to @danielpetrica and @Pomettini
* Added ability to swipe-to-resume on the parent of grouped timers (thanks [cl3misch](https://news.ycombinator.com/item?id=22750635) on HN!)

## [1.3.3+22] - 2020-03-30
### Added
* 3 report charts: project breakdown pie chart, weekly total hours line chart, and average daily hours bar chart

### Fixed
* Fixed start button positioning for right-to-left languages (Arabic)

## [1.2.0+14] - 2020-03-27
### Changed
* Added stop and add functions to the start button depending on whether any timers are running or not

## [1.1.0+12] - 2020-03-19
### Added
* Automatically group similar timers on the dashboard view within each day
* Option to group similar timers on a day-by-day basis when exporting

### Changed
* Changed UI of selecting which projects to filter by when exporting to be in line
  with the other sections on the export page

## [1.0.0+11] - 2020-03-14
### Added
* Ability to start / stop / create / edit / delete timers
* Ability to create / edit / delete projects
* Ability to export database file
* Ability to export csv of filtered data

[Unreleased]: https://github.com/twohardthings/timecopfork/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/twohardthings/timecopfork/compare/v1.0.2...v1.1.0
[1.0.2]: https://github.com/twohardthings/timecopfork/compare/v1.0.1...v1.0.2
[1.0.1]: https://github.com/twohardthings/timecopfork/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/twohardthings/timecopfork/releases/tag/v1.0.0
[1.8.0]: https://github.com/hamaluik/timecop/compare/v1.7.2...v1.8.0
[1.7.2]: https://github.com/hamaluik/timecop/compare/v1.7.1...v1.7.2
[1.7.1]: https://github.com/hamaluik/timecop/compare/v1.7.0...v1.7.1
[1.7.0]: https://github.com/hamaluik/timecop/compare/v1.6.0...v1.7.0
[1.6.0]: https://github.com/hamaluik/timecop/compare/v1.5.0...v1.6.0
[1.5.0]: https://github.com/hamaluik/timecop/compare/v1.4.0+23...v1.5.0
[1.4.0+23]: https://github.com/hamaluik/timecop/compare/v1.3.3+22...v1.4.0+23
[1.3.3+22]: https://github.com/hamaluik/timecop/compare/v1.2.0+14...v1.3.3+22
[1.2.0+14]: https://github.com/hamaluik/timecop/compare/v1.1.0+12...v1.2.0+14
[1.1.0+12]: https://github.com/hamaluik/timecop/compare/v1.0.0+11...v1.1.0+12
[1.0.0+11]: https://github.com/hamaluik/timecop/compare/223213...v1.0.0+11
