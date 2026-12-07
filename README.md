# ShotKit

Screenshot-app voor macOS in de menubalk, geïnspireerd door Greenshot.
Website: https://shotkit.lrvdlinden.app · Meer apps: https://lrvdlinden.app

## Functies

- Gebied, venster of volledig scherm vastleggen (scherm bevriest tijdens het kiezen, met vergrootglas)
- Laatste gebied opnieuw, vastleggen met vertraging
- Scrollend vastleggen (lange pagina's en chats worden aan elkaar geplakt)
- Editor: selecteren/verplaatsen, rechthoek, ellips, pijl, lijn, tekst, markeren, vervagen, genummerde tellers, bijsnijden, ongedaan maken/opnieuw
- Kopiëren, bewaren, bewaren als, delen, afdrukken, openen in Voorvertoning
- Tekst van het scherm kopiëren (Vision, op het apparaat)
- Screenshots vastpinnen boven andere vensters
- Scherm opnemen als MP4 of GIF
- Recente opnamen (laatste 10), openen vanaf klembord of bestand
- Algemene sneltoetsen (⌥⇧4, ⌥⇧R, ⌥⇧W, ⌥⇧3, ⌥⇧S, ⌥⇧D, ⌥⇧V, ⌥⇧T, ⌥⇧5)

## Project

| | |
|---|---|
| Bundle ID | `app.lrvdlinden.shotkit` |
| Versie | 1.0.0 (1) |
| Team | EU3UY476T6, automatic signing |
| Minimaal | macOS 14 Sonoma |
| Categorie | Productivity |
| Talen | en, nl, de, fr, es, it, sv, nb, da, pl |
| Sandbox | ja (Mac App Store) |

Open `ShotKit.xcodeproj` in Xcode 16 of nieuwer. De bronmap `ShotKit/` is een gesynchroniseerde map: nieuwe bestanden komen automatisch in het project.

- `ShotKit/App` — app, menubalk, `AppController` (alle acties)
- `ShotKit/Capture` — ScreenCaptureKit, selectie-overlay, scrollen, opname/GIF, OCR, vastpinnen
- `ShotKit/Editor` — annotaties, renderer, editor
- `ShotKit/Views` — instellingen, welkomstscherm, wat is nieuw, MoreAppsCard, AppInfoFooter
- `ShotKit/Core` — thema, voorkeuren, bestanden, sneltoetsen, toast, review-prompt
- `tools/` — scripts voor de String Catalog (`make_catalog.py`), de website (`make_site.py`) en de iconen
- `web/` — website voor shotkit.lrvdlinden.app (zelf uploaden naar je hosting)

Teksten wijzigen: pas `tools/translations.py` aan en draai `python3 tools/make_catalog.py` (stopt als een tekst geen vertaling heeft).

## Rechten

Entitlements: App Sandbox, Afbeeldingen- en Films-map (lezen/schrijven), door gebruiker gekozen mappen + bookmarks, printen. Geen netwerk.
Bij de eerste start vraagt het welkomstscherm om toestemming voor schermopname.
