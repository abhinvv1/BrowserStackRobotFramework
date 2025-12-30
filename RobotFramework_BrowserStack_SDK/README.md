# BrowserStack SDK - Robot Framework iOS App Automate

Complete iOS App Automate test suite using BrowserStack SDK with Robot Framework.

## Versions

| Package | Version |
|---------|---------|
| Selenium | 4.15.2 |
| BrowserStack SDK | robot-pythonagent/1.33.8+ |
| Robot Framework | 6.0+ |
| Python | 3.9+ |

## Project Structure

```
.
├── tests/
│   ├── common/
│   │   ├── KeywordsFile.robot    # All test keywords (7 phases)
│   │   └── Variables.robot       # Locators and credentials
│   └── ios/
│       ├── config/
│       │   └── browserstack.yml  # BrowserStack SDK configuration
│       └── SingleTestiOS.robot   # Main test file
├── requirements.txt              # Python dependencies
└── README.md                     # This file
```

## Test Phases

| Phase | Description |
|-------|-------------|
| Phase 1 | App Launch & State Detection |
| Phase 2 | Settings Configuration (Dev environment) |
| Phase 3 | Login Flow |
| Phase 4 | Dashboard State Detection |
| Phase 5 | Test 1 - Group Search Filter |
| Phase 6 | Navigate Back to Dashboard (Commands 2-21) |
| Phase 7 | Test 2 - Select All (Commands 22-43) |

---

## Setup Instructions

### Step 1: Clone/Extract Project

```bash
# Extract the project
unzip RobotFramework_BrowserStack_SDK.zip
cd RobotFramework_BrowserStack_SDK
```

### Step 2: Create Virtual Environment

```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
# On macOS/Linux:
source venv/bin/activate

# On Windows:
.\venv\Scripts\activate
```

### Step 3: Install Dependencies

```bash
# Install all required packages
pip install --upgrade pip
pip install -r requirements.txt
```

### Step 4: Install BrowserStack SDK

```bash
# Install BrowserStack SDK
pip install browserstack-sdk

# Setup SDK (optional - generates initial config)
browserstack-sdk setup --framework "robot" --username "YOUR_USERNAME" --key "YOUR_ACCESS_KEY"
```

### Step 5: Set BrowserStack Credentials

**Option A: Environment Variables (Recommended)**

```bash
# On macOS/Linux:
export BROWSERSTACK_USERNAME="your_browserstack_username"
export BROWSERSTACK_ACCESS_KEY="your_browserstack_access_key"

# On Windows (PowerShell):
$env:BROWSERSTACK_USERNAME="your_browserstack_username"
$env:BROWSERSTACK_ACCESS_KEY="your_browserstack_access_key"

# On Windows (CMD):
set BROWSERSTACK_USERNAME=your_browserstack_username
set BROWSERSTACK_ACCESS_KEY=your_browserstack_access_key
```

**Option B: Update browserstack.yml**

Edit `tests/ios/config/browserstack.yml`:
```yaml
userName: your_browserstack_username
accessKey: your_browserstack_access_key
```

### Step 6: Upload App (If Needed)

If you need to upload a new app:

```bash
curl -u "YOUR_USERNAME:YOUR_ACCESS_KEY" \
  -X POST "https://api-cloud.browserstack.com/app-automate/upload" \
  -F "file=@/path/to/your/app.ipa"
```

Update the `app` field in `browserstack.yml` with the returned `app_url`.

---

## Running Tests

### Run Single Test

```bash
# Set config file and run
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
browserstack-sdk robot tests/ios/SingleTestiOS.robot
```

### Run with Output Directory

```bash
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
browserstack-sdk robot --outputdir ./results tests/ios/SingleTestiOS.robot
```

### One-Line Command (macOS/Linux)

```bash
export BROWSERSTACK_USERNAME="your_username" && \
export BROWSERSTACK_ACCESS_KEY="your_access_key" && \
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml" && \
browserstack-sdk robot --outputdir ./results tests/ios/SingleTestiOS.robot
```

### Run All Tests in Directory

```bash
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
browserstack-sdk robot tests/ios/*.robot
```

### Run with Parallel Execution (using Pabot)

```bash
# Install pabot
pip install robotframework-pabot

# Run parallel tests
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
browserstack-sdk pabot --testlevelsplit ./tests/ios/*.robot
```

---

## Configuration Details

### browserstack.yml

The `browserstack.yml` file contains all BrowserStack capabilities:

```yaml
# BrowserStack Credentials
userName: ${BROWSERSTACK_USERNAME}
accessKey: ${BROWSERSTACK_ACCESS_KEY}

# Framework
framework: robot

# App URL
app: bs://f335ad0119adac5451656b5723d2103d3e9b53ce

# Platform Configuration
platforms:
  - platformName: ios
    deviceName: iPhone 15 Pro
    platformVersion: 17.*

# Parallel Sessions
parallelsPerPlatform: 1

# Build Info
projectName: Replay SH_Dairy
buildName: Robot Framework SDK iOS Test

# Features
debug: true
video: true
appiumVersion: 2.4.1
automationName: XCUITest
autoAcceptAlerts: true
```

### Test Credentials

Configured in `tests/common/Variables.robot`:

| Field | Value |
|-------|-------|
| Username | sh_mobile_remote_ios@yopmail.com |
| Password | SHauto12! |
| Farm ID | EU2860713 |
| Group Search Term | GrUfEkZoQG |

---

## Quick Start Commands

```bash
# Complete setup and run (copy-paste these commands)

# 1. Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate  # macOS/Linux

# 2. Install dependencies
pip install -r requirements.txt

# 3. Set credentials
export BROWSERSTACK_USERNAME="your_username"
export BROWSERSTACK_ACCESS_KEY="your_access_key"

# 4. Run test
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
browserstack-sdk robot --outputdir ./results tests/ios/SingleTestiOS.robot
```

---

## View Results

- **Robot Framework Reports**: `./results/report.html`, `./results/log.html`
- **BrowserStack Dashboard**: https://app-automate.browserstack.com/dashboard

---

## Troubleshooting

### SDK Not Found

```bash
pip install --upgrade browserstack-sdk
```

### Permission Denied

```bash
pip install --user browserstack-sdk
# Or use virtual environment
```

### Config File Not Found

Ensure you set the config file path:
```bash
export BROWSERSTACK_CONFIG_FILE="tests/ios/config/browserstack.yml"
```

### Session Not Starting

1. Verify credentials are correct
2. Check app URL is valid
3. Ensure device/OS combination is available

### Check SDK Version

```bash
pip show browserstack-sdk
```

---

## Additional Resources

- [BrowserStack SDK Documentation](https://www.browserstack.com/docs/app-automate/appium/getting-started/python/robot)
- [SDK Config Generator](https://www.browserstack.com/docs/automate/selenium/sdk-config-generator)
- [App Automate Capabilities](https://www.browserstack.com/docs/app-automate/capabilities)
- [Robot Framework AppiumLibrary](https://github.com/serhatbolsu/robotframework-appiumlibrary)
