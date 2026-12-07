"""The animated homepage for shotkit.lrvdlinden.app (used by make_site.py)."""

CURSOR = ('<svg class="cursor" viewBox="0 0 26 26" aria-hidden="true">'
          '<g stroke="#121726" stroke-width="2.2" stroke-linecap="round"><path d="M13 2v8M13 16v8M2 13h8M16 13h8"/></g>'
          '<g stroke="#fff" stroke-width="1.2" stroke-linecap="round"><path d="M13 3v6M13 17v6M3 13h6M17 13h6"/></g></svg>')

DEMOS = {
    "area": ('<div class="demo d-area" aria-hidden="true"><div class="pg"></div>'
             '<div class="ln" style="left:18%;top:30%;width:40%"></div><div class="ln" style="left:18%;top:44%;width:52%"></div>'
             '<div class="ln" style="left:18%;top:58%;width:30%"></div><div class="s"></div><div class="lens"></div></div>'),
    "scroll": ('<div class="demo d-scroll" aria-hidden="true"><div class="pg"><div class="feed">' + '<i></i>' * 14 +
               '</div></div><span class="plus">→</span><div class="long"></div></div>'),
    "edit": ('<div class="demo d-edit" aria-hidden="true"><div class="pg"></div>'
             '<div class="ln" style="left:20%;top:34%;width:44%"></div><div class="ln" style="left:20%;top:50%;width:30%"></div>'
             '<div class="hl"></div><svg viewBox="0 0 300 170" preserveAspectRatio="none">'
             '<rect class="bx" pathLength="100" x="52" y="44" width="120" height="44" rx="8"/>'
             '<path class="arr" pathLength="100" d="M250 140 L180 82 M180 82 L183 104 M180 82 L202 84"/></svg>'
             '<span class="bd" style="left:14%;top:20%">1</span><span class="bd n2" style="left:62%;top:58%">2</span></div>'),
    "ocr": ('<div class="demo d-ocr" aria-hidden="true"><div class="pg"></div>'
            '<div class="ln" style="left:18%;top:28%;width:60%"></div><div class="ln" style="left:18%;top:40%;width:48%"></div>'
            '<div class="ln" style="left:18%;top:52%;width:56%"></div><div class="ln" style="left:18%;top:64%;width:36%"></div>'
            '<div class="scan"></div><span class="copied">⌘V ✓</span></div>'),
    "pin": ('<div class="demo d-pin" aria-hidden="true"><div class="back"></div>'
            '<div class="ln" style="left:16%;top:30%;width:34%"></div><div class="ln" style="left:16%;top:44%;width:42%"></div>'
            '<div class="ln" style="left:16%;top:58%;width:26%"></div><div class="pinned"></div></div>'),
    "rec": ('<div class="demo d-rec" aria-hidden="true"><div class="frame"></div>'
            '<div class="bar"><i></i><span>REC</span><b></b><span>GIF</span></div></div>'),
}

FEATURES = [
    ("area", "f1", "Gebied, venster of volledig scherm", "Het scherm bevriest terwijl je kiest, met een vergrootglas voor pixelprecieze randen."),
    ("scroll", "f2", "Scrollend vastleggen", "Lange webpagina’s en chats in één afbeelding: scroll gewoon en ShotKit plakt het aan elkaar."),
    ("edit", "f3", "Editor met alle tools", "Pijlen, rechthoeken, ellipsen, tekst, genummerde stappen, markeerstift, vervagen en bijsnijden."),
    ("ocr", "f4", "Tekst van het scherm kopiëren", "Kies een gebied en de tekst staat op je klembord. Herkenning gebeurt op je Mac."),
    ("pin", "f5", "Vastpinnen op het scherm", "Laat een screenshot boven andere vensters zweven als naslag tijdens je werk."),
    ("rec", "f6", "Video of GIF opnemen", "Neem een deel van het scherm op als MP4, of als GIF voor chats en tickets."),
]

KEYS = [("⌥⇧4", "k1", "Gebied vastleggen"), ("⌥⇧R", "k2", "Laatste gebied opnieuw"), ("⌥⇧W", "k3", "Venster vastleggen"),
        ("⌥⇧3", "k4", "Volledig scherm vastleggen"), ("⌥⇧S", "k5", "Scrollend vastleggen"), ("⌥⇧D", "k6", "Vastleggen met vertraging"),
        ("⌥⇧V", "k7", "Openen vanaf klembord"), ("⌥⇧T", "k8", "Tekst van scherm kopiëren"), ("⌥⇧5", "k9", "Scherm opnemen")]

MARQUEE = [("m1", "Bugrapporten"), ("m2", "Handleidingen"), ("m3", "Klantvragen"), ("m4", "Presentaties"), ("m5", "Tickets"),
           ("m6", "Lange chats"), ("m7", "Wachtwoorden vervagen"), ("m8", "Stappenplannen"), ("m9", "Ontwerpfeedback"),
           ("m10", "Bonnetjes en bestellingen")]

HERO = """<main>
<section class="hero" aria-labelledby="hero-title">
  <div class="hero-text">
    <p class="eyebrow rise" style="--d:0"><i></i><span data-i18n="hero.eyebrow">Screenshot-app voor macOS</span></p>
    <h1 id="hero-title" class="rise" style="--d:1"><span data-i18n="hero.title1">Vastleggen, markeren en delen.</span> <span class="grad" data-i18n="hero.title2">In seconden.</span></h1>
    <p class="lead rise" style="--d:2" data-i18n="hero.lead">ShotKit woont in je menubalk. Kies een gebied, een venster of het hele scherm, teken pijlen en kaders, vervaag wat privé is en deel het meteen.</p>
    <div class="cta rise" style="--d:3">
      <a class="btn btn-primary" href="#functies" aria-disabled="true" data-i18n="hero.cta">Binnenkort in de Mac App Store</a>
      <a class="btn btn-ghost" href="#hoe" data-i18n="hero.more">Bekijk wat het kan</a>
    </div>
    <p class="note rise" style="--d:4" data-i18n="hero.note">Gratis · macOS 14 Sonoma of nieuwer · Geen account, geen tracking</p>
  </div>
  <div class="stage-wrap">
    <div class="stage" role="img" aria-label="Animatie: een gebied wordt geselecteerd, vastgelegd en gemarkeerd met een pijl, een kader en genummerde stappen" data-en-label="Animation: an area is selected, captured and marked up with an arrow, a box and numbered steps">
      <div class="menubar"><span></span><span></span><b></b></div>
      <div class="win">
        <div class="win-bar"><i style="background:#FF5F57"></i><i style="background:#FEBC2E"></i><i style="background:#28C840"></i></div>
        <div class="l hd"></div>
        <div class="l" style="top:30%;width:50%"></div>
        <div class="l" style="top:39%;width:44%"></div>
        <div class="l" style="top:48%;width:34%"></div>
        <div class="pb"></div>
        <div class="img"></div>
        <div class="mail"></div>
        <div class="mark-box"></div>
        <svg class="mark-arrow" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true"><path pathLength="100" vector-effect="non-scaling-stroke" d="M96 92 L4 10 M4 10 L4 40 M4 10 L34 10"/></svg>
        <span class="badge b1">1</span>
        <span class="badge b2">2</span>
      </div>
      <div class="dim"></div>
      <div class="sel"><span class="sel-size">640 × 380</span></div>
      <div class="flash"></div>
      __CURSOR__
      <div class="toast"><i></i><span data-i18n="toast">Gekopieerd naar klembord</span></div>
    </div>
    <div class="chip c1"><kbd>⌥⇧4</kbd></div>
    <div class="chip c2"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M8 9h8M12 9v7"/></svg><span data-i18n="chip.copied">Tekst gekopieerd</span></div>
    <div class="chip c3"><i class="rec"></i><span data-i18n="chip.rec">GIF opnemen</span></div>
  </div>
</section>
"""

STEPS = """
<section id="hoe" aria-labelledby="s-title">
  <p class="kicker reveal" data-i18n="s.kicker">Zo werkt het</p>
  <h2 id="s-title" class="reveal" data-i18n="s.title">Drie stappen. Klaar.</h2>
  <p class="section-lead reveal" data-i18n="s.lead">Geen vensters om door te klikken: ShotKit blijft uit beeld tot je het nodig hebt.</p>
  <div class="steps">
    <div class="step reveal" style="--r:0"><div class="step-n" style="--i:0">1</div><h3 data-i18n="s1.t">Druk op ⌥⇧4</h3><p data-i18n="s1.d">Het scherm bevriest, dus menu’s en tooltips blijven staan.</p></div>
    <div class="step reveal" style="--r:1"><div class="step-n" style="--i:1">2</div><h3 data-i18n="s2.t">Kies een gebied</h3><p data-i18n="s2.d">Sleep, of klik op een venster. Het vergrootglas helpt bij pixelprecieze randen.</p></div>
    <div class="step reveal" style="--r:2"><div class="step-n" style="--i:2">3</div><h3 data-i18n="s3.t">Markeer en deel</h3><p data-i18n="s3.d">Pijl, kader, vervagen. Daarna kopiëren, bewaren of delen in één klik.</p></div>
  </div>
</section>
"""

TAIL = """
<section aria-labelledby="p-title">
  <div class="privacy reveal">
    <div class="lock" aria-hidden="true"><span></span></div>
    <div>
      <p class="kicker" style="color:#B3C0FF" data-i18n="p.kicker">Privacy</p>
      <h2 id="p-title" data-i18n="p.title">Je scherm blijft van jou</h2>
      <p data-i18n="p.text">ShotKit maakt geen netwerkverbindingen, heeft geen account en verzamelt geen gegevens. Screenshots blijven op je Mac tot je ze zelf deelt.</p>
      <p style="margin-top:12px"><a href="privacy.html" data-i18n="p.link">Lees de privacyverklaring</a></p>
    </div>
  </div>
</section>

<section class="final" aria-labelledby="cta-title">
  <div class="icon reveal"><span class="orb"></span><span class="orb o2"></span><span class="orb o3"></span><img src="assets/icon-256.png" alt="" width="112" height="112"></div>
  <h2 id="cta-title" class="reveal" data-i18n="cta.title">Klaar om vast te leggen?</h2>
  <p class="reveal" data-i18n="cta.text">ShotKit komt naar de Mac App Store. Gratis, zonder account, en alles blijft op je Mac.</p>
  <div class="cta reveal"><a class="btn btn-primary" href="#" aria-disabled="true" data-i18n="hero.cta">Binnenkort in de Mac App Store</a></div>
</section>
</main>
"""


def build_index(head, foot):
    html = head("ShotKit – screenshots maken, markeren en delen op je Mac",
                "ShotKit is een snelle screenshot-app voor de Mac: gebied, venster of scherm vastleggen, tekenen, vervagen, "
                "tekst kopiëren, vastpinnen en opnemen als video of GIF.", "")
    html += HERO.replace("__CURSOR__", CURSOR)
    html += '<div class="marquee" aria-hidden="true"><div class="marquee-track">\n'
    for _ in range(2):
        for k, t in MARQUEE:
            html += f'  <span data-i18n="{k}">{t}</span>\n'
    html += '</div></div>\n'
    html += STEPS
    html += ('\n<section id="functies" aria-labelledby="f-title">\n'
             '  <p class="kicker reveal" data-i18n="f.kicker">Functies</p>\n'
             '  <h2 id="f-title" class="reveal" data-i18n="f.title">Alles voor een duidelijke screenshot</h2>\n'
             '  <p class="section-lead reveal" data-i18n="f.lead">Geïnspireerd door de vertrouwde werkwijze van Greenshot, opnieuw gebouwd voor de Mac.</p>\n'
             '  <div class="grid">\n')
    for i, (demo, key, title, text) in enumerate(FEATURES):
        html += (f'    <article class="card reveal" style="--r:{i % 3}">{DEMOS[demo]}'
                 f'<h3 data-i18n="{key}.t">{title}</h3><p data-i18n="{key}.d">{text}</p></article>\n')
    html += '  </div>\n</section>\n'
    html += ('\n<section id="sneltoetsen" aria-labelledby="k-title">\n'
             '  <p class="kicker reveal" data-i18n="k.kicker">Toetsenbord</p>\n'
             '  <h2 id="k-title" class="reveal" data-i18n="k.title">Sneltoetsen die overal werken</h2>\n'
             '  <p class="section-lead reveal" data-i18n="k.lead">Elke sneltoets is ⌥⇧ plus één toets, dus je hoeft nooit naar de menubalk.</p>\n'
             '  <div class="keys-grid">\n')
    for i, (k, key, label) in enumerate(KEYS):
        html += f'    <div class="key-row reveal" style="--r:{i % 3}"><kbd style="--i:{i}">{k}</kbd><span data-i18n="{key}">{label}</span></div>\n'
    html += '  </div>\n</section>\n'
    html += TAIL + foot
    return html
