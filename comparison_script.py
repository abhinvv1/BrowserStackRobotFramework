import csv

def analyze_trace(filename, label):
    commands = []
    with open(filename, 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            commands.append({
                'seq': int(row['Seq']),
                'command': row['Command'],
                'duration_ms': float(row['Duration_ms']),
                'gap_ms': float(row['Gap_from_prev_ms']),
                'params': row['Params']
            })
    return commands

bstack = analyze_trace('/Users/abhinavpandey/Downloads/BrowserStackRobotFramework/detailed_trace.csv', 'BrowserStack')
local = analyze_trace('/Users/abhinavpandey/Downloads/BrowserStackRobotFramework/BrowserStackRobotFramework-local/local_detailed_trace.csv', 'Local')

# Calculate totals
b_total = sum(c['duration_ms'] for c in bstack)
l_total = sum(c['duration_ms'] for c in local)
b_gap = sum(c['gap_ms'] for c in bstack)
l_gap = sum(c['gap_ms'] for c in local)

print("=" * 110)
print("DETAILED BROWSERSTACK vs LOCAL COMPARISON - WHAT TO DEBUG ON BSTACK")
print("=" * 110)

print(f"\n{'METRIC':<45} {'BSTACK':>15} {'LOCAL':>15} {'DIFF':>15} {'OVERHEAD %':>15}")
print("-" * 110)

# Session
b_session = bstack[0]['duration_ms']
l_session = local[0]['duration_ms']
print(f"{'Session Create (newSession)':<45} {b_session:>12.0f}ms {l_session:>12.0f}ms {b_session-l_session:>+12.0f}ms {((b_session/l_session)-1)*100:>+12.0f}%")

# Test time (excluding session)
b_test = b_total - b_session
l_test = l_total - l_session
print(f"{'Test Execution (excl session)':<45} {b_test:>12.0f}ms {l_test:>12.0f}ms {b_test-l_test:>+12.0f}ms {((b_test/l_test)-1)*100:>+12.0f}%")

print(f"{'Total Commands':<45} {len(bstack):>15} {len(local):>15} {len(bstack)-len(local):>+15}")
print(f"{'Total HTTP Time':<45} {b_total:>12.0f}ms {l_total:>12.0f}ms {b_total-l_total:>+12.0f}ms {((b_total/l_total)-1)*100:>+12.0f}%")
print(f"{'Total Gap Time':<45} {b_gap:>12.0f}ms {l_gap:>12.0f}ms {b_gap-l_gap:>+12.0f}ms")

# Group by command type
b_by_cmd = {}
l_by_cmd = {}

for c in bstack:
    cmd = c['command']
    if cmd not in b_by_cmd:
        b_by_cmd[cmd] = {'count': 0, 'total': 0, 'times': []}
    b_by_cmd[cmd]['count'] += 1
    b_by_cmd[cmd]['total'] += c['duration_ms']
    b_by_cmd[cmd]['times'].append(c['duration_ms'])

for c in local:
    cmd = c['command']
    if cmd not in l_by_cmd:
        l_by_cmd[cmd] = {'count': 0, 'total': 0, 'times': []}
    l_by_cmd[cmd]['count'] += 1
    l_by_cmd[cmd]['total'] += c['duration_ms']
    l_by_cmd[cmd]['times'].append(c['duration_ms'])

print("\n" + "=" * 110)
print("COMMAND TYPE BREAKDOWN - SORTED BY OVERHEAD (what's costing BrowserStack the most)")
print("=" * 110)
print(f"\n{'Command':<25} {'BS Count':>8} {'L Count':>8} {'BS Total':>12} {'L Total':>12} {'BS Avg':>10} {'L Avg':>10} {'Overhead':>12}")
print("-" * 110)

# Calculate overhead and sort
overheads = []
for cmd in b_by_cmd:
    bt = b_by_cmd[cmd]['total']
    bc = b_by_cmd[cmd]['count']
    lt = l_by_cmd.get(cmd, {'total': 0, 'count': 1})['total']
    lc = l_by_cmd.get(cmd, {'total': 0, 'count': 1})['count']
    bavg = bt/bc if bc > 0 else 0
    lavg = lt/lc if lc > 0 else 0
    overhead = bt - lt  # Total overhead
    overheads.append((cmd, bc, lc, bt, lt, bavg, lavg, overhead))

# Sort by total overhead (descending)
overheads.sort(key=lambda x: x[7], reverse=True)

for cmd, bc, lc, bt, lt, bavg, lavg, overhead in overheads:
    print(f"{cmd:<25} {bc:>8} {lc:>8} {bt:>10.0f}ms {lt:>10.0f}ms {bavg:>8.0f}ms {lavg:>8.0f}ms {overhead:>+10.0f}ms")

# Calculate per-command latency overhead
print("\n" + "=" * 110)
print("AVERAGE LATENCY PER COMMAND TYPE (how much slower each command is on BrowserStack)")
print("=" * 110)
print(f"\n{'Command':<25} {'BS Avg':>12} {'Local Avg':>12} {'Per-Cmd Overhead':>18} {'Analysis':>40}")
print("-" * 110)

overheads.sort(key=lambda x: x[5] - x[6], reverse=True)  # Sort by per-command overhead

for cmd, bc, lc, bt, lt, bavg, lavg, overhead in overheads:
    if lc == 0:
        continue
    per_cmd_overhead = bavg - lavg
    pct = (bavg/lavg - 1) * 100 if lavg > 0 else 0
    
    if per_cmd_overhead > 100:
        analysis = "*** SIGNIFICANT OVERHEAD ***"
    elif per_cmd_overhead > 50:
        analysis = "Notable overhead"
    elif per_cmd_overhead < -100:
        analysis = "Local is slower"
    else:
        analysis = "~Same"
    
    print(f"{cmd:<25} {bavg:>10.0f}ms {lavg:>10.0f}ms {per_cmd_overhead:>+15.0f}ms ({pct:>+5.0f}%) {analysis:>30}")

# Deep dive into screenshots
print("\n" + "=" * 110)
print("SCREENSHOT DEEP DIVE")
print("=" * 110)

b_screenshots = [c for c in bstack if c['command'] == 'screenshot']
l_screenshots = [c for c in local if c['command'] == 'screenshot']

b_ss_total = sum(c['duration_ms'] for c in b_screenshots)
l_ss_total = sum(c['duration_ms'] for c in l_screenshots)

print(f"\nBrowserStack: {len(b_screenshots)} screenshots, total {b_ss_total:.0f}ms, avg {b_ss_total/len(b_screenshots):.0f}ms")
print(f"Local:        {len(l_screenshots)} screenshots, total {l_ss_total:.0f}ms, avg {l_ss_total/len(l_screenshots):.0f}ms")
print(f"Overhead:     {b_ss_total - l_ss_total:.0f}ms ({((b_ss_total/l_ss_total)-1)*100:.0f}% slower on BStack)")
print(f"\n-> This is {(b_ss_total - l_ss_total) / (b_total - l_total) * 100:.0f}% of total BrowserStack overhead!")

# Deep dive into findElements
print("\n" + "=" * 110)
print("findElements DEEP DIVE")
print("=" * 110)

b_finds = [c for c in bstack if c['command'] == 'findElements']
l_finds = [c for c in local if c['command'] == 'findElements']

b_find_total = sum(c['duration_ms'] for c in b_finds)
l_find_total = sum(c['duration_ms'] for c in l_finds)

print(f"\nBrowserStack: {len(b_finds)} calls, total {b_find_total:.0f}ms, avg {b_find_total/len(b_finds):.0f}ms")
print(f"Local:        {len(l_finds)} calls, total {l_find_total:.0f}ms, avg {l_find_total/len(l_finds):.0f}ms")

# XPath vs accessibility_id breakdown
b_xpath = [c for c in b_finds if 'xpath=' in c['params'].lower()]
l_xpath = [c for c in l_finds if 'xpath=' in c['params'].lower()]
b_accid = [c for c in b_finds if 'accessibility id=' in c['params'].lower()]
l_accid = [c for c in l_finds if 'accessibility id=' in c['params'].lower()]

print(f"\nXPath lookups:")
print(f"  BrowserStack: {len(b_xpath)} calls, avg {sum(c['duration_ms'] for c in b_xpath)/max(len(b_xpath),1):.0f}ms")
print(f"  Local:        {len(l_xpath)} calls, avg {sum(c['duration_ms'] for c in l_xpath)/max(len(l_xpath),1):.0f}ms")

print(f"\nAccessibility ID lookups:")
print(f"  BrowserStack: {len(b_accid)} calls, avg {sum(c['duration_ms'] for c in b_accid)/max(len(b_accid),1):.0f}ms")
print(f"  Local:        {len(l_accid)} calls, avg {sum(c['duration_ms'] for c in l_accid)/max(len(l_accid),1):.0f}ms")

# Click analysis
print("\n" + "=" * 110)
print("clickElement DEEP DIVE")
print("=" * 110)

b_clicks = [c for c in bstack if c['command'] == 'clickElement']
l_clicks = [c for c in local if c['command'] == 'clickElement']

print(f"\nBrowserStack clicks ({len(b_clicks)}):")
for c in sorted(b_clicks, key=lambda x: x['duration_ms'], reverse=True)[:5]:
    print(f"  #{c['seq']:>3}: {c['duration_ms']:>6.0f}ms")

print(f"\nLocal clicks ({len(l_clicks)}):")
for c in sorted(l_clicks, key=lambda x: x['duration_ms'], reverse=True)[:5]:
    print(f"  #{c['seq']:>3}: {c['duration_ms']:>6.0f}ms")

# Summary of what to debug
print("\n" + "=" * 110)
print("ACTIONABLE ITEMS TO DEBUG ON BROWSERSTACK")
print("=" * 110)

total_overhead = b_total - l_total
session_overhead = b_session - l_session
test_overhead = total_overhead - session_overhead

print(f"\nTotal extra time on BrowserStack: {total_overhead/1000:.1f}s")
print(f"\n1. SESSION CREATION OVERHEAD: {session_overhead/1000:.1f}s ({session_overhead/total_overhead*100:.0f}% of overhead)")
print("   -> This is BrowserStack device provisioning. Cannot be reduced much.")
print("   -> SUGGESTION: Check if session caching is available on your plan")

screenshot_overhead = b_ss_total - l_ss_total
print(f"\n2. SCREENSHOT OVERHEAD: {screenshot_overhead/1000:.1f}s ({screenshot_overhead/total_overhead*100:.0f}% of overhead)")
print(f"   -> BrowserStack screenshots avg {b_ss_total/len(b_screenshots):.0f}ms vs local {l_ss_total/len(l_screenshots):.0f}ms")
print("   -> SUGGESTION: Reduce screenshot count if possible, or ask BStack support about slow screenshot transfer")

# Calculate remaining overhead
remaining_overhead = test_overhead - screenshot_overhead
print(f"\n3. REMAINING TEST OVERHEAD: {remaining_overhead/1000:.1f}s ({remaining_overhead/total_overhead*100:.0f}% of overhead)")
print("   This is spread across all commands as network latency (~100-200ms per command RTT)")

# Network latency estimate
num_commands = len(bstack) - 1  # Exclude session
avg_b = (b_total - b_session) / num_commands
avg_l = (l_total - l_session) / (len(local) - 1)
rtt_estimate = avg_b - avg_l

print(f"\n   Average per-command overhead: {rtt_estimate:.0f}ms")
print(f"   This is approximately your network RTT to BrowserStack")
print(f"   Total RTT overhead: ~{rtt_estimate * num_commands / 1000:.1f}s")

print("\n" + "=" * 110)
print("SPECIFIC ISSUES TO RAISE WITH BROWSERSTACK SUPPORT:")
print("=" * 110)

print("""
1. SESSION CREATE TIME: 36.3s vs 3.1s local
   - Ask if there are ways to reduce device provisioning time
   - Ask about session warm-up or device pre-allocation features

2. SCREENSHOT LATENCY: ~400ms avg vs ~180ms local
   - Ask if there are compression options for faster transfer
   - Consider if all screenshots are necessary

3. ELEMENT LOOKUP LATENCY: ~30% slower than local
   - This is mostly network RTT and cannot be avoided
   - Typical for cloud-based testing

4. CLICK OPERATIONS: Some clicks take 2-3s
   - This appears to be app-side UI animation wait time
   - Both local and BStack see similar slow clicks
""")

print("=" * 110)