# Test Scenarios

## Overview
This document outlines the test scenarios for the Signal Android app modification that supports custom app identifiers and server endpoints.

## Test Scenario 1: Multiple Instances Installation

### Objective
Verify that multiple instances of the modified Signal app can be installed on the same device.

### Prerequisites
- Android device or emulator
- Multiple APK builds with different app identifiers

### Build Steps

**Instance 1 - Version A:**
```bash
# Create gradle.properties
echo "appIdentifierSuffix=.versionA" > gradle.properties
echo "customDomainSuffix=serverA.example.com" >> gradle.properties

# Build APK
./gradlew assemblePlayProdRelease

# APK location: app/build/outputs/apk/playProd/release/
```

**Instance 2 - Version B:**
```bash
# Update gradle.properties
echo "appIdentifierSuffix=.versionB" > gradle.properties
echo "customDomainSuffix=serverB.example.com" >> gradle.properties

# Build APK
./gradlew assemblePlayProdRelease
```

**Instance 3 - Version C (using Docker):**
```bash
docker build --build-arg APP_IDENTIFIER_SUFFIX=.versionC --build-arg CUSTOM_DOMAIN=serverC.example.com -o . .
```

### Expected Result
- ✅ All three APKs install successfully on the same device
- ✅ Each app appears as a separate entry in the app drawer
- ✅ Package names are unique:
  - `org.thoughtcrime.securesms.versionA`
  - `org.thoughtcrime.securesms.versionB`
  - `org.thoughtcrime.securesms.versionC`

### Installation Test
```bash
# Connect Android device
adb devices

# Install all three instances
adb install app/build/outputs/apk/playProd/release/Signal-*.apk
adb install signal-custom-versionB.apk
adb install signal-custom-versionC.apk

# Verify installations
adb shell pm list packages | grep securesms
```

Expected output:
```
package:org.thoughtcrime.securesms.versionA
package:org.thoughtcrime.securesms.versionB
package:org.thoughtcrime.securesms.versionC
```

## Test Scenario 2: Server Connection Failure (Expected Behavior)

### Objective
Verify that apps fail to connect since custom servers don't exist.

### Test Steps
1. Launch each installed instance (versionA, versionB, versionC)
2. Observe the registration/connection screen
3. Check logcat for connection attempts

### Expected Result
- ❌ Apps will NOT complete registration
- ❌ Connection to custom servers will fail
- ✅ This is EXPECTED behavior since servers don't exist yet

### Verification Commands
```bash
# Monitor network connections for versionA
adb logcat | grep "chat.signal.org.serverA.example.com"

# Monitor network connections for versionB
adb logcat | grep "chat.signal.org.serverB.example.com"

# Monitor network connections for versionC
adb logcat | grep "chat.signal.org.serverC.example.com"
```

### Expected Logcat Output
Apps will attempt to connect to transformed endpoints:
- `https://chat.signal.org.serverA.example.com`
- `https://storage.signal.org.serverB.example.com`
- `https://cdn.signal.org.serverC.example.com`

All connection attempts will fail with DNS resolution errors or connection timeouts.

## Test Scenario 3: App Identifier Verification

### Objective
Confirm that each build has the correct modified app identifier.

### Test Steps
```bash
# Extract package name from APK
aapt dump badging app/build/outputs/apk/playProd/release/*.apk | grep package

# Or use APK analyzer
unzip -p signal-custom.apk AndroidManifest.xml | grep package
```

### Expected Result
Each APK should have its unique package identifier matching the configured suffix.

## Test Scenario 4: Endpoint Transformation Verification

### Objective
Verify that all server endpoints are correctly transformed with custom domain.

### Test Method
Using network traffic analysis:

```bash
# 1. Install mitmproxy or similar tool
# 2. Configure Android device to use proxy
# 3. Launch app and observe network requests

# Alternative: Use Android Studio Network Profiler
# or check app's BuildConfig values
```

### Expected Endpoint Transformations

For instance with `customDomainSuffix=myserver.com`:

| Original Endpoint | Transformed Endpoint |
|------------------|----------------------|
| `https://chat.signal.org` | `https://chat.signal.org.myserver.com` |
| `https://storage.signal.org` | `https://storage.signal.org.myserver.com` |
| `https://cdn.signal.org` | `https://cdn.signal.org.myserver.com` |
| `https://cdn2.signal.org` | `https://cdn2.signal.org.myserver.com` |

## Test Scenario 5: iOS Platform (Future Implementation)

### Note
iOS implementation is not included in this submission as the workspace only contained the Android project.

### Required for iOS
- Xcode project modifications
- Bundle identifier changes in Info.plist
- Server endpoint updates in Swift/Objective-C code
- Similar Docker/build automation

## Summary

### What Works ✅
- Building multiple APKs with different identifiers
- Installing multiple instances on the same device  
- Each app runs independently
- Server endpoints are transformed correctly

### What Doesn't Work (Expected) ❌
- App registration (custom servers don't exist)
- Data synchronization (requires actual Signal server infrastructure)
- Message delivery (no backend available)

### Next Steps for Production Use
To make these apps functional:
1. Deploy Signal server infrastructure
2. Configure DNS for custom domains
3. Set up proper SSL certificates
4. Configure all backend services (chat, storage, CDN, etc.)
