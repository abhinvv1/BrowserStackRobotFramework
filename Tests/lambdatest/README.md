# LambdaTest Robot Framework Test Suite

This directory contains Robot Framework tests for LambdaTest Android app automation, based on the `basetest.py` script.

## Directory Structure

```
Tests/lambdatest/
├── README.md                    # This file
├── android/
│   ├── AndroidTest.robot       # Main test file
│   └── run_lt_tests.sh         # Convenience run script
└── common/
    ├── LTVariables.robot       # LambdaTest configuration & credentials
    └── LTKeywordsFile.robot    # Keywords and helper functions
```

## Prerequisites

1. **Python 3.x** with pip
2. **Install dependencies:**
   ```bash
   pip install robotframework robotframework-appiumlibrary robotframework-pabot
   ```

## Configuration

### Step 1: Update LambdaTest Credentials

Edit `Tests/lambdatest/common/LTVariables.robot` and replace the placeholder values:

```robot
${LT_USERNAME}                  YOUR_LT_USERNAME        # Replace with your LT username
${LT_ACCESS_KEY}                YOUR_LT_ACCESS_KEY      # Replace with your LT access key
${LT_APP_URL}                   YOUR_LT_APP_ID          # Replace with your app hash (lt://APP...)
```

### Step 2: Configure Device (Optional)

The default configuration uses:
- **Device:** Galaxy S23
- **Platform:** Android 13
- **Automation:** UiAutomator2

You can modify these in `LTVariables.robot`:

```robot
${PLATFORM_VERSION}             13
${DEVICE_NAME}                  Galaxy S23
```

## Running Tests

### Option 1: Using Robot Framework directly

```bash
# Navigate to project root
cd /Users/abhinavpandey/Downloads/BrowserStackRobotFramework

# Run single iteration test
robot --outputdir ./results/lambdatest \
      --include single \
      --loglevel DEBUG \
      Tests/lambdatest/android/AndroidTest.robot

# Run multiple iteration test (with app restart)
robot --outputdir ./results/lambdatest \
      --include multiple \
      --loglevel DEBUG \
      Tests/lambdatest/android/AndroidTest.robot

# Run all tests
robot --outputdir ./results/lambdatest \
      --loglevel DEBUG \
      Tests/lambdatest/android/AndroidTest.robot
```

### Option 2: Using Pabot for Parallel Execution

```bash
# Run tests in parallel (2 processes)
pabot --processes 2 \
      --outputdir ./results/lambdatest \
      --loglevel DEBUG \
      Tests/lambdatest/android/AndroidTest.robot

# Run with more processes for larger test suites
pabot --processes 4 \
      --outputdir ./results/lambdatest \
      Tests/lambdatest/android/
```

### Option 3: Using the run script

```bash
# Make script executable (first time only)
chmod +x Tests/lambdatest/android/run_lt_tests.sh

# Run all tests
./Tests/lambdatest/android/run_lt_tests.sh

# Run specific test
./Tests/lambdatest/android/run_lt_tests.sh single
./Tests/lambdatest/android/run_lt_tests.sh multiple
./Tests/lambdatest/android/run_lt_tests.sh parallel
```

## Pabot Commands (Parallel Execution)

### Basic Pabot Usage

```bash
# Simple parallel run
pabot --processes 2 Tests/lambdatest/android/AndroidTest.robot

# With output directory
pabot --processes 2 --outputdir ./results/lambdatest Tests/lambdatest/android/

# With verbose logging
pabot --processes 2 --verbose --outputdir ./results/lambdatest Tests/lambdatest/android/
```

### Advanced Pabot Options

```bash
# Run with specific tags
pabot --processes 2 \
      --include smoke \
      --outputdir ./results/lambdatest \
      Tests/lambdatest/android/

# Run on test level parallelization (each test case in parallel)
pabot --processes 2 \
      --testlevelsplit \
      --outputdir ./results/lambdatest \
      Tests/lambdatest/android/

# With custom timeout
pabot --processes 2 \
      --pabotlib \
      --outputdir ./results/lambdatest \
      Tests/lambdatest/android/
```

### Running Multiple Test Files in Parallel

```bash
# If you have multiple test files
pabot --processes 4 \
      --outputdir ./results/lambdatest \
      Tests/lambdatest/android/*.robot
```

## Trace Reports

The test suite automatically generates detailed trace reports similar to BrowserStack:

### Generated Files

After test execution, you'll find:
- `detailed_trace_YYYYMMDD_HHMMSS.txt` - Human-readable trace
- `detailed_trace_YYYYMMDD_HHMMSS.csv` - CSV for analysis

### Trace Contents

Each trace includes:
- **Command sequence number**
- **Command name** (e.g., `findElement`, `click`, `sendKeys`)
- **Start time** (milliseconds from session start)
- **Duration** (HTTP request/response time)
- **Gap time** (time between commands - Robot Framework processing)

### Sample Trace Output

```
[TRACE #001] newSession                      | Start:      0.0ms | Duration: 15234.2ms | Gap:    0.0ms
[TRACE #002] findElement                     | Start:  15240.5ms | Duration:   342.1ms | Gap:    6.3ms
[TRACE #003] click                           | Start:  15585.2ms | Duration:   156.8ms | Gap:    2.6ms
...
```

## Test Flow (Based on basetest.py)

1. **Permission Handling** - Accept "While using the app" dialog
2. **Element Finding** - Find longitude element (10x repeated)
3. **Element Interactions** - Click, check displayed/enabled status
4. **Text Input** - Enter URL in text field
5. **Device Info** - Execute `mobile: deviceInfo`
6. **Contexts** - Get available contexts
7. **Screenshot** - Capture page screenshot
8. **Clear & Attributes** - Clear text, get element attributes
9. **Touch Actions** - Tap at coordinates
10. **Window Info** - Get window rect, page source
11. **Long Press** - Perform long press action
12. **App Lifecycle** - Terminate and reactivate app (multi-iteration only)

## Customization

### Adding New Test Cases

1. Add keywords to `LTKeywordsFile.robot`
2. Create test cases in `AndroidTest.robot`
3. Add locators to `LTVariables.robot`

### Changing Device Configuration

Edit `LTVariables.robot`:

```robot
# Example: Run on Pixel 7
${DEVICE_NAME}                  Pixel 7
${PLATFORM_VERSION}             14
```

## Troubleshooting

### Common Issues

1. **Connection Error**: Verify LT credentials and network connectivity
2. **App Not Found**: Ensure `LT_APP_URL` is correct (format: `lt://APP123...`)
3. **Element Not Found**: Increase `IMPLICIT_WAIT` in `LTVariables.robot`
4. **Permission Dialog**: App may show different permission text - update `LOC_PERMISSION_ALLOW`

### Debug Mode

Run with verbose logging:
```bash
robot --outputdir ./results --loglevel TRACE Tests/lambdatest/android/AndroidTest.robot
```

## Comparison: BrowserStack vs LambdaTest

| Feature | BrowserStack | LambdaTest |
|---------|--------------|------------|
| Hub URL | `hub.browserstack.com` | `mobile-hub.lambdatest.com` |
| Options Key | `bstack:options` | `lt:options` |
| App Format | `bs://hash` | `lt://hash` |
| Trace Support | Yes (via detailed_trace.py) | Yes (via detailed_trace.py) |
