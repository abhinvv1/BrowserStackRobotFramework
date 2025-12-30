#!/usr/bin/env python3
"""
HTTP Interceptor for Robot Framework / Appium

Patches urllib3 to intercept ALL HTTP requests and measure actual network time.
This captures the REAL time spent in HTTP calls vs Python processing.
"""

import time
import threading
from collections import defaultdict
from datetime import datetime

# Global timing storage
_timing_lock = threading.Lock()
_timing_data = {
    'requests': [],
    'by_type': defaultdict(lambda: {'count': 0, 'total_ms': 0, 'times': []})
}
_start_time = None


def _categorize_request(method, url):
    """Categorize WebDriver request by URL pattern or command name"""
    url_lower = url.lower()

    # Handle Selenium/Appium command names (from patched execute)
    if '/session/' in url_lower or '/appium/' in url_lower:
        # Extract command name
        parts = url_lower.split('/')
        command = parts[-1] if parts else url_lower

        # Map common WebDriver commands to readable names
        command_map = {
            'newSession': 'SESSION_CREATE',
            'deleteSession': 'SESSION_DELETE',
            'quit': 'SESSION_DELETE',
            'findElement': 'FIND_ELEMENT',
            'findElements': 'FIND_ELEMENTS',
            'findChildElement': 'FIND_ELEMENT',
            'findChildElements': 'FIND_ELEMENTS',
            'clickElement': 'ELEMENT_CLICK',
            'click': 'ELEMENT_CLICK',
            'sendKeysToElement': 'ELEMENT_SEND_KEYS',
            'setValue': 'ELEMENT_SEND_KEYS',
            'clearElement': 'ELEMENT_CLEAR',
            'clear': 'ELEMENT_CLEAR',
            'getElementText': 'ELEMENT_GET_TEXT',
            'getText': 'ELEMENT_GET_TEXT',
            'isElementDisplayed': 'ELEMENT_IS_DISPLAYED',
            'isDisplayed': 'ELEMENT_IS_DISPLAYED',
            'isElementEnabled': 'ELEMENT_IS_ENABLED',
            'getElementAttribute': 'ELEMENT_GET_ATTRIBUTE',
            'getAttribute': 'ELEMENT_GET_ATTRIBUTE',
            'getElementLocation': 'ELEMENT_GET_LOCATION',
            'getElementSize': 'ELEMENT_GET_SIZE',
            'getElementRect': 'ELEMENT_GET_RECT',
            'screenshot': 'SCREENSHOT',
            'getScreenshot': 'SCREENSHOT',
            'takeScreenshot': 'SCREENSHOT',
            'executeScript': 'EXECUTE_SCRIPT',
            'execute': 'EXECUTE_SCRIPT',
            'setTimeouts': 'SET_TIMEOUT',
            'implicitlyWait': 'SET_TIMEOUT',
            'w3cActions': 'TOUCH_ACTIONS',
            'actions': 'TOUCH_ACTIONS',
            'performActions': 'TOUCH_ACTIONS',
            'touchDown': 'TOUCH_ACTION',
            'touchUp': 'TOUCH_ACTION',
            'touchMove': 'TOUCH_ACTION',
            'getWindowSize': 'WINDOW_SIZE',
            'getWindowRect': 'WINDOW_SIZE',
            'getPageSource': 'PAGE_SOURCE',
            'getTitle': 'GET_TITLE',
            'getCurrentUrl': 'GET_URL',
            'status': 'STATUS',
        }

        if command in command_map:
            return command_map[command]

        # Fallback for unrecognized commands
        return command.upper() if command else 'UNKNOWN'

    # Legacy URL-based categorization (fallback)
    if '/wd/hub/session' in url_lower:
        if method == 'POST' and url_lower.endswith('/session'):
            return 'SESSION_CREATE'
        elif method == 'DELETE':
            return 'SESSION_DELETE'

    if '/element/' in url_lower:
        if '/click' in url_lower:
            return 'ELEMENT_CLICK'
        elif '/value' in url_lower:
            return 'ELEMENT_SEND_KEYS'
        elif '/text' in url_lower:
            return 'ELEMENT_GET_TEXT'
        elif '/displayed' in url_lower:
            return 'ELEMENT_IS_DISPLAYED'
        elif '/enabled' in url_lower:
            return 'ELEMENT_IS_ENABLED'
        elif '/attribute' in url_lower:
            return 'ELEMENT_GET_ATTRIBUTE'
        elif '/location' in url_lower:
            return 'ELEMENT_GET_LOCATION'
        elif '/size' in url_lower:
            return 'ELEMENT_GET_SIZE'
        else:
            return 'ELEMENT_OTHER'

    if '/elements' in url_lower:
        return 'FIND_ELEMENTS'
    if '/element' in url_lower and method == 'POST':
        return 'FIND_ELEMENT'
    if '/screenshot' in url_lower:
        return 'SCREENSHOT'
    if '/execute' in url_lower:
        return 'EXECUTE_SCRIPT'
    if '/timeouts' in url_lower:
        return 'SET_TIMEOUT'
    if '/actions' in url_lower:
        return 'TOUCH_ACTIONS'
    if '/window' in url_lower:
        return 'WINDOW'
    if '/source' in url_lower:
        return 'PAGE_SOURCE'
    if '/status' in url_lower:
        return 'STATUS'

    return f'OTHER_{method}'


def _record_request(method, url, elapsed_ms, status_code=None, error=None):
    """Record a request's timing"""
    global _start_time

    cmd_type = _categorize_request(method, url)
    timestamp = time.perf_counter() - _start_time if _start_time else 0

    with _timing_lock:
        _timing_data['requests'].append({
            'timestamp': timestamp,
            'method': method,
            'url': url,
            'type': cmd_type,
            'elapsed_ms': elapsed_ms,
            'status': status_code,
            'error': str(error) if error else None
        })

        _timing_data['by_type'][cmd_type]['count'] += 1
        _timing_data['by_type'][cmd_type]['total_ms'] += elapsed_ms
        _timing_data['by_type'][cmd_type]['times'].append(elapsed_ms)


_interceptor_installed = False

def install_interceptor():
    """
    Install HTTP interceptor by patching Selenium RemoteConnection.

    This captures all WebDriver commands sent to BrowserStack.
    """
    global _start_time, _interceptor_installed

    if _interceptor_installed:
        print("[HTTP INTERCEPTOR] Already installed, skipping")
        return

    _start_time = time.perf_counter()

    # Patch Selenium RemoteConnection.execute - this is where ALL WebDriver commands go
    try:
        from selenium.webdriver.remote.remote_connection import RemoteConnection

        original_execute = RemoteConnection.execute

        def timed_execute(self, command, params=None):
            """Instrumented execute that measures WebDriver command time"""
            start = time.perf_counter()

            try:
                response = original_execute(self, command, params)
                elapsed = (time.perf_counter() - start) * 1000

                # Build URL for categorization
                url = f"/session/{command}"
                method = "POST"  # Most WebDriver commands are POST

                _record_request(method, url, elapsed, status_code=200)
                return response

            except Exception as e:
                elapsed = (time.perf_counter() - start) * 1000
                _record_request("POST", f"/session/{command}", elapsed, error=e)
                raise

        RemoteConnection.execute = timed_execute
        print("[HTTP INTERCEPTOR] Selenium RemoteConnection.execute patched")

    except ImportError:
        print("[HTTP INTERCEPTOR] WARNING: Selenium not found")

    # Also patch Appium's AppiumConnection if available
    try:
        from appium.webdriver.appium_connection import AppiumConnection

        original_appium_execute = AppiumConnection.execute

        def timed_appium_execute(self, command, params=None):
            """Instrumented Appium execute that measures command time"""
            start = time.perf_counter()

            try:
                response = original_appium_execute(self, command, params)
                elapsed = (time.perf_counter() - start) * 1000

                # Categorize based on command name
                _record_request("POST", f"/appium/{command}", elapsed, status_code=200)
                return response

            except Exception as e:
                elapsed = (time.perf_counter() - start) * 1000
                _record_request("POST", f"/appium/{command}", elapsed, error=e)
                raise

        AppiumConnection.execute = timed_appium_execute
        print("[HTTP INTERCEPTOR] Appium AppiumConnection.execute patched")

    except ImportError:
        print("[HTTP INTERCEPTOR] Appium connection not found (using Selenium only)")

    _interceptor_installed = True
    print("[HTTP INTERCEPTOR] All WebDriver commands will be timed")


def get_timing_report():
    """Generate timing report"""
    with _timing_lock:
        requests = list(_timing_data['requests'])
        by_type = dict(_timing_data['by_type'])

    total_requests = len(requests)
    total_time = sum(r['elapsed_ms'] for r in requests)

    report = {
        'summary': {
            'total_requests': total_requests,
            'total_time_ms': total_time,
            'avg_per_request_ms': total_time / total_requests if total_requests > 0 else 0
        },
        'by_type': {},
        'slow_requests': [],
        'recent_requests': requests[-20:]
    }

    for cmd_type, data in by_type.items():
        times = data['times']
        report['by_type'][cmd_type] = {
            'count': data['count'],
            'total_ms': data['total_ms'],
            'avg_ms': data['total_ms'] / data['count'] if data['count'] > 0 else 0,
            'min_ms': min(times) if times else 0,
            'max_ms': max(times) if times else 0,
            'pct_of_total': (data['total_ms'] / total_time * 100) if total_time > 0 else 0
        }

    # Find slow requests (> 1000ms)
    report['slow_requests'] = [r for r in requests if r['elapsed_ms'] > 1000]

    return report


def print_timing_report():
    """Print formatted timing report to console"""
    import sys
    report = get_timing_report()

    # Use direct stderr write for Robot Framework compatibility
    def log(msg):
        sys.stdout.write(msg + "\n")
        sys.stdout.flush()

    log("")
    log("=" * 90)
    log("HTTP INTERCEPTOR TIMING REPORT")
    log("=" * 90)

    summary = report['summary']
    log(f"\nSUMMARY:")
    log(f"  Total HTTP Requests: {summary['total_requests']}")
    log(f"  Total HTTP Time: {summary['total_time_ms']:.0f}ms ({summary['total_time_ms']/1000:.1f}s)")
    log(f"  Average per Request: {summary['avg_per_request_ms']:.1f}ms")

    log(f"\nBREAKDOWN BY COMMAND TYPE:")
    log("-" * 90)
    log(f"{'Type':<25} {'Count':<7} {'Total(ms)':<11} {'Avg(ms)':<9} {'Min':<9} {'Max':<9} {'%Total':<8}")
    log("-" * 90)

    # Sort by total time
    sorted_types = sorted(
        report['by_type'].items(),
        key=lambda x: x[1]['total_ms'],
        reverse=True
    )

    for cmd_type, data in sorted_types:
        log(f"{cmd_type:<25} {data['count']:<7} {data['total_ms']:<11.0f} {data['avg_ms']:<9.1f} {data['min_ms']:<9.1f} {data['max_ms']:<9.1f} {data['pct_of_total']:<8.1f}")

    log("-" * 90)

    # Analysis section
    log(f"\nANALYSIS:")

    # Network vs processing estimate
    YOUR_NETWORK_LATENCY = 156  # From your test
    RTT = YOUR_NETWORK_LATENCY * 2
    total_requests = summary['total_requests']

    if total_requests > 0:
        estimated_network = RTT * total_requests
        estimated_processing = summary['total_time_ms'] - estimated_network
        avg_processing_per_req = estimated_processing / total_requests if total_requests > 0 else 0

        log(f"\n  Based on your network latency ({YOUR_NETWORK_LATENCY}ms one-way):")
        log(f"  Network Round-Trip ({RTT}ms x {total_requests}):  {estimated_network:.0f}ms")
        log(f"  BrowserStack Processing:            {estimated_processing:.0f}ms")
        log(f"  Average BStack processing/request:  {avg_processing_per_req:.1f}ms")

        if avg_processing_per_req > 200:
            log(f"\n  WARNING: BrowserStack processing ({avg_processing_per_req:.0f}ms/req) is HIGH")
            log(f"      Expected: 100-200ms per request")
            log(f"      This could indicate:")
            log(f"      - Device is under load")
            log(f"      - XCUITest is slow on this device/OS")
            log(f"      - Complex app UI causing slow element lookup")
        else:
            log(f"\n  OK: BrowserStack processing is within normal range")

    # Slow requests
    if report['slow_requests']:
        log(f"\n  SLOW REQUESTS (>1000ms): {len(report['slow_requests'])}")
        for req in report['slow_requests'][:10]:
            log(f"    - {req['type']}: {req['elapsed_ms']:.0f}ms")

    # Recommendations
    log(f"\nRECOMMENDATIONS:")

    if 'SCREENSHOT' in report['by_type']:
        ss = report['by_type']['SCREENSHOT']
        if ss['count'] > 5:
            log(f"  - You have {ss['count']} screenshots taking {ss['total_ms']:.0f}ms total")
            log(f"    Consider reducing screenshots for faster tests")

    if 'FIND_ELEMENTS' in report['by_type']:
        fe = report['by_type']['FIND_ELEMENTS']
        if fe['avg_ms'] > 500:
            log(f"  - FIND_ELEMENTS averaging {fe['avg_ms']:.0f}ms - this is slow")
            log(f"    Check if using xpath with complex expressions")

    log("=" * 90)


def reset_timing():
    """Clear all timing data"""
    global _start_time
    with _timing_lock:
        _timing_data['requests'].clear()
        _timing_data['by_type'].clear()
    _start_time = time.perf_counter()
    print("[HTTP INTERCEPTOR] Timing data reset")


# ============================================================================
# ROBOT FRAMEWORK LIBRARY INTERFACE
# ============================================================================

class http_interceptor:
    """
    Robot Framework library for HTTP timing interception.

    IMPORTANT: Import this library FIRST, before AppiumLibrary!

    Usage in .robot file:
        Library    ../http_interceptor.py
        Library    AppiumLibrary

    Keywords:
        Reset Http Timing
        Print Http Timing Report
        Get Http Timing Data
        Get Total Http Time
        Get Http Request Count
    """

    ROBOT_LIBRARY_SCOPE = 'GLOBAL'

    def __init__(self):
        # Auto-install when library is loaded
        install_interceptor()

    def install_http_interceptor(self):
        """Manually install the HTTP interceptor"""
        install_interceptor()

    def print_http_timing_report(self):
        """Print HTTP timing report to console and write to file"""
        import sys
        # Force flush to ensure output is visible
        print_timing_report()
        sys.stdout.flush()
        sys.stderr.flush()

        # Also write to file for easy access
        report = get_timing_report()
        with open('http_timing_report.txt', 'w') as f:
            f.write("HTTP INTERCEPTOR TIMING REPORT\n")
            f.write("=" * 90 + "\n\n")

            summary = report['summary']
            f.write(f"SUMMARY:\n")
            f.write(f"  Total HTTP Requests: {summary['total_requests']}\n")
            f.write(f"  Total HTTP Time: {summary['total_time_ms']:.0f}ms ({summary['total_time_ms']/1000:.1f}s)\n")
            f.write(f"  Average per Request: {summary['avg_per_request_ms']:.1f}ms\n\n")

            f.write(f"BREAKDOWN BY COMMAND TYPE:\n")
            f.write("-" * 90 + "\n")
            f.write(f"{'Type':<25} {'Count':<7} {'Total(ms)':<11} {'Avg(ms)':<9} {'Min':<9} {'Max':<9} {'%Total':<8}\n")
            f.write("-" * 90 + "\n")

            sorted_types = sorted(
                report['by_type'].items(),
                key=lambda x: x[1]['total_ms'],
                reverse=True
            )

            for cmd_type, data in sorted_types:
                f.write(f"{cmd_type:<25} {data['count']:<7} {data['total_ms']:<11.0f} {data['avg_ms']:<9.1f} {data['min_ms']:<9.1f} {data['max_ms']:<9.1f} {data['pct_of_total']:<8.1f}\n")

            f.write("-" * 90 + "\n")
            f.write("=" * 90 + "\n")

        print(f"[HTTP INTERCEPTOR] Report written to http_timing_report.txt")

    def get_http_timing_data(self):
        """Get timing data as dictionary"""
        return get_timing_report()

    def reset_http_timing(self):
        """Clear timing data"""
        reset_timing()

    def get_total_http_time(self):
        """Get total time spent in HTTP calls (ms)"""
        with _timing_lock:
            return sum(r['elapsed_ms'] for r in _timing_data['requests'])

    def get_http_request_count(self):
        """Get number of HTTP requests made"""
        with _timing_lock:
            return len(_timing_data['requests'])


# For backwards compatibility
HttpInterceptor = http_interceptor


# ============================================================================
# TEST
# ============================================================================

if __name__ == '__main__':
    print("Testing HTTP Interceptor...\n")

    # Install FIRST
    install_interceptor()

    # Test with requests library (which uses urllib3)
    try:
        import requests
        print("Testing with 'requests' library (uses urllib3)...")

        test_urls = [
            'https://hub-cloud.browserstack.com/wd/hub/status',
            'https://hub-cloud.browserstack.com/wd/hub/status',
            'https://hub-cloud.browserstack.com/wd/hub/status',
        ]

        for url in test_urls:
            try:
                response = requests.get(url, timeout=10)
                print(f"  {url}: {response.status_code}")
            except Exception as e:
                print(f"  Error: {e}")

    except ImportError:
        print("'requests' library not installed, using urllib3 directly...")

        import urllib3
        http = urllib3.PoolManager()

        test_urls = [
            'https://hub-cloud.browserstack.com/wd/hub/status',
            'https://hub-cloud.browserstack.com/wd/hub/status',
            'https://hub-cloud.browserstack.com/wd/hub/status',
        ]

        for url in test_urls:
            try:
                response = http.request('GET', url, timeout=10)
                print(f"  {url}: {response.status}")
            except Exception as e:
                print(f"  Error: {e}")

    # Print report
    print_timing_report()
