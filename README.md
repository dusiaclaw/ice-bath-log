# Ice Bath Log

A small installable web app for cold-water swimming clubs: current water and air temperature for your own spot, a daily dip suggestion, a timed dip recorder (walk-to-water countdown, in-water timer (in a group, one stop per person while the clock keeps running), **voice stop** so you don't need to touch the wet screen), per-person statistics and an optional shared Google Sheet.

No account, no ads, no tracking. Data stays on the phone unless you set up the Sheet.

## Install (Android / Chrome)
Open the app's web address in Chrome → menu → **Install app**. Microphone (voice stop) only works over https.

## First start
The app asks for your club name (and optional logo), your city and lake, and the club members. Everything can be changed later in **Settings**.

**Joining an existing club:** open the invite link from the club's master phone (Settings › Club › Invite members, or the QR code in Settings › Shared Sheet). The new phone skips these questions: it loads the club name, logo, swimming spot, members, dip defaults and all past dips from the shared sheet and only asks who you are. The link can also be pasted on the first screen.

## Shared Google Sheet (optional)
Settings › Shared Sheet explains the one-time Apps Script setup. Then connect the other phones with the QR code or share link on the same page. The app syncs by itself when it opens, when it comes back to the screen and a few minutes after a dip (dips saved without signal are retried). Anyone with the web-app URL can read and add rows, so share it only inside the club.

## Water data feed
Browsers are not allowed to read the Alplakes API directly, so `.github/workflows/water-data.yml` runs every hour, asks the service which 3D lakes it offers, fetches each lake's surface-temperature grid (now and the next 48 h) and publishes `index.json` plus one `lakes/<key>.json` per lake on the `data` branch. The app reads them from `raw.githubusercontent.com/<owner>/<repo>/data/…`, so it works for any lake in the Alplakes service without any setup per club. Lakes outside the service use hand-entered temperatures. Forks: enable Actions once in the repo's Actions tab.

## Releasing a new version
1. Edit `APP_VERSION` and add an entry to `CHANGELOG` in `index.html`.
2. Run `python3 make-version.py` (writes `version.json`, bumps the cache name in `sw.js`, writes `CHANGELOG.md`).
3. Commit and push. Installed apps show an update pop-up at the next start.

## Data sources
Lake temperature: [Alplakes](https://www.alplakes.eawag.ch) (EPFL, Eawag; simulated data). Measuring stations: BAFU via [existenz.ch](https://api.existenz.ch). Weather and place search: [Open-Meteo](https://open-meteo.com).

## License
GPL-3.0 – see `LICENSE`. Icons: [Tabler Icons](https://tabler.io/icons) (MIT). QR codes: [qrcode-generator](https://github.com/kazuhikoarase/qrcode-generator) by Kazuhiko Arase (MIT, in `lib/`). Map: [Leaflet](https://leafletjs.com) (BSD-2, in `lib/`) with © OpenStreetMap contributors.
