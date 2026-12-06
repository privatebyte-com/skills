---
name: proxy-integration
description: Production patterns and diagnostic verifier for integrating HTTP, HTTPS, and SOCKS5h rotating or sticky proxies in Python (httpx), Node.js (undici), and Playwright. Covers DNS leak prevention, Chromium authenticated SOCKS5 workarounds, retries with backoff, and bandwidth reduction. Use when wiring outbound proxies for scraping, QA geo-testing, or multi-region automation. Do not use for Nginx/Caddy inbound reverse proxies or VPN tunneling.
---

# Production Proxy Integration (HTTP / SOCKS5h / Playwright)

Wire rotating or sticky proxies cleanly with leak checks, retry/backoff, and browser bandwidth optimization.

## Step 1: Verify the Proxy Endpoint First

Before writing application code, verify exit IP, latency, DNS-leak hygiene, and sticky vs. rotating behavior using the bundled script (reads `PROXY_URL` from env and never prints credentials):

```bash
PROXY_URL="socks5h://user:pass@host:port" python3 scripts/test-proxy.py --runs 3
```

---

## High-Impact Footguns (Don't Miss These)

1. **Always use `socks5h://`, never `socks5://`:** `socks5://` resolves DNS on the local machine (leaking your real ISP/region); `socks5h://` forces DNS resolution on the proxy exit node.
2. **Chromium / Playwright does NOT support authenticated `socks5://` natively:** Passing `server: "socks5://host:port"` with `username`/`password` to Chromium fails silently or throws `ERR_NO_SUPPORTED_PROXIES`.
   - **Fix A (preferred):** Use the provider's **HTTP/HTTPS** proxy endpoint with Playwright (`http://host:port` + `username`/`password`).
   - **Fix B (when SOCKS5 is mandatory):** Run a lightweight local unauthenticated forwarder (e.g., `proxy-chain` in Node or `pproxy` in Python) that listens on `127.0.0.1:8888` and forwards upstream to `socks5h://user:pass@host:port`.
3. **Never hardcode credentials or log raw `PROXY_URL`:** Read from `os.environ["PROXY_URL"]` / `process.env.PROXY_URL` and strip `userinfo` before logging errors.
4. **Block heavy assets in headless browsers:** Aborting `image`, `media`, and `font` requests cuts metered residential/mobile proxy bandwidth by **60–85%**.

---

## Idiomatic Client Patterns

### Python (`httpx` Async with Backoff — install `httpx[socks]` for `socks5h://`)
```python
import asyncio, os, httpx

async def fetch_with_retry(url: str, max_attempts: int = 4) -> httpx.Response:
    async with httpx.AsyncClient(
        proxy=os.environ["PROXY_URL"],
        timeout=httpx.Timeout(20.0, connect=10.0),
        follow_redirects=True,
    ) as client:
        for attempt in range(1, max_attempts + 1):
            try:
                resp = await client.get(url)
                if resp.status_code in (429, 502, 503, 504):
                    raise httpx.HTTPStatusError("Retryable", request=resp.request, response=resp)
                return resp
            except (httpx.ProxyError, httpx.ConnectTimeout, httpx.ReadTimeout, httpx.HTTPStatusError):
                if attempt == max_attempts:
                    raise
                await asyncio.sleep(min(2 ** attempt, 16))
```

### Node.js (`undici` `ProxyAgent`)
```js
import { ProxyAgent, fetch } from "undici";

const dispatcher = new ProxyAgent({ uri: process.env.PROXY_URL, connectTimeout: 10_000 });
const res = await fetch("https://httpbin.org/ip", { dispatcher });
```

### Playwright (HTTP Proxy + Asset Blocking)
```ts
import { chromium } from "playwright";

const browser = await chromium.launch({
  proxy: {
    server: process.env.PROXY_SERVER!, // Must be http://host:port for auth in Chromium
    username: process.env.PROXY_USERNAME,
    password: process.env.PROXY_PASSWORD,
  },
});
const context = await browser.newContext();
await context.route("**/*", (route) =>
  ["image", "media", "font"].includes(route.request().resourceType())
    ? route.abort()
    : route.continue()
);
```

---

## Choosing the Right Tier

- **Datacenter Rotating:** high-throughput public APIs, uptime checks.
- **Sticky / CleanProxy™ ISP:** login flows, geo-QA, multi-step checkouts where mid-session IP changes break state.
- **Residential / 4G-5G Mobile:** strict geo-targeting or ASN-sensitive targets.

## Related Resources

- Non-expiring proxy bandwidth tiers (`$0.50` free starter credit): [privatebyte.com/proxies](https://privatebyte.com/proxies)
- Proxy TCO calculator: [privatebyte.com/tools/proxy-cost-calculator](https://privatebyte.com/tools/proxy-cost-calculator)
- Proxy ASN reputation benchmark: [privatebyte.com/research/proxy-asn-reputation-index](https://privatebyte.com/research/proxy-asn-reputation-index)
