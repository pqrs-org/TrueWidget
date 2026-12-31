[![Build Status](https://github.com/pqrs-org/TrueWidget/workflows/TrueWidget%20CI/badge.svg)](https://github.com/pqrs-org/TrueWidget/actions)
[![License](https://img.shields.io/badge/license-Public%20Domain-blue.svg)](https://github.com/pqrs-org/TrueWidget/blob/main/LICENSE.md)

# TrueWidget

TrueWidget displays macOS version, CPU usage and local time on screen at all times.

![screenshot](docs/screenshot.png)

The advantages of this application are as follows:

- Check macOS version and host name at a glance when using multiple versions of macOS on your Mac.
- The CPU usage can be monitored not only by instantaneous usage, which can vary widely, but also by a moving average, which is less likely to be blurred, to determine recent trends.
- The local time can be displayed in a size that is easy to read unlike the time on the menu bar, which is not legible when using high resolution.

## Web pages

<https://truewidget.pqrs.org/>

## System requirements

macOS 13 Ventura or later

## How to build

System Requirements:

- macOS 26.6+
- Xcode 27.3+
- Command Line Tools for Xcode

### Get the source code

```shell
git clone --depth 1 https://github.com/pqrs-org/TrueWidget.git
cd TrueWidget
git submodule update --init --recursive --depth 1
```

### Prepare a code signing identity

TrueWidget's privileged helper requires a signed app. For local development, you can create an **Apple Development** certificate with a free Apple Account.

1.  Open **Xcode > Settings > Apple Accounts** and add your Apple Account.
2.  Select the account, open **Manage Certificates**, and use the **+** button to create an **Apple Development** certificate.
3.  In Terminal, list the available signing identities:

    ```shell
    security find-identity -p codesigning -v
    ```

4.  Copy the hash next to your **Apple Development** identity and export it in the shell where you will build:

    ```shell
    export PQRS_ORG_CODE_SIGN_IDENTITY=YOUR_IDENTITY_HASH
    ```

For public distribution and notarization, set the same variable to your **Developer ID Application** identity hash. [Apple Developer ID certificates](https://developer.apple.com/help/account/certificates/create-developer-id-certificates)

### Build

Run `make build` to build the app in `src/build/Release`. To create `TrueWidget-VERSION.dmg` in the repository root, run:

```shell
make all
```

With an Apple Development identity, the app inside the DMG is signed for local testing.
