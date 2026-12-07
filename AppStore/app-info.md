# ShotKit: App Store Connect-informatie (macOS)

## Algemene informatie
| Veld | Waarde |
|---|---|
| Naam | ShotKit: Screenshot & Markup (nl-NL en en-US). "ShotKit" alleen is al in gebruik in de Mac App Store. Onder het icoon blijft "ShotKit" staan (`CFBundleDisplayName`). |
| Bundle ID | app.lrvdlinden.shotkit |
| SKU | app.lrvdlinden.shotkit |
| Apple ID | TODO: Léon (nummer uit App Store Connect) |
| Versie / build | 1.0.0 (1) |
| Platform | macOS 14.0 of nieuwer (menubalk-app, sandboxed) |
| Primaire taal | Dutch (nl-NL) |
| App-talen | Nederlands, Engels, Duits, Frans, Spaans, Italiaans, Zweeds, Noors (Bokmål), Deens, Pools |
| Categorie | Primair **Productivity** (screenshots voor werk, bugrapporten, handleidingen; ook `LSApplicationCategoryType` = productivity). Secundair **Graphics & Design** (afbeeldingen markeren en bewerken). |
| Content Rights | Does not contain, show, or access third-party content |
| License Agreement | Apple Standard EULA |
| Prijs | Gratis (Tier 0), alle landen |
| Copyright | © 2026 LRvdLinden |
| Support-URL | https://shotkit.lrvdlinden.app/support.html |
| Marketing-URL | https://shotkit.lrvdlinden.app/ |
| Privacy-URL | https://shotkit.lrvdlinden.app/privacy.html |

## Leeftijdsclassificatie (vragenlijst)
Alle inhoudsvragen **None / No**: geen geweld, seksuele inhoud, grof taalgebruik, drugs, gokken, horror, medische informatie. Geen onbeperkte webtoegang, geen gebruikerscontent die met anderen gedeeld wordt via de app, geen chat, geen loot boxes. Resultaat: **4+**.

## App Privacy (nutrition label)
**Data Not Collected.** Bron: code, entitlements (geen `network.client`) en `PrivacyInfo.xcprivacy` (NSPrivacyTracking false, geen CollectedDataTypes). Geen SDK's van derden. Required-reason API: UserDefaults (CA92.1), gedeclareerd. Screenshots en opnamen blijven lokaal; tekstherkenning via Apple Vision op het apparaat.

## App Accessibility (Accessibility Nutrition Labels, Mac)
| Kenmerk | Status |
|---|---|
| Dark Interface | **Ja**: volgt systeem, plus keuze Automatisch/Licht/Donker in Instellingen |
| VoiceOver | Niet geclaimd (knoppen hebben labels, maar het tekencanvas van de editor is niet toegankelijk) |
| Voice Control | Niet geclaimd |
| Larger Text | Niet geclaimd (macOS kent geen Dynamic Type) |
| Differentiate Without Color Alone | Niet geclaimd |
| Sufficient Contrast | Niet geclaimd |
| Reduced Motion | Niet geclaimd |
| Captions / Audio Descriptions | Niet van toepassing |

## App Review Information
Notes: `metadata/review_information/notes.txt` (Engels). Contact: Léon van der Linden, hallo@pixelforges.nl, telefoon TODO. Sign-in required: **No**.
Aanbevolen bijlage: geen nodig; eventueel een korte schermopname van het menubalk-icoon en de toestemming voor schermopname.
