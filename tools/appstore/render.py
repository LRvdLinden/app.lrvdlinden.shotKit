"""Renders the ShotKit App Store screenshots and marketing images (HTML -> PNG with Playwright).

The ShotKit screens are faithful recreations of the SwiftUI/AppKit views, using the app's own strings
(tools/translations.py). Run from the repo root:  python3 tools/appstore/render.py
"""
import asyncio, os, sys, pathlib
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from translations import T, LANGS  # noqa: E402

OUT = ROOT / "AppStore"
ICON = (ROOT / "web/assets/icon-512.png").as_uri()


def tr(key, lang):
    """App string in the given language (en = key)."""
    if lang == "en":
        return key
    return T[key][LANGS.index("nl")]


L = {
    "nl": {
        "menus": ["Finder", "Archief", "Wijzig", "Weergave", "Ga", "Venster", "Help"], "date": "ma 7 dec. 09:41",
        "plan_title": "Teamplanning", "plan_week": "Week 50", "new_task": "+ Nieuwe taak",
        "tasks": [("Ontwerp nieuwe homepage", "Bezig"), ("Klantgesprek voorbereiden", "Gepland"),
                  ("Factuur november versturen", "Klaar"), ("Release 2.4 testen", "Bezig"), ("Teamuitje plannen", "Gepland")],
        "progress": "Voortgang", "side": ["Overzicht", "Taken", "Agenda", "Team", "Rapporten"],
        "ann_text": "Klik hier", "chat_title": "Berichten", "doc_title": "Handleiding.pdf",
        "doc": ["Stap 1  Open de app en log in met je account.", "Stap 2  Kies rechtsboven je profielfoto.",
                "Stap 3  Open Instellingen en kies Algemeen.", "Stap 4  Zet ‘Automatisch bijwerken’ aan.",
                "Stap 5  Sluit het venster; je wijziging is bewaard."],
        "chat": [("in", "Hoi! Heb je de nieuwe planning al gezien?"), ("out", "Ja, ziet er goed uit 👍"),
                 ("in", "Kun je de release-notities checken?"), ("out", "Doe ik vanmiddag."),
                 ("in", "Top. En het klantgesprek staat op donderdag."), ("out", "Genoteerd!"),
                 ("in", "Wil je er een screenshot van sturen?"), ("out", "Komt eraan, hele chat in één beeld."),
                 ("in", "Handig! Hoe doe je dat?"), ("out", "ShotKit: scrollend vastleggen ⌥⇧S"),
                 ("in", "Ga ik ook proberen."), ("out", "Succes!")],
        "slides": "Presentatie", "slide_title": "Kwartaalcijfers", "slide_sub": "Q4 2026",
    },
    "en": {
        "menus": ["Finder", "File", "Edit", "View", "Go", "Window", "Help"], "date": "Mon 7 Dec 9:41",
        "plan_title": "Team planner", "plan_week": "Week 50", "new_task": "+ New task",
        "tasks": [("Design new homepage", "In progress"), ("Prepare client call", "Planned"),
                  ("Send November invoice", "Done"), ("Test release 2.4", "In progress"), ("Plan team outing", "Planned")],
        "progress": "Progress", "side": ["Overview", "Tasks", "Calendar", "Team", "Reports"],
        "ann_text": "Click here", "chat_title": "Messages", "doc_title": "Guide.pdf",
        "doc": ["Step 1  Open the app and sign in with your account.", "Step 2  Choose your profile picture, top right.",
                "Step 3  Open Settings and choose General.", "Step 4  Switch on ‘Update automatically’.",
                "Step 5  Close the window; your change is saved."],
        "chat": [("in", "Hi! Have you seen the new schedule?"), ("out", "Yes, looks good 👍"),
                 ("in", "Could you check the release notes?"), ("out", "Will do this afternoon."),
                 ("in", "Great. The client call is on Thursday."), ("out", "Noted!"),
                 ("in", "Can you send me a screenshot?"), ("out", "Coming up, the whole chat in one image."),
                 ("in", "Handy! How do you do that?"), ("out", "ShotKit: scrolling capture ⌥⇧S"),
                 ("in", "I’ll try that too."), ("out", "Good luck!")],
        "slides": "Presentation", "slide_title": "Quarterly results", "slide_sub": "Q4 2026",
    },
}

HEAD = {
    "editor": {"nl": ("Markeer je screenshot.", "In seconden.", "Pijlen, kaders, tekst, stappen, markeren en vervagen. Daarna kopiëren, bewaren of delen."),
               "en": ("Mark up any screenshot.", "In seconds.", "Arrows, boxes, text, numbered steps, highlight and blur. Then copy, save or share.")},
    "select": {"nl": ("Pixelprecies.", "Gebied of venster.", "Het scherm bevriest terwijl je kiest, met vergrootglas en maatlabel."),
               "en": ("Pixel-perfect.", "Area or window.", "The screen freezes while you choose, with a magnifier and a size label.")},
    "menubar": {"nl": ("Alles vanuit", "je menubalk.", "Met sneltoetsen die in elke app werken: druk op ⌥⇧4 en je bent klaar."),
                "en": ("Everything from", "your menu bar.", "With shortcuts that work in every app: press ⌥⇧4 and you’re done.")},
    "scroll": {"nl": ("Lange pagina’s.", "Eén screenshot.", "Scroll rustig omlaag en ShotKit plakt alles naadloos aan elkaar."),
               "en": ("Long pages.", "One screenshot.", "Scroll down slowly and ShotKit stitches everything together.")},
    "textpin": {"nl": ("Tekst kopiëren.", "Of vastpinnen.", "Haal tekst uit elk deel van het scherm en laat een screenshot boven je werk zweven."),
                "en": ("Copy the text.", "Or pin it.", "Grab text from any part of the screen and keep a screenshot floating above your work.")},
    "record": {"nl": ("Opnemen als", "video of GIF.", "Neem een deel van het scherm op voor een ticket, een chat of een handleiding."),
               "en": ("Record as", "video or GIF.", "Record part of the screen for a ticket, a chat or a guide.")},
}

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{width:1440px;height:900px;overflow:hidden;font-family:Inter,system-ui,sans-serif;-webkit-font-smoothing:antialiased;
 background:radial-gradient(900px 600px at 12% -10%,rgba(76,107,255,.55),transparent 60%),radial-gradient(800px 600px at 110% 110%,rgba(255,122,47,.28),transparent 60%),linear-gradient(160deg,#1B2457,#0D1230 70%)}
.hd{position:absolute;left:0;right:0;top:44px;text-align:center;color:#fff}
.hd h1{font:800 54px/1.08 'Inter Display',Inter,sans-serif;letter-spacing:-.02em}
.hd h1 b{background:linear-gradient(95deg,#8A9DFF,#B49CFF 50%,#FF9A5C);-webkit-background-clip:text;background-clip:text;color:transparent}
.hd p{margin-top:12px;font:500 21px/1.4 Inter,sans-serif;color:#B9C0D2}
.mac{position:absolute;left:192px;top:186px;width:1056px}
.bezel{background:#0B0C10;border-radius:24px 24px 8px 8px;padding:14px 14px 18px;box-shadow:0 30px 80px rgba(0,0,0,.5),0 0 0 2px #2A2D36 inset}
.screen{position:relative;width:1028px;height:642px;border-radius:6px;overflow:hidden;background:linear-gradient(135deg,#DCE3FF,#F2E8FF 45%,#FFE6D6)}
.screen::before{content:"";position:absolute;width:520px;height:520px;left:-120px;top:120px;border-radius:50%;background:radial-gradient(#B9C6FF,transparent 70%);opacity:.8}
.screen::after{content:"";position:absolute;width:520px;height:520px;right:-140px;bottom:-200px;border-radius:50%;background:radial-gradient(#FFC9A8,transparent 70%);opacity:.8}
.base{height:22px;margin:0 -96px;background:linear-gradient(#E3E5EA,#A9ADB6);border-radius:0 0 16px 16px;position:relative}
.base::before{content:"";position:absolute;left:50%;top:0;width:150px;height:8px;margin-left:-75px;background:#B8BCC4;border-radius:0 0 8px 8px}
.mb{position:absolute;left:0;right:0;top:0;height:24px;background:rgba(255,255,255,.55);backdrop-filter:blur(10px);display:flex;align-items:center;padding:0 12px;gap:16px;font:500 12.5px/1 Inter,sans-serif;color:#1D1D1F;z-index:20}
.mb b{font-weight:700}
.mb .r{margin-left:auto;display:flex;align-items:center;gap:14px}
.mb .sk{width:20px;height:16px;display:grid;place-items:center;border-radius:4px}
.mb .sk.on{background:rgba(0,0,0,.14)}
.win{position:absolute;background:#fff;border-radius:11px;box-shadow:0 18px 50px rgba(20,25,60,.28),0 0 0 .5px rgba(0,0,0,.15);overflow:hidden;font-family:Inter,sans-serif;color:#1D1D1F}
.tb{height:34px;display:flex;align-items:center;gap:7px;padding:0 13px;background:#F6F6F8;border-bottom:1px solid #E3E3E8;font:600 12.5px/1 Inter;color:#4A4D57}
.tb i{width:12px;height:12px;border-radius:50%;display:inline-block}
.tb .t{flex:1;text-align:center;margin-right:50px}
.r1{background:#FF5F57}.r2{background:#FEBC2E}.r3{background:#28C840}
/* planner */
.pl{display:flex;height:100%}
.pl .sd{width:150px;background:#F4F5FA;padding:14px 10px;font:500 12.5px/1 Inter;color:#5D6578;display:flex;flex-direction:column;gap:6px}
.pl .sd span{padding:8px 10px;border-radius:7px}
.pl .sd span.on{background:#E3E8FF;color:#2747E8;font-weight:600}
.pl .mn{flex:1;padding:18px 20px}
.pl h3{font:700 19px/1 Inter;display:flex;align-items:center;gap:10px}
.pl h3 small{font:500 12px/1 Inter;color:#8A90A2}
.pl .btn{margin-left:auto;background:#2747E8;color:#fff;font:600 12px/1 Inter;padding:8px 12px;border-radius:7px}
.pl .row{display:flex;align-items:center;gap:10px;padding:10px 0;border-bottom:1px solid #EEF0F5;font:500 13px/1 Inter}
.pl .av{width:22px;height:22px;border-radius:50%}
.chipx{margin-left:auto;font:600 11px/1 Inter;padding:5px 9px;border-radius:999px}
.st0{background:#FFF1E0;color:#C25E00}.st1{background:#E8ECFF;color:#2747E8}.st2{background:#DDF7EC;color:#0F8A5F}
.bars{display:flex;align-items:flex-end;gap:10px;height:90px;margin-top:14px}
.bars i{flex:1;border-radius:6px 6px 0 0;background:linear-gradient(#8A9DFF,#2747E8)}
/* editor */
.ed{display:flex;flex-direction:column;height:100%}
.et{display:flex;align-items:center;gap:2px;padding:7px 10px;border-bottom:1px solid #E3E3E8;font:500 9.5px/1 Inter;color:#3A3F4E}
.tool{display:flex;flex-direction:column;align-items:center;gap:4px;min-width:46px;padding:5px 2px;border-radius:7px}
.tool.on{background:#E3E8FF;color:#2747E8}
.tool svg{width:15px;height:15px}
.sw{width:15px;height:15px;border-radius:50%;box-shadow:0 0 0 1px rgba(0,0,0,.15) inset}
.sw.on{box-shadow:0 0 0 2px #fff,0 0 0 3.5px #2747E8}
.pick{margin-left:8px;border:1px solid #D5D9E4;border-radius:6px;padding:5px 8px;font:500 11px/1 Inter;white-space:nowrap}
.ec{flex:1;background:#E9EBF1;display:grid;place-items:center;position:relative}
.eb{display:flex;align-items:center;gap:6px;padding:8px 10px;border-top:1px solid #E3E3E8;font:500 11px/1 Inter}
.eb span{border:1px solid #D5D9E4;border-radius:6px;padding:6px 9px;white-space:nowrap;display:flex;gap:5px;align-items:center}
.eb span.p{background:#2747E8;border-color:#2747E8;color:#fff;font-weight:600}
.eb .sz{margin-left:auto;border:0;color:#8A90A2}
/* overlays */
.dim{position:absolute;inset:0;background:rgba(8,12,30,.42);z-index:10}
.hint{position:absolute;left:50%;top:48px;transform:translateX(-50%);background:rgba(18,23,38,.88);color:#fff;font:500 12.5px/1 Inter;padding:9px 16px;border-radius:999px;white-space:nowrap;z-index:30}
.pill{position:absolute;background:rgba(18,23,38,.92);color:#fff;font:700 11.5px/1 'DejaVu Sans Mono',monospace;padding:5px 10px;border-radius:999px;z-index:30}
.menu{position:absolute;right:150px;top:27px;width:300px;background:rgba(246,247,250,.97);border-radius:10px;box-shadow:0 14px 40px rgba(0,0,0,.28),0 0 0 .5px rgba(0,0,0,.2);padding:5px;font:500 13px/1 Inter;color:#1D1D1F;z-index:30}
.mi{display:flex;justify-content:space-between;padding:5.5px 10px;border-radius:5px}
.mi span:last-child{color:#8A8F9C}
.mi.on{background:#2747E8;color:#fff}.mi.on span:last-child{color:#DCE3FF}
.mi.dis{color:#A7ABB6}
.sep{height:1px;background:#DDE0E8;margin:4px 8px}
.toast{position:absolute;left:50%;top:40px;transform:translateX(-50%);display:flex;align-items:center;gap:8px;background:rgba(255,255,255,.96);border-radius:999px;padding:10px 16px;font:600 13px/1 Inter;color:#121726;box-shadow:0 10px 30px rgba(0,0,0,.2);z-index:40;white-space:nowrap}
.panel{position:absolute;display:flex;align-items:center;gap:12px;background:rgba(246,247,250,.96);border-radius:14px;padding:11px 15px;box-shadow:0 12px 34px rgba(0,0,0,.25),0 0 0 .5px rgba(0,0,0,.15);font:600 13px/1.25 Inter;color:#121726;z-index:40}
.panel small{display:block;font:500 11.5px/1.3 Inter;color:#6A7088}
.b{border:1px solid #D5D9E4;background:#fff;border-radius:7px;padding:6px 11px;font:500 12.5px/1 Inter;white-space:nowrap}
.b.p{background:#2747E8;border-color:#2747E8;color:#fff}
.b.red{background:#E5342B;border-color:#E5342B;color:#fff}
"""

SVG = {
    "select": '<path d="M4 2l11 8-5 1-2 5z"/>', "rectangle": '<rect x="3" y="5" width="14" height="10" rx="1.5"/>',
    "ellipse": '<ellipse cx="10" cy="10" rx="7" ry="5"/>', "arrow": '<path d="M4 16L16 4M9 4h7v7"/>',
    "line": '<path d="M3 17L17 3"/>', "text": '<path d="M4 4h12M10 4v12"/>',
    "highlight": '<path d="M5 15l7-7 3 3-7 7H5z"/><path d="M11 6l3-3 3 3-3 3"/>',
    "blur": '<path d="M2 10s3-5 8-5 8 5 8 5-3 5-8 5-8-5-8-5z"/><path d="M3 17L17 3"/>',
    "counter": '<circle cx="10" cy="10" r="7"/><path d="M9 7h1.5v6"/>', "crop": '<path d="M5 2v13h13M2 5h13v13"/>',
}


def icon(name, stroke="currentColor", w=1.6):
    return f'<svg viewBox="0 0 20 20" fill="none" stroke="{stroke}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round">{SVG[name]}</svg>'


SK_ICON = '<svg viewBox="0 0 20 20" width="15" height="15" fill="none" stroke="#1D1D1F" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 7V3h4M13 3h4v4M17 13v4h-4M7 17H3v-4"/><circle cx="10" cy="10" r="2" fill="#1D1D1F" stroke="none"/></svg>'
REC_ICON = '<svg viewBox="0 0 20 20" width="15" height="15"><circle cx="10" cy="10" r="8" fill="#1D1D1F"/><circle cx="10" cy="10" r="4" fill="#fff"/></svg>'


def menubar(lang, sk_on=False, recording=False):
    m = L[lang]["menus"]
    items = f'<b>{m[0]}</b>' + "".join(f"<span>{x}</span>" for x in m[1:])
    sk = REC_ICON if recording else SK_ICON
    return (f'<div class="mb">{items}<div class="r"><span class="sk{" on" if sk_on else ""}">{sk}</span>'
            '<svg width="22" height="11" viewBox="0 0 22 11"><rect x=".5" y=".5" width="19" height="10" rx="3" fill="none" stroke="#1D1D1F" opacity=".5"/><rect x="2" y="2" width="15" height="7" rx="1.5" fill="#1D1D1F"/><rect x="20.5" y="3.5" width="1.5" height="4" rx=".7" fill="#1D1D1F" opacity=".5"/></svg>'
            '<svg width="16" height="12" viewBox="0 0 16 12"><path d="M8 11.5l2.2-2.6a3.3 3.3 0 00-4.4 0zM8 5.6a6.3 6.3 0 014.3 1.7l1.4-1.6a8.4 8.4 0 00-11.4 0l1.4 1.6A6.3 6.3 0 018 5.6zM8 1.5a10.6 10.6 0 017.3 2.9L16 3.6A11.8 11.8 0 000 3.6l.7.8A10.6 10.6 0 018 1.5z" fill="#1D1D1F"/></svg>'
            f'<span>{L[lang]["date"]}</span></div></div>')


def planner(lang, x, y, w, h, title=True):
    d = L[lang]
    colors = ["#FFB088", "#8A9DFF", "#6FD8B4", "#FF8FA3", "#C3A6FF"]
    rows = ""
    for i, (t, s) in enumerate(d["tasks"]):
        cls = {0: "st0", 1: "st1", 2: "st2"}[["Bezig", "Gepland", "Klaar", "In progress", "Planned", "Done"].index(s) % 3]
        rows += f'<div class="row"><span class="av" style="background:{colors[i]}"></span>{t}<span class="chipx {cls}">{s}</span></div>'
    side = "".join(f'<span class="{"on" if i == 1 else ""}">{s}</span>' for i, s in enumerate(d["side"]))
    bars = "".join(f'<i style="height:{v}%"></i>' for v in [40, 62, 55, 78, 70, 92, 84])
    tb = f'<div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">{d["plan_title"]}</span></div>' if title else ""
    return (f'<div class="win" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px">{tb}<div class="pl"><div class="sd">{side}</div>'
            f'<div class="mn"><h3>{d["plan_title"]} <small>{d["plan_week"]}</small><span class="btn">{d["new_task"]}</span></h3>{rows}'
            f'<div style="margin-top:14px;font:600 13px/1 Inter">{d["progress"]}</div><div class="bars">{bars}</div></div></div></div>')


def frame(lang, key, screen_html):
    a, b, sub = HEAD[key][lang]
    return (f'<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>{CSS}</style></head><body>'
            f'<div class="hd"><h1>{a} <b>{b}</b></h1><p>{sub}</p></div>'
            f'<div class="mac"><div class="bezel"><div class="screen">{screen_html}</div></div><div class="base"></div></div></body></html>')


# ---------- the six screens ----------

def s_editor(lang):
    tools = ["select", "rectangle", "ellipse", "arrow", "line", "text", "highlight", "blur", "counter", "crop"]
    tb = "".join(f'<span class="tool{" on" if t == "arrow" else ""}">{icon(t)}{tr(t.capitalize() if t != "highlight" else "Highlight", lang)}</span>' for t in tools)
    sws = "".join(f'<span class="sw{" on" if i == 0 else ""}" style="background:{c}"></span>' for i, c in enumerate(["#FF3B30", "#FF9500", "#FFCC00", "#34C759", "#2747E8", "#000", "#fff"]))
    bottom = "".join(f'<span class="{"p" if i == 0 else ""}">{tr(k, lang)}</span>' for i, k in enumerate(
        ["Copy", "Save", "Save as…", "Share", "Print", "Pin", "Copy text"]))
    shot = ('<div style="position:relative;width:640px;height:380px;background:#fff;border-radius:4px;box-shadow:0 6px 20px rgba(0,0,0,.18);overflow:hidden">'
            + planner(lang, -150, -36, 790, 470, title=True).replace('class="win"', 'class="win" data-x').replace("box-shadow", "x") +
            '<div style="position:absolute;inset:0">'
            '<div style="position:absolute;left:452px;top:12px;width:178px;height:40px;border:3.5px solid #FF3B30;border-radius:7px"></div>'
            '<svg style="position:absolute;left:330px;top:44px" width="140" height="180" viewBox="0 0 140 180"><g fill="none" stroke="#FF7A2F" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"><path d="M14 172 L124 12"/><path d="M100 14 L124 12 L124 36"/></g></svg>'
            f'<div style="position:absolute;left:286px;top:226px;color:#FF7A2F;font:800 24px/1 Inter;text-shadow:0 2px 4px rgba(0,0,0,.25)">{L[lang]["ann_text"]}</div>'
            '<div style="position:absolute;left:0;top:104px;width:430px;height:30px;background:rgba(255,214,0,.45);mix-blend-mode:multiply"></div>'
            '<div style="position:absolute;left:4px;top:182px;width:300px;height:34px;background:repeating-linear-gradient(90deg,#AEB6CA 0 12px,#C8CEDC 12px 24px),#C8CEDC"></div>'
            '<span style="position:absolute;left:10px;top:92px;width:26px;height:26px;border-radius:50%;background:#2747E8;color:#fff;font:800 13px/26px Inter;text-align:center;box-shadow:0 2px 6px rgba(0,0,0,.3)">1</span>'
            '<span style="position:absolute;left:432px;top:2px;width:26px;height:26px;border-radius:50%;background:#2747E8;color:#fff;font:800 13px/26px Inter;text-align:center;box-shadow:0 2px 6px rgba(0,0,0,.3)">2</span>'
            '</div></div>')
    ed = (f'<div class="win" style="left:62px;top:44px;width:904px;height:580px"><div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">ShotKit — 2026-12-07 09.41.12</span></div>'
          f'<div class="ed" style="height:546px"><div class="et">{tb}<span style="width:1px;height:26px;background:#E3E3E8;margin:0 6px"></span>'
          f'<div style="display:flex;gap:5px">{sws}</div><span class="pick">{tr("Thickness", lang)}: 4 pt ⌄</span><span style="flex:1"></span>'
          '<span style="font-size:14px;color:#6A7088;letter-spacing:4px">↶ ↷</span></div>'
          f'<div class="ec">{shot}</div><div class="eb">{bottom}<span class="sz">1280 × 760</span></div></div></div>')
    return menubar(lang) + planner(lang, 120, 120, 760, 470) + ed


def s_select(lang):
    hint = tr("Drag to select an area · Click a window · Space: window mode · Esc: cancel", lang)
    content = menubar(lang) + planner(lang, 110, 70, 800, 500)
    sel = (f'<div style="position:absolute;left:300px;top:130px;width:500px;height:300px;overflow:hidden;z-index:12">'
           f'<div style="position:absolute;left:-300px;top:-130px;width:1028px;height:642px">{planner(lang, 110, 70, 800, 500)}</div></div>'
           '<div style="position:absolute;left:299px;top:129px;width:502px;height:302px;border:1.5px dashed #fff;z-index:13"></div>'
           '<span class="pill" style="left:300px;top:440px">1000 × 600</span>')
    mag = ('<div style="position:absolute;left:824px;top:454px;width:112px;height:112px;border-radius:50%;border:3px solid #fff;overflow:hidden;z-index:14;box-shadow:0 6px 18px rgba(0,0,0,.35);'
           'background:repeating-linear-gradient(0deg,#EEF0F5 0 8px,#fff 8px 16px)">'
           '<div style="position:absolute;left:0;top:0;width:56px;height:56px;background:#E3E8FF"></div>'
           '<div style="position:absolute;left:0;top:48px;width:112px;height:16px;background:#2747E8;opacity:.85"></div>'
           '<div style="position:absolute;left:55px;top:0;width:2px;height:112px;background:#4C6BFF"></div>'
           '<div style="position:absolute;top:55px;left:0;height:2px;width:112px;background:#4C6BFF"></div></div>'
           '<span class="pill" style="left:824px;top:574px">1600, 860</span>'
           '<svg style="position:absolute;left:787px;top:417px;z-index:15" width="26" height="26" viewBox="0 0 26 26"><g stroke="#121726" stroke-width="2.4" stroke-linecap="round"><path d="M13 2v8M13 16v8M2 13h8M16 13h8"/></g><g stroke="#fff" stroke-width="1.2" stroke-linecap="round"><path d="M13 3v6M13 17v6M3 13h6M17 13h6"/></g></svg>')
    return content + '<div class="dim"></div>' + sel + mag + f'<div class="hint">{hint}</div>'


def s_menubar(lang):
    rows = [("Capture area", "⌥⇧4", "on"), ("Capture last area again", "⌥⇧R", ""), ("Capture window", "⌥⇧W", ""),
            ("Capture full screen", "⌥⇧3", ""), ("Scrolling capture", "⌥⇧S", ""), (None, "⌥⇧D", "delay"), "-",
            ("Copy text from screen", "⌥⇧T", ""), ("Pin an area to the screen", "", ""), ("Record screen", "⌥⇧5", ""),
            ("Record GIF", "", ""), "-", ("Open from clipboard", "⌥⇧V", ""), ("Open image…", "", ""), ("Recent", "›", ""), "-",
            ("After capturing", "›", ""), "-", ("Settings…", "⌘,", ""), ("Quit ShotKit", "⌘Q", "")]
    html = ""
    for r in rows:
        if r == "-":
            html += '<div class="sep"></div>'
            continue
        k, sc, cls = r
        label = tr("Capture with delay", lang) + " (5 s)" if cls == "delay" else tr(k, lang)
        html += f'<div class="mi {"on" if cls == "on" else ""}"><span>{label}</span><span>{sc}</span></div>'
    return menubar(lang, sk_on=True) + planner(lang, 70, 80, 760, 480) + f'<div class="menu">{html}</div>'


def s_scroll(lang):
    d = L[lang]
    bubbles = ""
    for who, t in d["chat"][:7]:
        al = "flex-end" if who == "out" else "flex-start"
        bg = "#2747E8;color:#fff" if who == "out" else "#ECEEF3;color:#1D1D1F"
        bubbles += f'<div style="display:flex;justify-content:{al}"><span style="max-width:300px;padding:9px 13px;border-radius:16px;background:{bg};font:500 13px/1.35 Inter">{t}</span></div>'
    chat = (f'<div class="win" style="left:60px;top:58px;width:470px;height:560px"><div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">{d["chat_title"]}</span></div>'
            f'<div style="padding:16px;display:flex;flex-direction:column;gap:10px">{bubbles}</div></div>'
            '<div style="position:absolute;left:66px;top:100px;width:458px;height:420px;border:2.5px dashed #4C6BFF;border-radius:4px;z-index:12"></div>')
    panel = (f'<div class="panel" style="left:110px;top:540px"><svg width="22" height="22" viewBox="0 0 20 20" fill="none" stroke="#2747E8" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="2" width="12" height="16" rx="2"/><path d="M10 7v6M7.5 10.5L10 13l2.5-2.5"/></svg>'
             f'<div>{tr("Scroll slowly down", lang)}<small>14 · 5320 px</small></div><span class="b">{tr("Cancel", lang)}</span><span class="b p">{tr("Done", lang)}</span></div>')
    tall = ""
    for who, t in d["chat"]:
        al = "flex-end" if who == "out" else "flex-start"
        bg = "#2747E8;color:#fff" if who == "out" else "#ECEEF3;color:#1D1D1F"
        tall += f'<div style="display:flex;justify-content:{al}"><span style="max-width:210px;padding:6px 9px;border-radius:12px;background:{bg};font:500 9.5px/1.3 Inter">{t}</span></div>'
    result = (f'<div class="win" style="left:600px;top:44px;width:330px;height:584px"><div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">ShotKit</span></div>'
              f'<div style="background:#E9EBF1;height:100%;padding:14px 30px"><div style="background:#fff;border-radius:4px;box-shadow:0 4px 14px rgba(0,0,0,.15);padding:12px;display:flex;flex-direction:column;gap:7px">{tall}</div></div></div>'
              '<span class="pill" style="left:850px;top:600px;z-index:41">1000 × 5320</span>')
    return menubar(lang) + chat + panel + result


def s_textpin(lang):
    d = L[lang]
    lines = "".join(f'<p style="font:500 14px/1 Inter;padding:11px 0;border-bottom:1px solid #F0F1F5">{t}</p>' for t in d["doc"])
    doc = (f'<div class="win" style="left:56px;top:64px;width:560px;height:430px"><div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">{d["doc_title"]}</span></div>'
           f'<div style="padding:22px 30px"><div style="font:800 22px/1 Inter;margin-bottom:12px">{d["doc_title"].replace(".pdf", "")}</div>{lines}</div></div>'
           '<div style="position:absolute;left:72px;top:192px;width:520px;height:76px;border:2px dashed #2747E8;background:rgba(39,71,232,.08);border-radius:4px;z-index:12"></div>')
    toast = (f'<div class="toast"><svg width="18" height="18" viewBox="0 0 20 20" fill="none" stroke="#2747E8" stroke-width="1.8" stroke-linecap="round"><path d="M3 7V3h4M13 3h4v4M17 13v4h-4M7 17H3v-4M7 8h6M10 8v5"/></svg>'
             f'{tr("Text copied to clipboard", lang)}</div>')
    pin_src = planner(lang, -150, -36, 790, 470)
    pin = (f'<div style="position:absolute;left:560px;top:250px;width:420px;height:250px;border-radius:6px;overflow:hidden;box-shadow:0 22px 50px rgba(20,25,60,.4),0 0 0 1px rgba(0,0,0,.15);z-index:20;background:#fff">'
           f'<div style="position:absolute;left:0;top:0;transform:scale(.66);transform-origin:0 0;width:640px;height:380px">{pin_src}</div></div>')
    ctx_items = ["Copy", "Save", "Open in editor", "Actual size", "-", "Close"]
    ctx = "".join('<div class="sep"></div>' if k == "-" else f'<div class="mi{" on" if i == 2 else ""}"><span>{tr(k, lang)}</span><span></span></div>' for i, k in enumerate(ctx_items))
    menu = f'<div class="menu" style="right:auto;left:800px;top:400px;width:190px">{ctx}</div>'
    return menubar(lang) + doc + toast + pin + menu


def s_record(lang):
    d = L[lang]
    slide = (f'<div class="win" style="left:90px;top:56px;width:840px;height:520px"><div class="tb"><i class="r1"></i><i class="r2"></i><i class="r3"></i><span class="t">{d["slides"]}</span></div>'
             '<div style="display:flex;height:486px"><div style="width:150px;background:#F4F5FA;padding:14px;display:flex;flex-direction:column;gap:10px">'
             + "".join(f'<div style="height:64px;border-radius:6px;background:#fff;box-shadow:0 0 0 {2 if i == 1 else 1}px {"#2747E8" if i == 1 else "#E3E3E8"}"></div>' for i in range(5)) +
             '</div><div style="flex:1;display:grid;place-items:center;background:#E9EBF1"><div style="width:600px;height:340px;border-radius:8px;background:linear-gradient(135deg,#1B2457,#2747E8);color:#fff;padding:34px;position:relative;overflow:hidden">'
             f'<div style="font:800 34px/1 Inter">{d["slide_title"]}</div><div style="font:500 16px/1 Inter;opacity:.8;margin-top:8px">{d["slide_sub"]}</div>'
             '<div style="position:absolute;left:34px;right:34px;bottom:30px;display:flex;align-items:flex-end;gap:14px;height:170px">'
             + "".join(f'<i style="flex:1;height:{v}%;border-radius:6px 6px 0 0;background:rgba(255,255,255,{.35 + i * .1})"></i>' for i, v in enumerate([35, 52, 48, 70, 88])) +
             '</div></div></div></div></div>')
    border = '<div style="position:absolute;left:256px;top:104px;width:668px;height:400px;border:2.5px dashed #FF3B30;border-radius:4px;z-index:12"></div>'
    hud = ('<div class="panel" style="left:430px;top:520px;border-radius:999px;padding:9px 12px 9px 18px">'
           '<span style="width:11px;height:11px;border-radius:50%;background:#FF3B30"></span><span style="font:600 14px/1 \'DejaVu Sans Mono\',monospace">0:12</span>'
           f'<span style="font:600 12px/1 Inter;color:#6A7088">GIF</span><span class="b red">■ {tr("Stop", lang)}</span></div>')
    cursor = '<svg style="position:absolute;left:640px;top:330px;z-index:13" width="22" height="30" viewBox="0 0 22 30"><path d="M2 2v22l6-6 4 9 4-2-4-9h8z" fill="#111" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg>'
    return menubar(lang, recording=True) + slide + border + cursor + hud


SCREENS = [("01_editor", "editor", s_editor), ("02_vastleggen", "select", s_select), ("03_menubalk", "menubar", s_menubar),
           ("04_scrollen", "scroll", s_scroll), ("05_tekst_vastpinnen", "textpin", s_textpin), ("06_opnemen", "record", s_record)]

# ---------- marketing ----------

MKT_TEXT = {
    "nl": ("Vastleggen, markeren en delen.", "In seconden.", "De screenshot-app in je menubalk. Gebied, venster of scherm, met editor, tekstherkenning en opnemen als GIF.",
           ["Gratis", "Geen tracking", "Menubalk", "10 talen"]),
    "en": ("Capture, mark up and share.", "In seconds.", "The screenshot app in your menu bar. Area, window or screen, with an editor, text recognition and GIF recording.",
           ["Free", "No tracking", "Menu bar", "10 languages"]),
}


def marketing(lang, w, h):
    a, b, sub, chips = MKT_TEXT[lang]
    u = min(w / 1920, h / 1080)  # scale unit
    wide = w / h > 2
    chip_html = "".join(f'<span style="padding:{10*u}px {18*u}px;border-radius:999px;background:rgba(255,255,255,.1);border:1px solid rgba(255,255,255,.18);font:600 {20*u}px/1 Inter">{c}</span>' for c in chips)
    card_w = (w * 0.44 if not wide else w * 0.46)
    text_w = w - card_w - (110 + 100 + 90) * u
    left = (f'<div style="position:absolute;left:{110*u}px;top:50%;transform:translateY(-50%);width:{text_w}px;color:#fff">'
            f'<div style="display:flex;align-items:center;gap:{18*u}px;margin-bottom:{36*u}px"><img src="{ICON}" style="width:{96*u}px;height:{96*u}px"><span style="font:800 {48*u}px/1 \'Inter Display\',Inter">ShotKit</span></div>'
            f'<div style="font:800 {84*u}px/1.04 \'Inter Display\',Inter;letter-spacing:-.02em">{a}<br><b style="background:linear-gradient(95deg,#8A9DFF,#B49CFF 50%,#FF9A5C);-webkit-background-clip:text;background-clip:text;color:transparent">{b}</b></div>'
            f'<p style="margin-top:{26*u}px;font:500 {28*u}px/1.4 Inter;color:#B9C0D2">{sub}</p>'
            f'<div style="display:flex;gap:{12*u}px;margin-top:{34*u}px;flex-wrap:wrap">{chip_html}</div></div>')
    # editor screenshot card on the right, scaled from the 1028x642 screen
    scr = s_editor(lang)
    s = card_w / 1028
    card = (f'<div style="position:absolute;right:{100*u}px;top:50%;width:{card_w}px;height:{642*s}px;transform:translateY(-50%);border-radius:{18*u}px;overflow:hidden;'
            f'box-shadow:0 {40*u}px {100*u}px rgba(0,0,0,.5),0 0 0 {2*u}px rgba(255,255,255,.12)">'
            f'<div class="screen" style="transform:scale({s});transform-origin:0 0">{scr}</div></div>')
    return (f'<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>{CSS}</style><style>body{{width:{w}px;height:{h}px}}</style></head>'
            f'<body>{left}{card}</body></html>')


MKT = [("header", 5244, 2950, 2), ("header", 3840, 1646, 2), ("search", 5244, 2950, 2), ("search", 3840, 2560, 2), ("search", 1920, 1280, 1)]


async def main():
    from playwright.async_api import async_playwright
    tmp = pathlib.Path("/tmp/shotkit-appstore")
    tmp.mkdir(exist_ok=True)
    async with async_playwright() as p:
        browser = await p.chromium.launch(executable_path="/usr/bin/google-chrome")
        for lang, loc in [("nl", "nl-NL"), ("en", "en-US")]:
            page = await browser.new_page(viewport={"width": 1440, "height": 900}, device_scale_factor=2)
            for name, key, fn in SCREENS:
                f = tmp / f"{lang}-{name}.html"
                f.write_text(frame(lang, key, fn(lang)))
                await page.goto(f.as_uri())
                await page.wait_for_timeout(150)
                out = OUT / "screenshots" / loc / "mac" / f"{name}_2880x1800.png"
                out.parent.mkdir(parents=True, exist_ok=True)
                await page.screenshot(path=str(out))
                Image.open(out).convert("RGB").save(out)
            await page.close()
            for kind, w, h, scale in MKT:
                page = await browser.new_page(viewport={"width": w // scale, "height": h // scale}, device_scale_factor=scale)
                f = tmp / f"{lang}-{kind}-{w}.html"
                f.write_text(marketing(lang, w // scale, h // scale))
                await page.goto(f.as_uri())
                await page.wait_for_timeout(150)
                out = OUT / "marketing" / loc / f"{kind}_{w}x{h}.png"
                out.parent.mkdir(parents=True, exist_ok=True)
                await page.screenshot(path=str(out))
                Image.open(out).convert("RGB").save(out)
                await page.close()
        await browser.close()
    print("rendered")

if __name__ == "__main__":
    asyncio.run(main())
