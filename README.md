# Ice Bath Log

A small installable web app for cold-water swimming clubs: current water and air temperature for your own spot, a daily dip suggestion, a timed dip recorder (walk-to-water countdown, in-water timer (in a group, one stop per person while the clock keeps running), **voice stop** so you don't need to touch the wet screen), per-person statistics and an optional private club server that keeps the whole club's dips in one place.

No account, no ads, no tracking. Data stays on the phone unless you connect it to a club server.

## Install (Android / Chrome)
Open the app's web address in Chrome → menu → **Install app**. Microphone (voice stop) only works over https.

## First start
The app asks for your club name (and optional logo), your city and lake, and the club members. Everything can be changed later in **Settings**.

**Joining an existing club:** open the invite link you got from your club (Settings › Club server › Share invite link, or the QR code on the same page). Each link works once, on one phone, for 14 days. The new phone skips these questions: it loads the club name, logo, swimming spot, members, dip defaults and all past dips from the club server and only asks who you are. The link can also be pasted on the first screen.

## Club server (optional)
A small self-hosted server keeps the club's shared log. Every phone and watch gets its own key when it redeems an invite, and signs each request with it (HMAC-SHA256 over method, path, time and payload), so only invited devices can read or write. The server address travels in the invite link, so nothing club-specific is built into the app. The app syncs by itself when it opens, when it comes back to the screen and a few minutes after a dip (dips saved without signal are retried). One phone can be the club's master: then only it changes the club details, and the other phones send suggestions. The server itself is not part of this repository.

## Garmin watch app
`garmin/` holds a Connect IQ watch app (Vivoactive 4, Venu X1, fenix 6/7/8 and others). It opens on a menu with New dip and Settings (walk-to-water time and time in water, adjusted on the watch with − / +). A dip has a walk-to-water countdown and an in-water timer with a vibration every minute and at your target; heart rate is recorded the whole time (also saved as a Garmin activity). After the dip the watch shows the time and the heart-rate curve: save or discard with the buttons. Dips are queued on the watch and uploaded to the club server through the Garmin Connect app on the phone, so they show up in the app's History with a heart-rate curve. Build with `garmin/build.ps1`. Each watch needs its own key: keep it in a config file outside the repository (see the script), never commit it.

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
