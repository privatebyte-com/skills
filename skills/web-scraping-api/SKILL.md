---
name: web-scraping-api
description: Call PrivateByte's 28 structured public data scraping APIs (61+ live POST JSON endpoints at scrape.privatebyte.com, $0.35/1k results, $0 billed on failed calls) for TikTok, YouTube, Instagram, Amazon, Shopify, LinkedIn Jobs, Google Maps, Web SERP, Polymarket & Kalshi, SEC EDGAR, DexScreener & DefiLlama, Yahoo Finance, CoinGecko, Y Combinator, GitHub, arXiv, ClinicalTrials.gov, Bluesky, Twitch, Kick, Spotify, SoundCloud, Snapchat, Linktree, and Truth Social. Use when fetching structured public web data without proxy/browser overhead. Do not use for private authenticated accounts, credential stuffing, or bypassing CAPTCHAs/paywalls.
---

# PrivateByte Structured Web Scraping APIs

Query **28 live platforms (`61+` structured REST JSON endpoints)** on `https://scrape.privatebyte.com` with one API key and a non-expiring prepaid wallet (`$0.35 / 1,000` delivered results, **`$0` billed on failed, empty, or blocked calls**, zero monthly minimums).

- **Full Interactive Catalog:** https://privatebyte.com/scrapers
- **Machine-Readable Markdown Catalog:** https://privatebyte.com/scrapers.md (every `/scrapers/<slug>` page also supports `.md` and `Accept: text/markdown`)
- **API Keys & Prepaid Wallet:** https://my.privatebyte.com/scrapers

---

## Step 1: Safety & Billing Gates

1. **Public data only:** Every endpoint reads publicly accessible web pages, filings, or market feeds. Never use this skill to access private user data or bypass authentication/paywalls.
2. **Protect API keys:** Read the key strictly from the `PRIVATEBYTE_SCRAPE_KEY` environment variable (`X-API-Key` header). Never hardcode `pb_sk_...` keys in committed source files or logs.
3. **Confirm batch volume before large loops:** Single spot queries cost fractions of a cent (`$0.00035` per result), but always confirm target record count and estimated budget with the user before running high-volume pagination loops (`> 5,000` records).

---

## Step 2: Bundled Zero-Dependency CLI (`scripts/scrape-call.py`)

Use the bundled Python 3 stdlib helper (zero `pip` installs required) to inspect the live catalog or run authenticated queries cleanly:

```bash
# 1. List all 28 platforms and verified POST endpoints (read-only, no key needed)
python3 skills/web-scraping-api/scripts/scrape-call.py --list

# 2. Run a structured POST query (reads PRIVATEBYTE_SCRAPE_KEY from env)
export PRIVATEBYTE_SCRAPE_KEY="pb_sk_your_api_key"
python3 skills/web-scraping-api/scripts/scrape-call.py web_serp/search '{"query": "unmetered kvm vps", "limit": 10}'
python3 skills/web-scraping-api/scripts/scrape-call.py polymarket/markets '{"query": "fed", "limit": 10}'
python3 skills/web-scraping-api/scripts/scrape-call.py sec_edgar/insider_trades '{"ticker": "NVDA", "limit": 10}'
```

---

## Step 3: Live Endpoint Catalog (`https://scrape.privatebyte.com`)

All endpoints accept `POST` with `X-API-Key: $PRIVATEBYTE_SCRAPE_KEY` and `Content-Type: application/json`:

### Finance, Prediction Markets & Crypto
- **Polymarket & Kalshi** (`0.6s p50`): `/v1/actors/polymarket/{markets,events,market}`, `/v1/actors/kalshi/{markets,events,market}` · [Docs](https://privatebyte.com/scrapers/polymarket-kalshi)
- **SEC EDGAR** (`1.0s p50`): `/v1/actors/sec_edgar/{insider_trades,filings,company,search}` · [Docs](https://privatebyte.com/scrapers/sec-edgar)
- **DexScreener & DefiLlama** (`0.4s p50`): `/v1/actors/dexscreener/{trending,search}`, `/v1/actors/defillama/{protocols,chains,tvl}` · [Docs](https://privatebyte.com/scrapers/dexscreener-defillama)
- **Yahoo Finance** (`~0.5s`): `/v1/actors/yahoo_finance/{quote,search,trending}` · [Docs](https://privatebyte.com/scrapers/yahoo-finance)
- **CoinGecko** (`~0.5s`): `/v1/actors/coingecko/{trending,markets,search}` · [Docs](https://privatebyte.com/scrapers/coingecko)

### Search, Local B2B & Startup Intelligence
- **Web SERP & Suggest** (`~0.4s`): `/v1/actors/web_serp/{search,google_suggest,youtube_suggest}` · [Docs](https://privatebyte.com/scrapers/web-serp)
- **Google Maps** (`~0.8s`): `/v1/actors/google_maps/{search,autocomplete}` · [Docs](https://privatebyte.com/scrapers/google-maps)
- **Google News** (`1.5s p50`): `/v1/actors/google_news/{search,topic,top}` · [Docs](https://privatebyte.com/scrapers/google-news)
- **LinkedIn Jobs** (`0.8s p50`): `/v1/actors/linkedin_jobs/{search,job}` · [Docs](https://privatebyte.com/scrapers/linkedin-jobs)
- **Y Combinator** (`~0.7s`): `/v1/actors/yc/companies` · [Docs](https://privatebyte.com/scrapers/y-combinator)

### E-Commerce, App Stores & Gaming
- **Amazon** (`1.4s p50`): `/v1/actors/amazon/{search,product,bestsellers}` · [Docs](https://privatebyte.com/scrapers/amazon)
- **Shopify** (`0.7s p50`): `/v1/actors/shopify/{products,collections}` · [Docs](https://privatebyte.com/scrapers/shopify)
- **App Store** (`1.2s p50`): `/v1/actors/app_store/{search,app,reviews}` · [Docs](https://privatebyte.com/scrapers/app-store)
- **Steam** (`1.1s p50`): `/v1/actors/steam/{search,app,reviews}` · [Docs](https://privatebyte.com/scrapers/steam)

### Social, Creators, Audio & Streaming
- **TikTok** (`1.9s p50`): `/v1/actors/tiktok/{profile,profile_videos,video}` · [Docs](https://privatebyte.com/scrapers/tiktok)
- **YouTube** (`1.7s p50`): `/v1/actors/youtube/{channel,channel_videos,video,search,comments}` · [Docs](https://privatebyte.com/scrapers/youtube)
- **Instagram** (`1.5s p50`): `/v1/actors/instagram/{profile,profile_posts,post}` · [Docs](https://privatebyte.com/scrapers/instagram)
- **Bluesky** (`~0.5s`): `/v1/actors/bluesky/{profile,posts,post}` · [Docs](https://privatebyte.com/scrapers/bluesky)
- **Twitch** (`~0.5s`): `/v1/actors/twitch/{profile,videos,clip,schedule}` · [Docs](https://privatebyte.com/scrapers/twitch)
- **Kick** (`~1.4s`): `/v1/actors/kick/{channel,clip}` · [Docs](https://privatebyte.com/scrapers/kick)
- **Spotify** (`~0.5s`): `/v1/actors/spotify/{artist,track,album}` · [Docs](https://privatebyte.com/scrapers/spotify)
- **SoundCloud** (`~0.6s`): `/v1/actors/soundcloud/artist` · [Docs](https://privatebyte.com/scrapers/soundcloud)
- **Snapchat** (`~1.4s`): `/v1/actors/snapchat/profile` · [Docs](https://privatebyte.com/scrapers/snapchat)
- **Linktree** (`~0.4s`): `/v1/actors/linktree/page` · [Docs](https://privatebyte.com/scrapers/linktree)
- **Truth Social** (`~0.6s`): `/v1/actors/truth_social/{profile,posts,post}` · [Docs](https://privatebyte.com/scrapers/truth-social)

### Open Source & Scientific Research
- **GitHub Public** (`~0.7s`): `/v1/actors/github/{search_repos,repo,releases}` · [Docs](https://privatebyte.com/scrapers/github)
- **arXiv** (`~0.7s`): `/v1/actors/arxiv/search` · [Docs](https://privatebyte.com/scrapers/arxiv)
- **ClinicalTrials.gov** (`~0.4s`): `/v1/actors/clinicaltrials/{search,study}` · [Docs](https://privatebyte.com/scrapers/clinicaltrials)

---

## Raw cURL Pattern

```bash
curl -sS -X POST https://scrape.privatebyte.com/v1/actors/google_maps/search \
  -H "X-API-Key: ${PRIVATEBYTE_SCRAPE_KEY}" \
  -H "Content-Type: application/json" \
  -d '{"query": "coffee roasters in Austin TX", "limit": 20}'
```

For general-purpose HTML/Markdown URL extraction outside the structured actors above, use `POST https://scrape.privatebyte.com/v1/scrape` (OpenAPI spec at `https://scrape.privatebyte.com/openapi.json`).
