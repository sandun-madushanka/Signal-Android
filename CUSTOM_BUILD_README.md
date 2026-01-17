# Signal Android Custom Build

This repository contains modifications to the Signal Android app to support:
1. Custom app identifiers (allowing multiple Signal instances on one device)
2. Custom server endpoints (connecting to your own Signal server infrastructure)
3. Docker-based builds with configurable parameters

## Quick Start

### Building with Docker

The easiest way to build a custom Signal APK is using Docker:

```bash
# Build with default settings (.custom suffix, customserver.com domain)
docker build --build-arg APP_IDENTIFIER_SUFFIX=.custom --build-arg CUSTOM_DOMAIN=customserver.com -o . .

# The APK will be extracted to the current directory as signal-custom.apk
```

### Building Locally

1. Copy the template configuration:
   ```bash
   cp gradle-docker.properties.template gradle.properties
   ```

2. Edit `gradle.properties` to set your custom values:
   ```properties
   appIdentifierSuffix=.myapp
   customDomainSuffix=myserver.com
   ```

3. Build the APK:
   ```bash
   ./gradlew assemblePlayProdRelease
   ```

4. Find your APK in:
   ```
   app/build/outputs/apk/playProd/release/
   ```

## Configuration

### App Identifier Suffix

The app identifier suffix is appended to the base package name `org.thoughtcrime.securesms`.

Examples:
- `.custom` → `org.thoughtcrime.securesms.custom`
- `.myversion` → `org.thoughtcrime.securesms.myversion`

This allows the custom build to be installed alongside the official Signal app.

### Custom Domain Suffix

The custom domain suffix is appended to all Signal server endpoints.

Examples with `customDomainSuffix=myserver.com`:
- `https://chat.signal.org` → `https://chat.signal.org.myserver.com`
- `https://cdn.signal.org` → `https://cdn.signal.org.myserver.com`
- `https://storage.signal.org` → `https://storage.signal.org.myserver.com`

**Note:** This requires you to have your own Signal server infrastructure configured at these custom domains.

## Server Endpoints Modified

All Signal server endpoints are transformed to use the custom domain suffix:
- Chat service: `chat.signal.org`
- Storage service: `storage.signal.org`
- CDN services: `cdn.signal.org`, `cdn2.signal.org`, `cdn3.signal.org`
- CDSI service: `cdsi.signal.org`
- SVR2 service: `svr2.signal.org`
- SFU service: `sfu.voip.signal.org`
- Captcha services: `signalcaptchas.org`
- Update services: `updates.signal.org`, `updates2.signal.org`

For a complete list, see `server_endpoints.md` in the artifacts directory.

## Docker Build Arguments

| Argument               | Default           | Description                          |
|------------------------|-------------------|--------------------------------------|
| `APP_IDENTIFIER_SUFFIX`| `.custom`         | Suffix for app package name          |
| `CUSTOM_DOMAIN`        | `customserver.com`| Domain suffix for server endpoints   |

## Requirements

### Local Build
- JDK 17 or later
- Android SDK with API 35
- NDK 26.1.10909125
- 8GB+ RAM recommended

### Docker Build
- Docker or Docker Desktop
- 8GB+ RAM allocated to Docker
- 20GB+ free disk space

## Building Different Variants

Signal has multiple build variants. By default, the Dockerfile builds `playProdRelease`.

Other variants can be built by modifying the Dockerfile's gradle command:
- `playProdDebug` - Debug build for Play Store
- `websiteProdRelease` - Release build for direct distribution
- `playStagingRelease` - Staging server variant

## Important Notes

1. **Server Infrastructure Required**: Custom domain endpoints require you to operate your own Signal server infrastructure
2. **Security**: Building custom Signal clients may have security implications. Ensure you understand the risks.
3. **Updates**: This build will not receive automatic updates from the Play Store
4. **Compatibility**: Custom apps cannot communicate with official Signal clients - they must connect to the same custom server infrastructure

## Troubleshooting

### Build Fails with OOM Error
Increase Docker's memory allocation to 8GB or more in Docker settings.

### APK Not Found
Check that the build completed successfully. Look for the APK in:
```bash
find app/build/outputs/apk -name "*.apk"
```

### Custom Domain Not Applied
Verify that `gradle.properties` contains the correct `customDomainSuffix` value and that the file is in the project root.

## License

Signal Android is licensed under the AGPL-3.0 License. See LICENSE file for details.
