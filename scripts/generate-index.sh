#!/bin/bash
# Generate the GitHub Pages index.html for the OT Security Notes site.
# Run from the repository root. Expects the built PDFs, thumbnails/ and
# search-index.json in ./public (as downloaded by the deploy job) and
# writes ./public/index.html.
set -e
[ -d public ] || { echo "error: ./public not found (run from repo root)" >&2; exit 1; }

PDF_COUNT=$(ls public/*.pdf 2>/dev/null | grep -v '\-poster\.pdf$' | wc -l)
POSTER_COUNT=$(ls public/*-poster.pdf 2>/dev/null | wc -l)

cat > public/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>OT Security Notes - ICS/SCADA Security Learning Resources</title>
  <meta name="description" content="Comprehensive learning documents for ICS/SCADA security professionals covering OT fundamentals, standards, protocols, and incident response.">
  <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🛡️</text></svg>">
  <script src="https://cdn.jsdelivr.net/npm/fuse.js@7.0.0/dist/fuse.min.js"></script>
  <style>
    :root {
      --primary: #0f172a;
      --accent: #0ea5e9;
      --bg: #0f172a;
      --card-bg: rgba(30, 41, 59, 0.85);
      --text: #e2e8f0;
      --text-muted: #94a3b8;
      --border: rgba(71, 85, 105, 0.5);
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    html { scroll-behavior: smooth; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: linear-gradient(135deg, #0f172a 0%, #1e293b 50%, #0f172a 100%);
      color: var(--text);
      line-height: 1.6;
      min-height: 100vh;
    }
    /* Sticky Header */
    .sticky-header {
      position: fixed;
      top: 0;
      left: 0;
      right: 0;
      z-index: 1000;
      background: rgba(15, 23, 42, 0.9);
      backdrop-filter: blur(12px);
      -webkit-backdrop-filter: blur(12px);
      border-bottom: 1px solid var(--border);
      padding: 0.75rem 1.5rem;
      transform: translateY(-100%);
      transition: transform 0.3s ease;
    }
    .sticky-header.visible { transform: translateY(0); }
    .sticky-header-inner {
      max-width: 1000px;
      margin: 0 auto;
      display: flex;
      align-items: center;
      gap: 1rem;
    }
    .sticky-logo {
      display: flex;
      align-items: center;
      gap: 0.5rem;
      font-weight: 700;
      font-size: 1rem;
      color: var(--text);
      text-decoration: none;
    }
    .sticky-logo-icon { font-size: 1.25rem; }
    .sticky-search {
      flex: 1;
      max-width: 400px;
    }
    .sticky-search input {
      width: 100%;
      padding: 0.5rem 1rem;
      font-size: 0.9rem;
      border: 1px solid var(--border);
      border-radius: 8px;
      background: rgba(30, 41, 59, 0.8);
      color: var(--text);
    }
    .sticky-search input:focus {
      outline: none;
      border-color: var(--accent);
    }
    .sticky-search input::placeholder { color: var(--text-muted); }
    .sticky-actions {
      display: flex;
      gap: 0.5rem;
    }
    .sticky-btn {
      padding: 0.5rem 0.875rem;
      font-size: 0.8rem;
      font-weight: 600;
      border: 1px solid var(--border);
      border-radius: 8px;
      background: rgba(255,255,255,0.05);
      color: var(--text-muted);
      text-decoration: none;
      transition: all 0.2s;
    }
    .sticky-btn:hover {
      background: rgba(14, 165, 233, 0.2);
      border-color: var(--accent);
      color: var(--text);
    }
    .sticky-btn-primary {
      background: linear-gradient(135deg, #10b981 0%, #059669 100%);
      border-color: #10b981;
      color: white;
    }
    .sticky-btn-primary:hover {
      background: linear-gradient(135deg, #059669 0%, #047857 100%);
    }
    #particles-canvas {
      position: fixed;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      z-index: 0;
      pointer-events: none;
    }
    .glow-orb {
      position: fixed;
      border-radius: 50%;
      z-index: 0;
      pointer-events: none;
      will-change: transform;
    }
    .glow-orb-1 {
      width: 700px;
      height: 700px;
      background: radial-gradient(circle, rgba(14, 165, 233, 0.5) 0%, rgba(14, 165, 233, 0.15) 40%, transparent 70%);
      top: -250px;
      left: -250px;
      animation: orbFloat1 25s ease-in-out infinite;
    }
    .glow-orb-2 {
      width: 600px;
      height: 600px;
      background: radial-gradient(circle, rgba(139, 92, 246, 0.45) 0%, rgba(139, 92, 246, 0.12) 40%, transparent 70%);
      bottom: -200px;
      right: -200px;
      animation: orbFloat2 30s ease-in-out infinite;
    }
    .glow-orb-3 {
      width: 450px;
      height: 450px;
      background: radial-gradient(circle, rgba(16, 185, 129, 0.4) 0%, rgba(16, 185, 129, 0.1) 40%, transparent 70%);
      top: 40%;
      right: 15%;
      animation: orbFloat3 20s ease-in-out infinite;
    }
    .glow-orb-4 {
      width: 400px;
      height: 400px;
      background: radial-gradient(circle, rgba(245, 158, 11, 0.35) 0%, rgba(245, 158, 11, 0.08) 40%, transparent 70%);
      bottom: 25%;
      left: 5%;
      animation: orbFloat4 22s ease-in-out infinite;
    }
    @keyframes orbFloat1 {
      0%, 100% { transform: translate(0, 0); }
      33% { transform: translate(100px, 50px); }
      66% { transform: translate(50px, 100px); }
    }
    @keyframes orbFloat2 {
      0%, 100% { transform: translate(0, 0); }
      33% { transform: translate(-80px, -40px); }
      66% { transform: translate(-40px, -80px); }
    }
    @keyframes orbFloat3 {
      0%, 100% { transform: translate(0, 0); }
      50% { transform: translate(-60px, 60px); }
    }
    @keyframes orbFloat4 {
      0%, 100% { transform: translate(0, 0); }
      50% { transform: translate(70px, -50px); }
    }
    .hero {
      position: relative;
      z-index: 1;
      color: white;
      padding: 5rem 1.5rem;
      text-align: center;
      min-height: 450px;
      display: flex;
      flex-direction: column;
      justify-content: center;
      align-items: center;
    }
    .hero-icon {
      font-size: 5rem;
      margin-bottom: 1.5rem;
      animation: pulse-glow 2s ease-in-out infinite;
      filter: drop-shadow(0 0 40px rgba(14, 165, 233, 0.6));
    }
    @keyframes pulse-glow {
      0%, 100% { transform: scale(1); filter: drop-shadow(0 0 40px rgba(14, 165, 233, 0.6)); }
      50% { transform: scale(1.1); filter: drop-shadow(0 0 60px rgba(14, 165, 233, 0.9)); }
    }
    .hero h1 {
      font-size: 3.5rem;
      font-weight: 800;
      margin-bottom: 1rem;
      background: linear-gradient(135deg, #ffffff 0%, #0ea5e9 40%, #8b5cf6 60%, #ffffff 100%);
      background-size: 300% auto;
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      background-clip: text;
      animation: shine 4s linear infinite;
    }
    @keyframes shine {
      to { background-position: 300% center; }
    }
    .hero-subtitle {
      font-size: 1.25rem;
      opacity: 0.9;
      max-width: 650px;
      margin: 0 auto 2rem;
      line-height: 1.8;
    }
    .badges {
      display: flex;
      gap: 1rem;
      justify-content: center;
      flex-wrap: wrap;
    }
    .badge {
      display: inline-flex;
      align-items: center;
      gap: 0.5rem;
      background: rgba(255,255,255,0.08);
      border: 1px solid rgba(255,255,255,0.15);
      padding: 0.6rem 1.2rem;
      border-radius: 9999px;
      font-size: 0.95rem;
      backdrop-filter: blur(20px);
      transition: all 0.3s ease;
    }
    .badge:hover {
      background: rgba(255,255,255,0.15);
      transform: translateY(-3px);
      box-shadow: 0 15px 40px rgba(0,0,0,0.4);
    }
    .badge-download {
      text-decoration: none;
      color: inherit;
      cursor: pointer;
    }
    .badge-download:hover {
      background: rgba(16, 185, 129, 0.25);
      border-color: rgba(16, 185, 129, 0.5);
    }
    .badge-github {
      text-decoration: none;
      color: inherit;
      cursor: pointer;
    }
    .badge-github:hover {
      background: rgba(245, 158, 11, 0.25);
      border-color: rgba(245, 158, 11, 0.5);
    }
    .container {
      position: relative;
      z-index: 1;
      max-width: 1000px;
      margin: 0 auto;
      padding: 2rem 1.5rem 4rem;
    }
    .search-container {
      background: var(--card-bg);
      border: 1px solid var(--border);
      border-radius: 20px;
      padding: 1.25rem;
      margin-bottom: 2rem;
      backdrop-filter: blur(20px);
      box-shadow: 0 8px 32px rgba(0,0,0,0.3);
    }
    .search-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 1rem;
      gap: 1rem;
      flex-wrap: wrap;
    }
    .search-tabs {
      display: flex;
      background: rgba(15, 23, 42, 0.6);
      border-radius: 12px;
      padding: 4px;
      gap: 4px;
    }
    .search-tab {
      padding: 0.6rem 1.25rem;
      font-size: 0.9rem;
      font-weight: 600;
      border: none;
      border-radius: 10px;
      background: transparent;
      color: var(--text-muted);
      cursor: pointer;
      transition: all 0.2s ease;
      display: flex;
      align-items: center;
      gap: 0.4rem;
    }
    .search-tab:hover { color: var(--text); background: rgba(255,255,255,0.05); }
    .search-tab.active {
      background: linear-gradient(135deg, var(--accent) 0%, #8b5cf6 100%);
      color: white;
      box-shadow: 0 2px 10px rgba(14, 165, 233, 0.4);
    }
    .expand-toggle {
      padding: 0.5rem 1rem;
      font-size: 0.85rem;
      font-weight: 500;
      border: 1px solid var(--border);
      border-radius: 10px;
      background: rgba(255,255,255,0.03);
      color: var(--text-muted);
      cursor: pointer;
      transition: all 0.2s ease;
    }
    .expand-toggle:hover {
      border-color: var(--accent);
      color: var(--text);
      background: rgba(14, 165, 233, 0.1);
    }
    .search-input-wrap {
      position: relative;
    }
    .search-input-wrap input {
      width: 100%;
      padding: 1rem 1.25rem 1rem 3rem;
      font-size: 1rem;
      border: 1px solid var(--border);
      border-radius: 12px;
      background: rgba(15, 23, 42, 0.6);
      color: var(--text);
      transition: all 0.2s ease;
    }
    .search-input-wrap input:focus {
      outline: none;
      border-color: var(--accent);
      background: rgba(15, 23, 42, 0.9);
      box-shadow: 0 0 0 3px rgba(14, 165, 233, 0.15);
    }
    .search-input-wrap input::placeholder { color: var(--text-muted); }
    .search-input-wrap::before {
      content: "🔍";
      position: absolute;
      left: 1rem;
      top: 50%;
      transform: translateY(-50%);
      font-size: 1rem;
      pointer-events: none;
    }
    .categories { display: grid; gap: 1.75rem; }
    .category {
      background: var(--card-bg);
      border-radius: 20px;
      overflow: hidden;
      box-shadow: 0 8px 32px rgba(0,0,0,0.3);
      border: 1px solid var(--border);
      transition: all 0.3s ease;
      backdrop-filter: blur(20px);
    }
    .category:hover {
      transform: translateY(-6px);
      box-shadow: 0 25px 60px rgba(0,0,0,0.4);
      border-color: rgba(14, 165, 233, 0.3);
    }
    .category-header {
      display: flex;
      align-items: center;
      gap: 1rem;
      padding: 1.25rem 1.5rem;
      background: linear-gradient(135deg, rgba(30, 41, 59, 0.5) 0%, rgba(15, 23, 42, 0.5) 100%);
      border-bottom: 1px solid var(--border);
      cursor: pointer;
      user-select: none;
      transition: background 0.2s ease;
    }
    .category-header:hover {
      background: linear-gradient(135deg, rgba(40, 51, 69, 0.6) 0%, rgba(25, 33, 52, 0.6) 100%);
    }
    .category.collapsed .category-header {
      border-bottom: none;
    }
    .category-icon {
      font-size: 1.75rem;
      width: 55px;
      height: 55px;
      display: flex;
      align-items: center;
      justify-content: center;
      background: linear-gradient(135deg, rgba(14, 165, 233, 0.2) 0%, rgba(139, 92, 246, 0.2) 100%);
      border-radius: 14px;
      border: 1px solid rgba(255,255,255,0.1);
    }
    .category-title { font-size: 1.2rem; font-weight: 600; color: var(--text); }
    .category-toggle {
      margin-left: auto;
      font-size: 1.2rem;
      color: var(--text-muted);
      transition: transform 0.3s ease;
    }
    .category.collapsed .category-toggle {
      transform: rotate(-90deg);
    }
    .category-range {
      font-size: 0.8rem;
      color: var(--text-muted);
      font-family: monospace;
      background: rgba(0,0,0,0.3);
      padding: 0.4rem 0.8rem;
      border-radius: 8px;
      border: 1px solid var(--border);
    }
    .doc-list {
      list-style: none;
      max-height: 2000px;
      overflow: hidden;
      transition: max-height 0.4s ease, opacity 0.3s ease;
      opacity: 1;
    }
    .category.collapsed .doc-list {
      max-height: 0;
      opacity: 0;
    }
    .doc-item {
      display: flex;
      align-items: center;
      padding: 1rem 1.5rem;
      border-bottom: 1px solid var(--border);
      transition: all 0.25s ease;
      gap: 1rem;
      position: relative;
    }
    .doc-item:last-child { border-bottom: none; }
    .doc-item:hover {
      background: linear-gradient(135deg, rgba(14, 165, 233, 0.1) 0%, rgba(139, 92, 246, 0.1) 100%);
    }
    .doc-thumb {
      width: 60px;
      height: 80px;
      background: #1e293b;
      border-radius: 6px;
      overflow: hidden;
      flex-shrink: 0;
      box-shadow: 0 2px 8px rgba(0,0,0,0.3);
      border: 1px solid var(--border);
    }
    .doc-thumb img {
      width: 100%;
      height: 100%;
      object-fit: cover;
      transition: transform 0.3s ease;
    }
    .doc-item:hover .doc-thumb img {
      transform: scale(1.05);
    }
    .doc-info {
      flex: 1;
      min-width: 0;
    }
    .doc-num {
      font-family: monospace;
      font-size: 0.75rem;
      color: var(--accent);
      font-weight: 600;
      margin-bottom: 0.25rem;
    }
    .doc-title-text {
      color: var(--text);
      font-weight: 500;
      font-size: 1rem;
      margin-bottom: 0.25rem;
    }
    .doc-actions {
      display: flex;
      gap: 0.5rem;
      flex-shrink: 0;
    }
    .doc-btn {
      padding: 0.5rem 1rem;
      border-radius: 8px;
      font-size: 0.8rem;
      font-weight: 600;
      text-decoration: none;
      transition: all 0.2s;
      display: flex;
      align-items: center;
      gap: 0.4rem;
    }
    .doc-btn-view {
      background: linear-gradient(135deg, #0ea5e9 0%, #8b5cf6 100%);
      color: white;
    }
    .doc-btn-view:hover {
      transform: translateY(-2px);
      box-shadow: 0 4px 15px rgba(14, 165, 233, 0.4);
    }
    .doc-btn-download {
      background: rgba(255,255,255,0.05);
      border: 1px solid var(--border);
      color: var(--text-muted);
    }
    .doc-btn-download:hover {
      background: rgba(16, 185, 129, 0.2);
      border-color: #10b981;
      color: #10b981;
    }
    .doc-btn-poster {
      background: rgba(139, 92, 246, 0.15);
      border: 1px solid rgba(139, 92, 246, 0.3);
      color: #a78bfa;
    }
    .doc-btn-poster:hover {
      background: rgba(139, 92, 246, 0.3);
      border-color: #8b5cf6;
      color: #c4b5fd;
      transform: translateY(-2px);
    }
    .footer {
      position: relative;
      z-index: 1;
      text-align: center;
      padding: 4rem 1.5rem;
      color: var(--text-muted);
      font-size: 0.95rem;
    }
    .footer a { color: var(--accent); text-decoration: none; font-weight: 500; }
    .footer a:hover { text-decoration: underline; }
    .footer-links { display: flex; justify-content: center; gap: 2.5rem; margin-bottom: 1.5rem; flex-wrap: wrap; }
    .hidden { display: none !important; }
    .no-results { text-align: center; padding: 3rem; color: var(--text-muted); }
    /* Content search results */
    .content-results { margin-bottom: 2rem; display: none; }
    .content-results.visible { display: block; }
    .content-result-item {
      background: var(--card-bg);
      border: 1px solid var(--border);
      border-radius: 12px;
      padding: 1rem 1.25rem;
      margin-bottom: 0.75rem;
      transition: all 0.2s ease;
      cursor: pointer;
    }
    .content-result-item:hover {
      border-color: var(--accent);
      transform: translateX(4px);
      background: rgba(14, 165, 233, 0.1);
    }
    .content-result-header {
      display: flex;
      align-items: center;
      gap: 0.75rem;
      margin-bottom: 0.5rem;
      flex-wrap: wrap;
    }
    .content-result-num {
      font-family: monospace;
      font-size: 0.75rem;
      color: var(--accent);
      background: rgba(14, 165, 233, 0.1);
      padding: 0.2rem 0.5rem;
      border-radius: 4px;
    }
    .content-result-title { font-weight: 600; color: var(--text); }
    .content-result-page {
      font-size: 0.7rem;
      color: #10b981;
      background: rgba(16, 185, 129, 0.15);
      padding: 0.2rem 0.5rem;
      border-radius: 4px;
      font-weight: 600;
    }
    .content-result-category { font-size: 0.75rem; color: var(--text-muted); margin-left: auto; }
    .content-result-snippet { font-size: 0.85rem; color: var(--text-muted); line-height: 1.5; }
    .content-result-snippet mark {
      background: rgba(14, 165, 233, 0.3);
      color: var(--text);
      padding: 0 2px;
      border-radius: 2px;
    }
    .search-loading { text-align: center; padding: 2rem; color: var(--text-muted); display: none; }
    .search-loading.visible { display: block; }
    /* Mobile responsive */
    @media (max-width: 768px) {
      .doc-thumb { width: 50px; height: 65px; }
      .doc-btn span:not(:first-child) { display: none; }
      .doc-btn { padding: 0.5rem 0.75rem; }
      .sticky-header-inner { padding: 0.5rem 1rem; gap: 0.75rem; }
      .sticky-logo span { display: none; }
      .sticky-search { max-width: 200px; }
      .sticky-btn span { display: none; }
      .sticky-btn { padding: 0.5rem; }
      .glow-orb { opacity: 0.2; }
      .content-result-category { display: none; }
    }
    @media (max-width: 640px) {
      .hero h1 { font-size: 2.2rem; }
      .hero-icon { font-size: 3.5rem; }
      .hero { padding: 3rem 1rem; min-height: 300px; }
      .hero-subtitle { font-size: 0.95rem; }
      .doc-item { flex-wrap: wrap; gap: 0.5rem; padding: 0.75rem 1rem; }
      .doc-thumb { width: 45px; height: 58px; }
      .doc-info { flex: 1; min-width: 0; }
      .doc-title-text { font-size: 0.9rem; }
      .doc-actions { width: 100%; display: flex; justify-content: stretch; }
      .doc-actions .doc-btn { flex: 1; justify-content: center; font-size: 0.75rem; padding: 0.4rem; }
      .footer-links { gap: 1rem; flex-direction: column; }
      .badges { gap: 0.5rem; }
      .badge { padding: 0.4rem 0.8rem; font-size: 0.8rem; }
      .container { padding: 1.5rem 1rem 3rem; }
      .search-container { padding: 1rem; }
      .search-header { flex-direction: column; gap: 0.75rem; align-items: stretch; }
      .search-tabs { justify-content: center; }
      .search-tab { flex: 1; justify-content: center; padding: 0.5rem 0.75rem; font-size: 0.8rem; }
      .expand-toggle { text-align: center; }
      .category-header { padding: 1rem; gap: 0.75rem; }
      .category-icon { width: 45px; height: 45px; font-size: 1.5rem; }
      .category-title { font-size: 1rem; }
      .category-range { display: none; }
    }
  </style>
</head>
<body>
  <div class="glow-orb glow-orb-1"></div>
  <div class="glow-orb glow-orb-2"></div>
  <div class="glow-orb glow-orb-3"></div>
  <div class="glow-orb glow-orb-4"></div>
  <canvas id="particles-canvas"></canvas>
  <div class="sticky-header" id="sticky-header">
    <div class="sticky-header-inner">
      <a href="#" class="sticky-logo">
        <span class="sticky-logo-icon">🛡️</span>
        <span>OT Security Notes</span>
      </a>
      <div class="sticky-search">
        <input type="text" id="sticky-search-input" placeholder="Search documents...">
      </div>
      <div class="sticky-actions">
        <a href="OTsecNotes-all-documents.zip" class="sticky-btn sticky-btn-primary" download>📦 <span>Download All</span></a>
        <a href="https://github.com/mniedermaier/OTsecNotes" class="sticky-btn" target="_blank">⭐ <span id="sticky-star-count">GitHub</span></a>
      </div>
    </div>
  </div>
  <header class="hero">
    <div class="hero-icon">🛡️</div>
    <h1>OT Security Notes</h1>
    <p class="hero-subtitle">
      Comprehensive learning documents for ICS/SCADA security professionals.
      Vendor-neutral, standards-based, and focused on practical knowledge.
    </p>
    <div class="badges">
      <span class="badge">📄 PDF_COUNT Documents</span>
      <span class="badge">📋 POSTER_COUNT Posters</span>
      <span class="badge">📖 Under 10 pages each</span>
      <span class="badge">⚖️ CC BY-SA 4.0</span>
      <a href="https://github.com/mniedermaier/OTsecNotes" class="badge badge-github" target="_blank">⭐ <span id="star-count">GitHub</span></a>
      <a href="OTsecNotes-all-documents.zip" class="badge badge-download" download>📦 Download All</a>
    </div>
  </header>
  <main class="container">
    <div class="search-container">
      <div class="search-header">
        <div class="search-tabs">
          <button class="search-tab" data-mode="title">📑 Titles</button>
          <button class="search-tab active" data-mode="content">📄 Content</button>
        </div>
        <button class="expand-toggle" id="toggle-all" onclick="toggleAll()">Expand All</button>
      </div>
      <div class="search-input-wrap">
        <input type="text" id="search" placeholder="Search documents..." autocomplete="off">
      </div>
    </div>
    <div class="search-loading" id="search-loading">Loading search index...</div>
    <div class="content-results" id="content-results"></div>
    <div class="categories" id="categories">
HTMLEOF

# Define categories with icons
declare -A CATEGORIES
declare -A ICONS
CATEGORIES["001-099"]="Fundamentals"
CATEGORIES["100-199"]="Standards & Compliance"
CATEGORIES["200-299"]="Protocols & Technologies"
CATEGORIES["300-399"]="Architecture & Design"
CATEGORIES["400-499"]="Threats & Attacks"
CATEGORIES["500-599"]="Detection & Monitoring"
CATEGORIES["600-699"]="Incident Response"
CATEGORIES["700-799"]="Assessments"
CATEGORIES["800-899"]="Solutions & Tools"

ICONS["001-099"]="💡"
ICONS["100-199"]="📜"
ICONS["200-299"]="🔌"
ICONS["300-399"]="🏗️"
ICONS["400-499"]="💀"
ICONS["500-599"]="🔍"
ICONS["600-699"]="🚨"
ICONS["700-799"]="📋"
ICONS["800-899"]="🔧"

for range in "001-099" "100-199" "200-299" "300-399" "400-499" "500-599" "600-699" "700-799" "800-899"; do
  start=${range%-*}
  end=${range#*-}
  category_name="${CATEGORIES[$range]}"
  category_icon="${ICONS[$range]}"

  pdfs=$(ls public/*.pdf 2>/dev/null | xargs -I {} basename {} .pdf | grep -E "^[0-9]{3}-" | grep -v '\-poster$' | while read name; do
    num=${name%%-*}
    if [ "$num" -ge "$start" ] && [ "$num" -le "$end" ]; then
      echo "$name"
    fi
  done | sort)

  if [ -n "$pdfs" ]; then
    echo "            <div class=\"category collapsed\" data-category=\"$category_name\">" >> public/index.html
    echo "              <div class=\"category-header\" onclick=\"this.parentElement.classList.toggle('collapsed')\">" >> public/index.html
    echo "                <span class=\"category-icon\">$category_icon</span>" >> public/index.html
    echo "                <span class=\"category-title\">$category_name</span>" >> public/index.html
    echo "                <span class=\"category-range\">$range</span>" >> public/index.html
    echo "                <span class=\"category-toggle\">▼</span>" >> public/index.html
    echo "              </div>" >> public/index.html
    echo "              <ul class=\"doc-list\">" >> public/index.html

    echo "$pdfs" | while read pdf_name; do
      doc_num=${pdf_name%%-*}
      # Extract title from document.tex (first argument after \maketitlepage)
      tex_file=$(find . -path "./[0-9]*-*/${pdf_name}/document.tex" -type f 2>/dev/null | head -1)
      if [ -n "$tex_file" ]; then
        # Extract title and unescape LaTeX special characters
        title=$(grep -A1 '\\maketitlepage' "$tex_file" | tail -1 | sed 's/.*{\(.*\)}.*/\1/' | \
          sed 's/\\&/\&amp;/g; s/\\_/_/g; s/\\%/%/g; s/\\#/#/g; s/\\$/$/g')
      else
        # Fallback: generate from filename
        title=$(echo "${pdf_name#*-}" | sed 's/-/ /g' | sed 's/\b\(.\)/\u\1/g')
      fi
      echo "                <li class=\"doc-item\" data-title=\"$title\">" >> public/index.html
      echo "                  <div class=\"doc-thumb\"><img src=\"thumbnails/${pdf_name}.png\" alt=\"\" loading=\"lazy\"></div>" >> public/index.html
      echo "                  <div class=\"doc-info\">" >> public/index.html
      echo "                    <div class=\"doc-num\">Document $doc_num</div>" >> public/index.html
      echo "                    <div class=\"doc-title-text\">$title</div>" >> public/index.html
      echo "                  </div>" >> public/index.html
      echo "                  <div class=\"doc-actions\">" >> public/index.html
      echo "                    <a href=\"viewer.html?file=${pdf_name}.pdf\" class=\"doc-btn doc-btn-view\">&#128065; View</a>" >> public/index.html
      echo "                    <a href=\"${pdf_name}.pdf\" class=\"doc-btn doc-btn-download\" download>&#8595; PDF</a>" >> public/index.html
      # Add poster button if poster PDF exists
      if [ -f "public/${pdf_name}-poster.pdf" ]; then
        echo "                    <a href=\"viewer.html?file=${pdf_name}-poster.pdf\" class=\"doc-btn doc-btn-poster\">&#128203; Poster</a>" >> public/index.html
      fi
      echo "                  </div>" >> public/index.html
      echo "                </li>" >> public/index.html
    done

    echo "              </ul>" >> public/index.html
    echo "            </div>" >> public/index.html
  fi
done

cat >> public/index.html << 'HTMLEOF'
    </div>
    <div class="no-results hidden" id="no-results">No documents found matching your search.</div>
  </main>
  <footer class="footer">
    <div class="footer-links">
      <a href="https://github.com/mniedermaier/OTsecNotes">📦 GitHub Repository</a>
      <a href="https://github.com/mniedermaier/OTsecNotes/issues/new?template=new-document-request.yml">📝 Request Document</a>
      <a href="https://github.com/mniedermaier/OTsecNotes/issues">🐛 Report Issue</a>
    </div>
    <p>Last updated: TIMESTAMP</p>
    <p style="margin-top: 0.5rem;">🤖 Created with AI assistance · Licensed under CC BY-SA 4.0</p>
  </footer>
  <script>
    // Toggle all categories expand/collapse
    function toggleAll() {
      const categories = document.querySelectorAll('.category');
      const btn = document.getElementById('toggle-all');
      const allCollapsed = Array.from(categories).every(c => c.classList.contains('collapsed'));

      categories.forEach(cat => {
        if (allCollapsed) {
          cat.classList.remove('collapsed');
        } else {
          cat.classList.add('collapsed');
        }
      });

      btn.textContent = allCollapsed ? 'Collapse All' : 'Expand All';
    }

    const canvas = document.getElementById('particles-canvas');
    const ctx = canvas.getContext('2d');
    let particles = [];
    let mouse = { x: null, y: null, radius: 150 };

    function resizeCanvas() {
      canvas.width = window.innerWidth;
      canvas.height = window.innerHeight;
    }
    resizeCanvas();
    window.addEventListener('resize', () => { resizeCanvas(); initParticles(); });

    document.addEventListener('mousemove', (e) => {
      mouse.x = e.clientX;
      mouse.y = e.clientY;
    });
    document.addEventListener('mouseleave', () => { mouse.x = null; mouse.y = null; });

    class Particle {
      constructor() {
        this.x = Math.random() * canvas.width;
        this.y = Math.random() * canvas.height;
        this.size = Math.random() * 2.5 + 0.5;
        this.speedX = (Math.random() - 0.5) * 0.8;
        this.speedY = (Math.random() - 0.5) * 0.8;
        this.opacity = Math.random() * 0.5 + 0.2;
        const hue = 190 + Math.random() * 50;
        this.color = 'hsla(' + hue + ', 80%, 65%, ' + this.opacity + ')';
      }
      draw() {
        ctx.fillStyle = this.color;
        ctx.beginPath();
        ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2);
        ctx.fill();
      }
      update() {
        if (mouse.x != null && mouse.y != null) {
          let dx = mouse.x - this.x;
          let dy = mouse.y - this.y;
          let distance = Math.sqrt(dx * dx + dy * dy);
          if (distance < mouse.radius) {
            let force = (mouse.radius - distance) / mouse.radius;
            this.x -= (dx / distance) * force * 3;
            this.y -= (dy / distance) * force * 3;
          }
        }
        this.x += this.speedX;
        this.y += this.speedY;
        if (this.x < 0) this.x = canvas.width;
        if (this.x > canvas.width) this.x = 0;
        if (this.y < 0) this.y = canvas.height;
        if (this.y > canvas.height) this.y = 0;
      }
    }

    function initParticles() {
      particles = [];
      const num = Math.min((canvas.width * canvas.height) / 15000, 100);
      for (let i = 0; i < num; i++) particles.push(new Particle());
    }
    initParticles();

    function connectParticles() {
      for (let a = 0; a < particles.length; a++) {
        for (let b = a + 1; b < particles.length; b++) {
          let dx = particles[a].x - particles[b].x;
          let dy = particles[a].y - particles[b].y;
          let distSq = dx * dx + dy * dy;
          if (distSq < 12100) {
            let distance = Math.sqrt(distSq);
            ctx.strokeStyle = 'rgba(14, 165, 233, ' + ((1 - distance / 110) * 0.12) + ')';
            ctx.lineWidth = 1;
            ctx.beginPath();
            ctx.moveTo(particles[a].x, particles[a].y);
            ctx.lineTo(particles[b].x, particles[b].y);
            ctx.stroke();
          }
        }
      }
    }

    function animate() {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      particles.forEach(p => { p.update(); p.draw(); });
      connectParticles();
      requestAnimationFrame(animate);
    }
    animate();

    // Sticky header visibility on scroll
    const stickyHeader = document.getElementById('sticky-header');
    const hero = document.querySelector('.hero');
    const stickySearchInput = document.getElementById('sticky-search-input');
    let lastScrollY = 0;

    function updateStickyHeader() {
      const heroBottom = hero.offsetTop + hero.offsetHeight;
      const scrollY = window.scrollY;
      if (scrollY > heroBottom - 100) {
        stickyHeader.classList.add('visible');
      } else {
        stickyHeader.classList.remove('visible');
      }
      lastScrollY = scrollY;
    }
    window.addEventListener('scroll', updateStickyHeader, { passive: true });

    // Sync sticky search with main search
    const search = document.getElementById('search');
    stickySearchInput.addEventListener('input', (e) => {
      search.value = e.target.value;
      search.dispatchEvent(new Event('input'));
    });
    search.addEventListener('input', () => {
      stickySearchInput.value = search.value;
    });

    // Search mode and content search
    const categories = document.querySelectorAll('.category');
    const noResults = document.getElementById('no-results');
    const searchTabs = document.querySelectorAll('.search-tab');
    const contentResults = document.getElementById('content-results');
    const searchLoading = document.getElementById('search-loading');
    let searchMode = 'content';
    let searchIndex = null;
    let contentFuse = null;

    // Load search index for content search
    fetch('search-index.json')
      .then(res => res.json())
      .then(data => {
        searchIndex = data;
        // Flatten to page-level entries for Fuse
        const pageEntries = [];
        data.forEach(doc => {
          if (doc.pages) {
            doc.pages.forEach(p => {
              pageEntries.push({
                id: doc.id,
                num: doc.num,
                title: doc.title,
                category: doc.category,
                page: p.page,
                totalPages: doc.totalPages,
                text: p.text
              });
            });
          }
        });
        contentFuse = new Fuse(pageEntries, {
          keys: ['text'],
          threshold: 0.3,
          ignoreLocation: true,
          includeMatches: true,
          minMatchCharLength: 3
        });
      })
      .catch(err => console.error('Failed to load search index:', err));

    // Toggle search mode
    searchTabs.forEach(tab => {
      tab.addEventListener('click', () => {
        searchTabs.forEach(t => t.classList.remove('active'));
        tab.classList.add('active');
        searchMode = tab.dataset.mode;
        search.dispatchEvent(new Event('input'));
      });
    });

    // Main search handler
    search.addEventListener('input', (e) => {
      const query = e.target.value.toLowerCase().trim();

      if (searchMode === 'title') {
        // Title search mode
        contentResults.classList.remove('visible');
        document.getElementById('categories').style.display = '';
        let hasResults = false;
        categories.forEach(cat => {
          const items = cat.querySelectorAll('.doc-item');
          let match = false;
          items.forEach(item => {
            const title = item.dataset.title.toLowerCase();
            const num = item.querySelector('.doc-num').textContent;
            const m = title.includes(query) || num.includes(query);
            item.classList.toggle('hidden', !m && query !== '');
            if (m || query === '') match = true;
          });
          cat.classList.toggle('hidden', !match);
          if (match) hasResults = true;
        });
        noResults.classList.toggle('hidden', hasResults || query === '');
      } else {
        // Content search mode
        document.getElementById('categories').style.display = query ? 'none' : '';
        noResults.classList.add('hidden');

        if (!query) {
          contentResults.classList.remove('visible');
          categories.forEach(cat => cat.classList.remove('hidden'));
          return;
        }

        if (!contentFuse) {
          searchLoading.classList.add('visible');
          contentResults.classList.remove('visible');
          return;
        }

        searchLoading.classList.remove('visible');
        const results = contentFuse.search(query, { limit: 20 });

        if (results.length === 0) {
          contentResults.innerHTML = '<div class="no-results">No content matches found.</div>';
          contentResults.classList.add('visible');
          return;
        }

        // Build results HTML
        let html = '';
        results.forEach(r => {
          const item = r.item;
          let snippet = item.text.substring(0, 200);
          // Try to highlight around match
          if (r.matches && r.matches[0]) {
            const m = r.matches[0];
            const start = Math.max(0, m.indices[0][0] - 50);
            const end = Math.min(item.text.length, m.indices[0][1] + 150);
            snippet = (start > 0 ? '...' : '') + item.text.substring(start, end) + (end < item.text.length ? '...' : '');
            // Highlight matches
            const re = new RegExp('(' + query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ')', 'gi');
            snippet = snippet.replace(re, '<mark>$1</mark>');
          }
          html += '<div class="content-result-item" onclick="window.location.href=\'viewer.html?file=' + item.id + '.pdf&page=' + item.page + '\'">';
          html += '<div class="content-result-header">';
          html += '<span class="content-result-num">' + item.num + '</span>';
          html += '<span class="content-result-title">' + item.title + '</span>';
          html += '<span class="content-result-page">Page ' + item.page + '/' + item.totalPages + '</span>';
          html += '<span class="content-result-category">' + item.category + '</span>';
          html += '</div>';
          html += '<div class="content-result-snippet">' + snippet + '</div>';
          html += '</div>';
        });

        contentResults.innerHTML = html;
        contentResults.classList.add('visible');
      }
    });

    // Fetch GitHub stars
    fetch('https://api.github.com/repos/mniedermaier/OTsecNotes')
      .then(res => res.json())
      .then(data => {
        if (data.stargazers_count !== undefined) {
          const count = data.stargazers_count;
          const starText = count >= 1000 ? (count / 1000).toFixed(1) + 'k' : count;
          document.getElementById('star-count').textContent = starText + ' Stars';
          // Also update sticky header if it has a star count element
          const stickyStars = document.getElementById('sticky-star-count');
          if (stickyStars) stickyStars.textContent = starText;
        }
      })
      .catch(err => console.log('Could not fetch GitHub stars'));
  </script>
</body>
</html>
HTMLEOF

sed -i "s/TIMESTAMP/$(date -u +'%Y-%m-%d %H:%M UTC')/g" public/index.html
sed -i "s/PDF_COUNT/$PDF_COUNT/g" public/index.html
sed -i "s/POSTER_COUNT/$POSTER_COUNT/g" public/index.html
