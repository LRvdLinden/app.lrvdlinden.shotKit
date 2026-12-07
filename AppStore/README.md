# ShotKit: App Store-pakket (macOS) 1.0.0 (1)

Gemaakt 2026-12-07. Mac App Store, menubalk-app `app.lrvdlinden.shotkit`.

## Inhoud
- `metadata/` (fastlane-deliver-indeling): naam, subtitel, promotietekst, beschrijving, trefwoorden, release notes en URL's in **nl-NL** en **en-US**; categorie; copyright; privacyverklaring nl/en (gelijk aan de website); review notes (Engels + Nederlandse kopie).
- `app-info.md`: algemene info, leeftijdsclassificatie, privacylabel, toegankelijkheid.
- `screenshots/<taal>/mac/`: 6 screenshots per taal, 2880×1800, RGB zonder alfa.
  1. Editor met markeringen · 2. Gebied/venster kiezen · 3. Menubalk · 4. Scrollend vastleggen · 5. Tekst kopiëren + vastpinnen · 6. Opnemen als GIF
- `marketing/<taal>/`: header (5244×2950, 3840×1646) en zoekresultaat (5244×2950, 3840×2560, 1920×1280).
- Bron van de beelden: `tools/appstore/render.py` in deze repo (`python3 tools/appstore/render.py`).

## Talen van de afbeeldingen
nl-NL en en-US. De app ondersteunt 10 talen (`Localizable.xcstrings`); standaard maken we NL en EN. Andere talen alleen op verzoek.

## Let op
- De screenshots zijn **getrouwe namaak** van de SwiftUI/AppKit-schermen (zelfde teksten per taal, kleuren en indeling), gerenderd in HTML; geen opnames van een echte Mac. Vervang ze gerust door echte opnames.
- De voorbeeldinhoud (teamplanning, chat, handleiding, presentatie) is fictief en neutraal.
- Naam in de store: **ShotKit: Screenshot & Markup**, omdat "ShotKit" alleen al bestaat in de Mac App Store.

## Uploadchecklist
1. App Store Connect > ShotKit > macOS-app > 1.0: screenshots per taal uploaden (nl-NL en en-US).
2. Teksten uit `metadata/<taal>/` invullen; trefwoorden ≤ 100 bytes (gecontroleerd).
3. App-informatie: categorie, leeftijd, Content Rights en copyright volgens `app-info.md`.
4. App Privacy: "Data Not Collected".
5. App Review Information: notes plakken, contact invullen (telefoon), Sign-in required uit.
6. Openstaande TODO's: Apple ID en telefoonnummer.
