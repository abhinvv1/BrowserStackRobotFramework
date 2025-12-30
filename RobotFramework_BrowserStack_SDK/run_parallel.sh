#!/bin/bash
# BrowserStack SDK Parallel Test Runner Wrapper
# Usage: ./run_parallel.sh [number_of_threads]

set -e

# Default number of threads
NUM_THREADS=${1:-10}

echo "=================================================="
echo "BrowserStack SDK Parallel Test Runner"
echo "=================================================="

# Check if virtual environment is activated
if [ -z "$VIRTUAL_ENV" ]; then
    echo ""
    echo "ERROR: Virtual environment not activated!"
    echo "Please run: source venv/bin/activate"
    exit 1
fi

# Verify Python script exists
if [ ! -f "parallel_runner.py" ]; then
    echo ""
    echo "ERROR: parallel_runner.py not found!"
    exit 1
fi

# Update NUM_THREADS in the Python script if argument provided
if [ $# -eq 1 ]; then
    echo "Setting number of threads to: $NUM_THREADS"
    # Use sed to update NUM_THREADS in the Python script
    sed -i.bak "s/^NUM_THREADS = [0-9]\+/NUM_THREADS = $NUM_THREADS/" parallel_runner.py
    rm -f parallel_runner.py.bak
fi

echo ""
echo "Starting parallel test execution with $NUM_THREADS threads..."
echo ""

# Run the parallel test runner
python3 parallel_runner.py

echo ""
echo "=================================================="
echo "Parallel execution complete!"
echo "=================================================="
