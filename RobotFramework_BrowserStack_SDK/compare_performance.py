#!/usr/bin/env python3
"""
BrowserStack SDK vs Non-SDK Performance Comparison Tool
Runs tests with and without SDK to measure actual overhead.
"""

import subprocess
import time
import sys
import os
from datetime import datetime, timezone

# Configuration
NUM_RUNS = 3  # Number of test runs for each mode
TEST_FILE = "tests/ios/SingleTestiOS.robot"
BROWSERSTACK_CONFIG = "tests/ios/config/browserstack.yml"
OUTPUT_DIR_SDK = "./results/comparison/sdk"
OUTPUT_DIR_NONSDK = "./results/comparison/nonsdk"

# BrowserStack credentials (from environment or config)
BROWSERSTACK_USERNAME = os.getenv('BROWSERSTACK_USERNAME', '')
BROWSERSTACK_ACCESS_KEY = os.getenv('BROWSERSTACK_ACCESS_KEY', '')

# BrowserStack server URL
BROWSERSTACK_URL = f"https://{BROWSERSTACK_USERNAME}:{BROWSERSTACK_ACCESS_KEY}@hub-cloud.browserstack.com/wd/hub"

def run_with_sdk(run_number):
    """Run test with BrowserStack SDK."""
    print(f"\n{'='*60}")
    print(f"SDK Run #{run_number}")
    print('='*60)
    
    start_time = time.time()
    start_utc = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    
    # Set environment
    env = os.environ.copy()
    env['BROWSERSTACK_CONFIG_FILE'] = BROWSERSTACK_CONFIG
    
    # Create output directory
    output_dir = f"{OUTPUT_DIR_SDK}/run_{run_number}"
    os.makedirs(output_dir, exist_ok=True)
    
    # Run with SDK
    cmd = [
        "browserstack-sdk",
        "robot",
        "--outputdir", output_dir,
        TEST_FILE
    ]
    
    print(f"Start: {start_utc}")
    print(f"Command: {' '.join(cmd)}")
    
    result = subprocess.run(cmd, env=env, capture_output=True, text=True)
    
    end_time = time.time()
    end_utc = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    duration = end_time - start_time
    
    print(f"End: {end_utc}")
    print(f"Duration: {duration:.2f} seconds")
    print(f"Status: {'SUCCESS' if result.returncode == 0 else 'FAILED'}")
    
    return {
        'run': run_number,
        'mode': 'SDK',
        'start': start_utc,
        'end': end_utc,
        'duration': duration,
        'status': 'SUCCESS' if result.returncode == 0 else 'FAILED'
    }

def run_without_sdk(run_number):
    """Run test without BrowserStack SDK (direct Appium)."""
    print(f"\n{'='*60}")
    print(f"Non-SDK Run #{run_number}")
    print('='*60)
    
    start_time = time.time()
    start_utc = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    
    # Create output directory
    output_dir = f"{OUTPUT_DIR_NONSDK}/run_{run_number}"
    os.makedirs(output_dir, exist_ok=True)
    
    # Set BrowserStack remote URL as environment variable
    # This requires modifying the test to use direct connection
    env = os.environ.copy()
    env['BROWSERSTACK_REMOTE_URL'] = BROWSERSTACK_URL
    env['BROWSERSTACK_APP'] = 'bs://f335ad0119adac5451656b5723d2103d3e9b53ce'
    
    # Run directly with robot (without SDK)
    cmd = [
        "robot",
        "--outputdir", output_dir,
        "--variable", f"REMOTE_URL:{BROWSERSTACK_URL}",
        "--variable", "USE_SDK:false",
        TEST_FILE
    ]
    
    print(f"Start: {start_utc}")
    print(f"Command: {' '.join(cmd)}")
    print("\nNOTE: This requires your test to support direct Appium connection.")
    print("      If test fails, you may need to create a non-SDK version.")
    
    result = subprocess.run(cmd, env=env, capture_output=True, text=True)
    
    end_time = time.time()
    end_utc = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    duration = end_time - start_time
    
    print(f"End: {end_utc}")
    print(f"Duration: {duration:.2f} seconds")
    print(f"Status: {'SUCCESS' if result.returncode == 0 else 'FAILED'}")
    
    return {
        'run': run_number,
        'mode': 'Non-SDK',
        'start': start_utc,
        'end': end_utc,
        'duration': duration,
        'status': 'SUCCESS' if result.returncode == 0 else 'FAILED'
    }

def calculate_statistics(results, mode):
    """Calculate statistics for a set of results."""
    mode_results = [r for r in results if r['mode'] == mode]
    durations = [r['duration'] for r in mode_results if r['status'] == 'SUCCESS']
    
    if not durations:
        return None
    
    return {
        'mode': mode,
        'count': len(durations),
        'avg': sum(durations) / len(durations),
        'min': min(durations),
        'max': max(durations),
        'total': sum(durations)
    }

def print_comparison_report(results):
    """Print detailed comparison report."""
    print("\n" + "="*80)
    print("PERFORMANCE COMPARISON REPORT")
    print("="*80)
    
    sdk_stats = calculate_statistics(results, 'SDK')
    nonsdk_stats = calculate_statistics(results, 'Non-SDK')
    
    if sdk_stats and nonsdk_stats:
        print("\nSDK Performance:")
        print(f"  Runs:        {sdk_stats['count']}")
        print(f"  Average:     {sdk_stats['avg']:.2f} seconds")
        print(f"  Min:         {sdk_stats['min']:.2f} seconds")
        print(f"  Max:         {sdk_stats['max']:.2f} seconds")
        print(f"  Total:       {sdk_stats['total']:.2f} seconds")
        
        print("\nNon-SDK Performance:")
        print(f"  Runs:        {nonsdk_stats['count']}")
        print(f"  Average:     {nonsdk_stats['avg']:.2f} seconds")
        print(f"  Min:         {nonsdk_stats['min']:.2f} seconds")
        print(f"  Max:         {nonsdk_stats['max']:.2f} seconds")
        print(f"  Total:       {nonsdk_stats['total']:.2f} seconds")
        
        # Calculate overhead
        overhead_seconds = sdk_stats['avg'] - nonsdk_stats['avg']
        overhead_percent = (overhead_seconds / nonsdk_stats['avg']) * 100
        
        print("\n" + "-"*80)
        print("OVERHEAD ANALYSIS:")
        print("-"*80)
        print(f"  Absolute Overhead:    {overhead_seconds:.2f} seconds")
        print(f"  Percentage Overhead:  {overhead_percent:.1f}%")
        
        # Provide recommendation
        print("\n" + "-"*80)
        print("RECOMMENDATION:")
        print("-"*80)
        if overhead_percent < 20:
            print("  ✅ SDK overhead is acceptable (<20%)")
            print("  → Continue using SDK for its benefits")
        elif overhead_percent < 35:
            print("  ⚠️  SDK overhead is moderate (20-35%)")
            print("  → Use SDK if you need Observability/Percy features")
            print("  → Consider removing SDK for performance-critical tests")
        elif overhead_percent < 50:
            print("  ⚠️  SDK overhead is significant (35-50%)")
            print("  → Strongly consider removing SDK")
            print("  → Apply all optimizations in PERFORMANCE_ANALYSIS.md")
        else:
            print("  ❌ SDK overhead is excessive (>50%)")
            print("  → Remove SDK unless absolutely necessary")
            print("  → Check for configuration issues")
    else:
        print("\n⚠️  Insufficient data to generate comparison")
        if not sdk_stats:
            print("  - No successful SDK runs")
        if not nonsdk_stats:
            print("  - No successful Non-SDK runs")
    
    print("\n" + "="*80)
    
    # Print individual run details
    print("\nDetailed Run Results:")
    print("-"*80)
    print(f"{'Run':<6} {'Mode':<12} {'Duration':<15} {'Status':<10}")
    print("-"*80)
    for r in results:
        print(f"{r['run']:<6} {r['mode']:<12} {r['duration']:<15.2f} {r['status']:<10}")
    print("="*80)

def main():
    """Main execution function."""
    print("="*80)
    print("BrowserStack SDK vs Non-SDK Performance Comparison")
    print("="*80)
    print(f"Test file:    {TEST_FILE}")
    print(f"Runs per mode: {NUM_RUNS}")
    print(f"Total tests:   {NUM_RUNS * 2}")
    print("="*80)
    
    # Verify test file exists
    if not os.path.isfile(TEST_FILE):
        print(f"\n❌ ERROR: Test file not found: {TEST_FILE}")
        sys.exit(1)
    
    # Create output directories
    os.makedirs(OUTPUT_DIR_SDK, exist_ok=True)
    os.makedirs(OUTPUT_DIR_NONSDK, exist_ok=True)
    
    results = []
    
    # Run with SDK
    print("\n" + "="*80)
    print("PHASE 1: Running with BrowserStack SDK")
    print("="*80)
    for i in range(1, NUM_RUNS + 1):
        try:
            result = run_with_sdk(i)
            results.append(result)
        except Exception as e:
            print(f"❌ SDK Run #{i} failed with exception: {e}")
        
        # Small delay between runs
        if i < NUM_RUNS:
            print(f"\nWaiting 5 seconds before next run...")
            time.sleep(5)
    
    # Run without SDK
    print("\n" + "="*80)
    print("PHASE 2: Running without BrowserStack SDK (Direct Appium)")
    print("="*80)
    print("\n⚠️  NOTE: Non-SDK runs require proper Appium capabilities setup.")
    print("If tests fail, you may need to modify your test to support both modes.\n")
    
    for i in range(1, NUM_RUNS + 1):
        try:
            result = run_without_sdk(i)
            results.append(result)
        except Exception as e:
            print(f"❌ Non-SDK Run #{i} failed with exception: {e}")
        
        # Small delay between runs
        if i < NUM_RUNS:
            print(f"\nWaiting 5 seconds before next run...")
            time.sleep(5)
    
    # Generate comparison report
    print_comparison_report(results)
    
    print("\n📁 Detailed logs available in:")
    print(f"   SDK:     {OUTPUT_DIR_SDK}")
    print(f"   Non-SDK: {OUTPUT_DIR_NONSDK}")

if __name__ == "__main__":
    main()
