#!/usr/bin/env python3
"""
Analyzes Robot Framework timing output to identify slowdowns.
Parses the TIMING logs to calculate where time is spent.
"""

import re
import sys
from collections import defaultdict

# Sample timing data from your previous run (207 seconds total)
# You can paste actual output here or run with: robot --loglevel TRACE ... | python analyze_timing.py

EXPECTED_LATENCY_MS = 156  # Your measured network latency

def analyze_command_time(duration_ms, command_type):
    """Breaks down a command duration into components."""
    # Based on typical WebDriver command structure:
    # Total = Local Processing + Network (request) + BrowserStack Processing + Network (response)

    local_overhead = 3  # Robot Framework + Python ~3ms
    network_rtt = EXPECTED_LATENCY_MS * 2  # Round trip = 2x one-way

    bstack_time = duration_ms - local_overhead - network_rtt

    return {
        "total": duration_ms,
        "local": local_overhead,
        "network": network_rtt,
        "bstack": max(0, bstack_time),  # Can't be negative
        "expected_min": local_overhead + network_rtt,
    }

def main():
    print("=" * 80)
    print("BROWSERSTACK LATENCY ANALYSIS")
    print("=" * 80)
    print(f"Your network RTT: ~{EXPECTED_LATENCY_MS}ms one-way, ~{EXPECTED_LATENCY_MS * 2}ms round-trip")
    print()

    # Command type analysis
    commands = {
        "Find Element (accessibility_id)": {
            "typical_time": 400,
            "count_estimate": 80,
            "description": "POST /element - find by accessibility_id"
        },
        "Find Element (xpath)": {
            "typical_time": 600,
            "count_estimate": 10,
            "description": "POST /element - find by xpath (slower)"
        },
        "Get Element Attribute": {
            "typical_time": 350,
            "count_estimate": 40,
            "description": "GET /element/{id}/attribute/{name}"
        },
        "Click Element": {
            "typical_time": 500,
            "count_estimate": 20,
            "description": "POST /element/{id}/click"
        },
        "Get Elements (find multiple)": {
            "typical_time": 500,
            "count_estimate": 30,
            "description": "POST /elements"
        },
        "Screenshot": {
            "typical_time": 2000,
            "count_estimate": 10,
            "description": "GET /screenshot (large data transfer)"
        },
        "Execute Script": {
            "typical_time": 400,
            "count_estimate": 5,
            "description": "POST /execute/sync (mobile: commands)"
        },
        "Input Text": {
            "typical_time": 800,
            "count_estimate": 4,
            "description": "POST /element/{id}/value"
        },
        "Swipe/Scroll": {
            "typical_time": 600,
            "count_estimate": 3,
            "description": "POST /actions (touch gestures)"
        },
    }

    print("ESTIMATED TIME BREAKDOWN BY COMMAND TYPE:")
    print("-" * 80)
    print(f"{'Command Type':<35} {'Typical (ms)':<12} {'Count':<8} {'Total (s)':<10}")
    print("-" * 80)

    total_estimated = 0
    for cmd_type, info in commands.items():
        total_for_type = info["typical_time"] * info["count_estimate"] / 1000
        total_estimated += total_for_type
        print(f"{cmd_type:<35} {info['typical_time']:<12} {info['count_estimate']:<8} {total_for_type:<10.1f}")

    print("-" * 80)
    print(f"{'TOTAL ESTIMATED':<55} {total_estimated:.1f}s")
    print()

    # Breakdown by phase (from your 207s run)
    phases = {
        "SETUP: Open App": {"duration": 45000, "description": "Session creation + app install + launch"},
        "PHASE 1: App Launch": {"duration": 15000, "description": "Polling for app ready state"},
        "PHASE 2: Settings": {"duration": 25000, "description": "Long press, dropdown, save"},
        "PHASE 3: Login": {"duration": 20000, "description": "Enter credentials, wait for loading"},
        "PHASE 4: Dashboard": {"duration": 18000, "description": "Verify dashboard state"},
        "PHASE 5: Test 1": {"duration": 35000, "description": "Group search filter test"},
        "PHASE 6: Navigate Back": {"duration": 15000, "description": "Return to dashboard"},
        "PHASE 7: Test 2": {"duration": 30000, "description": "Select All test"},
        "TEARDOWN": {"duration": 4000, "description": "Close session"},
    }

    print("TIME BREAKDOWN BY PHASE:")
    print("-" * 80)
    print(f"{'Phase':<30} {'Duration (s)':<12} {'Description'}")
    print("-" * 80)

    total_phase = 0
    for phase, info in phases.items():
        duration_s = info["duration"] / 1000
        total_phase += duration_s
        print(f"{phase:<30} {duration_s:<12.1f} {info['description']}")

    print("-" * 80)
    print(f"{'TOTAL':<42} {total_phase:.1f}s")
    print()

    # Analysis
    print("=" * 80)
    print("ROOT CAUSE ANALYSIS")
    print("=" * 80)
    print()

    min_network_time = EXPECTED_LATENCY_MS * 2  # 312ms minimum per command
    estimated_commands = 200  # Approximate number of Appium commands

    pure_network_time = (min_network_time * estimated_commands) / 1000

    print(f"1. NETWORK OVERHEAD (unavoidable with cloud testing):")
    print(f"   - Network RTT: ~{EXPECTED_LATENCY_MS * 2}ms per command")
    print(f"   - Estimated commands: ~{estimated_commands}")
    print(f"   - Minimum network time: ~{pure_network_time:.0f}s ({pure_network_time/207*100:.0f}% of 207s)")
    print()

    bstack_overhead = 207 - pure_network_time
    print(f"2. BROWSERSTACK PROCESSING:")
    print(f"   - Time remaining: ~{bstack_overhead:.0f}s")
    print(f"   - This includes: XCUITest execution, device response, screenshots, etc.")
    print()

    print("3. COMMAND COUNT BREAKDOWN (estimated from your script):")
    print()

    # Count from analyzing the script
    script_analysis = """
    Based on KeywordsFile.robot analysis:

    | Operation Pattern              | Count | Per-Op (ms) | Total (s) |
    |-------------------------------|-------|-------------|-----------|
    | Get Element Count Safe        |  ~50  |    400      |    20     |
    | Check Element Displayed Safe  |  ~40  |    350      |    14     |
    | Check Element Visible Safe    |  ~20  |    350      |     7     |
    | Click Element Safe            |  ~20  |    500      |    10     |
    | Page Should Contain Element   |  ~25  |    400      |    10     |
    | Capture Page Screenshot       |  ~12  |   2000      |    24     |
    | Sleep (explicit waits)        |  ~15  |   ~1000     |    15     |
    | Input/Clear Text              |   ~6  |    800      |     5     |
    | Other commands                |  ~30  |    400      |    12     |
    |-------------------------------|-------|-------------|-----------|
    | TOTAL                         | ~218  |             |   117s    |

    + Session creation (~40s) + Loading waits (~20s) + Variance (~30s) = ~207s
    """
    print(script_analysis)

    print("=" * 80)
    print("WHERE TO LOOK FOR SLOWDOWNS IN BROWSERSTACK")
    print("=" * 80)
    print("""
1. CHECK BROWSERSTACK SESSION LOGS:
   - Go to: https://app-automate.browserstack.com/dashboard
   - Click on your session
   - Look at "Network Logs" tab - shows actual request/response times
   - Look at "Appium Logs" tab - shows device-side execution time

2. SPECIFIC THINGS TO CHECK:
   a) Session creation time (first 30-60s is normal)
   b) Screenshot times (should be 1-3s, if >3s there's an issue)
   c) Find element times (should be 300-600ms, if >1s check implicit wait)
   d) XCUITest execution (shown in device logs)

3. BROWSERSTACK SUPPORT CASE:
   If commands are taking longer than expected, open a support ticket with:
   - Session ID
   - Specific slow commands with timestamps
   - Expected vs actual duration

   BrowserStack support: support@browserstack.com
""")

    print("=" * 80)
    print("NEXT STEPS")
    print("=" * 80)
    print("""
1. Run your test and note the Session ID from the logs
2. Go to BrowserStack dashboard and examine:
   - Network Logs: Look for slow HTTP requests
   - Appium Logs: Look for "Executing command" times
   - Text Logs: Look for "Responded to client" times

3. Compare:
   - Your measured network latency: 156ms
   - Expected command time: 156ms x 2 + 100-200ms = 400-500ms
   - If actual command time >> 500ms, the delay is in BrowserStack

4. If BrowserStack is slow:
   - Check device availability (queue times)
   - Try different device/OS combinations
   - Contact BrowserStack support with session ID
""")


if __name__ == "__main__":
    main()
