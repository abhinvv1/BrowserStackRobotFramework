#!/usr/bin/env python3
"""
Parallel BrowserStack SDK Robot Framework Test Runner
Runs multiple Robot Framework test sessions in parallel on BrowserStack using threads.
Tracks execution times, session IDs, and logs results to CSV.
"""

import threading
import subprocess
import sys
import os
import csv
import time
import re
from datetime import datetime, timezone

# Configuration
NUM_THREADS = 5  # Change this to run 10-25 threads for load testing
TEST_FILE = "tests/ios/SingleTestiOS.robot"
OUTPUT_BASE_DIR = "./results"
CSV_LOG_FILE = "./results/execution_logs.csv"
BROWSERSTACK_CONFIG = "tests/ios/config/browserstack.yml"

# Thread-safe lock for CSV writing and console output
csv_lock = threading.Lock()
print_lock = threading.Lock()

def safe_print(message):
    """Thread-safe print function."""
    with print_lock:
        print(message)

def extract_session_id(output_text):
    """
    Extract BrowserStack session ID from SDK output.
    
    Args:
        output_text: Combined stdout/stderr from the command
    
    Returns:
        Session ID string or "N/A" if not found
    """
    # Look for session ID patterns in BrowserStack output
    patterns = [
        r'session[_\s](?:id|ID)[:\s]+([a-f0-9-]{36})',
        r'https://app-automate\.browserstack\.com/.*?/([a-f0-9]{40,})',
        r'Session ID:\s*([a-f0-9-]+)',
    ]
    
    for pattern in patterns:
        match = re.search(pattern, output_text, re.IGNORECASE)
        if match:
            return match.group(1)
    
    return "N/A"

def extract_build_id(output_text):
    """
    Extract BrowserStack build ID from SDK output.
    
    Args:
        output_text: Combined stdout/stderr from the command
    
    Returns:
        Build ID string or "N/A" if not found
    """
    # Look for build patterns
    patterns = [
        r'build[_\s](?:id|ID)[:\s]+([a-zA-Z0-9-]+)',
        r'Build:\s*([a-zA-Z0-9\s-]+)',
    ]
    
    for pattern in patterns:
        match = re.search(pattern, output_text, re.IGNORECASE)
        if match:
            return match.group(1).strip()
    
    return "N/A"

def run_browserstack_test(thread_id):
    """
    Run a single BrowserStack SDK Robot Framework test in a thread.
    
    Args:
        thread_id: Unique identifier for this thread
    """
    # Record start time in UTC
    start_time_utc = datetime.now(timezone.utc)
    start_time_str = start_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
    
    # Create separate output directory for each thread to avoid conflicts
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    output_dir = f"{OUTPUT_BASE_DIR}/thread_{thread_id}_{timestamp}"
    
    # Ensure output directory exists
    os.makedirs(output_dir, exist_ok=True)
    
    # Set environment variable for BrowserStack config
    env = os.environ.copy()
    env['BROWSERSTACK_CONFIG_FILE'] = BROWSERSTACK_CONFIG
    
    # Build the browserstack-sdk command
    cmd = [
        "browserstack-sdk",
        "robot",
        "--outputdir", output_dir,
        TEST_FILE
    ]
    
    safe_print(f"[Thread {thread_id}] Starting BrowserStack test at {start_time_str}...")
    
    session_id = "N/A"
    build_id = "N/A"
    
    try:
        # Run the command
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            env=env
        )
        
        # Combine stdout and stderr for parsing
        output_text = result.stdout + "\n" + result.stderr
        
        # Extract BrowserStack session and build IDs
        session_id = extract_session_id(output_text)
        build_id = extract_build_id(output_text)
        
        # Record end time in UTC
        end_time_utc = datetime.now(timezone.utc)
        end_time_str = end_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
        
        # Calculate execution time
        execution_time_seconds = (end_time_utc - start_time_utc).total_seconds()
        execution_time_str = f"{execution_time_seconds:.2f} seconds"
        
        status = "SUCCESS" if result.returncode == 0 else "FAILED"
        
        if result.returncode == 0:
            safe_print(f"[Thread {thread_id}] ✓ Test completed successfully in {execution_time_str} | Session: {session_id}")
        else:
            safe_print(f"[Thread {thread_id}] ✗ Test failed with return code {result.returncode} after {execution_time_str} | Session: {session_id}")
            
        # Print errors for debugging
        if result.returncode != 0 and result.stderr:
            safe_print(f"[Thread {thread_id}] Error output: {result.stderr[:500]}...")
        
        # Write to CSV log file (thread-safe)
        log_data = {
            'execution_number': thread_id,
            'start_time_utc': start_time_str,
            'end_time_utc': end_time_str,
            'execution_time_seconds': round(execution_time_seconds, 2),
            'status': status,
            'return_code': result.returncode,
            'session_id': session_id,
            'build_id': build_id,
            'output_dir': output_dir
        }
        write_to_csv(log_data)
            
    except Exception as e:
        # Record end time even on exception
        end_time_utc = datetime.now(timezone.utc)
        end_time_str = end_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
        execution_time_seconds = (end_time_utc - start_time_utc).total_seconds()
        
        safe_print(f"[Thread {thread_id}] Exception occurred: {str(e)}")
        
        # Log exception to CSV
        log_data = {
            'execution_number': thread_id,
            'start_time_utc': start_time_str,
            'end_time_utc': end_time_str,
            'execution_time_seconds': round(execution_time_seconds, 2),
            'status': 'EXCEPTION',
            'return_code': -1,
            'session_id': session_id,
            'build_id': build_id,
            'output_dir': output_dir
        }
        write_to_csv(log_data)

def write_to_csv(log_data):
    """
    Write execution log data to CSV file in a thread-safe manner.
    
    Args:
        log_data: Dictionary containing execution metrics
    """
    with csv_lock:
        file_exists = os.path.isfile(CSV_LOG_FILE)
        
        with open(CSV_LOG_FILE, 'a', newline='') as csvfile:
            fieldnames = ['execution_number', 'start_time_utc', 'end_time_utc', 
                         'execution_time_seconds', 'status', 'return_code',
                         'session_id', 'build_id', 'output_dir']
            writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
            
            # Write header if file is new
            if not file_exists:
                writer.writeheader()
            
            writer.writerow(log_data)

def print_summary():
    """Print summary statistics from the CSV log file."""
    if not os.path.isfile(CSV_LOG_FILE):
        safe_print("No log file found to generate summary.")
        return
    
    with open(CSV_LOG_FILE, 'r') as csvfile:
        reader = csv.DictReader(csvfile)
        rows = list(reader)
        
        if not rows:
            safe_print("No execution data found.")
            return
        
        total = len(rows)
        success = sum(1 for row in rows if row['status'] == 'SUCCESS')
        failed = sum(1 for row in rows if row['status'] == 'FAILED')
        exceptions = sum(1 for row in rows if row['status'] == 'EXCEPTION')
        
        exec_times = [float(row['execution_time_seconds']) for row in rows if row['execution_time_seconds']]
        avg_time = sum(exec_times) / len(exec_times) if exec_times else 0
        min_time = min(exec_times) if exec_times else 0
        max_time = max(exec_times) if exec_times else 0
        
        print("\n" + "=" * 60)
        print("EXECUTION SUMMARY")
        print("=" * 60)
        print(f"Total Executions:    {total}")
        print(f"Successful:          {success} ({success/total*100:.1f}%)")
        print(f"Failed:              {failed} ({failed/total*100:.1f}%)")
        print(f"Exceptions:          {exceptions} ({exceptions/total*100:.1f}%)")
        print(f"\nExecution Time:")
        print(f"  Average:           {avg_time:.2f} seconds")
        print(f"  Minimum:           {min_time:.2f} seconds")
        print(f"  Maximum:           {max_time:.2f} seconds")
        print("=" * 60)

def main():
    """Main function to spawn and manage threads."""
    print("=" * 60)
    print("BrowserStack SDK Parallel Test Runner")
    print("=" * 60)
    print(f"Number of threads:    {NUM_THREADS}")
    print(f"Test file:            {TEST_FILE}")
    print(f"BrowserStack config:  {BROWSERSTACK_CONFIG}")
    print(f"Output directory:     {OUTPUT_BASE_DIR}")
    print(f"CSV log file:         {CSV_LOG_FILE}")
    print("=" * 60)
    
    # Verify test file exists
    if not os.path.isfile(TEST_FILE):
        print(f"ERROR: Test file not found: {TEST_FILE}")
        sys.exit(1)
    
    # Verify config file exists
    if not os.path.isfile(BROWSERSTACK_CONFIG):
        print(f"ERROR: BrowserStack config not found: {BROWSERSTACK_CONFIG}")
        sys.exit(1)
    
    # Create the base output directory if it doesn't exist
    os.makedirs(OUTPUT_BASE_DIR, exist_ok=True)
    
    # Record overall start time
    overall_start = time.time()
    
    # Create and start threads
    threads = []
    for i in range(NUM_THREADS):
        thread = threading.Thread(target=run_browserstack_test, args=(i+1,))
        threads.append(thread)
        thread.start()
        # Small delay to stagger thread starts
        time.sleep(0.5)
    
    # Wait for all threads to complete
    for thread in threads:
        thread.join()
    
    # Calculate total execution time
    overall_end = time.time()
    total_time = overall_end - overall_start
    
    print("\n" + "=" * 60)
    print(f"All {NUM_THREADS} test sessions completed!")
    print(f"Total wall clock time: {total_time:.2f} seconds ({total_time/60:.2f} minutes)")
    print(f"Execution logs saved to: {CSV_LOG_FILE}")
    print("=" * 60)
    
    # Print summary statistics
    print_summary()
    
    print("\nView detailed results on BrowserStack Dashboard:")
    print("https://app-automate.browserstack.com/dashboard")

if __name__ == "__main__":
    main()
