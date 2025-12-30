#!/usr/bin/env python3
"""
Deep Timing Library for Robot Framework + Appium

This library provides deep instrumentation to measure:
1. Robot Framework keyword dispatch overhead
2. AppiumLibrary Python processing time
3. Selenium WebDriver client processing time
4. Actual HTTP network time
5. BrowserStack server processing time (calculated)

Install this BEFORE AppiumLibrary in your Robot test to capture everything.
"""

import time
import functools
import threading
import json
import sys
from datetime import datetime
from collections import defaultdict
from io import StringIO

# Try to import and patch selenium
try:
    from selenium.webdriver.remote import remote_connection
    from selenium.webdriver.remote.remote_connection import RemoteConnection
    SELENIUM_AVAILABLE = True
except ImportError:
    SELENIUM_AVAILABLE = False
    print("WARNING: Selenium not found - HTTP timing will be limited")


class DeepTimingCollector:
    """Collects and analyzes timing data from multiple levels"""

    def __init__(self):
        self.lock = threading.Lock()
        self.reset()

    def reset(self):
        with self.lock:
            self.http_requests = []
            self.keyword_timings = []
            self.selenium_commands = []
            self.start_time = time.perf_counter()
            self.summary = {
                'http': defaultdict(lambda: {'count': 0, 'total_ms': 0, 'times': []}),
                'keywords': defaultdict(lambda: {'count': 0, 'total_ms': 0, 'times': []}),
                'selenium': defaultdict(lambda: {'count': 0, 'total_ms': 0, 'times': []})
            }

    def record_http(self, method, url, elapsed_ms, response_status=None):
        """Record an HTTP request timing"""
        cmd_type = self._categorize_url(url, method)
        with self.lock:
            self.http_requests.append({
                'timestamp': time.perf_counter() - self.start_time,
                'method': method,
                'url': url,
                'elapsed_ms': elapsed_ms,
                'status': response_status,
                'type': cmd_type
            })
            self.summary['http'][cmd_type]['count'] += 1
            self.summary['http'][cmd_type]['total_ms'] += elapsed_ms
            self.summary['http'][cmd_type]['times'].append(elapsed_ms)

    def record_keyword(self, name, elapsed_ms, args=None):
        """Record a Robot Framework keyword timing"""
        with self.lock:
            self.keyword_timings.append({
                'timestamp': time.perf_counter() - self.start_time,
                'name': name,
                'elapsed_ms': elapsed_ms,
                'args': str(args)[:100] if args else ''
            })
            self.summary['keywords'][name]['count'] += 1
            self.summary['keywords'][name]['total_ms'] += elapsed_ms
            self.summary['keywords'][name]['times'].append(elapsed_ms)

    def record_selenium(self, command, elapsed_ms, params=None):
        """Record a Selenium command timing"""
        with self.lock:
            self.selenium_commands.append({
                'timestamp': time.perf_counter() - self.start_time,
                'command': command,
                'elapsed_ms': elapsed_ms
            })
            self.summary['selenium'][command]['count'] += 1
            self.summary['selenium'][command]['total_ms'] += elapsed_ms
            self.summary['selenium'][command]['times'].append(elapsed_ms)

    def _categorize_url(self, url, method):
        """Categorize WebDriver command by URL"""
        if '/element/' in url:
            if '/click' in url:
                return 'CLICK'
            elif '/value' in url:
                return 'SEND_KEYS'
            elif '/text' in url:
                return 'GET_TEXT'
            elif '/displayed' in url:
                return 'IS_DISPLAYED'
            elif '/attribute' in url:
                return 'GET_ATTRIBUTE'
            elif '/location' in url:
                return 'GET_LOCATION'
            elif '/size' in url:
                return 'GET_SIZE'
            else:
                return 'ELEMENT_OTHER'
        elif '/elements' in url:
            return 'FIND_ELEMENTS'
        elif '/element' in url and method == 'POST':
            return 'FIND_ELEMENT'
        elif '/screenshot' in url:
            return 'SCREENSHOT'
        elif '/execute' in url:
            return 'EXECUTE_SCRIPT'
        elif '/session' in url:
            if method == 'POST' and url.endswith('/session'):
                return 'CREATE_SESSION'
            elif method == 'DELETE':
                return 'DELETE_SESSION'
            else:
                return 'SESSION_OTHER'
        elif '/timeouts' in url:
            return 'TIMEOUT'
        elif '/actions' in url:
            return 'ACTIONS'
        else:
            return f'OTHER_{method}'

    def get_report(self):
        """Generate comprehensive timing report"""
        with self.lock:
            total_http_time = sum(r['elapsed_ms'] for r in self.http_requests)
            total_keyword_time = sum(r['elapsed_ms'] for r in self.keyword_timings)

            report = {
                'totals': {
                    'http_requests': len(self.http_requests),
                    'http_time_ms': total_http_time,
                    'keywords': len(self.keyword_timings),
                    'keyword_time_ms': total_keyword_time,
                },
                'http_by_type': {},
                'keywords_by_name': {},
                'overhead_analysis': {}
            }

            # HTTP breakdown
            for cmd_type, data in self.summary['http'].items():
                times = data['times']
                report['http_by_type'][cmd_type] = {
                    'count': data['count'],
                    'total_ms': data['total_ms'],
                    'avg_ms': data['total_ms'] / data['count'] if data['count'] > 0 else 0,
                    'min_ms': min(times) if times else 0,
                    'max_ms': max(times) if times else 0
                }

            # Keyword breakdown
            for name, data in self.summary['keywords'].items():
                times = data['times']
                report['keywords_by_name'][name] = {
                    'count': data['count'],
                    'total_ms': data['total_ms'],
                    'avg_ms': data['total_ms'] / data['count'] if data['count'] > 0 else 0,
                    'min_ms': min(times) if times else 0,
                    'max_ms': max(times) if times else 0
                }

            return report


# Global collector instance
COLLECTOR = DeepTimingCollector()


# ============================================================================
# SELENIUM REMOTE CONNECTION PATCHING
# ============================================================================

if SELENIUM_AVAILABLE:
    # Store original execute method
    _original_execute = RemoteConnection.execute

    def _timed_execute(self, command, params=None):
        """Instrumented execute that times HTTP requests"""
        start = time.perf_counter()
        try:
            result = _original_execute(self, command, params)
            elapsed = (time.perf_counter() - start) * 1000

            # Record the timing
            COLLECTOR.record_selenium(command, elapsed, params)

            # Also try to record HTTP-level if we can extract URL
            if hasattr(self, '_url'):
                COLLECTOR.record_http('POST', f"{self._url}/{command}", elapsed)

            return result
        except Exception as e:
            elapsed = (time.perf_counter() - start) * 1000
            COLLECTOR.record_selenium(f"{command}_ERROR", elapsed)
            raise

    def patch_selenium():
        """Patch Selenium's RemoteConnection to add timing"""
        RemoteConnection.execute = _timed_execute
        print("[DEEP TIMING] Selenium RemoteConnection patched")


# ============================================================================
# ROBOT FRAMEWORK LIBRARY
# ============================================================================

class DeepTimingLibrary:
    """
    Robot Framework library for comprehensive timing analysis.

    Usage:
        Library    deep_timing_library.DeepTimingLibrary

    Keywords:
        Start Deep Timing
        Stop Deep Timing
        Print Deep Timing Report
        Get Deep Timing Data
    """

    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    ROBOT_LISTENER_API_VERSION = 2

    def __init__(self):
        self._active = False
        self._keyword_stack = []

    def start_deep_timing(self):
        """Initialize and start deep timing collection"""
        COLLECTOR.reset()

        # Patch Selenium if available
        if SELENIUM_AVAILABLE:
            patch_selenium()

        self._active = True
        print("=" * 70)
        print("[DEEP TIMING] Started - collecting timing data at all levels")
        print("=" * 70)

    def stop_deep_timing(self):
        """Stop timing collection"""
        self._active = False
        print("[DEEP TIMING] Stopped")

    def print_deep_timing_report(self):
        """Print comprehensive timing analysis"""
        report = COLLECTOR.get_report()

        print("\n")
        print("=" * 80)
        print("DEEP TIMING ANALYSIS REPORT")
        print("=" * 80)

        # Totals
        print(f"\nTOTALS:")
        print(f"  HTTP Requests: {report['totals']['http_requests']}")
        print(f"  Total HTTP Time: {report['totals']['http_time_ms']:.0f}ms ({report['totals']['http_time_ms']/1000:.1f}s)")

        # HTTP by type
        print(f"\nHTTP REQUESTS BY TYPE:")
        print("-" * 80)
        print(f"{'Type':<25} {'Count':<8} {'Total(ms)':<12} {'Avg(ms)':<10} {'Min':<10} {'Max':<10}")
        print("-" * 80)

        sorted_http = sorted(
            report['http_by_type'].items(),
            key=lambda x: x[1]['total_ms'],
            reverse=True
        )

        for cmd_type, data in sorted_http:
            print(f"{cmd_type:<25} {data['count']:<8} {data['total_ms']:<12.0f} {data['avg_ms']:<10.1f} {data['min_ms']:<10.1f} {data['max_ms']:<10.1f}")

        print("-" * 80)

        # Analysis
        total_http = report['totals']['http_time_ms']
        total_requests = report['totals']['http_requests']

        if total_requests > 0:
            avg_per_request = total_http / total_requests
            print(f"\nANALYSIS:")
            print(f"  Average per HTTP request: {avg_per_request:.1f}ms")

            # Calculate overhead
            # Assuming ~150ms is pure network latency (from your test)
            NETWORK_LATENCY = 156 * 2  # Round trip
            estimated_network = NETWORK_LATENCY * total_requests
            estimated_bstack = total_http - estimated_network

            print(f"\n  ESTIMATED BREAKDOWN for {total_requests} requests:")
            print(f"    Network latency (~312ms RTT x {total_requests}): {estimated_network:.0f}ms ({estimated_network/1000:.1f}s)")
            print(f"    BrowserStack processing: {estimated_bstack:.0f}ms ({estimated_bstack/1000:.1f}s)")

            # Per-request breakdown
            print(f"\n  PER-REQUEST BREAKDOWN (avg {avg_per_request:.0f}ms):")
            print(f"    Network RTT:           ~312ms (your measured latency)")
            print(f"    BrowserStack/XCUITest: ~{avg_per_request - 312:.0f}ms")

        # Slow requests analysis
        print(f"\nSLOW COMMAND ANALYSIS:")
        for cmd_type, data in sorted_http[:5]:
            if data['avg_ms'] > 400:
                print(f"  {cmd_type}: avg {data['avg_ms']:.0f}ms")
                if data['avg_ms'] > 600:
                    print(f"    ⚠️  This is SLOWER than expected (>600ms)")
                    if 'SCREENSHOT' in cmd_type:
                        print(f"    → Screenshots are expensive due to image transfer")
                    elif 'FIND' in cmd_type:
                        print(f"    → Check implicit wait setting and locator strategy")

        print("=" * 80)

    def get_deep_timing_data(self):
        """Return raw timing data as dictionary"""
        return COLLECTOR.get_report()

    def measure_keyword(self, keyword_name, *args):
        """
        Wrapper to measure a specific keyword's execution time.
        Usage: ${result}=  Measure Keyword  Click Element  ${locator}
        """
        from robot.libraries.BuiltIn import BuiltIn
        builtin = BuiltIn()

        start = time.perf_counter()
        result = builtin.run_keyword(keyword_name, *args)
        elapsed = (time.perf_counter() - start) * 1000

        COLLECTOR.record_keyword(keyword_name, elapsed, args)
        print(f"[TIMING] {keyword_name}: {elapsed:.1f}ms")

        return result

    # Robot Framework Listener methods
    def start_keyword(self, name, attrs):
        """Called when a keyword starts (listener interface)"""
        if self._active:
            self._keyword_stack.append({
                'name': name,
                'start': time.perf_counter()
            })

    def end_keyword(self, name, attrs):
        """Called when a keyword ends (listener interface)"""
        if self._active and self._keyword_stack:
            kw = self._keyword_stack.pop()
            if kw['name'] == name:
                elapsed = (time.perf_counter() - kw['start']) * 1000
                COLLECTOR.record_keyword(name, elapsed)


# ============================================================================
# STANDALONE TEST
# ============================================================================

def test_timing():
    """Test the timing library standalone"""
    print("Testing Deep Timing Library...\n")

    # Initialize
    lib = DeepTimingLibrary()
    lib.start_deep_timing()

    # Simulate some HTTP requests
    import urllib.request
    import ssl

    ctx = ssl.create_default_context()

    urls = [
        ('GET', 'https://hub-cloud.browserstack.com/wd/hub/status'),
    ]

    for method, url in urls:
        try:
            start = time.perf_counter()
            req = urllib.request.Request(url)
            with urllib.request.urlopen(req, timeout=10, context=ctx) as response:
                data = response.read()
            elapsed = (time.perf_counter() - start) * 1000
            COLLECTOR.record_http(method, url, elapsed, response.status)
            print(f"  {method} {url}: {elapsed:.0f}ms")
        except Exception as e:
            print(f"  {method} {url}: ERROR - {e}")

    # Simulate some selenium commands
    COLLECTOR.record_selenium('findElement', 450)
    COLLECTOR.record_selenium('findElement', 380)
    COLLECTOR.record_selenium('click', 520)
    COLLECTOR.record_selenium('findElements', 620)
    COLLECTOR.record_selenium('screenshot', 2100)

    # Print report
    lib.print_deep_timing_report()


if __name__ == '__main__':
    test_timing()
