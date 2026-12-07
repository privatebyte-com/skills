#!/usr/bin/env python3
"""
Zero-dependency CLI helper for PrivateByte Structured Web Scraping APIs.

Usage:
  python3 scrape-call.py --list
  PRIVATEBYTE_SCRAPE_KEY=pb_sk_... python3 scrape-call.py web_serp/search '{"query":"kvm vps","limit":5}'
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import urllib.error
import urllib.request

BASE_URL = "https://scrape.privatebyte.com/v1/actors"

CATALOG = {
    "tiktok": ["profile", "profile_videos", "video"],
    "youtube": ["channel", "channel_videos", "video", "search", "comments"],
    "instagram": ["profile", "profile_posts", "post"],
    "amazon": ["search", "product", "bestsellers"],
    "linkedin_jobs": ["search", "job"],
    "google_news": ["search", "topic", "top"],
    "app_store": ["search", "app", "reviews"],
    "shopify": ["products", "collections"],
    "steam": ["search", "app", "reviews"],
    "polymarket": ["markets", "events", "market"],
    "kalshi": ["markets", "events", "market"],
    "sec_edgar": ["insider_trades", "filings", "company", "search"],
    "dexscreener": ["trending", "search"],
    "defillama": ["protocols", "chains", "tvl"],
    "google_maps": ["search", "autocomplete"],
    "web_serp": ["search", "google_suggest", "youtube_suggest"],
    "yahoo_finance": ["quote", "search", "trending"],
    "coingecko": ["trending", "markets", "search"],
    "yc": ["companies"],
    "github": ["search_repos", "repo", "releases"],
    "arxiv": ["search"],
    "clinicaltrials": ["search", "study"],
    "bluesky": ["profile", "posts", "post"],
    "twitch": ["profile", "videos", "clip", "schedule"],
    "kick": ["channel", "clip"],
    "spotify": ["artist", "track", "album"],
    "soundcloud": ["artist"],
    "snapchat": ["profile"],
    "linktree": ["page"],
    "truth_social": ["profile", "posts", "post"],
}


def print_catalog() -> None:
    total = sum(len(v) for v in CATALOG.values())
    print(f"PrivateByte Structured Scraping APIs ({len(CATALOG)} namespaces, {total} endpoints)")
    print("Base URL: https://scrape.privatebyte.com/v1/actors/<namespace>/<operation>")
    print("Docs:     https://privatebyte.com/scrapers (or /scrapers.md)\n")
    for ns, ops in CATALOG.items():
        print(f"  {ns:16s} -> {', '.join(ops)}")


def call_actor(route: str, payload_raw: str, timeout: int) -> int:
    key = os.environ.get("PRIVATEBYTE_SCRAPE_KEY", "").strip()
    if not key:
        print(
            "ERROR: PRIVATEBYTE_SCRAPE_KEY environment variable is not set.\n"
            "Create a key at https://my.privatebyte.com/scrapers and export PRIVATEBYTE_SCRAPE_KEY.",
            file=sys.stderr,
        )
        return 2

    route_clean = route.strip().lstrip("/")
    if route_clean.startswith("v1/actors/"):
        route_clean = route_clean[len("v1/actors/") :]
    if "/" not in route_clean:
        print(f"ERROR: route must be <namespace>/<operation>, got: {route}", file=sys.stderr)
        return 2

    try:
        payload_obj = json.loads(payload_raw)
    except json.JSONDecodeError as exc:
        print(f"ERROR: invalid JSON payload: {exc}", file=sys.stderr)
        return 2

    url = f"{BASE_URL}/{route_clean}"
    req = urllib.request.Request(
        url,
        data=json.dumps(payload_obj).encode("utf-8"),
        headers={
            "X-API-Key": key,
            "Content-Type": "application/json",
            "User-Agent": "privatebyte-skills-scrape-call/1.0",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8", errors="replace")
            try:
                print(json.dumps(json.loads(body), indent=2, ensure_ascii=False))
            except json.JSONDecodeError:
                print(body)
            return 0
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"HTTP {exc.code} from {url}:\n{err_body}", file=sys.stderr)
        return 1
    except urllib.error.URLError as exc:
        print(f"Network error calling {url}: {exc}", file=sys.stderr)
        return 1


def main() -> int:
    parser = argparse.ArgumentParser(description="Call PrivateByte Structured Web Scraping APIs.")
    parser.add_argument("--list", action="store_true", help="List all verified actor namespaces and operations.")
    parser.add_argument("route", nargs="?", help="Actor route as <namespace>/<operation>, e.g. web_serp/search")
    parser.add_argument("payload", nargs="?", default="{}", help="JSON request body string")
    parser.add_argument("--timeout", type=int, default=30, help="HTTP timeout in seconds (default: 30)")
    args = parser.parse_args()

    if args.list:
        print_catalog()
        return 0
    if not args.route:
        parser.print_help()
        return 2
    return call_actor(args.route, args.payload, args.timeout)


if __name__ == "__main__":
    sys.exit(main())
