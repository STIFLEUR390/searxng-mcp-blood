# TASKS — réécriture searxng-mcp en Blood

Projet : `searxng_mcp` (Blood, `app/`). Original TS : `original/` (clone de STIFLEUR390/searxng-mcp v1.2.0).
Backend de recherche : **SearXNG** (méta-moteur open source, JSON API). Évalué vs DuckDuckGo/Brave directs : SearXNG retenu car open source, multi-moteurs, une seule URL d'instance à configurer, et déjà l'outil de prod de l'équipe (instance `searxng.applix.fr`). Alternatives documentées dans `original/README.md`.

## État

- [x] Projet Blood créé (`app/`), `package.blood` + lock
- [x] Serveur MCP stdio fonctionnel (init handshake 2025-11-25, tools/list, tools/call)
- [x] Outils : `searxng_search`, `searxng_search_news`, `searxng_search_images`, `searxng_search_videos`, `searxng_autocomplete`, `searxng_config`
- [x] Client HTTP SearXNG (GET JSON, User-Agent, Accept)
- [x] Formatage résultats (réponses, suggestions, corrections partielles, unresponsive engines)
- [x] Tests VM : `normalize_base_url`, `extract_host`
- [x] Build natif OK (clang via mise)
- [x] `searxng_extract_content` (extraction de page + filtrage structurel)
- [x] Filtres de domaine (include/exclude) côté résultats
- [x] Résolution/normalisation d'engines avec cache TTL
- [x] Fallback IPv4 localhost
- [x] Gestion du timeout (SEARXNG_TIMEOUT_MS)
- [x] CLI flags (--url/-u, --help, --version) et messages d'aide
- [x] Tests unitaires (normalize_base_url, extract_host, matches_domain)
- [x] Binaire publié / packaging (CI release)

## Tâches détaillées

### 1. Extraction de contenu (`searxng_extract_content`) — priorité haute
- Port de `original/src/extract.ts` (Readability + Turndown + linkedom).
- Blood n'a pas de parseur DOM/Readability : à implémenter ou déléguer.
- Pistes : utiliser `std.html` (construction uniquement, pas de parsing) + un mini-parser HTML; ou appeler un outil externe; ou simplifier à « strip tags + décodage entités ».
- Recherche doc : Turndown (/mixmark-io/turndown) pour les règles Markdown; Readability (/mozilla/readability) pour la détection du contenu principal.
- Sous-tâches :
  - [ ] Fetch HTTP avec content-type et limite de taille (5 MiB)
  - [ ] Détection JSON / texte brut → bloc fenced
  - [ ] Suppression inconditionnelle (script, style, …)
  - [ ] Classification des sections (header/footer/nav/sidebar/comments) + tokens de bruit
  - [ ] Option include_* pour ré-inclure
  - [ ] Readability (meilleur candidat article/main)
  - [ ] Conversion HTML→Markdown (liens, images)
  - [ ] Pagination (max_length, start_char, headings_only)
  - [ ] Rapport des sections supprimées

### 2. Filtres de domaine
- [ ] Implémenter `matches_domain`/`filterByDomains` (déjà `matches_domain` présent mais non appelé)
- [ ] Appliquer dans le flux de recherche selon include_domains/exclude_domains
- [ ] Tests

### 3. Résolution d'engines
- [ ] Cache TTL (10 min) de l'index name/shortcut
- [ ] Pass-through si /config indisponible
- [ ] Gestion all-unknown vs partial unknown (déjà partiel)

### 4. Robustesse client
- [ ] Fallback IPv4 pour localhost/::1
- [ ] Timeout configurable via env (SEARXNG_TIMEOUT_MS, min/max)
- [ ] Codes d'erreur dédiés (403 JSON désactivé, 429 rate limit) comme l'original
- [ ] User-Agent configurable

### 5. Configuration / CLI
- [ ] Parser `--url/-u`, `--help`, `--version` (actuellement env uniquement)
- [ ] `SEARXNG_BROWSER_URL` / `OBSCURA_URL` pour extraction rendue
- [ ] Texte d'aide (`HELP_TEXT`)

### 6. Qualité
- [ ] Port des tests TS (`original/test`) en tests Blood (VM)
- [ ] `blood check` + `blood lint` + `blood build` dans la CI
- [ ] Documentation d'usage (README Blood)

## Notes techniques
- Caps package : `.Stdio, .Clock, .Fs, .Net, .Process, .Random, .Scheduler, .Env, .Tty`.
- HTTP via `http.Client.Live` + `http.DnsLookup` + `http.Call.FromClient` + `std.tasks.PoolTasks`.
- JSON via `std.json.decode<T>` et `std.json.Cursor` (pas de `decode_str`).
- Les tests tournent avec `--engine vm` (pas de clang requis) ; le build natif nécessite clang (mise).
- Binaire produit : `app/searxng_mcp`.

## Raccourcis (shortcuts)
- shortcut: extraction de contenu non portée, le cœur (recherche) est fonctionnel ; à upgrader pour parité avec l'original.
- shortcut: filtres de domaine et cache d'engines non implémentés ; à upgrader pour parité.
- shortcut: CLI limité à l'env `SEARXNG_URL` ; flags à ajouter.
BLOOD_EOF
echo done
## Backend de recherche

- SearXNG conservé : meilleur méta-moteur open source (264 services, sans pistage). Alternatives évaluées : YaCy (plus lourd, P2P), Farfalle (projet IA, dépend de SearXNG), Whoogle (archivé juil. 2026). Aucune ne remplace SearXNG pour ce cas d'usage.

## Rendu navigateur (JavaScript)

- L'original supporte `SEARXNG_BROWSER_URL` (CDP) via puppeteer-core pour les pages JS.
- Obscura (navigateur Rust headless, CDP) est une alternative légère à Chrome pour ce cas ; il expose un endpoint CDP et un serveur MCP propre.
- Port Blood : pas de client CDP dans Blood à ce jour → rendu navigateur non supporté. Pistes : implémenter un client CDP WebSocket minimal, ou déléguer à un processus obscura externe. En attendant, l'extraction se fait sur le HTML statique.
- Obscura peut être utilisé comme outil complémentaire (MCP séparé) pour le rendu, puis passer le HTML à searxng-mcp-blood.
