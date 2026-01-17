# Signal Android Custom Build - Interview Assignment

**Candidate:** Sandun Dematagoda

## Project Overview

This project modifies the Signal Android application to support:
1. Custom app identifiers (allowing multiple instances on the same device)
2. Custom server endpoint configuration
3. Docker-based build automation

## Project Structure

```
Signal-Android/
├── CUSTOM_BUILD_README.md       # Main documentation
├── TEST_SCENARIOS.md             # Test scenarios and validation
├── Dockerfile                    # Docker build configuration  
├── .dockerignore                 # Docker build optimization
├── gradle-docker.properties.template  # Configuration template
├── app/
│   ├── build.gradle.kts         # Modified with custom config support
│   └── src/main/java/org/thoughtcrime/securesms/
│       ├── config/
│       │   └── CustomServerConfig.kt  # Server configuration utility
│       └── s3/
│           └── S3.kt            # Modified for custom domains
```

## Key Modifications

### 1. App Identifier Customization
- **File:** `app/build.gradle.kts` (line 141)
- **Change:** `namespace = "org.thoughtcrime.securesms$appIdentifierSuffix"`
- **Purpose:** Allows multiple Signal instances via unique package names

### 2. Server Endpoint Configuration
- **Files:** 
  - `app/build.gradle.kts` (lines 37-78, 253-295)
  - `app/src/main/java/org/thoughtcrime/securesms/config/CustomServerConfig.kt`
  - `app/src/main/java/org/thoughtcrime/securesms/s3/S3.kt`
- **Purpose:** Transform all Signal server URLs to custom domains

### 3. Build Automation
- **File:** `Dockerfile`
- **Purpose:** Containerized build with configurable parameters

## How to Build

### Using Docker (Recommended)
```bash
docker build \
  --build-arg APP_IDENTIFIER_SUFFIX=.custom \
  --build-arg CUSTOM_DOMAIN=customserver.com \
  -o . .
```

### Using Gradle (Local)
```bash
# Configure
cp gradle-docker.properties.template gradle.properties
# Edit gradle.properties with your values

# Build
./gradlew assemblePlayProdRelease
```

## Modified Endpoints

All Signal server endpoints are transformed:
- `chat.signal.org` → `chat.signal.org.{CUSTOM_DOMAIN}`
- `storage.signal.org` → `storage.signal.org.{CUSTOM_DOMAIN}`
- `cdn.signal.org` → `cdn.signal.org.{CUSTOM_DOMAIN}`
- And 20+ more endpoints (CDN2, CDN3, CDSI, SVR2, SFU, etc.)

## Testing

See `TEST_SCENARIOS.md` for detailed testing instructions.

**Quick Test:**
```bash
# Build two different versions
./gradlew clean
echo "appIdentifierSuffix=.test1\ncustomDomainSuffix=server1.com" > gradle.properties
./gradlew assemblePlayProdRelease

./gradlew clean  
echo "appIdentifierSuffix=.test2\ncustomDomainSuffix=server2.com" > gradle.properties
./gradlew assemblePlayProdRelease

# Install both on device
adb install app/build/outputs/apk/playProd/release/Signal-*.apk
```

## Expected Behavior

✅ **What Works:**
- Multiple instances install successfully
- Each app has unique package identifier
- Server endpoints are correctly transformed

❌ **What Doesn't Work (Expected):**
- Registration will fail (custom servers don't exist)
- No message delivery (backend not deployed)

## Technical Implementation

### Configuration Flow
1. Gradle reads `customDomainSuffix` and `appIdentifierSuffix` properties
2. `transformUrl()` function modifies all endpoints at compile time
3. BuildConfig fields are generated with transformed URLs
4. Runtime code uses BuildConfig values

### Key Functions

**URL Transformation (`build.gradle.kts`):**
```kotlin
fun transformUrl(url: String): String {
  if (customDomainSuffix.isEmpty()) return url
  // Handles https://, http://, and domain-only URLs
  // Preserves path components
}
```

**Runtime Config (`CustomServerConfig.kt`):**
```kotlin
object CustomServerConfig {
  const val CUSTOM_DOMAIN_SUFFIX = BuildConfig.CUSTOM_DOMAIN_SUFFIX
  fun transformUrl(originalUrl: String): String { ... }
}
```

## Requirements Met

✅ Multiple instances can be installed on same device  
✅ Apps will not work without custom servers (expected)  
✅ All server endpoints identified and replaced  
✅ Docker build system with configurable parameters  
✅ Clean, production-ready code  
✅ Comprehensive documentation

## Notes

- iOS version not included (Android workspace only)
- Server infrastructure deployment is out of scope
- Code is production-ready but requires backend setup for functionality

---

**Submission:** Sandun_Dematagoda.zip  
**Date:** January 2026
