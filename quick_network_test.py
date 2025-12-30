#!/usr/bin/env python3
"""
Quick network latency test to BrowserStack
Run this WITHOUT starting an Appium session to isolate network issues
"""

import requests
import time
import statistics
from urllib.parse import urlparse

# BrowserStack endpoints to test
ENDPOINTS = {
    "US Hub (default)": "https://hub-cloud.browserstack.com/wd/hub/status",
    "APS Hub (default)": "https://hub-aps.browserstack.com/wd/hub/status",
    "EU Hub": "https://hub-eu.browserstack.com/wd/hub/status",
    "API": "https://api.browserstack.com/automate/plan.json",
}

# Your credentials
USERNAME = ""
ACCESS_KEY = ""


def measure_latency(url, auth=None, iterations=5):
    """Measure average latency to a URL"""
    times = []

    for i in range(iterations):
        start = time.perf_counter()
        try:
            response = requests.get(url, auth=auth, timeout=30)
            end = time.perf_counter()
            latency_ms = (end - start) * 1000
            times.append(latency_ms)
            print(f"  Ping {i+1}: {latency_ms:.1f}ms (status: {response.status_code})")
        except Exception as e:
            print(f"  Ping {i+1}: FAILED - {e}")

    if times:
        return {
            "avg": statistics.mean(times),
            "min": min(times),
            "max": max(times),
            "stdev": statistics.stdev(times) if len(times) > 1 else 0
        }
    return None


def main():
    print("=" * 70)
    print("BROWSERSTACK NETWORK LATENCY TEST")
    print("=" * 70)
    print(f"Testing from your machine to BrowserStack servers...")
    print()

    results = {}

    for name, url in ENDPOINTS.items():
        print(f"\n{name}: {url}")
        print("-" * 50)

        # Use auth for API endpoint
        auth = (USERNAME, ACCESS_KEY) if "api.browserstack.com" in url else None

        result = measure_latency(url, auth=auth)
        if result:
            results[name] = result
            print(f"  Average: {result['avg']:.1f}ms")
            print(f"  Range: {result['min']:.1f}ms - {result['max']:.1f}ms")
            print(f"  Std Dev: {result['stdev']:.1f}ms")

    print("\n" + "=" * 70)
    print("SUMMARY")
    print("=" * 70)

    for name, result in results.items():
        print(f"{name}: {result['avg']:.1f}ms avg")

    print("\n" + "-" * 70)
    print("INTERPRETATION:")
    print("-" * 70)

    us_latency = results.get("US Hub (default)", {}).get("avg", 0)
    eu_latency = results.get("EU Hub", {}).get("avg", 0)

    if us_latency > 0:
        if us_latency < 100:
            print("✓ Network latency is EXCELLENT (<100ms)")
            print("  Issue is likely in BrowserStack processing or test design")
        elif us_latency < 300:
            print("✓ Network latency is GOOD (100-300ms)")
            print("  This is normal for cloud testing")
        elif us_latency < 500:
            print("⚠ Network latency is MODERATE (300-500ms)")
            print("  Consider using EU hub if closer to Europe")
        else:
            print("✗ Network latency is HIGH (>500ms)")
            print("  Your geographic location may be far from BrowserStack servers")
            print("  Each Appium command will take at least this long")

    if eu_latency > 0 and us_latency > 0:
        if eu_latency < us_latency:
            savings = us_latency - eu_latency
            print(f"\n→ EU Hub is {savings:.0f}ms faster for you")
            print("  Consider using: hub-eu.browserstack.com")
        else:
            print(f"\n→ US Hub (default) is optimal for your location")

    print("\n" + "=" * 70)
    print("NEXT STEPS:")
    print("=" * 70)
    print("1. If latency is high: Check your internet connection")
    print("2. If latency is normal but tests are slow: Issue is in test design")
    print("3. Run the full Robot Framework diagnostic for detailed analysis")
    print("=" * 70)


if __name__ == "__main__":
    main()
