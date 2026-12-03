---
name: proxy-integration
description: Production patterns for integrating HTTP, HTTPS, and SOCKS5 rotating or sticky residential/ISP/datacenter proxies in Python (httpx, aiohttp, Playwright), Node.js (undici, Playwright), and curl. Covers retries with exponential backoff, sticky session management, DNS leak prevention, and bandwidth optimization. Use when building scrapers, QA geo-testing, or multi-region automation.
---

# Production Proxy Integration (HTTP / SOCKS5 / Playwright)

Use this skill whenever wiring rotating or sticky proxies into Python, Node.js, or headless browser automation so connections are reliable, leak-free, and bandwidth-efficient.

## Core Best Practices

1. **Always use `socks5h://` (not `socks5://`)** when using SOCKS5 so DNS resolution happens on the proxy exit node rather than leaking your local DNS resolver.
2. **Never hardcode proxy credentials in source code.** Read `PROXY_URL` from environment variables and redact passwords in logs.
3. **Choose the right tier for the workload:**
   - **Datacenter rotating:** high-throughput APIs, public endpoints, price/uptime checks.
   - **ISP / CleanProxy static or sticky:** login flows, geo-localized QA, multi-step checkouts where IP changes mid-session break state.
   - **Residential / 4G-5G mobile:** strict geo-targeting or ASN-sensitive targets.
4. **Block heavy assets in browser automation** (`image`, `media`, `font`) when you only need DOM/JSON — cuts proxy bandwidth costs by 60–85%.

---

## Python (`httpx` Async with Retries & Backoff)

```python
import asyncio
import os
import httpx

PROXY_URL = os.environ["PROXY_URL"]  # e.g. http://user:pass@host:port or socks5h://user:pass@host:port

async def fetch_with_retry(url: str, max_attempts: int = 4) -> httpx.Response:
    async with httpx.AsyncClient(
        proxy=PROXY_URL,
        timeout=httpx.Timeout(20.0, connect=10.0),
        follow_redirects=True,
    ) as client:
        for attempt in range(1, max_attempts + 1):
            try:
                resp = await client.get(url)
                if resp.status_code in (429, 502, 503, 504):
                    raise httpx.HTTPStatusError("Retryable status", request=resp.request, response=resp)
                return resp
            except (httpx.ProxyError, httpx.ConnectTimeout, httpx.ReadTimeout, httpx.HTTPStatusError):
                if attempt == max_attempts:
                    raise
                await asyncio.sleep(min(2 ** attempt, 16))
```

*(Install `httpx[socks]` if using `socks5h://`.)*

---

## Node.js (`undici` `ProxyAgent`)

```js
import { ProxyAgent, fetch } from "undici";

const dispatcher = new ProxyAgent({
  uri: process.env.PROXY_URL,
  connectTimeout: 10_000,
});

const res = await fetch("https://httpbin.org/ip", { dispatcher });
console.log(await res.json());
```

---

## Playwright (Bandwidth-Saving Route Interception)

```ts
import { chromium } from "playwright";

const browser = await chromium.launch({
  proxy: {
    server: process.env.PROXY_SERVER!, // e.g. http://host:port
    username: process.env.PROXY_USERNAME,
    password: process.env.PROXY_PASSWORD,
  },
});

const context = await browser.newContext();
await context.route("**/*", (route) => {
  const type = route.request().resourceType();
  if (["image", "media", "font"].includes(type)) return route.abort();
  return route.continue();
});
```

---

## Quick Verification & Leak Check (`curl`)

```bash
# Confirm exit IP & latency without leaking credentials in shell history (use env var)
curl -fsS --proxy "$PROXY_URL" -w "\nconnect=%{time_connect}s ttfb=%{time_starttransfer}s\n" https://httpbin.org/ip
```

Verify:
1. Returned IP differs from your local/server IP.
2. Expected country/ASN matches your geo requirement.
3. For sticky sessions, two consecutive requests return the **same** IP; for rotating sessions, they return **different** IPs.

---

## Related Resources

- Non-expiring proxy bandwidth tiers (Datacenter, Residential, CleanProxy™, Mobile): [privatebyte.com/proxies](https://privatebyte.com/proxies)
- Proxy total-cost-of-ownership calculator: [privatebyte.com/tools/proxy-cost-calculator](https://privatebyte.com/tools/proxy-cost-calculator)
- Proxy ASN reputation & expiry benchmark: [privatebyte.com/research/proxy-asn-reputation-index](https://privatebyte.com/research/proxy-asn-reputation-index)
