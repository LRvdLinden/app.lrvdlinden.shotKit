// ShotKit website: animations on scroll, Dutch/English switch, current year.
(function () {
  var d = document;
  d.documentElement.classList.add("js");
  var reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // Border under the sticky header once the page scrolls
  var top = d.querySelector(".top");
  var onScroll = function () { if (top) top.classList.toggle("scrolled", window.scrollY > 8); };
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  // Reveal blocks when they come into view
  var els = d.querySelectorAll(".reveal");
  if ("IntersectionObserver" in window && !reduce) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); } });
    }, { rootMargin: "0px 0px -8% 0px", threshold: 0.12 });
    els.forEach(function (el) { io.observe(el); });
  } else {
    els.forEach(function (el) { el.classList.add("in"); });
  }

  var en = {
    "nav.features": "Features", "nav.shortcuts": "Shortcuts", "nav.privacy": "Privacy", "nav.support": "Support",
    "hero.eyebrow": "Screenshot tool for macOS",
    "hero.title1": "Capture, mark up and share.", "hero.title2": "In seconds.",
    "chip.copied": "Text copied", "chip.rec": "Recording GIF", "toast": "Copied to clipboard",
    "m1": "Bug reports", "m2": "Manuals", "m3": "Customer questions", "m4": "Presentations", "m5": "Tickets",
    "m6": "Long chats", "m7": "Hiding passwords", "m8": "Step-by-step guides", "m9": "Design feedback", "m10": "Receipts and orders",
    "s.kicker": "How it works", "s.title": "Three steps. Done.", "s.lead": "No windows to click through: ShotKit stays out of the way until you need it.",
    "s1.t": "Press ⌥⇧4", "s1.d": "The screen freezes, so menus and tooltips stay put.",
    "s2.t": "Pick an area", "s2.d": "Drag, or click a window. The magnifier helps with pixel-perfect edges.",
    "s3.t": "Mark up and share", "s3.d": "Arrow, box, blur. Then copy, save or share in one click.",
    "f.kicker": "Features", "k.kicker": "Keyboard", "p.kicker": "Privacy",
    "cta.title": "Ready to capture?", "cta.text": "ShotKit is coming to the Mac App Store. Free, no account, everything stays on your Mac.",
    "hero.lead": "ShotKit lives in your menu bar. Pick an area, a window or the whole screen, draw arrows and boxes, blur what’s private and share it straight away.",
    "hero.cta": "Coming soon to the Mac App Store",
    "hero.more": "See what it can do",
    "hero.note": "Free · macOS 14 Sonoma or later · No account, no tracking",
    "f.title": "Everything you need for a clear screenshot",
    "f.lead": "Inspired by the classic Greenshot workflow, rebuilt natively for the Mac.",
    "f1.t": "Area, window or full screen", "f1.d": "The screen freezes while you select, with a magnifier for pixel-perfect edges.",
    "f2.t": "Scrolling capture", "f2.d": "Long web pages and chats in one image: just scroll and ShotKit stitches.",
    "f3.t": "Editor with all the tools", "f3.d": "Arrows, rectangles, ellipses, text, numbered steps, highlighter, blur and crop.",
    "f4.t": "Copy text from the screen", "f4.d": "Select any area and the text lands on your clipboard. Recognition runs on your Mac.",
    "f5.t": "Pin to the screen", "f5.d": "Keep a screenshot floating above other windows as a reference while you work.",
    "f6.t": "Record video or GIF", "f6.d": "Record an area of the screen as MP4, or as a GIF for chats and tickets.",
    "k.title": "Shortcuts that work everywhere",
    "k.lead": "Every shortcut is ⌥⇧ plus one key, so you never have to reach for the menu bar.",
    "k1": "Capture area", "k2": "Capture last area again", "k3": "Capture window", "k4": "Capture full screen",
    "k5": "Scrolling capture", "k6": "Capture with delay", "k7": "Open from clipboard", "k8": "Copy text from screen", "k9": "Record screen",
    "p.title": "Your screen stays yours",
    "p.text": "ShotKit makes no network connections, has no account and collects no data. Screenshots stay on your Mac until you share them yourself.",
    "p.link": "Read the privacy policy",
    "more.title": "More apps from the developer", "more.sub": "Apps for iPhone, iPad, Apple TV and Homey", "more.go": "View",
    "foot.version": "Version", "foot.home": "Home",
    "priv.title": "Privacy policy",
    "priv.updated": "Last updated: 7 December 2026",
    "priv.p1": "ShotKit is a screenshot app for macOS by LRvdLinden. This policy explains what happens with your data. In short: nothing leaves your Mac.",
    "priv.h1": "What ShotKit collects", "priv.p2": "Nothing. ShotKit has no account, no analytics, no advertising and no tracking, and it does not connect to the internet.",
    "priv.h2": "Screen recording permission", "priv.p3": "macOS asks you for screen recording permission. ShotKit only uses it when you start a screenshot or a recording yourself. The images and videos are processed on your Mac only.",
    "priv.h3": "Where your files are", "priv.p4": "Screenshots are saved in Pictures/ShotKit (or a folder you choose), recordings in Movies/ShotKit. ShotKit keeps your last 10 captures inside its own app folder so you can reopen them; you can clear them in Settings › About.",
    "priv.h4": "Text recognition", "priv.p5": "Copying text from the screen uses Apple’s Vision framework, which runs entirely on your Mac.",
    "priv.h5": "App Store", "priv.p6": "If you download ShotKit from the Mac App Store, Apple may collect data under its own privacy policy. The developer only receives the anonymous statistics Apple shares with all developers.",
    "priv.h6": "Questions", "priv.p7": "Questions about privacy? See the support page.",
    "sup.title": "Support",
    "sup.lead": "Answers to common questions about ShotKit.",
    "q1": "ShotKit says it has no permission to record the screen", "a1": "Open System Settings › Privacy & Security › Screen & System Audio Recording and switch on ShotKit. Then quit ShotKit from the menu bar and open it again.",
    "q2": "A shortcut does nothing", "a2": "Another app may already use the same shortcut. Check Settings › Shortcuts in ShotKit, and make sure “Use global shortcuts” is on.",
    "q3": "Where are my screenshots?", "a3": "In Pictures/ShotKit, unless you chose another folder in Settings › General. Recordings are saved in Movies/ShotKit.",
    "q4": "The scrolling capture has a strange seam", "a4": "Scroll slowly and steadily. Pages with a fixed header or moving content (videos, animations) can make stitching harder; select an area below the header for the best result.",
    "q5": "How do I copy text from an image?", "a5": "Press ⌥⇧T and select the text, or click “Copy text” in the editor. The text goes to your clipboard.",
    "sup.contact.h": "Contact", "sup.contact.p": "Can’t find your answer? Get in touch with the developer through"
  };

  var nl = {};
  function apply(lang) {
    document.documentElement.lang = lang;
    var nodes = document.querySelectorAll("[data-i18n]");
    for (var i = 0; i < nodes.length; i++) {
      var el = nodes[i], key = el.getAttribute("data-i18n");
      if (!(key in nl)) nl[key] = el.textContent;
      el.textContent = lang === "en" && en[key] ? en[key] : nl[key];
    }
    var btn = document.getElementById("lang");
    if (btn) {
      btn.textContent = lang === "en" ? "Nederlands" : "English";
      btn.setAttribute("aria-label", lang === "en" ? "Toon de site in het Nederlands" : "Show the site in English");
    }
  }

  var saved = null;
  try { saved = window.localStorage.getItem("shotkit.lang"); } catch (e) {}
  var lang = saved || ((navigator.language || "nl").toLowerCase().indexOf("nl") === 0 ? "nl" : "en");
  apply(lang);

  var btn = document.getElementById("lang");
  if (btn) btn.addEventListener("click", function () {
    lang = lang === "en" ? "nl" : "en";
    try { window.localStorage.setItem("shotkit.lang", lang); } catch (e) {}
    apply(lang);
  });

  var years = document.querySelectorAll(".year");
  for (var j = 0; j < years.length; j++) years[j].textContent = String(new Date().getFullYear());
})();
