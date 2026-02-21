# Copilot Premium Allowance - macOS Menu Bar Widget

A lightweight macOS menu bar app that shows your GitHub Copilot premium request usage as a percentage directly in the menu bar. Know at a glance how much of your monthly allowance you've used without opening a browser.

## What It Does

- Displays your current Copilot premium request usage percentage in the macOS menu bar
- Color-coded indicator: green (< 80%), orange (80-89%), red (90-94%), purple (95%+)
- Click to see detailed usage (requests used / total limit)
- Auto-refreshes every 15 minutes
- Stores your GitHub credentials securely in the macOS Keychain
- Supports all Copilot plans: Free (50 requests), Pro (300 requests), Pro+ (1500 requests)
- No external dependencies -- pure Swift, no Python, no cloud functions

## Prerequisites

- macOS 13.0 (Ventura) or later
- Xcode 14.0 or later (to build)
- A GitHub account with Copilot access

## GitHub Personal Access Token Setup

You need a **Classic** Personal Access Token (PAT) with the right scopes to read your billing data.

1. Go to [github.com/settings/tokens](https://github.com/settings/tokens)
2. Click **Generate new token** > **Generate new token (classic)**
3. Give it a descriptive name (e.g. "Copilot Menu Bar Widget")
4. Select the following scopes:
   - `copilot` -- Required to access Copilot billing data
   - `user` -- Required to access user billing endpoints
5. Click **Generate token**
6. **Copy the token immediately** -- you won't be able to see it again

## Building & Installing

1. Clone the repository:
   ```
   git clone https://github.com/p-nicolaou/copilot-premium-allowance-macos-menu-bar.git
   ```

2. Open the Xcode project:
   ```
   open CopilotWidget.xcodeproj
   ```

3. Select your signing team in Xcode:
   - Click on the **CopilotWidget** target
   - Go to **Signing & Capabilities**
   - Select your personal team or Apple ID

4. Build and run (Cmd+R), or archive for a release build:
   - **Product > Archive** to create a release build
   - Export the `.app` from the Organizer

5. Move `CopilotWidget.app` to your `/Applications` folder

6. (Optional) Add to Login Items so it starts automatically:
   - Open **System Settings > General > Login Items**
   - Click **+** and select `CopilotWidget.app`

## First Launch

1. After launching, you'll see `--% ` in your menu bar
2. Click on it and select **Settings...**
3. Enter your **GitHub username**
4. Paste your **Personal Access Token**
5. Select your **Copilot plan** (Free, Pro, or Pro+)
6. Click **Save**
7. The widget will immediately fetch your usage and display the percentage

## How It Works

The app calls the GitHub REST API directly from your Mac:

```
GET https://api.github.com/users/{username}/settings/billing/premium_request/usage?year={year}&month={month}
```

It filters the response for Copilot product usage, sums the `grossQuantity` values, and calculates the percentage against your plan's monthly limit.

Your GitHub PAT and username are stored in the macOS Keychain (not in plain text files). The selected plan is stored in UserDefaults.

### Color Thresholds

| Usage       | Color  |
|-------------|--------|
| < 80%       | Green  |
| 80% - 89%   | Orange |
| 90% - 94%   | Red    |
| 95%+        | Purple |

### Refresh Interval

The app auto-refreshes every 15 minutes. You can also click **Refresh Now** from the dropdown menu at any time.

## Project Structure

```
CopilotWidget/
  CopilotWidgetApp.swift   -- App entry point and menu bar UI
  CopilotManager.swift     -- State management and refresh logic
  GitHubService.swift      -- GitHub API client, models, and data processing
  KeychainHelper.swift     -- macOS Keychain wrapper for secure credential storage
  SettingsView.swift       -- Settings window for configuring credentials and plan
  Assets.xcassets/         -- App icon and accent color
```

## Troubleshooting

- **"Setup required"** -- Open Settings and configure your GitHub username and PAT
- **HTTP 401** -- Your PAT has expired or doesn't have the required scopes. Generate a new one.
- **HTTP 404** -- Check that your GitHub username is correct
- **No data showing** -- Make sure you have an active Copilot subscription
- **App doesn't appear in menu bar** -- Check that the app is running (it has no Dock icon by design)
