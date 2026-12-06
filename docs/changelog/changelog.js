// Wall o' Pay Dedicated Changelog Controller (/changelog/)
// Supports instant search, era & category filters, milestone jumps, EN/ID bilingual UI,
// Misty Pine Hybrid Mix styling, and offline file:// compatibility.

const CL_I18N = {
  en: {
    skipLink: "Skip to main content",
    navBackHome: "Home",
    navChangelog: "Changelog",
    navMilestones: "Milestones",
    navTimeline: "All releases",
    navMenuLabel: "Menu",
    downloadApkShort: "Download APK",
    backToLanding: "Back to landing page",
    heroKicker: "Complete release archive · v{first} to v{latest}",
    heroTitle: 'Every update,<br><span class="hero-title-accent">clearly documented</span>',
    heroLead: "Follow the full journey of Wall o' Pay from its first offline SQLite launch to the calm Misty Pine Hybrid Mix design system. Search any version, switch eras, or view major milestones at a glance.",
    statTotalLabel: "Total releases",
    statLatestLabel: "Latest build",
    statFirstLabel: "First release",
    statRangeLabel: "Timeline",
    milestonesEyebrow: "Jump to milestone",
    milestonesHint: "Select a major turning point to jump straight to its release notes",
    ms311: "Misty Pine",
    ms38: "Glassy V24",
    ms30: "v3.0 Launch",
    ms25: "Visual Refresh",
    ms20: "Biometrics & HUD",
    ms10: "Initial Launch",
    searchPlaceholder: "Search version or feature (e.g. 3.11, misty pine, biometric, budget)...",
    highlightsOnly: "Major & Minor only",
    filterEraLabel: "Era",
    eraAll: "All eras",
    filterTypeLabel: "Type",
    typeAll: "All",
    typeAdded: "Added",
    typeChanged: "Changed",
    typeFixed: "Fixed",
    typeRemoved: "Removed",
    resetFilters: "Reset filters",
    emptyTitle: "No matching releases found",
    emptyDesc: "Try another keyword, clear a category filter, or switch back to all eras.",
    loadMore: "Show {n} more releases",
    loadAll: "Show all {n} matching releases",
    backToTop: "Top",
    showingOf: "Showing {shown} of {filtered} matching releases ({total} total)",
    showingSimple: "Showing {shown} of {total} releases (v{first} to v{latest})",
    badgeLatest: "Latest",
    badgeMajor: "Major",
    badgeMinor: "Minor",
    catAdded: "Added",
    catChanged: "Changed",
    catFixed: "Fixed",
    catRemoved: "Removed",
    githubTag: "GitHub tag",
    techDetailsLabel: "View detailed technical notes (EN)",
    archiveNote: "Early launch archive entry (English original)",
    eraDesc: {
      "v4.x": {
        title: "v4.x Era: Misty Pine — Hybrid Mix",
        sub: "Calm Alpine Pine & River Mist design system, Vault Lock splash, Mint Tap chime, and unified brand identity"
      },
      "v3.x": {
        title: "v3.x Era: Glassy V24, Multi-Currency & Misty Pine Transition",
        sub: "True Glassy V24 craft, 7 global currencies, Installments & Receipt OCR, security hardening, and Misty Pine foundation"
      },
      "v2.x": {
        title: "v2.x Era: Biometric Security, Daily Pulse & Insights",
        sub: "Hardware Keystore biometrics, 50/30/20 budgeting, multi-currency, and insights"
      },
      "v1.x": {
        title: "v1.x Era: Offline-First Foundation",
        sub: "Initial Drift SQLite ledger, wallets, goals, debts, recurring bills, and cloud backup"
      }
    },
    footerTagline: "Clearer cashflow, calmer days. An offline-first personal finance application crafted in Indonesia with global multi-currency support.",
    footerNavTitle: "Navigation",
    footerCommunityTitle: "Open source & community",
    footerGithub: "GitHub repository",
    footerReleases: "GitHub Releases",
    footerRawMd: "Raw CHANGELOG.md",
    footerLicense: "MIT License"
  },
  id: {
    skipLink: "Langsung ke konten utama",
    navBackHome: "Beranda",
    navChangelog: "Changelog",
    navMilestones: "Milestone",
    navTimeline: "Semua rilis",
    navMenuLabel: "Menu",
    downloadApkShort: "Unduh APK",
    backToLanding: "Kembali ke halaman utama",
    heroKicker: "Arsip rilis lengkap · v{first} hingga v{latest}",
    heroTitle: 'Setiap pembaruan,<br><span class="hero-title-accent">terdokumentasi rapi</span>',
    heroLead: "Telusuri perjalanan lengkap Wall o' Pay sejak rilis perdana Drift SQLite offline hingga sistem desain tenang Misty Pine Hybrid Mix. Cari versi apa pun, filter berdasarkan era, atau lompat ke milestone utama.",
    statTotalLabel: "Total rilis",
    statLatestLabel: "Versi terbaru",
    statFirstLabel: "Rilis perdana",
    statRangeLabel: "Rentang waktu",
    milestonesEyebrow: "Lompat ke milestone",
    milestonesHint: "Pilih tonggak versi besar untuk langsung menuju catatan rilisnya",
    ms311: "Misty Pine",
    ms38: "Glassy V24",
    ms30: "Rilis v3.0",
    ms25: "Pembaruan Visual",
    ms20: "Biometrik & HUD",
    ms10: "Rilis Perdana",
    searchPlaceholder: "Cari versi atau fitur (mis. 3.11, misty pine, biometrik, budget)...",
    highlightsOnly: "Hanya Major & Minor",
    filterEraLabel: "Era",
    eraAll: "Semua era",
    filterTypeLabel: "Tipe",
    typeAll: "Semua",
    typeAdded: "Baru",
    typeChanged: "Ubah",
    typeFixed: "Perbaikan",
    typeRemoved: "Hapus",
    resetFilters: "Reset filter",
    emptyTitle: "Tidak ada rilis yang cocok",
    emptyDesc: "Coba kata kunci lain, hapus filter kategori, atau kembali ke semua era.",
    loadMore: "Tampilkan {n} rilis lagi",
    loadAll: "Tampilkan semua {n} rilis",
    backToTop: "Atas",
    showingOf: "Menampilkan {shown} dari {filtered} rilis cocok (total {total})",
    showingSimple: "Menampilkan {shown} dari {total} rilis (v{first} hingga v{latest})",
    badgeLatest: "Terbaru",
    badgeMajor: "Major",
    badgeMinor: "Minor",
    catAdded: "Baru",
    catChanged: "Ubah",
    catFixed: "Perbaikan",
    catRemoved: "Hapus",
    githubTag: "Tag GitHub",
    techDetailsLabel: "Lihat detail teknis lengkap (EN)",
    archiveNote: "Arsip rilis awal (catatan asli Bahasa Inggris)",
    eraDesc: {
      "v4.x": {
        title: "Era v4.x: Misty Pine — Hybrid Mix",
        sub: "Sistem desain tenang Alpine Pine & River Mist, splash Vault Lock, nada Mint Tap, dan identitas merek terpadu"
      },
      "v3.x": {
        title: "Era v3.x: Glassy V24, Multi-Mata Uang & Transisi Misty Pine",
        sub: "Desain True Glassy V24, 7 mata uang global, Cicilan & OCR Struk, penguatan keamanan, serta fondasi Misty Pine"
      },
      "v2.x": {
        title: "Era v2.x: Keamanan Biometrik, Daily Pulse & Analitik",
        sub: "Biometrik Hardware Keystore, anggaran 50/30/20, multi-mata uang, dan analitik"
      },
      "v1.x": {
        title: "Era v1.x: Fondasi Offline-First",
        sub: "Database lokal Drift SQLite perdana, dompet, target, utang, jadwal rutin, dan backup cloud"
      }
    },
    footerTagline: "Arus kas lebih jernih, hari lebih tenang. Aplikasi keuangan pribadi offline-first karya Indonesia dengan dukungan multi-mata uang global.",
    footerNavTitle: "Navigasi",
    footerCommunityTitle: "Open source & komunitas",
    footerGithub: "Repositori GitHub",
    footerReleases: "Rilis GitHub",
    footerRawMd: "CHANGELOG.md mentah",
    footerLicense: "Lisensi MIT"
  }
};

const DATA = window.WALLOPAY_CHANGELOG || {
  latestVersion: "4.0.0",
  firstVersion: "1.0.0",
  totalReleases: 0,
  eraCounts: {},
  releases: []
};

const state = {
  lang: "en",
  era: "all",
  type: "all",
  highlightsOnly: false,
  query: "",
  visibleLimit: 15,
  highlightedVersion: null
};

const INITIAL_PAGE_SIZE = 15;
const LOAD_STEP = 25;

function t(key, vars) {
  const dict = CL_I18N[state.lang] || CL_I18N.en;
  let val = dict[key] !== undefined ? dict[key] : (CL_I18N.en[key] || key);
  if (vars && typeof val === "string") {
    Object.keys(vars).forEach((k) => {
      val = val.replace(new RegExp("\\{" + k + "\\}", "g"), String(vars[k]));
    });
  }
  return val;
}

function formatIsoDate(iso, lang) {
  if (!iso) return "";
  const parts = iso.split("-").map(Number);
  if (parts.length !== 3) return iso;
  const d = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]));
  try {
    return new Intl.DateTimeFormat(lang === "id" ? "id-ID" : "en-US", {
      year: "numeric",
      month: "short",
      day: "numeric",
      timeZone: "UTC"
    }).format(d);
  } catch (_) {
    return iso;
  }
}

function formatMonthYear(iso, lang) {
  if (!iso) return "";
  const parts = iso.split("-").map(Number);
  if (parts.length !== 3) return iso;
  const d = new Date(Date.UTC(parts[0], parts[1] - 1, parts[2]));
  try {
    return new Intl.DateTimeFormat(lang === "id" ? "id-ID" : "en-US", {
      year: "numeric",
      month: "short",
      timeZone: "UTC"
    }).format(d);
  } catch (_) {
    return iso;
  }
}

/** Safely render inline `code` and **bold** spans without raw innerHTML injection. */
function appendFormattedText(parent, text) {
  const tokenRe = /(`[^`]+`|\*\*[^*]+\*\*)/g;
  let lastIndex = 0;
  let match;
  while ((match = tokenRe.exec(text)) !== null) {
    if (match.index > lastIndex) {
      parent.appendChild(document.createTextNode(text.slice(lastIndex, match.index)));
    }
    const token = match[0];
    if (token.startsWith("`") && token.endsWith("`")) {
      const code = document.createElement("code");
      code.textContent = token.slice(1, -1);
      parent.appendChild(code);
    } else if (token.startsWith("**") && token.endsWith("**")) {
      const strong = document.createElement("strong");
      strong.textContent = token.slice(2, -2);
      parent.appendChild(strong);
    }
    lastIndex = tokenRe.lastIndex;
  }
  if (lastIndex < text.length) {
    parent.appendChild(document.createTextNode(text.slice(lastIndex)));
  }
}

function getFilteredReleases() {
  const q = state.query.trim().toLowerCase();
  return DATA.releases.filter((rel) => {
    if (state.era !== "all" && rel.era !== state.era) return false;
    if (state.highlightsOnly && rel.tier === "patch" && rel.version !== DATA.latestVersion) {
      return false;
    }
    if (state.type !== "all") {
      const hasEnType = rel.en.some((g) => g.type === state.type);
      const hasIdType = rel.id.some((g) => g.type === state.type);
      if (!hasEnType && !hasIdType) return false;
    }
    if (q) {
      if (rel.version.toLowerCase().includes(q) || ("v" + rel.version).toLowerCase().includes(q)) {
        return true;
      }
      if (rel.date.toLowerCase().includes(q)) return true;
      const enHit = rel.en.some(
        (g) =>
          (g.title && g.title.toLowerCase().includes(q)) ||
          (g.summary && g.summary.toLowerCase().includes(q)) ||
          (g.details && g.details.some((d) => d.toLowerCase().includes(q)))
      );
      if (enHit) return true;
      const idHit = rel.id.some((g) => g.text && g.text.toLowerCase().includes(q));
      if (idHit) return true;
      return false;
    }
    return true;
  });
}

function buildCategoryBadge(type) {
  const span = document.createElement("span");
  const norm = ["added", "changed", "fixed", "removed"].includes(type) ? type : "changed";
  span.className = "cl-badge cl-badge-" + norm;
  const labelKey = "cat" + norm.charAt(0).toUpperCase() + norm.slice(1);
  span.textContent = t(labelKey);
  return span;
}

function buildEnItemsList(items, typeFilter) {
  const wrap = document.createElement("div");
  wrap.className = "cl-items";
  const filtered = typeFilter === "all" ? items : items.filter((g) => g.type === typeFilter);
  filtered.forEach((group) => {
    const row = document.createElement("div");
    row.className = "cl-item";
    row.appendChild(buildCategoryBadge(group.type));

    const content = document.createElement("div");
    content.className = "cl-item-content";

    if (group.title) {
      const titleEl = document.createElement("span");
      titleEl.className = "cl-item-title";
      appendFormattedText(titleEl, group.title);
      content.appendChild(titleEl);
    }
    if (group.summary) {
      const p = document.createElement("p");
      p.className = "cl-item-summary";
      appendFormattedText(p, group.summary);
      content.appendChild(p);
    }
    if (group.details && group.details.length > 0) {
      const ul = document.createElement("ul");
      ul.className = "cl-sublist";
      group.details.forEach((detail) => {
        const li = document.createElement("li");
        appendFormattedText(li, detail);
        ul.appendChild(li);
      });
      content.appendChild(ul);
    }

    row.appendChild(content);
    wrap.appendChild(row);
  });
  return wrap;
}

function buildIdItemsList(items, typeFilter) {
  const wrap = document.createElement("div");
  wrap.className = "cl-items";
  const filtered = typeFilter === "all" ? items : items.filter((g) => g.type === typeFilter);
  filtered.forEach((item) => {
    const row = document.createElement("div");
    row.className = "cl-item";
    row.appendChild(buildCategoryBadge(item.type));

    const content = document.createElement("div");
    content.className = "cl-item-content";
    const p = document.createElement("p");
    p.className = "cl-item-summary";
    appendFormattedText(p, item.text);
    content.appendChild(p);
    row.appendChild(content);
    wrap.appendChild(row);
  });
  return wrap;
}

function buildReleaseCard(rel) {
  const isLatest = rel.version === DATA.latestVersion;
  const article = document.createElement("article");
  article.className = "cl-card";
  article.id = "v-" + rel.version.replace(/\./g, "-");
  if (isLatest) article.classList.add("is-latest");
  else if (rel.tier === "major") article.classList.add("is-major");
  else if (rel.tier === "minor") article.classList.add("is-minor");
  if (state.highlightedVersion === rel.version) article.classList.add("is-highlighted");

  // Card header
  const head = document.createElement("div");
  head.className = "cl-card-head";

  const titleRow = document.createElement("div");
  titleRow.className = "cl-card-title-row";

  const h2 = document.createElement("h2");
  h2.className = "cl-version-heading";
  h2.textContent = "v" + rel.version;
  titleRow.appendChild(h2);

  if (isLatest) {
    const b = document.createElement("span");
    b.className = "cl-tier-badge cl-tier-latest";
    b.textContent = t("badgeLatest");
    titleRow.appendChild(b);
  } else if (rel.tier === "major") {
    const b = document.createElement("span");
    b.className = "cl-tier-badge cl-tier-major";
    b.textContent = t("badgeMajor");
    titleRow.appendChild(b);
  } else if (rel.tier === "minor") {
    const b = document.createElement("span");
    b.className = "cl-tier-badge cl-tier-minor";
    b.textContent = t("badgeMinor");
    titleRow.appendChild(b);
  }

  const meta = document.createElement("div");
  meta.className = "cl-card-meta";

  const timeEl = document.createElement("time");
  timeEl.dateTime = rel.date;
  timeEl.textContent = formatIsoDate(rel.date, state.lang);
  meta.appendChild(timeEl);

  const ghLink = document.createElement("a");
  ghLink.className = "cl-tag-link";
  ghLink.href = "https://github.com/hyenavia/wall-o-pay/releases/tag/v" + rel.version;
  ghLink.target = "_blank";
  ghLink.rel = "noopener";
  ghLink.textContent = t("githubTag");
  const ico = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  ico.setAttribute("viewBox", "0 0 24 24");
  ico.setAttribute("fill", "none");
  ico.setAttribute("stroke", "currentColor");
  ico.setAttribute("stroke-width", "1.75");
  ico.setAttribute("aria-hidden", "true");
  const l1 = document.createElementNS("http://www.w3.org/2000/svg", "line");
  l1.setAttribute("x1", "7"); l1.setAttribute("y1", "17"); l1.setAttribute("x2", "17"); l1.setAttribute("y2", "7");
  const p1 = document.createElementNS("http://www.w3.org/2000/svg", "polyline");
  p1.setAttribute("points", "7 7 17 7 17 17");
  ico.appendChild(l1);
  ico.appendChild(p1);
  ghLink.appendChild(ico);
  meta.appendChild(ghLink);

  head.appendChild(titleRow);
  head.appendChild(meta);
  article.appendChild(head);

  // Body (bilingual smart rendering)
  const useId = state.lang === "id" && rel.id && rel.id.length > 0;
  if (useId) {
    const idMatching = state.type === "all"
      ? rel.id
      : rel.id.filter((g) => g.type === state.type);
    if (idMatching.length > 0) {
      article.appendChild(buildIdItemsList(rel.id, state.type));
      if (rel.en && rel.en.length > 0) {
        const details = document.createElement("details");
        details.className = "cl-tech-details";
        const sum = document.createElement("summary");
        sum.textContent = t("techDetailsLabel");
        details.appendChild(sum);
        details.appendChild(buildEnItemsList(rel.en, state.type));
        article.appendChild(details);
      }
    } else {
      article.appendChild(buildEnItemsList(rel.en, state.type));
    }
  } else {
    if (state.lang === "id") {
      const note = document.createElement("p");
      note.className = "cl-archive-note";
      note.textContent = t("archiveNote");
      article.appendChild(note);
    }
    article.appendChild(buildEnItemsList(rel.en, state.type));
  }

  return article;
}

function buildEraDivider(era) {
  const div = document.createElement("div");
  div.className = "cl-era-divider";
  const dict = (CL_I18N[state.lang] || CL_I18N.en).eraDesc[era] || { title: era, sub: "" };
  const h = document.createElement("h2");
  h.className = "cl-era-title";
  h.textContent = dict.title;
  const sub = document.createElement("span");
  sub.className = "cl-era-sub";
  sub.textContent = dict.sub;
  div.appendChild(h);
  div.appendChild(sub);
  return div;
}

function renderTimeline() {
  const container = document.getElementById("cl-timeline");
  const emptyEl = document.getElementById("cl-empty-state");
  const pagEl = document.getElementById("cl-pagination");
  const loadMoreBtn = document.getElementById("cl-load-more");
  const loadAllBtn = document.getElementById("cl-load-all");
  const statusEl = document.getElementById("cl-result-status");
  const resetBtn = document.getElementById("cl-reset-btn");
  if (!container) return;

  const filtered = getFilteredReleases();
  const isFiltered =
    state.era !== "all" ||
    state.type !== "all" ||
    state.highlightsOnly ||
    state.query.trim().length > 0;

  if (resetBtn) resetBtn.hidden = !isFiltered;

  container.textContent = "";

  if (filtered.length === 0) {
    if (emptyEl) emptyEl.hidden = false;
    if (pagEl) pagEl.hidden = true;
    if (statusEl) {
      statusEl.textContent = t("showingOf", {
        shown: 0,
        filtered: 0,
        total: DATA.totalReleases
      });
    }
    return;
  }

  if (emptyEl) emptyEl.hidden = true;

  const shownList = filtered.slice(0, state.visibleLimit);
  const frag = document.createDocumentFragment();
  let lastEra = null;

  shownList.forEach((rel) => {
    if (rel.era !== lastEra) {
      frag.appendChild(buildEraDivider(rel.era));
      lastEra = rel.era;
    }
    frag.appendChild(buildReleaseCard(rel));
  });

  container.appendChild(frag);

  const remaining = filtered.length - shownList.length;
  if (pagEl) pagEl.hidden = remaining <= 0;
  if (loadMoreBtn && remaining > 0) {
    loadMoreBtn.textContent = t("loadMore", { n: Math.min(LOAD_STEP, remaining) });
  }
  if (loadAllBtn && remaining > 0) {
    loadAllBtn.textContent = t("loadAll", { n: filtered.length });
  }

  if (statusEl) {
    statusEl.textContent = isFiltered
      ? t("showingOf", {
          shown: shownList.length,
          filtered: filtered.length,
          total: DATA.totalReleases
        })
      : t("showingSimple", {
          shown: shownList.length,
          total: DATA.totalReleases,
          first: DATA.firstVersion,
          latest: DATA.latestVersion
        });
  }
}

function applyI18n() {
  document.documentElement.lang = state.lang;
  const vars = {
    first: DATA.firstVersion,
    latest: DATA.latestVersion
  };

  document.querySelectorAll("[data-i18n]").forEach((el) => {
    const key = el.getAttribute("data-i18n");
    if (key) el.textContent = t(key, vars);
  });

  document.querySelectorAll("[data-i18n-html]").forEach((el) => {
    const key = el.getAttribute("data-i18n-html");
    const dict = CL_I18N[state.lang] || CL_I18N.en;
    if (key && dict[key]) el.innerHTML = dict[key];
  });

  const searchInput = document.getElementById("cl-search");
  if (searchInput) searchInput.placeholder = t("searchPlaceholder");

  const rangeEl = document.getElementById("stat-range");
  if (rangeEl && DATA.firstDate && DATA.latestDate) {
    rangeEl.textContent =
      formatMonthYear(DATA.firstDate, state.lang) +
      " - " +
      formatMonthYear(DATA.latestDate, state.lang);
  }

  document.querySelectorAll(".lang-btn").forEach((btn) => {
    const active = btn.getAttribute("data-lang") === state.lang;
    btn.classList.toggle("active", active);
    btn.setAttribute("aria-pressed", String(active));
  });
}

function resetFilters() {
  state.era = "all";
  state.type = "all";
  state.highlightsOnly = false;
  state.query = "";
  state.visibleLimit = INITIAL_PAGE_SIZE;
  state.highlightedVersion = null;

  const searchInput = document.getElementById("cl-search");
  const clearBtn = document.getElementById("cl-search-clear");
  if (searchInput) searchInput.value = "";
  if (clearBtn) clearBtn.hidden = true;

  const hlBtn = document.getElementById("cl-highlights-btn");
  if (hlBtn) hlBtn.setAttribute("aria-pressed", "false");

  document.querySelectorAll("[data-era]").forEach((b) => {
    const on = b.getAttribute("data-era") === "all";
    b.classList.toggle("active", on);
    b.setAttribute("aria-pressed", String(on));
  });
  document.querySelectorAll("[data-type]").forEach((b) => {
    const on = b.getAttribute("data-type") === "all";
    b.classList.toggle("active", on);
    b.setAttribute("aria-pressed", String(on));
  });

  renderTimeline();
}

function jumpToVersion(targetVer) {
  // Reset filters so the milestone is guaranteed visible
  state.era = "all";
  state.type = "all";
  state.highlightsOnly = false;
  state.query = "";
  const searchInput = document.getElementById("cl-search");
  const clearBtn = document.getElementById("cl-search-clear");
  if (searchInput) searchInput.value = "";
  if (clearBtn) clearBtn.hidden = true;
  const hlBtn = document.getElementById("cl-highlights-btn");
  if (hlBtn) hlBtn.setAttribute("aria-pressed", "false");
  document.querySelectorAll("[data-era]").forEach((b) => {
    const on = b.getAttribute("data-era") === "all";
    b.classList.toggle("active", on);
    b.setAttribute("aria-pressed", String(on));
  });
  document.querySelectorAll("[data-type]").forEach((b) => {
    const on = b.getAttribute("data-type") === "all";
    b.classList.toggle("active", on);
    b.setAttribute("aria-pressed", String(on));
  });

  const idx = DATA.releases.findIndex((r) => r.version === targetVer);
  if (idx === -1) return;

  if (idx >= state.visibleLimit) {
    state.visibleLimit = idx + 8;
  }
  state.highlightedVersion = targetVer;
  renderTimeline();

  const card = document.getElementById("v-" + targetVer.replace(/\./g, "-"));
  if (card) {
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    card.scrollIntoView({ behavior: reduce ? "auto" : "smooth", block: "start" });
  }
}

function initOfflineLinks() {
  if (window.location.protocol !== "file:") return;
  document.querySelectorAll("[data-home-link]").forEach((a) => {
    a.setAttribute("href", "../index.html");
  });
}

function initHeaderAndScroll() {
  const header = document.getElementById("site-header");
  const backTop = document.getElementById("cl-back-top");
  const onScroll = () => {
    const y = window.scrollY || 0;
    if (header) header.classList.toggle("scrolled", y > 24);
    if (backTop) backTop.hidden = y < 480;
  };
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  if (backTop) {
    backTop.addEventListener("click", () => {
      const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      window.scrollTo({ top: 0, behavior: reduce ? "auto" : "smooth" });
    });
  }

  // Mobile nav drawer (matches style.css .nav-list.active, with Escape & outside-click dismiss)
  const mobileToggle = document.getElementById("mobile-toggle");
  const navList = document.querySelector(".site-header .nav-list");
  if (mobileToggle && navList) {
    const closeNav = () => {
      navList.classList.remove("active");
      mobileToggle.setAttribute("aria-expanded", "false");
    };
    mobileToggle.addEventListener("click", () => {
      const open = navList.classList.toggle("active");
      mobileToggle.setAttribute("aria-expanded", String(open));
    });
    navList.querySelectorAll("a").forEach((link) => {
      link.addEventListener("click", closeNav);
    });
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && navList.classList.contains("active")) {
        closeNav();
        mobileToggle.focus();
      }
    });
    document.addEventListener("click", (e) => {
      if (!navList.classList.contains("active")) return;
      const target = e.target;
      if (target instanceof Node && !navList.contains(target) && !mobileToggle.contains(target)) {
        closeNav();
      }
    });
  }
}

function init() {
  initOfflineLinks();

  // Sync saved language preference from landing page
  try {
    const savedLang = localStorage.getItem("wop_lang");
    if (savedLang === "id" || savedLang === "en") state.lang = savedLang;
  } catch (_) {}

  // Scroll progress bar (rAF-throttled)
  let progressTicking = false;
  const updateProgress = () => {
    progressTicking = false;
    const doc = document.documentElement;
    const max = Math.max(1, doc.scrollHeight - window.innerHeight);
    doc.style.setProperty("--scroll-p", Math.min(1, Math.max(0, window.scrollY / max)).toFixed(4));
  };
  window.addEventListener("scroll", () => {
    if (!progressTicking) {
      progressTicking = true;
      requestAnimationFrame(updateProgress);
    }
  }, { passive: true });
  updateProgress();

  // Populate static counters
  const headerVer = document.getElementById("cl-header-ver");
  if (headerVer) headerVer.textContent = "v" + DATA.latestVersion;
  const statTotal = document.getElementById("stat-total");
  if (statTotal) statTotal.textContent = String(DATA.totalReleases);
  const statLatest = document.getElementById("stat-latest");
  if (statLatest) statLatest.textContent = "v" + DATA.latestVersion;
  const statFirst = document.getElementById("stat-first");
  if (statFirst) statFirst.textContent = "v" + DATA.firstVersion;

  ["v4", "v3", "v2", "v1"].forEach((key) => {
    const el = document.getElementById("count-" + key);
    if (el) el.textContent = "(" + (DATA.eraCounts[key + ".x"] || 0) + ")";
  });

  // Language controls
  document.querySelectorAll(".lang-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      const next = btn.getAttribute("data-lang");
      if (next !== "en" && next !== "id") return;
      state.lang = next;
      try {
        localStorage.setItem("wop_lang", next);
      } catch (_) {}
      applyI18n();
      renderTimeline();
    });
  });

  // Search input (160ms debounce for smooth typing across 200+ releases)
  const searchInput = document.getElementById("cl-search");
  const clearBtn = document.getElementById("cl-search-clear");
  let searchDebounce = null;
  if (searchInput) {
    searchInput.addEventListener("input", () => {
      state.query = searchInput.value;
      state.visibleLimit = INITIAL_PAGE_SIZE;
      state.highlightedVersion = null;
      if (clearBtn) clearBtn.hidden = state.query.length === 0;
      if (searchDebounce) clearTimeout(searchDebounce);
      searchDebounce = setTimeout(() => {
        searchDebounce = null;
        renderTimeline();
      }, 160);
    });
  }
  if (clearBtn && searchInput) {
    clearBtn.addEventListener("click", () => {
      if (searchDebounce) {
        clearTimeout(searchDebounce);
        searchDebounce = null;
      }
      searchInput.value = "";
      state.query = "";
      clearBtn.hidden = true;
      state.visibleLimit = INITIAL_PAGE_SIZE;
      renderTimeline();
      searchInput.focus();
    });
  }

  // Highlights toggle
  const hlBtn = document.getElementById("cl-highlights-btn");
  if (hlBtn) {
    hlBtn.addEventListener("click", () => {
      state.highlightsOnly = !state.highlightsOnly;
      state.visibleLimit = INITIAL_PAGE_SIZE;
      hlBtn.setAttribute("aria-pressed", String(state.highlightsOnly));
      renderTimeline();
    });
  }

  // Era filter chips
  document.querySelectorAll("[data-era]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.era = btn.getAttribute("data-era") || "all";
      state.visibleLimit = INITIAL_PAGE_SIZE;
      state.highlightedVersion = null;
      document.querySelectorAll("[data-era]").forEach((b) => {
        const on = b === btn;
        b.classList.toggle("active", on);
        b.setAttribute("aria-pressed", String(on));
      });
      renderTimeline();
    });
  });

  // Type filter chips
  document.querySelectorAll("[data-type]").forEach((btn) => {
    btn.addEventListener("click", () => {
      state.type = btn.getAttribute("data-type") || "all";
      state.visibleLimit = INITIAL_PAGE_SIZE;
      state.highlightedVersion = null;
      document.querySelectorAll("[data-type]").forEach((b) => {
        const on = b === btn;
        b.classList.toggle("active", on);
        b.setAttribute("aria-pressed", String(on));
      });
      renderTimeline();
    });
  });

  // Milestone jump buttons
  document.querySelectorAll("[data-jump]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.getAttribute("data-jump");
      if (target) jumpToVersion(target);
    });
  });

  // Reset & pagination buttons
  const resetBtn = document.getElementById("cl-reset-btn");
  const emptyReset = document.getElementById("cl-empty-reset");
  if (resetBtn) resetBtn.addEventListener("click", resetFilters);
  if (emptyReset) emptyReset.addEventListener("click", resetFilters);

  const loadMoreBtn = document.getElementById("cl-load-more");
  const loadAllBtn = document.getElementById("cl-load-all");
  if (loadMoreBtn) {
    loadMoreBtn.addEventListener("click", () => {
      state.visibleLimit += LOAD_STEP;
      renderTimeline();
    });
  }
  if (loadAllBtn) {
    loadAllBtn.addEventListener("click", () => {
      state.visibleLimit = DATA.totalReleases;
      renderTimeline();
    });
  }

  initHeaderAndScroll();
  applyI18n();
  renderTimeline();

  // Support direct hash jump like /changelog/#v-3-0-0
  if (window.location.hash && window.location.hash.startsWith("#v-")) {
    const ver = window.location.hash.slice(3).replace(/-/g, ".");
    jumpToVersion(ver);
  }
}

document.addEventListener("DOMContentLoaded", init);
