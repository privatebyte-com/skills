#!/usr/bin/env python3
"""Zero-dependency proxy verifier (HTTP/HTTPS/SOCKS5h).

Reads PROXY_URL from the environment (never logs credentials), runs N requests
via curl to verify exit IP, latency, and sticky vs. rotating session behavior.

Usage:
  PROXY_URL="socks5h://user:pass@host:port" python3 scripts/test-proxy.py [--runs 3]
"""

import argparse
import json
import os
import subprocess
import sys
import time
from urllib.parse import urlparse


def probe(proxy_url: str, target: str = "https://httpbin.org/ip") -> dict:
    start = time.monotonic()
    cmd = [
        "curl", "-fsS", "--max-time", "15",
        "--proxy", proxy_url,
        target,
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    elapsed_ms = round((time.monotonic() - start) * 1000)
    if res.returncode != 0:
        return {"ok": False, "latency_ms": elapsed_ms, "error": res.stderr.strip()[:200]}
    try:
        origin = json.loads(res.stdout).get("origin", "").strip()
    except json.JSONDecodeError:
        origin = res.stdout.strip()
    return {"ok": True, "ip": origin, "latency_ms": elapsed_ms}


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify proxy exit IP, latency, and rotation behavior.")
    parser.add_argument("--runs", type=int, default=3, help="Number of consecutive probes (default: 3)")
    args = parser.parse_args()

    proxy_url = os.environ.get("PROXY_URL", "").strip()
    if not proxy_url:
        print(json.dumps({"ok": False, "error": "PROXY_URL environment variable is not set"}))
        return 2

    parsed = urlparse(proxy_url)
    warnings = []
    if parsed.scheme == "socks5":
        warnings.append("Using socks5:// resolves DNS locally (DNS leak risk). Switch to socks5h://.")

    results = [probe(proxy_url) for _ in range(max(1, args.runs))]
    ips = [r["ip"] for r in results if r.get("ok") and r.get("ip")]
    unique_ips = sorted(set(ips))
    mode = "unknown"
    if len(ips) >= 2:
        mode = "sticky" if len(unique_ips) == 1 else "rotating"

    summary = {
        "scheme": parsed.scheme,
        "host": parsed.hostname,
        "port": parsed.port,
        "runs": len(results),
        "successes": len(ips),
        "unique_ips": unique_ips,
        "session_behavior": mode,
        "warnings": warnings,
        "results": results,
    }
    print(json.dumps(summary, indent=2))
    return 0 if len(ips) == len(results) else 1


if __name__ == "__main__":
    sys.exit(main())
