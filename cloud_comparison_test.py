#!/usr/bin/env python3
"""
Network latency comparison: BrowserStack vs LambdaTest vs Sauce Labs
Run this to compare raw network latency to different cloud providers
"""

import requests
import time
import statistics
import socket
from concurrent.futures import ThreadPoolExecutor

# Cloud provider endpoints
ENDPOINTS = {
    # BrowserStack
    "BrowserStack US": "https://hub-cloud.browserstack.com/wd/hub/status",
    "BrowserStack APS": "https://hub-aps.browserstack.com/wd/hub/status",
    "BrowserStack EU": "https://hub-eu.browserstack.com/wd/hub/status",

    # LambdaTest
    "LambdaTest US": "https://mobile-hub.lambdatest.com/wd/hub/status",
    "LambdaTest EU": "https://mobile-hub-eu.lambdatest.com/wd/hub/status",
    "LambdaTest APAC": "https://mobile-hub-apac.lambdatest.com/wd/hub/status",

    # Sauce Labs
    "SauceLabs US": "https://ondemand.us-west-1.saucelabs.com/wd/hub/status",
    "SauceLabs EU": "https://ondemand.eu-central-1.saucelabs.com/wd/hub/status",
    "SauceLabs APAC": "https://ondemand.apac-southeast-1.saucelabs.com/wd/hub/status",
}


def measure_latency(name, url, iterations=5):
    """Measure average latency to a URL"""
    times = []

    for i in range(iterations):
        start = time.perf_counter()
        try:
            # Just measure the round-trip time, don't care about auth
            response = requests.get(url, timeout=10)
            end = time.perf_counter()
            latency_ms = (end - start) * 1000
            times.append(latency_ms)
        except requests.exceptions.Timeout:
            times.append(10000)  # Mark as 10s timeout
        except Exception as e:
            pass  # Skip failed requests

    if times:
        return {
            "name": name,
            "avg": statistics.mean(times),
            "min": min(times),
            "max": max(times),
            "stdev": statistics.stdev(times) if len(times) > 1 else 0
        }
    return {"name": name, "avg": float('inf'), "min": 0, "max": 0, "stdev": 0}


def resolve_ip(hostname):
    """Get IP address for hostname"""
    try:
        return socket.gethostbyname(hostname)
    except:
        return "N/A"


def main():
    print("=" * 80)
    print("CLOUD PROVIDER NETWORK LATENCY COMPARISON")
    print("=" * 80)
    print("Testing raw HTTP round-trip time to WebDriver hubs...")
    print("(Lower is better - this is the BASE latency per command)\n")

    results = []

    # Test each endpoint
    for name, url in ENDPOINTS.items():
        print(f"Testing {name}...", end=" ", flush=True)
        result = measure_latency(name, url)
        results.append(result)
        if result["avg"] < 10000:
            print(f"{result['avg']:.0f}ms")
        else:
            print("TIMEOUT/UNREACHABLE")

    print("\n" + "=" * 80)
    print("RESULTS (sorted by latency)")
    print("=" * 80)

    # Sort by average latency
    results.sort(key=lambda x: x["avg"])

    print(f"\n{'Provider':<25} {'Avg':<10} {'Min':<10} {'Max':<10} {'StdDev':<10}")
    print("-" * 65)

    for r in results:
        if r["avg"] < 10000:
            print(f"{r['name']:<25} {r['avg']:<10.0f} {r['min']:<10.0f} {r['max']:<10.0f} {r['stdev']:<10.1f}")
        else:
            print(f"{r['name']:<25} {'TIMEOUT':<10} {'-':<10} {'-':<10} {'-':<10}")

    # Group by provider
    print("\n" + "=" * 80)
    print("BEST OPTION PER PROVIDER")
    print("=" * 80)

    providers = {}
    for r in results:
        provider = r["name"].split()[0]
        if provider not in providers or r["avg"] < providers[provider]["avg"]:
            providers[provider] = r

    for provider, r in sorted(providers.items(), key=lambda x: x[1]["avg"]):
        if r["avg"] < 10000:
            print(f"  {provider}: {r['name']} - {r['avg']:.0f}ms")

    # Calculate impact
    print("\n" + "=" * 80)
    print("IMPACT ANALYSIS")
    print("=" * 80)

    # Get best results for comparison
    best_overall = results[0] if results[0]["avg"] < 10000 else None
    bstack_best = min([r for r in results if "BrowserStack" in r["name"]], key=lambda x: x["avg"], default=None)
    lambda_best = min([r for r in results if "LambdaTest" in r["name"]], key=lambda x: x["avg"], default=None)

    if bstack_best and lambda_best:
        diff = bstack_best["avg"] - lambda_best["avg"]
        print(f"\nBrowserStack best: {bstack_best['name']} = {bstack_best['avg']:.0f}ms")
        print(f"LambdaTest best:   {lambda_best['name']} = {lambda_best['avg']:.0f}ms")
        print(f"Difference: {abs(diff):.0f}ms per command")

        if diff > 0:
            print(f"\n→ LambdaTest is {diff:.0f}ms FASTER per command")
            print(f"  For 200 commands: {diff * 200 / 1000:.1f}s faster total")
        elif diff < 0:
            print(f"\n→ BrowserStack is {-diff:.0f}ms FASTER per command")
            print(f"  For 200 commands: {-diff * 200 / 1000:.1f}s faster total")
        else:
            print(f"\n→ Both providers have similar latency")

    print("\n" + "=" * 80)
    print("RECOMMENDATIONS")
    print("=" * 80)

    if best_overall:
        print(f"\n1. Best overall for your location: {best_overall['name']}")
        print(f"   Latency: {best_overall['avg']:.0f}ms per command")

    print("\n2. To reduce latency further:")
    print("   - Use region-specific hubs closest to you")
    print("   - Reduce total number of WebDriver commands")
    print("   - Use connection pooling (usually automatic)")

    print("\n3. If latency is similar but one provider is faster:")
    print("   - Difference is in their WebDriver proxy implementation")
    print("   - Some providers batch/optimize commands server-side")
    print("   - Check if provider supports HTTP/2 or persistent connections")


if __name__ == "__main__":
    main()
