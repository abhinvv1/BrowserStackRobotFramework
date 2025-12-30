#!/usr/bin/env python3
"""
Comprehensive Platform Comparison: BrowserStack vs LambdaTest
Analyzes trace logs to compare performance metrics across platforms with/without feature flags.

Metrics calculated:
- Average, Median, P50, P90, P95, P99
- Min, Max, Standard Deviation
- Total time, Gap time analysis
- Command-type breakdown
- Flag impact analysis

Usage:
    python platform_comparison.py [--output-dir OUTPUT_DIR]
"""

import csv
import os
import sys
import statistics
from pathlib import Path
from collections import defaultdict
from datetime import datetime
import argparse

# Try to import visualization libraries
try:
    import matplotlib.pyplot as plt
    import matplotlib.patches as mpatches
    HAS_MATPLOTLIB = True
except ImportError:
    HAS_MATPLOTLIB = False
    print("Warning: matplotlib not installed. Visualizations will be skipped.")
    print("Install with: pip install matplotlib")

try:
    import numpy as np
    HAS_NUMPY = True
except ImportError:
    HAS_NUMPY = False
    print("Warning: numpy not installed. Some calculations may be limited.")


# Configuration
TRACE_LOGS_DIR = Path("/Users/abhinavpandey/Downloads/BrowserStackRobotFramework/trace_logs")
OUTPUT_DIR = Path("/Users/abhinavpandey/Downloads/BrowserStackRobotFramework/analysis_output")


def load_csv_file(filepath):
    """Load a single CSV trace file and return list of command dicts."""
    commands = []
    try:
        with open(filepath, 'r') as f:
            reader = csv.DictReader(f)
            for row in reader:
                try:
                    commands.append({
                        'seq': int(row.get('Seq', 0)),
                        'command': row.get('Command', ''),
                        'duration_ms': float(row.get('Duration_ms', 0)),
                        'gap_ms': float(row.get('Gap_from_prev_ms', 0)),
                        'start_ms': float(row.get('Start_ms', 0)),
                        'end_ms': float(row.get('End_ms', 0)),
                        'params': row.get('Params', ''),
                        'status': row.get('Status', 'OK'),
                        'file': str(filepath)
                    })
                except (ValueError, KeyError) as e:
                    continue
    except Exception as e:
        print(f"Error loading {filepath}: {e}")
    return commands


def load_all_traces(base_dir, platform, with_flags):
    """Load all trace CSV files for a platform/flag combination."""
    if with_flags:
        trace_dir = base_dir / platform / "flag_true"
    else:
        trace_dir = base_dir / platform

    all_commands = []
    run_summaries = []

    if not trace_dir.exists():
        print(f"Warning: Directory not found: {trace_dir}")
        return all_commands, run_summaries

    csv_files = list(trace_dir.glob("*.csv"))
    # Filter out flag_true directory when loading non-flag runs
    if not with_flags:
        csv_files = [f for f in csv_files if "flag_true" not in str(f)]

    for csv_file in sorted(csv_files):
        commands = load_csv_file(csv_file)
        if commands:
            all_commands.extend(commands)
            # Create run summary
            total_duration = sum(c['duration_ms'] for c in commands)
            total_gap = sum(c['gap_ms'] for c in commands)
            session_time = commands[0]['duration_ms'] if commands else 0
            test_time = total_duration - session_time

            run_summaries.append({
                'file': csv_file.name,
                'total_duration_ms': total_duration,
                'total_gap_ms': total_gap,
                'session_time_ms': session_time,
                'test_time_ms': test_time,
                'command_count': len(commands)
            })

    return all_commands, run_summaries


def calculate_percentile(data, percentile):
    """Calculate percentile of a list."""
    if not data:
        return 0
    sorted_data = sorted(data)
    index = (len(sorted_data) - 1) * percentile / 100
    lower = int(index)
    upper = lower + 1
    if upper >= len(sorted_data):
        return sorted_data[-1]
    weight = index - lower
    return sorted_data[lower] * (1 - weight) + sorted_data[upper] * weight


def calculate_metrics(durations):
    """Calculate comprehensive metrics for a list of durations."""
    if not durations:
        return {
            'count': 0, 'total': 0, 'avg': 0, 'median': 0,
            'p50': 0, 'p90': 0, 'p95': 0, 'p99': 0,
            'min': 0, 'max': 0, 'std_dev': 0
        }

    return {
        'count': len(durations),
        'total': sum(durations),
        'avg': statistics.mean(durations),
        'median': statistics.median(durations),
        'p50': calculate_percentile(durations, 50),
        'p90': calculate_percentile(durations, 90),
        'p95': calculate_percentile(durations, 95),
        'p99': calculate_percentile(durations, 99),
        'min': min(durations),
        'max': max(durations),
        'std_dev': statistics.stdev(durations) if len(durations) > 1 else 0
    }


def group_by_command(commands):
    """Group commands by command type and return metrics per type."""
    by_command = defaultdict(list)
    for cmd in commands:
        by_command[cmd['command']].append(cmd['duration_ms'])

    metrics = {}
    for cmd_type, durations in by_command.items():
        metrics[cmd_type] = calculate_metrics(durations)

    return metrics


def format_duration(ms):
    """Format duration in ms to readable string."""
    if ms >= 1000:
        return f"{ms/1000:.2f}s"
    return f"{ms:.1f}ms"


def print_separator(char="=", length=120):
    print(char * length)


def print_header(text, char="="):
    print_separator(char)
    print(f" {text}")
    print_separator(char)


def print_metrics_table(metrics, label=""):
    """Print metrics in a formatted table."""
    print(f"\n{'Metric':<20} {'Value':>15}")
    print("-" * 40)
    print(f"{'Count':<20} {metrics['count']:>15}")
    print(f"{'Total':<20} {format_duration(metrics['total']):>15}")
    print(f"{'Average':<20} {format_duration(metrics['avg']):>15}")
    print(f"{'Median (P50)':<20} {format_duration(metrics['median']):>15}")
    print(f"{'P90':<20} {format_duration(metrics['p90']):>15}")
    print(f"{'P95':<20} {format_duration(metrics['p95']):>15}")
    print(f"{'P99':<20} {format_duration(metrics['p99']):>15}")
    print(f"{'Min':<20} {format_duration(metrics['min']):>15}")
    print(f"{'Max':<20} {format_duration(metrics['max']):>15}")
    print(f"{'Std Dev':<20} {format_duration(metrics['std_dev']):>15}")


def compare_platforms(bstack_metrics, lt_metrics, label=""):
    """Compare metrics between two platforms and print diff."""
    print(f"\n{'Metric':<15} {'BrowserStack':>15} {'LambdaTest':>15} {'Diff':>15} {'% Diff':>12} {'Winner':>12}")
    print("-" * 90)

    comparisons = []
    for metric in ['avg', 'median', 'p90', 'p95', 'p99', 'min', 'max']:
        b_val = bstack_metrics.get(metric, 0)
        l_val = lt_metrics.get(metric, 0)
        diff = b_val - l_val
        pct_diff = ((b_val / l_val) - 1) * 100 if l_val > 0 else 0
        winner = "BStack" if b_val < l_val else "LambdaTest" if l_val < b_val else "Tie"

        comparisons.append({
            'metric': metric,
            'bstack': b_val,
            'lambdatest': l_val,
            'diff': diff,
            'pct_diff': pct_diff,
            'winner': winner
        })

        print(f"{metric.upper():<15} {format_duration(b_val):>15} {format_duration(l_val):>15} "
              f"{format_duration(abs(diff)):>15} {pct_diff:>+10.1f}% {winner:>12}")

    return comparisons


def analyze_command_breakdown(bstack_by_cmd, lt_by_cmd):
    """Analyze and compare command-type breakdown between platforms."""
    all_commands = set(bstack_by_cmd.keys()) | set(lt_by_cmd.keys())

    results = []
    for cmd in sorted(all_commands):
        b_metrics = bstack_by_cmd.get(cmd, {'count': 0, 'avg': 0, 'total': 0, 'p90': 0})
        l_metrics = lt_by_cmd.get(cmd, {'count': 0, 'avg': 0, 'total': 0, 'p90': 0})

        avg_diff = b_metrics['avg'] - l_metrics['avg']
        total_diff = b_metrics['total'] - l_metrics['total']

        results.append({
            'command': cmd,
            'bstack_count': b_metrics['count'],
            'lt_count': l_metrics['count'],
            'bstack_avg': b_metrics['avg'],
            'lt_avg': l_metrics['avg'],
            'avg_diff': avg_diff,
            'bstack_total': b_metrics['total'],
            'lt_total': l_metrics['total'],
            'total_diff': total_diff,
            'bstack_p90': b_metrics['p90'],
            'lt_p90': l_metrics['p90'],
            'winner': 'BStack' if b_metrics['avg'] < l_metrics['avg'] else 'LTest'
        })

    return results


def analyze_flag_impact(no_flag_metrics, with_flag_metrics, platform_name):
    """Analyze the impact of enabling feature flags on performance."""
    print(f"\n{'Metric':<15} {'Flags OFF':>15} {'Flags ON':>15} {'Overhead':>15} {'% Overhead':>12}")
    print("-" * 80)

    impact = {}
    for metric in ['avg', 'median', 'p90', 'p95']:
        off_val = no_flag_metrics.get(metric, 0)
        on_val = with_flag_metrics.get(metric, 0)
        overhead = on_val - off_val
        pct = (overhead / off_val) * 100 if off_val > 0 else 0

        impact[metric] = {'off': off_val, 'on': on_val, 'overhead': overhead, 'pct': pct}

        print(f"{metric.upper():<15} {format_duration(off_val):>15} {format_duration(on_val):>15} "
              f"{format_duration(overhead):>15} {pct:>+10.1f}%")

    return impact


def create_visualizations(data, output_dir):
    """Create visualization charts."""
    if not HAS_MATPLOTLIB:
        print("Skipping visualizations - matplotlib not installed")
        return

    output_dir.mkdir(parents=True, exist_ok=True)

    # 1. Session Creation Time Comparison
    fig, ax = plt.subplots(figsize=(12, 6))

    categories = ['BStack\nFlags OFF', 'BStack\nFlags ON', 'LTest\nFlags OFF', 'LTest\nFlags ON']
    session_times = [
        data['bstack_no_flag']['session_avg'],
        data['bstack_flag']['session_avg'],
        data['lt_no_flag']['session_avg'],
        data['lt_flag']['session_avg']
    ]
    colors = ['#4CAF50', '#81C784', '#2196F3', '#64B5F6']

    bars = ax.bar(categories, session_times, color=colors, edgecolor='black', linewidth=1.2)
    ax.set_ylabel('Session Creation Time (ms)', fontsize=12)
    ax.set_title('Session Creation Time Comparison\nBrowserStack vs LambdaTest', fontsize=14, fontweight='bold')
    ax.set_ylim(0, max(session_times) * 1.2)

    for bar, val in zip(bars, session_times):
        ax.text(bar.get_x() + bar.get_width()/2, bar.get_height() + 200,
                f'{val/1000:.1f}s', ha='center', va='bottom', fontsize=10, fontweight='bold')

    plt.tight_layout()
    plt.savefig(output_dir / 'session_creation_comparison.png', dpi=150, bbox_inches='tight')
    plt.close()

    # 2. Command Type Performance Comparison
    fig, ax = plt.subplots(figsize=(14, 8))

    cmd_data = data['command_comparison']
    # Sort by total overhead
    cmd_data_sorted = sorted(cmd_data, key=lambda x: abs(x['total_diff']), reverse=True)[:10]

    commands = [c['command'][:20] for c in cmd_data_sorted]
    bstack_avgs = [c['bstack_avg'] for c in cmd_data_sorted]
    lt_avgs = [c['lt_avg'] for c in cmd_data_sorted]

    x = range(len(commands))
    width = 0.35

    bars1 = ax.bar([i - width/2 for i in x], bstack_avgs, width, label='BrowserStack', color='#4CAF50', edgecolor='black')
    bars2 = ax.bar([i + width/2 for i in x], lt_avgs, width, label='LambdaTest', color='#2196F3', edgecolor='black')

    ax.set_ylabel('Average Duration (ms)', fontsize=12)
    ax.set_title('Top 10 Command Types by Performance Difference\n(Lower is Better)', fontsize=14, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(commands, rotation=45, ha='right', fontsize=9)
    ax.legend(loc='upper right', fontsize=11)
    ax.grid(axis='y', alpha=0.3)

    plt.tight_layout()
    plt.savefig(output_dir / 'command_type_comparison.png', dpi=150, bbox_inches='tight')
    plt.close()

    # 3. P90 Latency Comparison by Command Type
    fig, ax = plt.subplots(figsize=(14, 8))

    cmd_data_p90 = sorted(data['command_comparison'], key=lambda x: max(x['bstack_p90'], x['lt_p90']), reverse=True)[:10]

    commands = [c['command'][:20] for c in cmd_data_p90]
    bstack_p90 = [c['bstack_p90'] for c in cmd_data_p90]
    lt_p90 = [c['lt_p90'] for c in cmd_data_p90]

    x = range(len(commands))

    bars1 = ax.bar([i - width/2 for i in x], bstack_p90, width, label='BrowserStack P90', color='#FF9800', edgecolor='black')
    bars2 = ax.bar([i + width/2 for i in x], lt_p90, width, label='LambdaTest P90', color='#9C27B0', edgecolor='black')

    ax.set_ylabel('P90 Duration (ms)', fontsize=12)
    ax.set_title('P90 Latency Comparison by Command Type\n(Lower is Better)', fontsize=14, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(commands, rotation=45, ha='right', fontsize=9)
    ax.legend(loc='upper right', fontsize=11)
    ax.grid(axis='y', alpha=0.3)

    plt.tight_layout()
    plt.savefig(output_dir / 'p90_latency_comparison.png', dpi=150, bbox_inches='tight')
    plt.close()

    # 4. Flag Impact Comparison
    fig, axes = plt.subplots(1, 2, figsize=(14, 6))

    metrics = ['avg', 'median', 'p90', 'p95']
    metric_labels = ['Average', 'Median', 'P90', 'P95']

    # BrowserStack flag impact
    bstack_off = [data['bstack_no_flag']['overall'][m] for m in metrics]
    bstack_on = [data['bstack_flag']['overall'][m] for m in metrics]

    x = range(len(metrics))
    axes[0].bar([i - 0.2 for i in x], bstack_off, 0.4, label='Flags OFF', color='#4CAF50', edgecolor='black')
    axes[0].bar([i + 0.2 for i in x], bstack_on, 0.4, label='Flags ON', color='#F44336', edgecolor='black')
    axes[0].set_xticks(x)
    axes[0].set_xticklabels(metric_labels)
    axes[0].set_ylabel('Duration (ms)')
    axes[0].set_title('BrowserStack: Flag Impact', fontsize=12, fontweight='bold')
    axes[0].legend()
    axes[0].grid(axis='y', alpha=0.3)

    # LambdaTest flag impact
    lt_off = [data['lt_no_flag']['overall'][m] for m in metrics]
    lt_on = [data['lt_flag']['overall'][m] for m in metrics]

    axes[1].bar([i - 0.2 for i in x], lt_off, 0.4, label='Flags OFF', color='#2196F3', edgecolor='black')
    axes[1].bar([i + 0.2 for i in x], lt_on, 0.4, label='Flags ON', color='#F44336', edgecolor='black')
    axes[1].set_xticks(x)
    axes[1].set_xticklabels(metric_labels)
    axes[1].set_ylabel('Duration (ms)')
    axes[1].set_title('LambdaTest: Flag Impact', fontsize=12, fontweight='bold')
    axes[1].legend()
    axes[1].grid(axis='y', alpha=0.3)

    plt.suptitle('Feature Flag Impact on Performance\n(network logs, interactive debugging, etc.)', fontsize=14, fontweight='bold')
    plt.tight_layout()
    plt.savefig(output_dir / 'flag_impact_comparison.png', dpi=150, bbox_inches='tight')
    plt.close()

    # 5. Overall Test Time Distribution (Box Plot style using bar + error)
    fig, ax = plt.subplots(figsize=(12, 6))

    categories = ['BStack OFF', 'BStack ON', 'LTest OFF', 'LTest ON']
    avgs = [
        data['bstack_no_flag']['test_time_avg'],
        data['bstack_flag']['test_time_avg'],
        data['lt_no_flag']['test_time_avg'],
        data['lt_flag']['test_time_avg']
    ]
    p90s = [
        data['bstack_no_flag']['test_time_p90'],
        data['bstack_flag']['test_time_p90'],
        data['lt_no_flag']['test_time_p90'],
        data['lt_flag']['test_time_p90']
    ]
    mins = [
        data['bstack_no_flag']['test_time_min'],
        data['bstack_flag']['test_time_min'],
        data['lt_no_flag']['test_time_min'],
        data['lt_flag']['test_time_min']
    ]

    x = range(len(categories))
    colors = ['#4CAF50', '#81C784', '#2196F3', '#64B5F6']

    bars = ax.bar(x, avgs, color=colors, edgecolor='black', linewidth=1.2, label='Average')

    # Add P90 markers
    ax.scatter(x, p90s, color='red', s=100, zorder=5, label='P90', marker='^')
    ax.scatter(x, mins, color='green', s=100, zorder=5, label='Min', marker='v')

    ax.set_ylabel('Test Execution Time (ms)', fontsize=12)
    ax.set_title('Test Execution Time Comparison (excluding session creation)', fontsize=14, fontweight='bold')
    ax.set_xticks(x)
    ax.set_xticklabels(categories, fontsize=11)
    ax.legend(loc='upper right')
    ax.grid(axis='y', alpha=0.3)

    for i, (avg, p90) in enumerate(zip(avgs, p90s)):
        ax.text(i, avg + 200, f'Avg: {avg/1000:.1f}s', ha='center', fontsize=9)

    plt.tight_layout()
    plt.savefig(output_dir / 'test_time_distribution.png', dpi=150, bbox_inches='tight')
    plt.close()

    print(f"\nVisualizations saved to: {output_dir}")


def generate_report(data, output_dir):
    """Generate a comprehensive markdown report."""
    output_dir.mkdir(parents=True, exist_ok=True)
    report_path = output_dir / 'platform_comparison_report.md'

    with open(report_path, 'w') as f:
        f.write("# Platform Comparison Report: BrowserStack vs LambdaTest\n\n")
        f.write(f"**Generated:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")

        f.write("## Executive Summary\n\n")
        f.write("This report compares performance metrics between BrowserStack and LambdaTest\n")
        f.write("for iOS mobile app testing, with and without feature flags enabled.\n\n")

        # Key Findings
        f.write("### Key Findings\n\n")

        # Determine overall winner
        bstack_avg = data['bstack_no_flag']['overall']['avg']
        lt_avg = data['lt_no_flag']['overall']['avg']
        winner = "BrowserStack" if bstack_avg < lt_avg else "LambdaTest"
        pct_faster = abs(bstack_avg - lt_avg) / max(bstack_avg, lt_avg) * 100

        f.write(f"- **Overall Winner (Flags OFF):** {winner} is {pct_faster:.1f}% faster on average\n")

        bstack_session = data['bstack_no_flag']['session_avg']
        lt_session = data['lt_no_flag']['session_avg']
        session_winner = "BrowserStack" if bstack_session < lt_session else "LambdaTest"
        f.write(f"- **Session Creation:** {session_winner} is faster ")
        f.write(f"({bstack_session/1000:.1f}s vs {lt_session/1000:.1f}s)\n")

        # Flag impact
        bstack_flag_overhead = (data['bstack_flag']['overall']['avg'] / data['bstack_no_flag']['overall']['avg'] - 1) * 100
        lt_flag_overhead = (data['lt_flag']['overall']['avg'] / data['lt_no_flag']['overall']['avg'] - 1) * 100

        f.write(f"- **Flag Overhead (BrowserStack):** {bstack_flag_overhead:+.1f}%\n")
        f.write(f"- **Flag Overhead (LambdaTest):** {lt_flag_overhead:+.1f}%\n\n")

        # Data Summary
        f.write("## Data Summary\n\n")
        f.write("| Platform | Flags | Runs | Total Commands |\n")
        f.write("|----------|-------|------|----------------|\n")
        f.write(f"| BrowserStack | OFF | {data['bstack_no_flag']['run_count']} | {data['bstack_no_flag']['command_count']} |\n")
        f.write(f"| BrowserStack | ON | {data['bstack_flag']['run_count']} | {data['bstack_flag']['command_count']} |\n")
        f.write(f"| LambdaTest | OFF | {data['lt_no_flag']['run_count']} | {data['lt_no_flag']['command_count']} |\n")
        f.write(f"| LambdaTest | ON | {data['lt_flag']['run_count']} | {data['lt_flag']['command_count']} |\n\n")

        # Overall Metrics Comparison
        f.write("## Overall Performance Metrics\n\n")
        f.write("### Flags OFF Comparison\n\n")
        f.write("| Metric | BrowserStack | LambdaTest | Diff | Winner |\n")
        f.write("|--------|-------------|------------|------|--------|\n")

        for metric in ['avg', 'median', 'p90', 'p95', 'p99']:
            bval = data['bstack_no_flag']['overall'][metric]
            lval = data['lt_no_flag']['overall'][metric]
            diff = bval - lval
            winner = "BStack" if bval < lval else "LTest"
            f.write(f"| {metric.upper()} | {format_duration(bval)} | {format_duration(lval)} | {format_duration(abs(diff))} | {winner} |\n")

        # Session Creation
        f.write("\n### Session Creation Time\n\n")
        f.write("| Platform | Flags OFF | Flags ON | Overhead |\n")
        f.write("|----------|-----------|----------|----------|\n")
        f.write(f"| BrowserStack | {format_duration(data['bstack_no_flag']['session_avg'])} | ")
        f.write(f"{format_duration(data['bstack_flag']['session_avg'])} | ")
        bstack_session_overhead = data['bstack_flag']['session_avg'] - data['bstack_no_flag']['session_avg']
        f.write(f"{format_duration(bstack_session_overhead)} |\n")
        f.write(f"| LambdaTest | {format_duration(data['lt_no_flag']['session_avg'])} | ")
        f.write(f"{format_duration(data['lt_flag']['session_avg'])} | ")
        lt_session_overhead = data['lt_flag']['session_avg'] - data['lt_no_flag']['session_avg']
        f.write(f"{format_duration(lt_session_overhead)} |\n")

        # Command Type Breakdown
        f.write("\n## Command Type Performance Breakdown\n\n")
        f.write("### Top 15 Commands by Total Time Difference\n\n")
        f.write("| Command | BStack Avg | LTest Avg | Diff | BStack P90 | LTest P90 | Winner |\n")
        f.write("|---------|-----------|-----------|------|-----------|-----------|--------|\n")

        cmd_data = sorted(data['command_comparison'], key=lambda x: abs(x['total_diff']), reverse=True)[:15]
        for cmd in cmd_data:
            f.write(f"| {cmd['command'][:25]} | {format_duration(cmd['bstack_avg'])} | ")
            f.write(f"{format_duration(cmd['lt_avg'])} | {format_duration(abs(cmd['avg_diff']))} | ")
            f.write(f"{format_duration(cmd['bstack_p90'])} | {format_duration(cmd['lt_p90'])} | {cmd['winner']} |\n")

        # Flag Impact Analysis
        f.write("\n## Feature Flag Impact Analysis\n\n")
        f.write("Feature flags tested: network logs, interactive debugging, device logs, etc.\n\n")

        f.write("### BrowserStack Flag Impact\n\n")
        f.write("| Metric | Flags OFF | Flags ON | Overhead | % Overhead |\n")
        f.write("|--------|-----------|----------|----------|------------|\n")
        for metric in ['avg', 'median', 'p90', 'p95']:
            off = data['bstack_no_flag']['overall'][metric]
            on = data['bstack_flag']['overall'][metric]
            overhead = on - off
            pct = (overhead / off * 100) if off > 0 else 0
            f.write(f"| {metric.upper()} | {format_duration(off)} | {format_duration(on)} | ")
            f.write(f"{format_duration(overhead)} | {pct:+.1f}% |\n")

        f.write("\n### LambdaTest Flag Impact\n\n")
        f.write("| Metric | Flags OFF | Flags ON | Overhead | % Overhead |\n")
        f.write("|--------|-----------|----------|----------|------------|\n")
        for metric in ['avg', 'median', 'p90', 'p95']:
            off = data['lt_no_flag']['overall'][metric]
            on = data['lt_flag']['overall'][metric]
            overhead = on - off
            pct = (overhead / off * 100) if off > 0 else 0
            f.write(f"| {metric.upper()} | {format_duration(off)} | {format_duration(on)} | ")
            f.write(f"{format_duration(overhead)} | {pct:+.1f}% |\n")

        # Recommendations
        f.write("\n## Recommendations\n\n")

        if bstack_avg < lt_avg:
            f.write("1. **For fastest test execution:** Use BrowserStack with feature flags disabled\n")
        else:
            f.write("1. **For fastest test execution:** Use LambdaTest with feature flags disabled\n")

        if bstack_session < lt_session:
            f.write("2. **For faster session startup:** BrowserStack has faster device provisioning\n")
        else:
            f.write("2. **For faster session startup:** LambdaTest has faster device provisioning\n")

        f.write("3. **Disable feature flags in CI/CD:** Both platforms show measurable overhead with flags enabled\n")
        f.write("4. **Use flags only for debugging:** Enable network logs/interactive debugging only when needed\n")

        f.write("\n## Visualizations\n\n")
        f.write("See the accompanying PNG files for visual comparisons:\n")
        f.write("- `session_creation_comparison.png` - Session startup times\n")
        f.write("- `command_type_comparison.png` - Command-level performance\n")
        f.write("- `p90_latency_comparison.png` - P90 latencies by command\n")
        f.write("- `flag_impact_comparison.png` - Impact of feature flags\n")
        f.write("- `test_time_distribution.png` - Overall test execution times\n")

    print(f"\nReport saved to: {report_path}")
    return report_path


def main():
    parser = argparse.ArgumentParser(description='Compare BrowserStack vs LambdaTest performance')
    parser.add_argument('--output-dir', type=str, default=str(OUTPUT_DIR),
                        help='Output directory for reports and visualizations')
    args = parser.parse_args()

    output_dir = Path(args.output_dir)

    print_header("PLATFORM COMPARISON: BROWSERSTACK vs LAMBDATEST")
    print(f"Trace logs directory: {TRACE_LOGS_DIR}")
    print(f"Output directory: {output_dir}")
    print()

    # Load all trace data
    print("Loading trace data...")

    bstack_no_flag_cmds, bstack_no_flag_runs = load_all_traces(TRACE_LOGS_DIR, "browserstack", with_flags=False)
    bstack_flag_cmds, bstack_flag_runs = load_all_traces(TRACE_LOGS_DIR, "browserstack", with_flags=True)
    lt_no_flag_cmds, lt_no_flag_runs = load_all_traces(TRACE_LOGS_DIR, "lambdatest", with_flags=False)
    lt_flag_cmds, lt_flag_runs = load_all_traces(TRACE_LOGS_DIR, "lambdatest", with_flags=True)

    print(f"\nData loaded:")
    print(f"  BrowserStack (flags OFF): {len(bstack_no_flag_runs)} runs, {len(bstack_no_flag_cmds)} commands")
    print(f"  BrowserStack (flags ON):  {len(bstack_flag_runs)} runs, {len(bstack_flag_cmds)} commands")
    print(f"  LambdaTest (flags OFF):   {len(lt_no_flag_runs)} runs, {len(lt_no_flag_cmds)} commands")
    print(f"  LambdaTest (flags ON):    {len(lt_flag_runs)} runs, {len(lt_flag_cmds)} commands")

    # Calculate overall metrics
    print_header("OVERALL METRICS COMPARISON")

    bstack_no_flag_durations = [c['duration_ms'] for c in bstack_no_flag_cmds]
    bstack_flag_durations = [c['duration_ms'] for c in bstack_flag_cmds]
    lt_no_flag_durations = [c['duration_ms'] for c in lt_no_flag_cmds]
    lt_flag_durations = [c['duration_ms'] for c in lt_flag_cmds]

    bstack_no_flag_metrics = calculate_metrics(bstack_no_flag_durations)
    bstack_flag_metrics = calculate_metrics(bstack_flag_durations)
    lt_no_flag_metrics = calculate_metrics(lt_no_flag_durations)
    lt_flag_metrics = calculate_metrics(lt_flag_durations)

    # Session metrics
    bstack_no_flag_sessions = [c['duration_ms'] for c in bstack_no_flag_cmds if c['command'] == 'newSession']
    bstack_flag_sessions = [c['duration_ms'] for c in bstack_flag_cmds if c['command'] == 'newSession']
    lt_no_flag_sessions = [c['duration_ms'] for c in lt_no_flag_cmds if c['command'] == 'newSession']
    lt_flag_sessions = [c['duration_ms'] for c in lt_flag_cmds if c['command'] == 'newSession']

    # Test time metrics (excluding session)
    bstack_no_flag_test_times = [r['test_time_ms'] for r in bstack_no_flag_runs]
    bstack_flag_test_times = [r['test_time_ms'] for r in bstack_flag_runs]
    lt_no_flag_test_times = [r['test_time_ms'] for r in lt_no_flag_runs]
    lt_flag_test_times = [r['test_time_ms'] for r in lt_flag_runs]

    print("\n--- FLAGS OFF: BrowserStack vs LambdaTest ---")
    compare_platforms(bstack_no_flag_metrics, lt_no_flag_metrics)

    print("\n--- FLAGS ON: BrowserStack vs LambdaTest ---")
    compare_platforms(bstack_flag_metrics, lt_flag_metrics)

    # Session Creation Comparison
    print_header("SESSION CREATION TIME COMPARISON")

    session_metrics = {
        'BrowserStack (OFF)': calculate_metrics(bstack_no_flag_sessions),
        'BrowserStack (ON)': calculate_metrics(bstack_flag_sessions),
        'LambdaTest (OFF)': calculate_metrics(lt_no_flag_sessions),
        'LambdaTest (ON)': calculate_metrics(lt_flag_sessions)
    }

    print(f"\n{'Platform':<25} {'Count':>8} {'Avg':>12} {'Median':>12} {'P90':>12} {'Min':>12} {'Max':>12}")
    print("-" * 95)
    for platform, metrics in session_metrics.items():
        print(f"{platform:<25} {metrics['count']:>8} {format_duration(metrics['avg']):>12} "
              f"{format_duration(metrics['median']):>12} {format_duration(metrics['p90']):>12} "
              f"{format_duration(metrics['min']):>12} {format_duration(metrics['max']):>12}")

    # Command Type Analysis
    print_header("COMMAND TYPE BREAKDOWN (FLAGS OFF)")

    bstack_by_cmd = group_by_command(bstack_no_flag_cmds)
    lt_by_cmd = group_by_command(lt_no_flag_cmds)

    cmd_comparison = analyze_command_breakdown(bstack_by_cmd, lt_by_cmd)

    # Sort by total overhead (absolute difference)
    cmd_sorted = sorted(cmd_comparison, key=lambda x: abs(x['total_diff']), reverse=True)

    print(f"\n{'Command':<25} {'BS Cnt':>8} {'LT Cnt':>8} {'BS Avg':>10} {'LT Avg':>10} {'Diff':>10} {'Winner':>8}")
    print("-" * 95)
    for cmd in cmd_sorted[:20]:  # Top 20
        print(f"{cmd['command'][:24]:<25} {cmd['bstack_count']:>8} {cmd['lt_count']:>8} "
              f"{format_duration(cmd['bstack_avg']):>10} {format_duration(cmd['lt_avg']):>10} "
              f"{format_duration(cmd['avg_diff']):>10} {cmd['winner']:>8}")

    # Flag Impact Analysis
    print_header("FLAG IMPACT ANALYSIS")

    print("\n--- BrowserStack: Flag Impact ---")
    analyze_flag_impact(bstack_no_flag_metrics, bstack_flag_metrics, "BrowserStack")

    print("\n--- LambdaTest: Flag Impact ---")
    analyze_flag_impact(lt_no_flag_metrics, lt_flag_metrics, "LambdaTest")

    # Prepare data for visualizations and report
    viz_data = {
        'bstack_no_flag': {
            'overall': bstack_no_flag_metrics,
            'session_avg': statistics.mean(bstack_no_flag_sessions) if bstack_no_flag_sessions else 0,
            'test_time_avg': statistics.mean(bstack_no_flag_test_times) if bstack_no_flag_test_times else 0,
            'test_time_p90': calculate_percentile(bstack_no_flag_test_times, 90) if bstack_no_flag_test_times else 0,
            'test_time_min': min(bstack_no_flag_test_times) if bstack_no_flag_test_times else 0,
            'run_count': len(bstack_no_flag_runs),
            'command_count': len(bstack_no_flag_cmds)
        },
        'bstack_flag': {
            'overall': bstack_flag_metrics,
            'session_avg': statistics.mean(bstack_flag_sessions) if bstack_flag_sessions else 0,
            'test_time_avg': statistics.mean(bstack_flag_test_times) if bstack_flag_test_times else 0,
            'test_time_p90': calculate_percentile(bstack_flag_test_times, 90) if bstack_flag_test_times else 0,
            'test_time_min': min(bstack_flag_test_times) if bstack_flag_test_times else 0,
            'run_count': len(bstack_flag_runs),
            'command_count': len(bstack_flag_cmds)
        },
        'lt_no_flag': {
            'overall': lt_no_flag_metrics,
            'session_avg': statistics.mean(lt_no_flag_sessions) if lt_no_flag_sessions else 0,
            'test_time_avg': statistics.mean(lt_no_flag_test_times) if lt_no_flag_test_times else 0,
            'test_time_p90': calculate_percentile(lt_no_flag_test_times, 90) if lt_no_flag_test_times else 0,
            'test_time_min': min(lt_no_flag_test_times) if lt_no_flag_test_times else 0,
            'run_count': len(lt_no_flag_runs),
            'command_count': len(lt_no_flag_cmds)
        },
        'lt_flag': {
            'overall': lt_flag_metrics,
            'session_avg': statistics.mean(lt_flag_sessions) if lt_flag_sessions else 0,
            'test_time_avg': statistics.mean(lt_flag_test_times) if lt_flag_test_times else 0,
            'test_time_p90': calculate_percentile(lt_flag_test_times, 90) if lt_flag_test_times else 0,
            'test_time_min': min(lt_flag_test_times) if lt_flag_test_times else 0,
            'run_count': len(lt_flag_runs),
            'command_count': len(lt_flag_cmds)
        },
        'command_comparison': cmd_comparison
    }

    # Generate visualizations
    print_header("GENERATING VISUALIZATIONS")
    create_visualizations(viz_data, output_dir)

    # Generate report
    print_header("GENERATING REPORT")
    generate_report(viz_data, output_dir)

    # Final Summary
    print_header("ANALYSIS COMPLETE")
    print(f"\nOutput files generated in: {output_dir}")
    print("\nFiles created:")
    print("  - platform_comparison_report.md (Detailed markdown report)")
    if HAS_MATPLOTLIB:
        print("  - session_creation_comparison.png")
        print("  - command_type_comparison.png")
        print("  - p90_latency_comparison.png")
        print("  - flag_impact_comparison.png")
        print("  - test_time_distribution.png")

    # Quick summary
    print("\n" + "=" * 80)
    print(" QUICK SUMMARY")
    print("=" * 80)

    bstack_avg_ms = bstack_no_flag_metrics['avg']
    lt_avg_ms = lt_no_flag_metrics['avg']
    overall_winner = "BrowserStack" if bstack_avg_ms < lt_avg_ms else "LambdaTest"
    pct_diff = abs(bstack_avg_ms - lt_avg_ms) / max(bstack_avg_ms, lt_avg_ms) * 100

    print(f"\n  Overall Winner (Flags OFF): {overall_winner} ({pct_diff:.1f}% faster)")

    bstack_session_avg = statistics.mean(bstack_no_flag_sessions) if bstack_no_flag_sessions else 0
    lt_session_avg = statistics.mean(lt_no_flag_sessions) if lt_no_flag_sessions else 0
    session_winner = "BrowserStack" if bstack_session_avg < lt_session_avg else "LambdaTest"

    print(f"  Session Creation Winner: {session_winner}")
    print(f"    - BrowserStack: {bstack_session_avg/1000:.1f}s")
    print(f"    - LambdaTest: {lt_session_avg/1000:.1f}s")

    bstack_overhead = (bstack_flag_metrics['avg'] / bstack_no_flag_metrics['avg'] - 1) * 100 if bstack_no_flag_metrics['avg'] > 0 else 0
    lt_overhead = (lt_flag_metrics['avg'] / lt_no_flag_metrics['avg'] - 1) * 100 if lt_no_flag_metrics['avg'] > 0 else 0

    print(f"\n  Flag Overhead:")
    print(f"    - BrowserStack: {bstack_overhead:+.1f}%")
    print(f"    - LambdaTest: {lt_overhead:+.1f}%")

    print("\n" + "=" * 80)


if __name__ == "__main__":
    main()
