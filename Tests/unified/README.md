# Unified iOS Robot Framework Test Suite

A unified test framework for running iOS tests on **BrowserStack**, **LambdaTest**, and **Local** devices with a single codebase.

Based on `base_test_ios.py` - AWS Device Farm Sample App test.

## Directory Structure

```
Tests/unified/
├── README.md                           # This file
├── run_unified_tests.sh                # Convenience run script
├── ios/
│   └── UnifiedTestiOS.robot            # iOS test file
└── common/
    ├── UnifiedVariables.robot          # Configuration & credentials
    └── UnifiedKeywords.robot           # Shared keywords (all test phases)
```

## Prerequisites

1. **Python 3.x** with pip
2. **Install dependencies:**
   ```bash
   pip install robotframework robotframework-appiumlibrary robotframework-pabot
   ```

## Quick Start

### Option 1: Using Robot Framework Directly

```bash
# Navigate to project root
cd /Users/abhinavpandey/Downloads/BrowserStackRobotFramework

# Run iOS on BrowserStack
robot --variable PLATFORM:browserstack \
      --outputdir ./results/unified \
      Tests/unified/ios/UnifiedTestiOS.robot

# Run iOS on LambdaTest
robot --variable PLATFORM:lambdatest \
      --outputdir ./results/unified \
      Tests/unified/ios/UnifiedTestiOS.robot

# Run iOS on Local device
robot --variable PLATFORM:local \
      --outputdir ./results/unified \
      Tests/unified/ios/UnifiedTestiOS.robot
```

### Option 2: Using the Run Script

```bash
# Make script executable (first time only)
chmod +x Tests/unified/run_unified_tests.sh

# Run iOS on BrowserStack
./Tests/unified/run_unified_tests.sh browserstack

# Run iOS on LambdaTest
./Tests/unified/run_unified_tests.sh lambdatest

# Run iOS on Local device
./Tests/unified/run_unified_tests.sh local

# Run with specific test type
./Tests/unified/run_unified_tests.sh browserstack single
./Tests/unified/run_unified_tests.sh lambdatest multiple
```

## Platform Configuration

### BrowserStack (iOS)
- **Hub URL:** `hub.browserstack.com/wd/hub`
- **Options Key:** `bstack:options`
- **App Format:** `bs://hash`
- **Default Device:** iPhone 15 Pro, iOS 17

### LambdaTest (iOS)
- **Hub URL:** `mobile-hub.lambdatest.com/wd/hub`
- **Options Key:** `lt:options`
- **App Format:** `lt://hash`
- **Default Device:** iPhone 15 Pro, iOS 17

### Local (iOS)
- **Hub URL:** `http://127.0.0.1:4723`
- **Requires:** Local Appium server running + WebDriverAgent
- **Default Device:** Configured via UDID

## Updating Credentials

Edit `Tests/unified/common/UnifiedVariables.robot`:

```robot
# BrowserStack
${BSTACK_USERNAME}              YOUR_BSTACK_USERNAME
${BSTACK_ACCESS_KEY}            YOUR_BSTACK_ACCESS_KEY
${BSTACK_APP_URL}               bs://YOUR_APP_HASH

# LambdaTest
${LT_USERNAME}                  YOUR_LT_USERNAME
${LT_ACCESS_KEY}                YOUR_LT_ACCESS_KEY
${LT_APP_URL}                   lt://YOUR_APP_HASH

# Local
${LOCAL_DEVICE_UDID}            YOUR_DEVICE_UDID
```

## Test Phases (Based on base_test_ios.py)

The test suite executes the following phases:

| Phase | Description |
|-------|-------------|
| **Phase 1** | Find app title element (5x), check is_displayed/is_enabled, get all buttons |
| **Phase 2** | Click app title, navigate to HTTP section |
| **Phase 3** | Enter URL in navigation bar, get page source |
| **Phase 4** | Execute pinch gesture, navigate home |
| **Phase 5** | Get element text, contexts, screenshot, clear, get attribute |
| **Phase 6** | Touch actions - tap on element, long press at coordinates |
| **Phase 7** | Get window rect, execute swipe down, tap at coordinates |
| **Phase 8** | Navigate to HTTP again, enter URL, click Go |
| **Phase 9** | Switch to webview context, get page source |
| **Phase 10** | App lifecycle - terminate and reactivate (multi-iteration only) |

## Pabot Parallel Execution

```bash
# Run tests in parallel (2 processes)
pabot --processes 2 \
      --variable PLATFORM:browserstack \
      --outputdir ./results/unified \
      Tests/unified/ios/UnifiedTestiOS.robot

# Or use the script
./Tests/unified/run_unified_tests.sh browserstack parallel
```

## Test Tags

| Tag | Description |
|-----|-------------|
| `ios` | iOS platform tests |
| `unified` | All unified framework tests |
| `single` | Single iteration tests |
| `multiple` | Multiple iteration tests (with app restart) |
| `smoke` | Quick smoke tests |
| `regression` | Full regression tests |

### Running Tests by Tag

```bash
# Run only single iteration
robot --variable PLATFORM:browserstack \
      --include single \
      Tests/unified/ios/UnifiedTestiOS.robot

# Run only multiple iterations
robot --variable PLATFORM:lambdatest \
      --include multiple \
      Tests/unified/ios/UnifiedTestiOS.robot
```

## Trace Reports

The framework automatically generates detailed timing traces:

### Generated Files
- `detailed_trace_YYYYMMDD_HHMMSS.txt` - Human-readable trace
- `detailed_trace_YYYYMMDD_HHMMSS.csv` - CSV for analysis

### Trace Contents
- Command sequence number
- Command name (e.g., `findElement`, `click`, `sendKeys`)
- Start time (milliseconds from session start)
- Duration (HTTP request/response time)
- Gap time (Robot Framework processing time)

## Environment Variables

Configure the platform via environment variable:

```bash
export PLATFORM=browserstack
robot Tests/unified/ios/UnifiedTestiOS.robot

# Or inline
PLATFORM=lambdatest robot Tests/unified/ios/UnifiedTestiOS.robot
```

## Troubleshooting

### Common Issues

1. **Connection Error**
   - Verify credentials in `UnifiedVariables.robot`
   - Check network connectivity to cloud service

2. **App Not Found**
   - Ensure app URL is correct (`bs://` or `lt://` format)
   - Verify app is uploaded to the cloud service

3. **Element Not Found**
   - Check if app UI matches expected locators (AWS Device Farm Sample App)
   - Increase `IMPLICIT_WAIT` in variables file

4. **Webview Context Not Available**
   - Some apps may not have webview contexts
   - The test handles this gracefully and continues

5. **Local Execution Issues**
   - Ensure Appium server is running on port 4723
   - Verify device UDID is correct
   - Check WebDriverAgent is installed and signed

### Debug Mode

```bash
# Run with trace-level logging
robot --variable PLATFORM:browserstack \
      --loglevel TRACE \
      --outputdir ./results/unified \
      Tests/unified/ios/UnifiedTestiOS.robot
```

## Comparison: Platform Differences

| Feature | BrowserStack | LambdaTest | Local |
|---------|--------------|------------|-------|
| Hub URL | `hub.browserstack.com` | `mobile-hub.lambdatest.com` | `localhost:4723` |
| Options Key | `bstack:options` | `lt:options` | N/A |
| App Format | `bs://hash` | `lt://hash` | bundleId |
| Video Recording | Yes | Yes | No |
| Network Logs | Yes | Yes | No |
| Device Logs | Yes | Yes | Yes (local) |
| Parallel Support | Yes | Yes | Limited |
| Cost | Paid | Paid | Free |

## Sample Test Output

```
========================================
UNIFIED iOS TEST SUITE
Platform: browserstack
Device: iPhone 15 Pro (iOS 17)
App: AWS Device Farm Sample App
========================================

TIMING START: SETUP: Open iOS App on browserstack
Opening iOS app on BrowserStack...
BrowserStack iOS app opened successfully
TIMING END: SETUP: Open iOS App on browserstack (Duration: 25432.5ms)

========== ITERATION 1/1 ==========

TIMING START: Phase 1: Find Elements
Found app title element
Find #1: 234.5ms
Displayed: True, Enabled: true
Found 5 buttons
...
TIMING END: Phase 1: Find Elements (Duration: 3456.7ms)

[... more phases ...]

========================================
iOS TEST SUITE COMPLETE
Platform: browserstack
Iterations: 1
Total Execution Time: 45678.9ms
========================================
```
