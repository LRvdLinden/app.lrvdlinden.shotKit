"""Builds the static website in web/ (Dutch markup, English via assets/site.js)."""

def head(title, desc, path):
    url = "https://shotkit.lrvdlinden.app/" + path
    return f'''<!doctype html>
<html lang="nl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{desc}">
<link rel="canonical" href="{url}">
<link rel="icon" href="assets/favicon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="assets/icon-180.png">
<meta name="theme-color" content="#121726">
<meta property="og:type" content="website">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="https://shotkit.lrvdlinden.app/assets/og-image.png">
<meta name="twitter:card" content="summary_large_image">
<link rel="stylesheet" href="assets/style.css">
</head>
<body>
<header class="top"><div class="wrap top-in">
  <a class="brand" href="index.html"><img src="assets/icon-64.png" alt="" width="36" height="36">ShotKit</a>
  <nav class="nav" aria-label="Hoofdmenu">
    <a href="index.html#functies" data-i18n="nav.features">Functies</a>
    <a href="index.html#sneltoetsen" data-i18n="nav.shortcuts">Sneltoetsen</a>
    <a href="privacy.html" data-i18n="nav.privacy">Privacy</a>
    <a href="support.html" data-i18n="nav.support">Support</a>
    <button class="lang" id="lang" type="button">English</button>
  </nav>
</div></header>
<div class="wrap">
'''

FOOT = '''<footer>
  <a class="more" href="https://lrvdlinden.app">
    <span class="logo" aria-hidden="true"><span></span></span>
    <span class="txt"><strong data-i18n="more.title">Meer apps van de ontwikkelaar</strong><small data-i18n="more.sub">Apps voor iPhone, iPad, Apple TV en Homey</small></span>
    <span class="go" data-i18n="more.go">Bekijk</span>
  </a>
  <div class="appinfo">
    <img src="assets/icon-256.png" alt="" width="56" height="56">
    <p><span data-i18n="foot.version">Versie</span>: 1.0.0 (1)</p>
    <p>© <span class="year">2026</span> ShotKit</p>
    <div class="foot-links">
      <a href="index.html" data-i18n="foot.home">Home</a>
      <a href="privacy.html" data-i18n="nav.privacy">Privacy</a>
      <a href="support.html" data-i18n="nav.support">Support</a>
    </div>
  </div>
</footer>
</div>
<script src="assets/site.js"></script>
</body>
</html>
'''

import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from site_index import build_index
index = build_index(head, FOOT)

privacy = head("Privacyverklaring – ShotKit", "Wat ShotKit met je gegevens doet: niets verlaat je Mac.", "privacy.html")
privacy += '''<main class="page">
  <h1 class="rise" data-i18n="priv.title">Privacyverklaring</h1>
  <p class="note" data-i18n="priv.updated">Laatst bijgewerkt: 7 december 2026</p>
  <p data-i18n="priv.p1">ShotKit is een screenshot-app voor macOS van LRvdLinden. Deze verklaring legt uit wat er met je gegevens gebeurt. Kort gezegd: niets verlaat je Mac.</p>
  <h2 data-i18n="priv.h1">Wat ShotKit verzamelt</h2>
  <p data-i18n="priv.p2">Niets. ShotKit heeft geen account, geen analytics, geen advertenties en geen tracking, en maakt geen verbinding met internet.</p>
  <h2 data-i18n="priv.h2">Toestemming voor schermopname</h2>
  <p data-i18n="priv.p3">macOS vraagt je om toestemming voor schermopname. ShotKit gebruikt die alleen als je zelf een screenshot of opname start. De beelden en video’s worden alleen op je Mac verwerkt.</p>
  <h2 data-i18n="priv.h3">Waar je bestanden staan</h2>
  <p data-i18n="priv.p4">Screenshots worden bewaard in Afbeeldingen/ShotKit (of een map die je zelf kiest), opnamen in Films/ShotKit. ShotKit bewaart je laatste 10 opnamen in zijn eigen app-map zodat je ze opnieuw kunt openen; je wist ze via Instellingen › Over.</p>
  <h2 data-i18n="priv.h4">Tekstherkenning</h2>
  <p data-i18n="priv.p5">Tekst van het scherm kopiëren gebruikt het Vision-framework van Apple, dat volledig op je Mac draait.</p>
  <h2 data-i18n="priv.h5">App Store</h2>
  <p data-i18n="priv.p6">Download je ShotKit uit de Mac App Store, dan kan Apple gegevens verzamelen volgens zijn eigen privacybeleid. De ontwikkelaar krijgt alleen de anonieme statistieken die Apple met alle ontwikkelaars deelt.</p>
  <h2 data-i18n="priv.h6">Vragen</h2>
  <p><span data-i18n="priv.p7">Vragen over privacy? Kijk op de supportpagina.</span> <a href="support.html">support.html</a></p>
</main>
''' + FOOT

faq = [("q1","a1","ShotKit zegt dat het geen toestemming heeft om het scherm op te nemen","Open Systeeminstellingen › Privacy en beveiliging › Scherm- en systeemaudio-opname en zet ShotKit aan. Stop ShotKit daarna via de menubalk en open het opnieuw."),
       ("q2","a2","Een sneltoets doet niets","Misschien gebruikt een andere app dezelfde sneltoets. Kijk in ShotKit bij Instellingen › Sneltoetsen en controleer of ‘Algemene sneltoetsen gebruiken’ aanstaat."),
       ("q3","a3","Waar staan mijn screenshots?","In Afbeeldingen/ShotKit, tenzij je bij Instellingen › Algemeen een andere map hebt gekozen. Opnamen staan in Films/ShotKit."),
       ("q4","a4","Scrollend vastleggen geeft een rare naad","Scroll rustig en gelijkmatig. Pagina’s met een vaste kop of bewegende inhoud (video’s, animaties) maken het lastiger; kies dan een gebied onder de kop."),
       ("q5","a5","Hoe kopieer ik tekst uit een afbeelding?","Druk op ⌥⇧T en kies de tekst, of klik in de editor op ‘Tekst kopiëren’. De tekst staat dan op je klembord.")]
support = head("Support – ShotKit", "Antwoorden op veelgestelde vragen over ShotKit voor de Mac.", "support.html")
support += '''<main class="page">
  <h1 class="rise" data-i18n="sup.title">Support</h1>
  <p class="lead" data-i18n="sup.lead">Antwoorden op veelgestelde vragen over ShotKit.</p>
'''
for q, a, qt, at in faq:
    support += f'  <details class="reveal"><summary data-i18n="{q}">{qt}</summary><p data-i18n="{a}">{at}</p></details>\n'
support += '''  <h2 data-i18n="sup.contact.h">Contact</h2>
  <p><span data-i18n="sup.contact.p">Staat je antwoord er niet bij? Neem contact op met de ontwikkelaar via</span> <a href="https://lrvdlinden.app">lrvdlinden.app</a>.</p>
</main>
''' + FOOT

open("web/index.html","w").write(index)
open("web/privacy.html","w").write(privacy)
open("web/support.html","w").write(support)
open("web/robots.txt","w").write("User-agent: *\nAllow: /\nSitemap: https://shotkit.lrvdlinden.app/sitemap.xml\n")
open("web/sitemap.xml","w").write('''<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://shotkit.lrvdlinden.app/</loc><lastmod>2026-12-07</lastmod></url>
  <url><loc>https://shotkit.lrvdlinden.app/privacy.html</loc><lastmod>2026-12-07</lastmod></url>
  <url><loc>https://shotkit.lrvdlinden.app/support.html</loc><lastmod>2026-12-07</lastmod></url>
</urlset>
''')
print("site ok")
