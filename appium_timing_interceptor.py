#!/usr/bin/env python3
"""
Appium Timing Interceptor - Deep dive into where time is spent

This module intercepts Appium/Selenium WebDriver HTTP calls to measure:
1. Robot Framework keyword overhead
2. Python/Selenium client processing time
3. Actual HTTP request/response time
4. Network vs server processing time

Usage:
    Import this in your Robot Framework test:
    Library    appium_timing_interceptor.py

    Or run standalone:
    python appium_timing_interceptor.py
"""

import time
import json
import functools
import threading
from datetime import datetime
from collections import defaultdict
import urllib.request
import http.client
import socket

# Global storage for timing data
TIMING_DATA = {
    'requests': [],
    'summary': defaultdict(lambda: {'count': 0, 'total_ms': 0, 'min_ms': float('inf'), 'max_ms': 0}),
    'lock': threading.Lock()
}


class TimingHTTPConnection(http.client.HTTPConnection):
    """Instrumented HTTP connection that measures actual network time"""

    def request(self, method, url, body=None, headers={}, *, encode_chunked=False):
        self._timing_start = time.perf_counter()
        self._timing_method = method
        self._timing_url = url
        self._timing_body_size = len(body) if body else 0
        super().request(method, url, body, headers, encode_chunked=encode_chunked)

    def getresponse(self):
        response = super().getresponse()
        elapsed = (time.perf_counter() - self._timing_start) * 1000

        # Determine command type from URL
        cmd_type = categorize_command(self._timing_url, self._timing_method)

        with TIMING_DATA['lock']:
            TIMING_DATA['requests'].append({
                'timestamp': datetime.now().isoformat(),
                'method': self._timing_method,
                'url': self._timing_url,
                'body_size': self._timing_body_size,
                'response_status': response.status,
                'elapsed_ms': elapsed,
                'cmd_type': cmd_type
            })

            # Update summary
            summary = TIMING_DATA['summary'][cmd_type]
            summary['count'] += 1
            summary['total_ms'] += elapsed
            summary['min_ms'] = min(summary['min_ms'], elapsed)
            summary['max_ms'] = max(summary['max_ms'], elapsed)

        return response


class TimingHTTPSConnection(http.client.HTTPSConnection):
    """Instrumented HTTPS connection that measures actual network time"""

    def request(self, method, url, body=None, headers={}, *, encode_chunked=False):
        self._timing_start = time.perf_counter()
        self._timing_method = method
        self._timing_url = url
        self._timing_body_size = len(body) if body else 0
        super().request(method, url, body, headers, encode_chunked=encode_chunked)

    def getresponse(self):
        response = super().getresponse()
        elapsed = (time.perf_counter() - self._timing_start) * 1000

        # Determine command type from URL
        cmd_type = categorize_command(self._timing_url, self._timing_method)

        with TIMING_DATA['lock']:
            TIMING_DATA['requests'].append({
                'timestamp': datetime.now().isoformat(),
                'method': self._timing_method,
                'url': self._timing_url,
                'body_size': self._timing_body_size,
                'response_status': response.status,
                'elapsed_ms': elapsed,
                'cmd_type': cmd_type
            })

            # Update summary
            summary = TIMING_DATA['summary'][cmd_type]
            summary['count'] += 1
            summary['total_ms'] += elapsed
            summary['min_ms'] = min(summary['min_ms'], elapsed)
            summary['max_ms'] = max(summary['max_ms'], elapsed)

        return response


def categorize_command(url, method):
    """Categorize WebDriver command by URL pattern"""
    if '/session' in url and method == 'POST' and url.endswith('/session'):
        return 'CREATE_SESSION'
    elif '/session' in url and method == 'DELETE':
        return 'DELETE_SESSION'
    elif '/element/' in url and '/click' in url:
        return 'CLICK'
    elif '/element/' in url and '/value' in url:
        return 'INPUT_TEXT'
    elif '/element/' in url and '/text' in url:
        return 'GET_TEXT'
    elif '/element/' in url and '/displayed' in url:
        return 'IS_DISPLAYED'
    elif '/element/' in url and '/attribute' in url:
        return 'GET_ATTRIBUTE'
    elif '/element/' in url and '/location' in url:
        return 'GET_LOCATION'
    elif '/element/' in url and '/size' in url:
        return 'GET_SIZE'
    elif '/elements' in url:
        return 'FIND_ELEMENTS'
    elif '/element' in url and method == 'POST':
        return 'FIND_ELEMENT'
    elif '/screenshot' in url:
        return 'SCREENSHOT'
    elif '/execute' in url:
        return 'EXECUTE_SCRIPT'
    elif '/timeouts' in url:
        return 'SET_TIMEOUT'
    elif '/actions' in url:
        return 'ACTIONS'
    elif '/window' in url:
        return 'WINDOW'
    elif '/source' in url:
        return 'PAGE_SOURCE'
    else:
        return f'OTHER_{method}'


def install_timing_interceptor():
    """
    Monkey-patch http.client to intercept all HTTP/HTTPS connections.
    This captures the actual network time for each WebDriver command.
    """
    http.client.HTTPConnection = TimingHTTPConnection
    http.client.HTTPSConnection = TimingHTTPSConnection
    print("[TIMING INTERCEPTOR] Installed - all HTTP requests will be timed")


def get_timing_summary():
    """Returns a summary of all captured timing data"""
    with TIMING_DATA['lock']:
        summary = dict(TIMING_DATA['summary'])
        requests = list(TIMING_DATA['requests'])

    total_requests = len(requests)
    total_time = sum(r['elapsed_ms'] for r in requests)

    return {
        'total_requests': total_requests,
        'total_time_ms': total_time,
        'by_command': {
            cmd: {
                'count': data['count'],
                'total_ms': data['total_ms'],
                'avg_ms': data['total_ms'] / data['count'] if data['count'] > 0 else 0,
                'min_ms': data['min_ms'] if data['min_ms'] != float('inf') else 0,
                'max_ms': data['max_ms']
            }
            for cmd, data in summary.items()
        },
        'requests': requests[-50:]  # Last 50 requests for detail
    }


def print_timing_report():
    """Prints a detailed timing report to console"""
    summary = get_timing_summary()

    print("\n" + "=" * 80)
    print("APPIUM TIMING INTERCEPTOR REPORT")
    print("=" * 80)
    print(f"Total HTTP Requests: {summary['total_requests']}")
    print(f"Total Network Time: {summary['total_time_ms']:.0f}ms ({summary['total_time_ms']/1000:.1f}s)")
    print()

    print("BY COMMAND TYPE:")
    print("-" * 80)
    print(f"{'Command':<20} {'Count':<8} {'Total(ms)':<12} {'Avg(ms)':<10} {'Min(ms)':<10} {'Max(ms)':<10}")
    print("-" * 80)

    # Sort by total time
    sorted_cmds = sorted(
        summary['by_command'].items(),
        key=lambda x: x[1]['total_ms'],
        reverse=True
    )

    for cmd, data in sorted_cmds:
        print(f"{cmd:<20} {data['count']:<8} {data['total_ms']:<12.0f} {data['avg_ms']:<10.1f} {data['min_ms']:<10.1f} {data['max_ms']:<10.1f}")

    print("-" * 80)
    print()

    # Analysis
    print("ANALYSIS:")
    print("-" * 80)

    if summary['total_requests'] > 0:
        avg_per_request = summary['total_time_ms'] / summary['total_requests']
        print(f"Average time per request: {avg_per_request:.1f}ms")

        # Identify slow commands
        slow_cmds = [
            (cmd, data) for cmd, data in summary['by_command'].items()
            if data['avg_ms'] > 500
        ]
        if slow_cmds:
            print("\nSLOW COMMANDS (avg > 500ms):")
            for cmd, data in sorted(slow_cmds, key=lambda x: x[1]['avg_ms'], reverse=True):
                print(f"  - {cmd}: {data['avg_ms']:.0f}ms avg ({data['count']} calls)")

        # High frequency commands
        high_freq = [
            (cmd, data) for cmd, data in summary['by_command'].items()
            if data['count'] >= 10
        ]
        if high_freq:
            print("\nHIGH FREQUENCY COMMANDS (10+ calls):")
            for cmd, data in sorted(high_freq, key=lambda x: x[1]['count'], reverse=True):
                print(f"  - {cmd}: {data['count']} calls, {data['total_ms']:.0f}ms total")

    print("=" * 80)


def reset_timing_data():
    """Clears all collected timing data"""
    with TIMING_DATA['lock']:
        TIMING_DATA['requests'].clear()
        TIMING_DATA['summary'].clear()


# ============================================================================
# ROBOT FRAMEWORK LIBRARY INTERFACE
# ============================================================================

class AppiumTimingInterceptor:
    """
    Robot Framework library for deep Appium timing analysis.

    Usage in .robot file:
        Library    appium_timing_interceptor.AppiumTimingInterceptor

    Then call:
        Install Timing Interceptor    # At start of test
        Print Timing Report           # At end of test
    """

    ROBOT_LIBRARY_SCOPE = 'GLOBAL'

    def __init__(self):
        self._installed = False

    def install_timing_interceptor(self):
        """Install the HTTP interceptor to capture all Appium requests"""
        if not self._installed:
            install_timing_interceptor()
            self._installed = True
            print("*INFO* Timing interceptor installed")
        return True

    def print_timing_report(self):
        """Print detailed timing report to console"""
        print_timing_report()

    def get_timing_summary(self):
        """Get timing summary as dictionary"""
        return get_timing_summary()

    def reset_timing_data(self):
        """Clear all collected timing data"""
        reset_timing_data()
        print("*INFO* Timing data reset")

    def get_request_count(self):
        """Get total number of HTTP requests made"""
        with TIMING_DATA['lock']:
            return len(TIMING_DATA['requests'])

    def get_total_network_time(self):
        """Get total time spent in network calls (ms)"""
        with TIMING_DATA['lock']:
            return sum(r['elapsed_ms'] for r in TIMING_DATA['requests'])


# ============================================================================
# STANDALONE TEST
# ============================================================================

if __name__ == '__main__':
    print("Testing timing interceptor...")

    # Install interceptor
    install_timing_interceptor()

    # Make some test requests
    import urllib.request

    print("\nMaking test requests to BrowserStack...")

    urls = [
        'https://hub-cloud.browserstack.com/wd/hub/status',
        'https://api.browserstack.com/',
    ]

    for url in urls:
        try:
            start = time.perf_counter()
            req = urllib.request.Request(url)
            with urllib.request.urlopen(req, timeout=10) as response:
                data = response.read()
            elapsed = (time.perf_counter() - start) * 1000
            print(f"  {url}: {elapsed:.0f}ms (urllib measurement)")
        except Exception as e:
            print(f"  {url}: ERROR - {e}")

    # Print report
    print_timing_report()
