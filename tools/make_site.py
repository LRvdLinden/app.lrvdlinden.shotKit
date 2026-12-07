"""Builds the static website in web/ (Dutch markup, English via assets/site.js)."""
ICON = {
 "area": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5"/><circle cx="12" cy="12" r="2" fill="currentColor"/></svg>',
 "scroll": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="5" y="3" width="14" height="18" rx="2"/><path d="M12 8v8M9 13l3 3 3-3"/></svg>',
 "edit": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 19L19 5M12 5h7v7"/></svg>',
 "text": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M8 9h8M12 9v7"/></svg>',
 "pin": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 4h6l-1 6 3 3H7l3-3-1-6zM12 13v7"/></svg>',
 "rec": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="3" fill="currentColor"/></svg>',
}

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
<div class="wrap">
<header class="top">
  <a class="brand" href="index.html"><img src="assets/icon-64.png" alt="" width="36" height="36">ShotKit</a>
  <nav class="nav" aria-label="Hoofdmenu">
    <a href="index.html#functies" data-i18n="nav.features">Functies</a>
    <a href="index.html#sneltoetsen" data-i18n="nav.shortcuts">Sneltoetsen</a>
    <a href="privacy.html" data-i18n="nav.privacy">Privacy</a>
    <a href="support.html" data-i18n="nav.support">Support</a>
    <button class="lang" id="lang" type="button">English</button>
  </nav>
</header>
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

def feature(icon, key, title, text):
    return f'''    <article class="card">{ICON[icon]}<h3 data-i18n="{key}.t">{title}</h3><p data-i18n="{key}.d">{text}</p></article>\n'''

keys = [("⌥⇧4","k1","Gebied vastleggen"),("⌥⇧R","k2","Laatste gebied opnieuw"),("⌥⇧W","k3","Venster vastleggen"),
        ("⌥⇧3","k4","Volledig scherm vastleggen"),("⌥⇧S","k5","Scrollend vastleggen"),("⌥⇧D","k6","Vastleggen met vertraging"),
        ("⌥⇧V","k7","Openen vanaf klembord"),("⌥⇧T","k8","Tekst van scherm kopiëren"),("⌥⇧5","k9","Scherm opnemen")]

index = head("ShotKit – screenshots maken, markeren en delen op je Mac",
             "ShotKit is een snelle screenshot-app voor de Mac: gebied, venster of scherm vastleggen, tekenen, vervagen, tekst kopiëren, vastpinnen en opnemen als video of GIF.", "")
index += '''<main>
<section class="hero" aria-labelledby="hero-title">
  <div class="hero-text">
    <p class="eyebrow" data-i18n="hero.eyebrow">Screenshot-app voor macOS</p>
    <h1 id="hero-title" data-i18n="hero.title">Vastleggen, markeren en delen. In seconden.</h1>
    <p class="lead" data-i18n="hero.lead">ShotKit woont in je menubalk. Kies een gebied, een venster of het hele scherm, teken pijlen en kaders, vervaag wat privé is en deel het meteen.</p>
    <div class="cta">
      <a class="btn btn-primary" href="#functies" aria-disabled="true" data-i18n="hero.cta">Binnenkort in de Mac App Store</a>
      <a class="btn btn-ghost" href="#functies" data-i18n="hero.more">Bekijk wat het kan</a>
    </div>
    <p class="note" data-i18n="hero.note">Gratis · macOS 14 Sonoma of nieuwer · Geen account, geen tracking</p>
  </div>
  <div class="mock" role="img" aria-label="Voorbeeld van de ShotKit-editor met een pijl, een kader, genummerde stappen en een vervaagd stuk">
    <div class="mock-bar"><span style="background:#FF5F57"></span><span style="background:#FEBC2E"></span><span style="background:#28C840"></span><span class="t">ShotKit — 2026-12-07 16.24.05</span></div>
    <div class="mock-tools"><i>Selecteer</i><i>Rechthoek</i><i>Ellips</i><i class="on">Pijl</i><i>Tekst</i><i>Markeer</i><i>Vervaag</i><i>Teller</i><i>Bijsnijden</i></div>
    <div class="mock-canvas">
      <div class="shot">
        <div class="nav-strip"></div>
        <div class="l" style="top:24%;width:40%;height:6%;background:#C9CEDB"></div>
        <div class="l" style="top:36%;width:48%"></div>
        <div class="l" style="top:44%;width:42%"></div>
        <div class="l" style="top:52%;width:30%"></div>
        <div class="btn-fake"></div>
        <div class="blur"></div>
        <div class="box"></div>
        <span class="count" style="left:2%;top:54%">1</span>
        <span class="count" style="right:4%;top:20%">2</span>
        <svg viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><g fill="none" stroke="#FF7A2F" stroke-width="7" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"><path d="M95 95 L8 12"/><path d="M8 40 L8 12 L34 12"/></g></svg>
      </div>
    </div>
  </div>
</section>

<section id="functies" aria-labelledby="f-title">
  <h2 id="f-title" data-i18n="f.title">Alles voor een duidelijke screenshot</h2>
  <p class="section-lead" data-i18n="f.lead">Geïnspireerd door de vertrouwde werkwijze van Greenshot, opnieuw gebouwd voor de Mac.</p>
  <div class="grid">
'''
index += feature("area","f1","Gebied, venster of volledig scherm","Het scherm bevriest terwijl je kiest, met een vergrootglas voor pixelprecieze randen.")
index += feature("scroll","f2","Scrollend vastleggen","Lange webpagina’s en chats in één afbeelding: scroll gewoon en ShotKit plakt het aan elkaar.")
index += feature("edit","f3","Editor met alle tools","Pijlen, rechthoeken, ellipsen, tekst, genummerde stappen, markeerstift, vervagen en bijsnijden.")
index += feature("text","f4","Tekst van het scherm kopiëren","Kies een gebied en de tekst staat op je klembord. Herkenning gebeurt op je Mac.")
index += feature("pin","f5","Vastpinnen op het scherm","Laat een screenshot boven andere vensters zweven als naslag tijdens je werk.")
index += feature("rec","f6","Video of GIF opnemen","Neem een deel van het scherm op als MP4, of als GIF voor chats en tickets.")
index += '''  </div>
</section>

<section id="sneltoetsen" aria-labelledby="k-title">
  <h2 id="k-title" data-i18n="k.title">Sneltoetsen die overal werken</h2>
  <p class="section-lead" data-i18n="k.lead">Elke sneltoets is ⌥⇧ plus één toets, dus je hoeft nooit naar de menubalk.</p>
  <div class="keys-box"><table class="keys"><tbody>
'''
for k, key, label in keys:
    index += f'    <tr><td><kbd>{k}</kbd></td><td data-i18n="{key}">{label}</td></tr>\n'
index += '''  </tbody></table></div>
</section>

<section aria-labelledby="p-title">
  <div class="privacy">
    <div class="dot" aria-hidden="true"><span></span></div>
    <div>
      <h2 id="p-title" data-i18n="p.title">Je scherm blijft van jou</h2>
      <p data-i18n="p.text">ShotKit maakt geen netwerkverbindingen, heeft geen account en verzamelt geen gegevens. Screenshots blijven op je Mac tot je ze zelf deelt.</p>
      <p style="margin-top:12px"><a href="privacy.html" style="color:#B3C0FF" data-i18n="p.link">Lees de privacyverklaring</a></p>
    </div>
  </div>
</section>
</main>
''' + FOOT

privacy = head("Privacyverklaring – ShotKit", "Wat ShotKit met je gegevens doet: niets verlaat je Mac.", "privacy.html")
privacy += '''<main class="page">
  <h1 data-i18n="priv.title">Privacyverklaring</h1>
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
  <h1 data-i18n="sup.title">Support</h1>
  <p class="lead" data-i18n="sup.lead">Antwoorden op veelgestelde vragen over ShotKit.</p>
'''
for q, a, qt, at in faq:
    support += f'  <details><summary data-i18n="{q}">{qt}</summary><p data-i18n="{a}">{at}</p></details>\n'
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
