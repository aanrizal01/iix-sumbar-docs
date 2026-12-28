(function () {
  "use strict";

  // 1. Mobile slide-over drawer toggle (mendukung klik luar & tombol Escape)
  var toggleBtn = document.getElementById("nav-toggle");
  var sidebar = document.getElementById("sidebar");
  var backdrop = document.getElementById("nav-backdrop");

  function setDrawerOpen(open) {
    if (!toggleBtn || !sidebar) return;
    sidebar.classList.toggle("is-open", open);
    toggleBtn.setAttribute("aria-expanded", open ? "true" : "false");
    if (backdrop) {
      backdrop.classList.toggle("is-open", open);
      backdrop.hidden = !open;
    }
  }

  if (toggleBtn && sidebar) {
    toggleBtn.addEventListener("click", function () {
      setDrawerOpen(!sidebar.classList.contains("is-open"));
    });
    if (backdrop) {
      backdrop.addEventListener("click", function () {
        setDrawerOpen(false);
      });
    }
    document.addEventListener("keydown", function (ev) {
      if (ev.key === "Escape" && sidebar.classList.contains("is-open")) {
        setDrawerOpen(false);
        toggleBtn.focus();
      }
    });
  }

  // 2. Wrap tables untuk horizontal scroll aman di viewport mobile (390px)
  var tables = document.querySelectorAll(".article table");
  for (var i = 0; i < tables.length; i++) {
    var tbl = tables[i];
    if (tbl.parentElement && !tbl.parentElement.classList.contains("table-wrap")) {
      var wrap = document.createElement("div");
      wrap.className = "table-wrap";
      tbl.parentNode.insertBefore(wrap, tbl);
      wrap.appendChild(tbl);
    }
  }

  // 3. Inline sidebar search memakai indeks bawaan MkDocs (tanpa modal pop-up)
  var input = document.getElementById("doc-search");
  var resultsBox = document.getElementById("search-results");
  if (!input || !resultsBox) return;

  var docsIndex = null;
  var loading = false;

  function resolveUrl(location) {
    var prefix = typeof base_url === "string" ? base_url : ".";
    if (prefix.endsWith("/")) return prefix + location;
    return prefix + "/" + location;
  }

  function loadIndex(cb) {
    if (docsIndex) {
      cb(docsIndex);
      return;
    }
    if (loading) return;
    loading = true;
    fetch(resolveUrl("search/search_index.json"))
      .then(function (r) {
        if (!r.ok) throw new Error("index fetch failed");
        return r.json();
      })
      .then(function (data) {
        docsIndex = Array.isArray(data.docs) ? data.docs : [];
        loading = false;
        cb(docsIndex);
      })
      .catch(function () {
        loading = false;
        docsIndex = [];
      });
  }

  var activeLang = (document.documentElement.getAttribute("lang") || "id").toLowerCase();
  var isEn = activeLang === "en";

  var decoder = document.createElement("textarea");
  function decodeEntities(str) {
    decoder.innerHTML = str;
    return decoder.value;
  }

  function matchesActiveLanguage(location) {
    var loc = (location || "").replace(/^\/+/, "");
    var docIsEn = loc === "en" || loc.indexOf("en/") === 0;
    return isEn ? docIsEn : !docIsEn;
  }

  function renderResults(query, docs) {
    var q = query.trim().toLowerCase();
    if (q.length < 2) {
      resultsBox.hidden = true;
      resultsBox.textContent = "";
      return;
    }

    var matches = [];
    for (var j = 0; j < docs.length; j++) {
      var doc = docs[j];
      if (!matchesActiveLanguage(doc.location)) continue;
      var title = decodeEntities(doc.title || "").toLowerCase();
      var text = decodeEntities(doc.text || "").toLowerCase();
      var score = 0;
      if (title.indexOf(q) !== -1) score += 3;
      if (text.indexOf(q) !== -1) score += 1;
      if (score > 0) {
        matches.push({ doc: doc, score: score });
      }
    }

    matches.sort(function (a, b) {
      return b.score - a.score;
    });

    resultsBox.textContent = "";

    if (matches.length === 0) {
      var empty = document.createElement("div");
      empty.className = "search-empty";
      empty.textContent = isEn ? "No results found." : "Tidak ditemukan hasil.";
      resultsBox.appendChild(empty);
      resultsBox.hidden = false;
      return;
    }

    var max = Math.min(matches.length, 6);
    for (var k = 0; k < max; k++) {
      var item = matches[k].doc;
      var link = document.createElement("a");
      link.className = "search-result-item";
      link.href = resolveUrl(item.location);

      var titleEl = document.createElement("span");
      titleEl.className = "search-result-title";
      titleEl.textContent = decodeEntities(item.title || item.location);
      link.appendChild(titleEl);

      var cleanText = decodeEntities(item.text || "").trim();
      if (cleanText) {
        var snippetEl = document.createElement("span");
        snippetEl.className = "search-result-snippet";
        snippetEl.textContent = cleanText.slice(0, 90) + "...";
        link.appendChild(snippetEl);
      }

      resultsBox.appendChild(link);
    }
    resultsBox.hidden = false;
  }

  input.addEventListener("input", function () {
    var val = input.value;
    if (val.trim().length < 2) {
      resultsBox.hidden = true;
      resultsBox.innerHTML = "";
      return;
    }
    loadIndex(function (docs) {
      renderResults(val, docs);
    });
  });
})();
