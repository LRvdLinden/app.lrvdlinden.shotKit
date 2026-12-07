/* Runs in <head>, before the page is drawn.
   Dutch for visitors in the Netherlands or Belgium (by time zone, otherwise by browser region);
   English for everyone else. */
(function () {
  var tz = "", region = "";
  try { tz = Intl.DateTimeFormat().resolvedOptions().timeZone || ""; } catch (e) {}
  var langs = navigator.languages || [navigator.language || ""];
  for (var i = 0; i < langs.length && !region; i++) {
    var m = /-([a-z]{2})\b/i.exec(langs[i] || "");
    if (m) region = m[1].toUpperCase();
  }
  var nlZones = ["Europe/Amsterdam", "Europe/Brussels", "America/Kralendijk"];
  var lang = tz ? (nlZones.indexOf(tz) >= 0 ? "nl" : "en") : (region === "NL" || region === "BE" ? "nl" : "en");
  window.__shotkitLang = lang;
  document.documentElement.lang = lang;
  if (lang === "en") document.documentElement.classList.add("i18n-pending");
})();
