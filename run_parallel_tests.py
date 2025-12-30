#!/usr/bin/env python3
"""
Parallel Robot Framework Test Runner
Runs multiple Robot Framework test sessions in parallel using threads.
"""

import threading
import subprocess
import sys
import os
import csv
import time
from datetime import datetime, timezone

# Configuration
NUM_THREADS = 10  # Change this to run 10-25 threads
TEST_FILE = "./Tests/ios/SingleTestiOS.robot"
OUTPUT_BASE_DIR = "./results"
CSV_LOG_FILE = "./results/execution_logs.csv"

# Thread-safe lock for CSV writing
csv_lock = threading.Lock()

def run_robot_test(thread_id):
    """
    Run a single Robot Framework test in a thread.
    
    Args:
        thread_id: Unique identifier for this thread
    """
    # Record start time in UTC
    start_time_utc = datetime.now(timezone.utc)
    start_time_str = start_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
    
    # Create separate output directory for each thread to avoid conflicts
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    output_dir = f"{OUTPUT_BASE_DIR}/thread_{thread_id}_{timestamp}"
    
    # Build the robot command
    cmd = [
        "robot",
        "--variable", "PLATFORM:browserstack",
        "--include", "multiple",
        "Tests/unified/ios/UnifiedTestiOS.robot",
        "--outputdir", output_dir
    ]
    
    print(f"[Thread {thread_id}] Starting test execution at {start_time_str}...")
    
    try:
        # Run the command
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            cwd=os.path.dirname(os.path.abspath(__file__))
        )
        
        # Record end time in UTC
        end_time_utc = datetime.now(timezone.utc)
        end_time_str = end_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
        
        # Calculate execution time
        execution_time_seconds = (end_time_utc - start_time_utc).total_seconds()
        execution_time_str = f"{execution_time_seconds:.2f} seconds"
        
        status = "SUCCESS" if result.returncode == 0 else "FAILED"
        
        if result.returncode == 0:
            print(f"[Thread {thread_id}] ✓ Test completed successfully in {execution_time_str}")
        else:
            print(f"[Thread {thread_id}] ✗ Test failed with return code {result.returncode} after {execution_time_str}")
            
        # Print output if there are errors
        if result.stderr:
            print(f"[Thread {thread_id}] Error output: {result.stderr}")
        
        # Write to CSV log file (thread-safe)
        log_data = {
            'execution_number': thread_id,
            'start_time_utc': start_time_str,
            'end_time_utc': end_time_str,
            'execution_time_seconds': execution_time_seconds,
            'status': status,
            'return_code': result.returncode
        }
        write_to_csv(log_data)
            
    except Exception as e:
        # Record end time even on exception
        end_time_utc = datetime.now(timezone.utc)
        end_time_str = end_time_utc.strftime("%Y-%m-%d %H:%M:%S.%f UTC")
        execution_time_seconds = (end_time_utc - start_time_utc).total_seconds()
        
        print(f"[Thread {thread_id}] Exception occurred: {str(e)}")
        
        # Log exception to CSV
        log_data = {
            'execution_number': thread_id,
            'start_time_utc': start_time_str,
            'end_time_utc': end_time_str,
            'execution_time_seconds': execution_time_seconds,
            'status': 'EXCEPTION',
            'return_code': -1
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
                         'execution_time_seconds', 'status', 'return_code']
            writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
            
            # Write header if file is new
            if not file_exists:
                writer.writeheader()
            
            writer.writerow(log_data)

def main():
    """Main function to spawn and manage threads."""
    print(f"Starting {NUM_THREADS} parallel Robot Framework test sessions...")
    print(f"Test file: {TEST_FILE}")
    print(f"Output directory: {OUTPUT_BASE_DIR}")
    print(f"CSV log file: {CSV_LOG_FILE}")
    print("-" * 60)
    
    # Create the base output directory if it doesn't exist
    os.makedirs(OUTPUT_BASE_DIR, exist_ok=True)
    
    # Create and start threads
    threads = []
    for i in range(NUM_THREADS):
        thread = threading.Thread(target=run_robot_test, args=(i+1,))
        threads.append(thread)
        thread.start()
    
    # Wait for all threads to complete
    for thread in threads:
        thread.join()
    
    print("-" * 60)
    print(f"All {NUM_THREADS} test sessions completed!")
    print(f"Execution logs appended to: {CSV_LOG_FILE}")

if __name__ == "__main__":
    main()
