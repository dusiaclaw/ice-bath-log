# Changelog

## v2.7.0 (2026-12-06)
- New: Statistics › Me has My heart rate (dips with heart rate, average, highest, lowest, at entry and a chart), My streak & achievements with funny new badges (Heart of Ice, Cool Cucumber and more) and a Monthly trophy: 8 dips in a month earn that month's trophy.
- New: Statistics › Club has its own Club streak (weeks in which anybody dipped) and Club achievements such as Lone Wolf, BFF, Party Hardy, Polar Bear Club and Century Club. It no longer shows your own streak.
- Club statistics also show the number of people and the average group size.
- New: dip analysis for dips with heart rate – a collapsible Analysis card in History (cold shock, settle time, calm share, cold dose, recovery, with hints against your own average) and a coloured heart-rate curve with Shock / Control / Deep cold phases, the walk to the water before and the recovery after.
- New: water-temperature zone on each dip (Cool, Cold, Icy) and an optional resting heart rate in Settings › Dip defaults, used as baseline when the watch has no baseline + walk reading.
- Watch: the walk-to-water countdown is now Baseline + walk: it measures your resting heart rate before you get in. During Recovery the watch buzzes and shows when your heart rate is back near that baseline (within 10 bpm).
- New: Statistics › Me › Getting used to the cold: cold shock and settle time per dip, with a trend, and your weekly cold dose.

## v2.6.0 (2026-12-06)
- New: Statistics switches between Me (your own dips, from the phone and the watch) and Club (everybody).
- History is now one list, newest first. Each dip shows how it was recorded: 📱 Phone or ⌚ Watch, with the heart rate.
- New: Review entry. After a dip recorded with your Garmin watch the app asks you to review it, with air temperature, weather and wind already filled in for your swimming spot. Save, Later or Keep as is.
- New: if you also recorded the dip with your phone, merge the watch heart rate into the phone dip.
- Editing a dip now keeps its heart rate and the Watch label.

## v2.5.0 (2026-12-06)
- New: the club's shared log moved from the Google Sheet to a private club server. Only invited phones and watches can read or write it.
- Invite links now work once, on one phone, for 14 days. Share one from Settings › Club server, or show its QR code.
- Phones that used the Sheet: open a new invite link from your club. Your dips are uploaded when you connect.
- New: dips recorded with the Garmin watch app show up in History with heart rate (average, max, min and a small curve).
- The Apps Script setup is gone.

## v2.4.5 (2026-12-06)
- New: weather and wind for each dip. The wrap-up screen shows weather icons (☀️ 🌤️ ☁️ 🌫️ 🌧️ 🌨️ ⛈️) and Calm / Light wind / Windy / Strong wind, already set from the forecast – tap to change. They can also be changed later with the pencil in History.
- History shows the weather and wind of each dip.
- Shared sheet: new columns weather, windLevel and windKmh. Needs the new sheet script (version 5): Settings › Shared Sheet shows how to update it. The URL stays the same.

## v2.4.4 (2026-12-06)
- New: edit a saved dip in History (pencil button). Add or remove people, change each person's time and Standing/Swimming, the date and time, the temperatures, the feeling and the notes.
- Dips from the other phones can be edited too. With a shared sheet, the changed dip replaces the old one there (the old rows move to the Archived tab), and the other phones get the change at their next sync.

## v2.4.3 (2026-12-06)
- New: Landscape button on the countdown and the dip timer. Put the phone sideways and the clock gets about half again as big. Tap Portrait to go back. Turning the phone with auto-rotate on gives the big clock too.
- The home screen now fits on one screen without scrolling: the club logo and the buttons get smaller on short phones and bigger on tall ones.
- New dip and the dip wrap-up screen are more compact, so on most phones they fit without scrolling. Time, water and air temperature on the wrap-up now sit side by side.

## v2.4.2 (2026-12-05)
- New: invite link. The master phone shares an invite (Settings › Club › Invite members). A new phone that opens it does not see the new-club questions: it loads the club from the shared sheet (name, logo, swimming spot, members, dip defaults and all past dips) and only asks who you are.
- No link at hand? The first screen of a new phone has a field to paste the invite link.
- History now also shows the dips of the other phones from the shared sheet, and Statistics opens on the whole club when a sheet is connected.
- Fix: club details (for example the logo) that never reached the shared sheet are now uploaded again at the next sync. A sync only counts as done when the sheet script confirms it saved the club details.

## v2.4.1 (2026-12-05)
- New: master phone (Settings › Club). Make one phone the master with a club PIN: club name, logo, swimming spot, members and dip defaults on all phones follow it. Other phones send their changes as suggestions, and the master accepts or rejects them. Another phone can take over with the PIN.
- Club changes are now ordered by the sheet’s clock, so a phone with a wrong clock no longer loses its changes.
- Dip defaults (countdown, target time, stop words, voice language) are now shared through the sheet too.
- Needs the new sheet script (version 4): Settings › Shared Sheet shows how to update it. The URL stays the same.

## v2.4 (2026-12-05)
- Club details are now shared through the shared sheet: club name, club logo, swimming spot and the member list are kept in a new Club tab, so every connected phone shows the same. If two phones change the same detail, the latest change wins.
- The first phone that syncs after the update fills the Club tab; the other phones take the club details from there and add any members the sheet does not have yet.
- This needs the new sheet script (version 3): copy it from Settings › Shared Sheet into Apps Script and deploy a new version (Manage deployments › Edit › New version). The URL stays the same.

## v2.3.3 (2026-12-05)
- Deleting a dip now also removes it from the shared sheet: the rows move to a new Archived tab (with the date and who deleted it), and the dip disappears from the other phones at their next sync.
- This needs the new sheet script: copy it from Settings › Shared Sheet into Apps Script and deploy a new version (Manage deployments › Edit › New version). The URL stays the same. The app tells you if the sheet still uses the old script.

## v2.3.2 (2026-12-05)
- The dip timer is much bigger, so it is easy to read from the water.
- The dip timer now counts up from 00:00 and turns green when the target time is reached. The target is shown below it.
- Settings › Dip defaults › Dip timer shows: choose Time in the water (counts up) or Countdown to target. Both turn green at the target.
- Tap the time itself to stop (same as the STOP button, which is now below it).
- Shared sheet: the app now syncs by itself when it opens, when it comes back to the screen and within a few minutes after a dip. Dips saved without signal are uploaded later.
- Home screen shows the sync status (Synced 2 min ago, or dips waiting). Tap it to sync now.
- Settings › Shared Sheet › Connect another phone: a QR code and a share link connect the other phone to the same sheet, no copying of the web app URL.

## v2.3.1 (2026-12-05)
- New: Conditions › Plan a dip – 7-day forecast with the best time to enter the water on each day (daylight only; weighs feels-like temperature, rain, wind and thunderstorms) and the expected water temperature. Share the chosen time with a buddy.
- The 48-hour charts in Advanced conditions still show 48 hours.
- New: spoken time – the phone says each full minute in the water and each person's stop time ("Number 1 out, 4 minutes"). Switch off in Settings › Dip defaults.
- New: Statistics › Streaks & challenges – weekly streak, best streak, coldest and longest dip, and season badges (1 Nov – 31 Mar).
- Group dip wrap-up: each person slot now shows its stop time (Out no. 1 · 04:00, Last out · 10:00), so it is clear where to move each name.

## v2.3 (2026-11-29)
- New: in a group dip the timer keeps running after the first stop. Press STOP (or say the stop word) once for each person; each time is saved.
- At the end, move the names up or down to match the times.
- The club logo is now shown at the top of the home screen, above the water temperature. The app icon stays next to the app name.

## v2.2 (2026-11-08)
- New: app language in Settings › Language – Automatic (follows your phone), English, Deutsch, Français or Italiano. The app offers to switch the voice language and stop words with it.
- New: Help & FAQ at the bottom of Settings – microphone problems, stop word, water temperature, new phone, install and more, with shortcuts to the right page.
- The first-time setup also follows your phone’s language.

## v2.1 (2026-11-08)
- Settings › Backup: new full backup (dips, members, settings, club logo and all photos in one file) and Restore backup, to move the app to a new phone.
- First-time setup now offers Restore backup, so a new phone can skip the questions.
- Fixed: results in Settings › Permissions & tests (Allow and Test) now stay on screen instead of disappearing.

## v2.0 (2026-11-08)
- Settings › Water temperature source: choose Automatic, lake model, measuring station, average of both, or typed by hand, with the current readings side by side.
- Advanced conditions (button on Conditions): 48-hour water, air and wind curves, readings of all sources, whole-lake coldest/average/warmest, temperature by depth, sunrise, sunset, UV and rain.
- Settings › Permissions & tests: allow and test microphone, voice recognition, sound, screen-on and camera. Offered once after first-time setup.
- Measuring stations are now read through the data feed (the direct call was blocked by browsers).
- Fixed: the dip wrap-up screen no longer jumps back to the top when you tap a feeling or Standing/Swimming.
- Fixed: voice keyword now asks for microphone access first, so Chrome shows the permission prompt.

## v1.9 (2026-11-08)
- Water temperature now works for every lake of the Alplakes service, not only Lake Zurich: the hourly data job publishes all lakes and the app picks the ones near your swimming spot. Lakes outside the service can still be used with hand-entered temperatures.

## v1.8 (2026-11-08)
- Fixed: on the dip wrap-up screen the feeling icons no longer push the page out of the window.

## v1.7 (2026-11-08)
- Privacy: Test connection no longer contains a built-in example location; without a saved spot it tests the middle of Lake Zurich.

## v1.6 (2026-11-08)
- Water temperature fixed: phones may not read the lake service directly, so an hourly job in the GitHub repo now publishes the lake temperatures and the app reads them from there. Spots saved as "lake not listed" are linked to their lake again.

## v1.5 (2026-11-08)
- New app icon (lake at dawn). It is also shown in the top bar and in About when no club logo is set.

## v1.4 (2026-11-08)
- Settings › Test connection: calls every data source from your phone and shows the exact answer or error.
- Settings › Install app on this phone.

## v1.3 (2026-11-08)
- Water temperature: the lake model is now linked reliably (the app uses the nearest model point and tells you how far it is); a spot saved without a lake is repaired automatically; measuring stations without temperature data are no longer used.

## v1.2 (2026-11-08)
- Swimming spot: a map with a draggable pin (or tap the map) to place your exact spot; weather and lake data follow the pin.

## v1.1 (2026-11-08)
- Top bar shows the app name with its version; burger menu stays at the top right.

## v1.0 (2026-11-08)
- First release: water and air temperature for your own swimming spot, daily dip suggestions, timed dips with a walk-to-water countdown and voice stop, standing or swimming per person, photos, statistics, optional shared Google Sheet.
- First-time setup for club name, logo, city and lake, and members.
- Themes, light/dark mode, icon style, backups, license and changelog in Settings. Update pop-up when a new version is available.

