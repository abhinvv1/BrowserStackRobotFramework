# BrowserStack iOS App Automate - Robot Framework Test Suite

This test suite replicates BrowserStack session `62045dc46446ec17a64542ac752b20833fcf85d3` using Robot Framework.

## Directory Structure

```
.
├── Tests/
│   ├── common/
│   │   ├── KeywordsFile.robot    # All test keywords
│   │   └── Variables.robot       # Configuration and locators
│   └── ios/
│       └── SingleTestiOS.robot   # Main test file
├── requirements.txt              # Python dependencies
└── README.md                     # This file
```

## Test Phases

1. **Phase 1: App Launch & State Detection** - Poll for app ready state
2. **Phase 2: Settings Configuration** - Long press logo, select Dev environment
3. **Phase 3: Login Flow** - Enter credentials and submit
4. **Phase 4: Dashboard State Detection** - Verify login and navigate
5. **Phase 5: Test 1 - Group Search Filter** - Search and select animal
6. **Phase 6: Navigate Back to Dashboard** - Commands 2-21
7. **Phase 7: Test 2 - Select All** - Commands 22-43

## Prerequisites

- Python 3.8+
- BrowserStack account with App Automate access

## Installation

```bash
pip install -r requirements.txt
```

## Configuration

Set environment variables:

```bash
export BROWSERSTACK_USERNAME="your_username"
export BROWSERSTACK_ACCESS_KEY="your_access_key"
```

## Running Tests

```bash
robot --outputdir ./results ./Tests/ios/SingleTestiOS.robot
```

## Test Credentials (configured in Variables.robot)

- Username: sh_mobile_remote_ios@yopmail.com
- Password: SHauto12!
- Farm ID: EU2860713
- Group Search Term: GrUfEkZoQG

## Device Configuration

- Platform: iOS 17
- Device: iPhone 15 Pro
- Automation: XCUITest
- Appium Version: 2.4.1
