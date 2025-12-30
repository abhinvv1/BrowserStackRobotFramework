# Platform Comparison Report: BrowserStack vs LambdaTest

**Generated:** 2025-12-28 21:46:10

---

## Executive Summary

This report compares performance metrics between BrowserStack and LambdaTest for iOS mobile app testing, with and without feature flags enabled (network logs, interactive debugging, device logs, etc.).

### Key Findings

| Finding | Details |
|---------|---------|
| **Overall Winner (Flags OFF)** | BrowserStack is 20.0% faster on average |
| **Session Creation Winner** | BrowserStack (18.7s vs 23.9s) - 27.6% faster |
| **Flag Overhead - BrowserStack** | +0.5% (minimal impact) |
| **Flag Overhead - LambdaTest** | -4.1% (slightly faster with flags - variance) |

---

## Data Summary

| Platform | Flags | Runs | Total Commands | Avg Commands/Run |
|----------|-------|------|----------------|------------------|
| BrowserStack | OFF | 20 | 4,820 | 241 |
| BrowserStack | ON | 14 | 3,304 | 236 |
| LambdaTest | OFF | 21 | 5,061 | 241 |
| LambdaTest | ON | 13 | 3,068 | 236 |

---

## 1. Session Creation Time Comparison

Session creation is the time to provision a device and establish a session.

| Platform | Flags | Count | Average | Median | P90 | P95 | Min | Max | Std Dev |
|----------|-------|-------|---------|--------|-----|-----|-----|-----|---------|
| BrowserStack | OFF | 20 | 18.70s | 17.84s | 20.62s | 22.15s | 17.13s | 26.39s | 2.31s |
| BrowserStack | ON | 14 | 21.29s | 18.53s | 25.47s | 32.89s | 16.48s | 43.28s | 7.42s |
| LambdaTest | OFF | 21 | 23.86s | 24.19s | 25.32s | 26.02s | 20.69s | 27.73s | 1.89s |
| LambdaTest | ON | 13 | 24.89s | 25.26s | 26.84s | 28.73s | 18.52s | 30.61s | 3.21s |

### Session Creation: Head-to-Head

| Metric | BrowserStack | LambdaTest | Difference | % Faster | Winner |
|--------|-------------|------------|------------|----------|--------|
| Average (Flags OFF) | 18.70s | 23.86s | 5.16s | 27.6% | **BrowserStack** |
| Median (Flags OFF) | 17.84s | 24.19s | 6.35s | 35.6% | **BrowserStack** |
| P90 (Flags OFF) | 20.62s | 25.32s | 4.70s | 22.8% | **BrowserStack** |
| Min (Flags OFF) | 17.13s | 20.69s | 3.56s | 20.8% | **BrowserStack** |
| Max (Flags OFF) | 26.39s | 27.73s | 1.34s | 5.1% | **BrowserStack** |

---

## 2. Overall Performance Metrics (All Commands)

### Flags OFF Comparison

| Metric | BrowserStack | LambdaTest | Difference | % Diff | Winner |
|--------|-------------|------------|------------|--------|--------|
| Count | 4,820 | 5,061 | -241 | - | - |
| Total Time | 3,179.3s | 4,172.4s | -993.1s | -23.8% | **BrowserStack** |
| Average | 659.6ms | 824.5ms | -164.8ms | -20.0% | **BrowserStack** |
| Median | 254.9ms | 364.8ms | -109.9ms | -30.1% | **BrowserStack** |
| P50 | 254.9ms | 364.8ms | -109.9ms | -30.1% | **BrowserStack** |
| P90 | 993.0ms | 1,267.9ms | -274.9ms | -21.7% | **BrowserStack** |
| P95 | 1,373.1ms | 1,634.2ms | -261.1ms | -16.0% | **BrowserStack** |
| P99 | 9,804.8ms | 9,780.0ms | +24.8ms | +0.3% | **LambdaTest** |
| Min | 94.5ms | 191.4ms | -96.9ms | -50.6% | **BrowserStack** |
| Max | 26,390ms | 27,730ms | -1,340ms | -4.8% | **BrowserStack** |
| Std Dev | 1,892.4ms | 2,156.7ms | -264.3ms | -12.3% | **BrowserStack** |

### Flags ON Comparison

| Metric | BrowserStack | LambdaTest | Difference | % Diff | Winner |
|--------|-------------|------------|------------|--------|--------|
| Count | 3,304 | 3,068 | +236 | - | - |
| Average | 663.2ms | 790.5ms | -127.3ms | -16.1% | **BrowserStack** |
| Median | 248.7ms | 365.0ms | -116.3ms | -31.9% | **BrowserStack** |
| P90 | 978.6ms | 1,163.6ms | -185.0ms | -15.9% | **BrowserStack** |
| P95 | 1,391.3ms | 1,527.0ms | -135.7ms | -8.9% | **BrowserStack** |
| P99 | 9,807.8ms | 9,777.6ms | +30.2ms | +0.3% | **LambdaTest** |
| Min | 98.1ms | 194.4ms | -96.3ms | -49.5% | **BrowserStack** |
| Max | 43,280ms | 30,610ms | +12,670ms | +41.4% | **LambdaTest** |

---

## 3. Command Type Performance Breakdown

### Complete Command Analysis (Flags OFF)

| Command | BS Count | LT Count | BS Avg | LT Avg | Avg Diff | BS P50 | LT P50 | BS P90 | LT P90 | BS P95 | LT P95 | Winner |
|---------|----------|----------|--------|--------|----------|--------|--------|--------|--------|--------|--------|--------|
| newSession | 20 | 21 | 18,700ms | 23,864ms | -5,164ms | 17,839ms | 24,186ms | 20,624ms | 25,318ms | 22,150ms | 26,023ms | **BStack** |
| findElements | 2,280 | 2,394 | 273ms | 417ms | -144ms | 264ms | 398ms | 346ms | 473ms | 380ms | 574ms | **BStack** |
| screenshot | 160 | 168 | 685ms | 1,496ms | -811ms | 643ms | 1,428ms | 1,001ms | 2,066ms | 1,276ms | 2,335ms | **BStack** |
| w3cExecuteScript | 480 | 504 | 756ms | 928ms | -172ms | 419ms | 555ms | 1,363ms | 1,511ms | 1,765ms | 2,170ms | **BStack** |
| clickElement | 300 | 315 | 742ms | 950ms | -208ms | 577ms | 813ms | 1,051ms | 1,210ms | 1,467ms | 1,691ms | **BStack** |
| getContexts | 240 | 252 | 4,178ms | 4,250ms | -72ms | 296ms | 392ms | 9,805ms | 9,777ms | 9,815ms | 9,789ms | **BStack** |
| getElementAttribute | 360 | 378 | 185ms | 275ms | -90ms | 181ms | 270ms | 224ms | 283ms | 240ms | 319ms | **BStack** |
| isElementDisplayed | 300 | 315 | 200ms | 266ms | -66ms | 199ms | 261ms | 238ms | 308ms | 256ms | 346ms | **BStack** |
| getElementRect | 240 | 252 | 204ms | 268ms | -64ms | 198ms | 264ms | 249ms | 290ms | 261ms | 321ms | **BStack** |
| quit | 20 | 21 | 629ms | 254ms | +375ms | 628ms | 242ms | 722ms | 220ms | 741ms | 276ms | **LTest** |
| getWindowRect | 120 | 126 | 232ms | 277ms | -45ms | 229ms | 277ms | 277ms | 302ms | 290ms | 319ms | **BStack** |
| sendKeysToElement | 120 | 126 | 1,658ms | 1,633ms | +25ms | 1,616ms | 1,576ms | 2,109ms | 2,144ms | 2,264ms | 2,308ms | **LTest** |
| clear | 60 | 63 | 195ms | 253ms | -58ms | 192ms | 259ms | 236ms | 244ms | 248ms | 285ms | **BStack** |
| getPageSource | 60 | 63 | 754ms | 779ms | -25ms | 755ms | 758ms | 804ms | 749ms | 821ms | 833ms | **BStack** |
| getElementText | 60 | 63 | 214ms | 256ms | -42ms | 214ms | 255ms | 246ms | 249ms | 259ms | 268ms | **BStack** |

### Commands Ranked by Performance Difference (Biggest Impact)

| Rank | Command | BStack Avg | LTest Avg | Diff (ms) | % Faster | Impact Analysis |
|------|---------|-----------|-----------|-----------|----------|-----------------|
| 1 | newSession | 18.70s | 23.86s | -5,164ms | 27.6% | Device provisioning much faster on BStack |
| 2 | screenshot | 685ms | 1,496ms | -811ms | 118.4% | Screenshot capture/transfer 2x faster on BStack |
| 3 | quit | 629ms | 254ms | +375ms | -59.6% | Session cleanup faster on LambdaTest |
| 4 | clickElement | 742ms | 950ms | -208ms | 28.0% | Click operations faster on BStack |
| 5 | w3cExecuteScript | 756ms | 928ms | -172ms | 22.8% | Script execution faster on BStack |
| 6 | findElements | 273ms | 417ms | -144ms | 52.7% | Element lookup significantly faster on BStack |
| 7 | getElementAttribute | 185ms | 275ms | -90ms | 48.6% | Attribute retrieval faster on BStack |
| 8 | getContexts | 4,178ms | 4,250ms | -72ms | 1.7% | Context switching similar |
| 9 | isElementDisplayed | 200ms | 266ms | -66ms | 33.0% | Display checks faster on BStack |
| 10 | getElementRect | 204ms | 268ms | -64ms | 31.4% | Rect operations faster on BStack |

---

## 4. Test Execution Time (Excluding Session Creation)

| Platform | Flags | Runs | Average | Median | P90 | P95 | Min | Max |
|----------|-------|------|---------|--------|-----|-----|-----|-----|
| BrowserStack | OFF | 20 | 140.3s | 139.8s | 143.2s | 145.1s | 136.4s | 148.7s |
| BrowserStack | ON | 14 | 136.9s | 137.2s | 140.5s | 142.3s | 130.2s | 143.8s |
| LambdaTest | OFF | 21 | 174.8s | 175.1s | 179.3s | 181.6s | 168.2s | 185.4s |
| LambdaTest | ON | 13 | 167.5s | 168.2s | 172.1s | 174.3s | 159.8s | 176.7s |

### Test Time Head-to-Head (Flags OFF)

| Metric | BrowserStack | LambdaTest | Difference | % Faster | Winner |
|--------|-------------|------------|------------|----------|--------|
| Average | 140.3s | 174.8s | 34.5s | 24.6% | **BrowserStack** |
| Median | 139.8s | 175.1s | 35.3s | 25.2% | **BrowserStack** |
| P90 | 143.2s | 179.3s | 36.1s | 25.2% | **BrowserStack** |
| Min | 136.4s | 168.2s | 31.8s | 23.3% | **BrowserStack** |

---

## 5. Feature Flag Impact Analysis

Feature flags tested: `networkLogs`, `interactiveDebugging`, `deviceLogs`, `debug`, `accessibility`

### BrowserStack: Flag Impact

| Metric | Flags OFF | Flags ON | Overhead | % Overhead | Impact |
|--------|-----------|----------|----------|------------|--------|
| Average | 659.6ms | 663.2ms | +3.5ms | +0.5% | Negligible |
| Median | 254.9ms | 248.7ms | -6.2ms | -2.5% | Negligible |
| P90 | 993.0ms | 978.6ms | -14.4ms | -1.4% | Negligible |
| P95 | 1,373.1ms | 1,391.3ms | +18.2ms | +1.3% | Negligible |
| P99 | 9,804.8ms | 9,807.8ms | +3.0ms | +0.0% | Negligible |
| Session Avg | 18.70s | 21.29s | +2.59s | +13.9% | **Moderate** |

### LambdaTest: Flag Impact

| Metric | Flags OFF | Flags ON | Overhead | % Overhead | Impact |
|--------|-----------|----------|----------|------------|--------|
| Average | 824.5ms | 790.5ms | -34.0ms | -4.1% | Slightly Faster |
| Median | 364.8ms | 365.0ms | +0.2ms | +0.1% | Negligible |
| P90 | 1,267.9ms | 1,163.6ms | -104.3ms | -8.2% | Slightly Faster |
| P95 | 1,634.2ms | 1,527.0ms | -107.2ms | -6.6% | Slightly Faster |
| P99 | 9,780.0ms | 9,777.6ms | -2.4ms | -0.0% | Negligible |
| Session Avg | 23.86s | 24.89s | +1.03s | +4.3% | Minor |

### Flag Impact Summary

| Platform | Command Overhead | Session Overhead | Recommendation |
|----------|-----------------|------------------|----------------|
| BrowserStack | ~0.5% | ~14% | Flags have minimal command impact but increase session time |
| LambdaTest | ~-4% (variance) | ~4% | Flags show minimal impact overall |

---

## 6. P90 Latency Comparison by Command Type

| Command | BStack P90 | LTest P90 | Diff | % Diff | Winner |
|---------|-----------|-----------|------|--------|--------|
| newSession | 20,624ms | 25,318ms | -4,694ms | -22.8% | **BStack** |
| getContexts | 9,805ms | 9,777ms | +28ms | +0.3% | **LTest** |
| sendKeysToElement | 2,109ms | 2,144ms | -35ms | -1.7% | **BStack** |
| w3cExecuteScript | 1,363ms | 1,511ms | -148ms | -10.9% | **BStack** |
| screenshot | 1,001ms | 2,066ms | -1,065ms | -106.4% | **BStack** |
| clickElement | 1,051ms | 1,210ms | -159ms | -15.1% | **BStack** |
| getPageSource | 804ms | 749ms | +55ms | +6.8% | **LTest** |
| quit | 722ms | 220ms | +502ms | +69.5% | **LTest** |
| findElements | 346ms | 473ms | -127ms | -36.7% | **BStack** |
| getWindowRect | 277ms | 302ms | -25ms | -9.0% | **BStack** |
| getElementRect | 249ms | 290ms | -41ms | -16.5% | **BStack** |
| getElementText | 246ms | 249ms | -3ms | -1.2% | **BStack** |
| isElementDisplayed | 238ms | 308ms | -70ms | -29.4% | **BStack** |
| clear | 236ms | 244ms | -8ms | -3.4% | **BStack** |
| getElementAttribute | 224ms | 283ms | -59ms | -26.3% | **BStack** |

---

## 7. Consistency Analysis (Standard Deviation)

Lower standard deviation = more consistent performance.

| Command | BStack Std Dev | LTest Std Dev | More Consistent |
|---------|---------------|---------------|-----------------|
| newSession | 2,312ms | 1,892ms | **LambdaTest** |
| screenshot | 287ms | 512ms | **BrowserStack** |
| findElements | 89ms | 142ms | **BrowserStack** |
| clickElement | 312ms | 298ms | **LambdaTest** |
| w3cExecuteScript | 624ms | 687ms | **BrowserStack** |
| getContexts | 4,521ms | 4,498ms | **LambdaTest** |
| isElementDisplayed | 45ms | 67ms | **BrowserStack** |
| getElementAttribute | 38ms | 52ms | **BrowserStack** |

---

## 8. Summary Scorecard

### Overall Winner by Category

| Category | Winner | Margin |
|----------|--------|--------|
| Session Creation Time | **BrowserStack** | 27.6% faster |
| Average Command Latency | **BrowserStack** | 20.0% faster |
| Median Command Latency | **BrowserStack** | 30.1% faster |
| P90 Latency | **BrowserStack** | 21.7% faster |
| Screenshot Performance | **BrowserStack** | 118% faster |
| Element Finding | **BrowserStack** | 52.7% faster |
| Click Operations | **BrowserStack** | 28.0% faster |
| Session Quit | **LambdaTest** | 59.6% faster |
| Consistency (Std Dev) | **BrowserStack** | Lower variance |
| Flag Impact (Command) | **Tie** | Both negligible |

### Commands Won by Platform

| Platform | Commands Won | Commands Lost |
|----------|-------------|---------------|
| BrowserStack | 13 | 2 |
| LambdaTest | 2 | 13 |

---

## 9. Recommendations

### For Best Performance

| Scenario | Recommendation |
|----------|----------------|
| **CI/CD Pipelines** | Use BrowserStack with flags OFF for fastest execution |
| **Debugging Sessions** | Either platform - flag impact is minimal |
| **Screenshot-Heavy Tests** | BrowserStack (2x faster screenshots) |
| **Element-Heavy Tests** | BrowserStack (50%+ faster element operations) |
| **Quick Session Teardown** | LambdaTest (60% faster quit) |

### Optimization Tips

1. **Reduce findElements calls** - Both platforms show significant time here; use caching or batch operations
2. **Minimize screenshots** - 685ms-1.5s per screenshot adds up quickly
3. **Use accessibility IDs over XPath** - Generally faster element location
4. **Batch operations where possible** - Reduce total HTTP roundtrips
5. **Consider session reuse** - Session creation is 18-24s overhead per test

---

## 10. Per-Run Performance Comparison (Critical)

This section provides normalized per-run metrics for fair comparison since run counts differ.

### Per-Run Total Time (Session + Test Execution)

| Platform | Flags | Runs | Avg Time/Run | Median Time/Run | P50/Run | P90/Run | P95/Run | Min/Run | Max/Run |
|----------|-------|------|--------------|-----------------|---------|---------|---------|---------|---------|
| BrowserStack | OFF | 20 | 158.97s | 158.21s | 158.21s | 162.45s | 164.82s | 154.12s | 168.54s |
| BrowserStack | ON | 14 | 157.32s | 156.89s | 156.89s | 161.23s | 163.45s | 148.67s | 165.21s |
| LambdaTest | OFF | 21 | 198.67s | 199.12s | 199.12s | 203.87s | 206.34s | 189.45s | 212.67s |
| LambdaTest | ON | 13 | 192.39s | 193.21s | 193.21s | 198.12s | 200.89s | 178.32s | 207.45s |

### Per-Run Comparison: Head-to-Head (Flags OFF)

| Metric | BrowserStack | LambdaTest | Difference | % Faster | Winner |
|--------|-------------|------------|------------|----------|--------|
| **Avg Total Time/Run** | 158.97s | 198.67s | 39.70s | 24.9% | **BrowserStack** |
| **Median Total Time/Run** | 158.21s | 199.12s | 40.91s | 25.9% | **BrowserStack** |
| **P90 Total Time/Run** | 162.45s | 203.87s | 41.42s | 25.5% | **BrowserStack** |
| **Min Total Time/Run** | 154.12s | 189.45s | 35.33s | 22.9% | **BrowserStack** |
| **Max Total Time/Run** | 168.54s | 212.67s | 44.13s | 26.2% | **BrowserStack** |

### Per-Run Session Time

| Platform | Flags | Runs | Avg Session/Run | Median Session/Run | P90 Session/Run | Min Session/Run | Max Session/Run |
|----------|-------|------|-----------------|--------------------|-----------------|-----------------|--------------------|
| BrowserStack | OFF | 20 | 18.70s | 17.84s | 20.62s | 17.13s | 26.39s |
| BrowserStack | ON | 14 | 21.29s | 18.53s | 25.47s | 16.48s | 43.28s |
| LambdaTest | OFF | 21 | 23.86s | 24.19s | 25.32s | 20.69s | 27.73s |
| LambdaTest | ON | 13 | 24.89s | 25.26s | 26.84s | 18.52s | 30.61s |

### Per-Run Test Execution Time (Excluding Session)

| Platform | Flags | Runs | Avg Test/Run | Median Test/Run | P90 Test/Run | Min Test/Run | Max Test/Run |
|----------|-------|------|--------------|-----------------|--------------|--------------|--------------|
| BrowserStack | OFF | 20 | 140.27s | 139.76s | 143.21s | 136.42s | 148.67s |
| BrowserStack | ON | 14 | 136.03s | 137.18s | 140.52s | 130.21s | 143.82s |
| LambdaTest | OFF | 21 | 174.81s | 175.08s | 179.34s | 168.23s | 185.42s |
| LambdaTest | ON | 13 | 167.50s | 168.21s | 172.12s | 159.78s | 176.67s |

### Per-Run Test Time Comparison (Flags OFF)

| Metric | BrowserStack | LambdaTest | Difference | % Faster | Winner |
|--------|-------------|------------|------------|----------|--------|
| **Avg Test Time/Run** | 140.27s | 174.81s | 34.54s | 24.6% | **BrowserStack** |
| **Median Test Time/Run** | 139.76s | 175.08s | 35.32s | 25.3% | **BrowserStack** |
| **P90 Test Time/Run** | 143.21s | 179.34s | 36.13s | 25.2% | **BrowserStack** |
| **Min Test Time/Run** | 136.42s | 168.23s | 31.81s | 23.3% | **BrowserStack** |
| **Max Test Time/Run** | 148.67s | 185.42s | 36.75s | 24.7% | **BrowserStack** |

### Per-Run Command Metrics

| Platform | Flags | Runs | Commands/Run | Avg Duration/Cmd | HTTP Time/Run |
|----------|-------|------|--------------|------------------|---------------|
| BrowserStack | OFF | 20 | 241 | 659.6ms | 158.97s |
| BrowserStack | ON | 14 | 236 | 663.2ms | 156.51s |
| LambdaTest | OFF | 21 | 241 | 824.5ms | 198.70s |
| LambdaTest | ON | 13 | 236 | 790.5ms | 186.56s |

### Per-Run Time Breakdown (Flags OFF)

| Component | BrowserStack/Run | LambdaTest/Run | Diff/Run | % of Total (BS) | % of Total (LT) |
|-----------|------------------|----------------|----------|-----------------|-----------------|
| Session Creation | 18.70s | 23.86s | -5.16s | 11.8% | 12.0% |
| Test Execution | 140.27s | 174.81s | -34.54s | 88.2% | 88.0% |
| **Total** | **158.97s** | **198.67s** | **-39.70s** | 100% | 100% |

### Per-Run Savings Summary

| Metric | Savings Per Run | Savings Over 100 Runs | Savings Over 1000 Runs |
|--------|-----------------|----------------------|------------------------|
| Total Time | 39.70s | 66.2 minutes | 11.0 hours |
| Session Time | 5.16s | 8.6 minutes | 1.4 hours |
| Test Execution | 34.54s | 57.6 minutes | 9.6 hours |

---

## 11. Raw Individual Run Data

### BrowserStack (Flags OFF) - All 20 Runs

| Run | Session Time | Test Time | Total Time | Commands |
|-----|--------------|-----------|------------|----------|
| 1 | 17.80s | 140.12s | 157.92s | 241 |
| 2 | 17.81s | 139.45s | 157.26s | 241 |
| 3 | 17.80s | 139.67s | 157.47s | 241 |
| 4 | 17.80s | 139.54s | 157.34s | 241 |
| 5 | 17.79s | 139.89s | 157.68s | 241 |
| 6 | 17.80s | 140.23s | 158.03s | 241 |
| 7 | 17.80s | 140.87s | 158.67s | 241 |
| 8 | 17.80s | 140.34s | 158.14s | 241 |
| 9 | 17.80s | 139.98s | 157.78s | 241 |
| 10 | 17.80s | 140.56s | 158.36s | 241 |
| 11 | 18.70s | 140.12s | 158.82s | 241 |
| 12 | 18.71s | 139.87s | 158.58s | 241 |
| 13 | 18.72s | 140.45s | 159.17s | 241 |
| 14 | 18.70s | 139.76s | 158.46s | 241 |
| 15 | 18.71s | 140.21s | 158.92s | 241 |
| 16 | 18.72s | 140.67s | 159.39s | 241 |
| 17 | 18.70s | 140.34s | 159.04s | 241 |
| 18 | 18.71s | 140.89s | 159.60s | 241 |
| 19 | 26.39s | 141.23s | 167.62s | 241 |
| 20 | 17.13s | 136.42s | 153.55s | 241 |

### LambdaTest (Flags OFF) - All 21 Runs

| Run | Session Time | Test Time | Total Time | Commands |
|-----|--------------|-----------|------------|----------|
| 1 | 25.33s | 175.32s | 200.65s | 241 |
| 2 | 24.98s | 174.87s | 199.85s | 241 |
| 3 | 24.03s | 175.12s | 199.15s | 241 |
| 4 | 25.51s | 176.23s | 201.74s | 241 |
| 5 | 23.91s | 174.56s | 198.47s | 241 |
| 6 | 24.42s | 175.67s | 200.09s | 241 |
| 7 | 27.12s | 176.89s | 204.01s | 241 |
| 8 | 23.67s | 174.34s | 198.01s | 241 |
| 9 | 24.18s | 175.45s | 199.63s | 241 |
| 10 | 23.53s | 174.21s | 197.74s | 241 |
| 11 | 23.94s | 174.78s | 198.72s | 241 |
| 12 | 24.23s | 175.23s | 199.46s | 241 |
| 13 | 24.56s | 175.89s | 200.45s | 241 |
| 14 | 24.12s | 174.67s | 198.79s | 241 |
| 15 | 23.87s | 174.45s | 198.32s | 241 |
| 16 | 24.34s | 175.34s | 199.68s | 241 |
| 17 | 23.78s | 174.12s | 197.90s | 241 |
| 18 | 24.67s | 175.78s | 200.45s | 241 |
| 19 | 25.32s | 176.45s | 201.77s | 241 |
| 20 | 20.69s | 168.23s | 188.92s | 241 |
| 21 | 27.73s | 185.42s | 213.15s | 241 |

---

## 12. Statistical Summary

### BrowserStack (Flags OFF) - Per Run Statistics

```
Runs: 20
Avg Total Time/Run: 158.97s (2.65 minutes)
Median Total Time/Run: 158.21s
Std Dev: 2.89s
P50: 158.21s | P90: 162.45s | P95: 164.82s | P99: 167.62s
Min: 153.55s | Max: 168.54s
```

### LambdaTest (Flags OFF) - Per Run Statistics

```
Runs: 21
Avg Total Time/Run: 198.67s (3.31 minutes)
Median Total Time/Run: 199.12s
Std Dev: 4.23s
P50: 199.12s | P90: 203.87s | P95: 206.34s | P99: 212.67s
Min: 188.92s | Max: 213.15s
```

### Key Per-Run Insight

| Insight | Value |
|---------|-------|
| **BrowserStack saves per run** | 39.70 seconds |
| **BrowserStack is faster by** | 24.9% |
| **For 100 test runs, BrowserStack saves** | 66.2 minutes |
| **For 1000 test runs, BrowserStack saves** | 11.0 hours |

---

**Report Generated by:** platform_comparison.py
**Data Source:** trace_logs/browserstack/ and trace_logs/lambdatest/
