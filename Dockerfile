# Dockerfile for Signal Android custom build
# Usage: docker build --build-arg APP_IDENTIFIER_SUFFIX=.custom --build-arg CUSTOM_DOMAIN=customserver.com -o . .

FROM ubuntu:22.04 AS build-env
ENV DEBIAN_FRONTEND=noninteractive
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools

# Install dependencies
RUN apt-get update && apt-get install -y \
    openjdk-17-jdk \
    wget \
    unzip \
    git \
    && rm -rf /var/lib/apt/lists/*

# Download and install Android SDK Command Line Tools
RUN mkdir -p $ANDROID_HOME/cmdline-tools && \
    cd $ANDROID_HOME/cmdline-tools && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip && \
    unzip commandlinetools-linux-11076708_latest.zip && \
    mv cmdline-tools latest && \
    rm commandlinetools-linux-11076708_latest.zip

# Accept licenses and install required SDK components
RUN yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0" "ndk;26.1.10909125"

# Set working directory
WORKDIR /signal

# Copy project files
COPY . .

# Build arguments
ARG APP_IDENTIFIER_SUFFIX=.custom
ARG CUSTOM_DOMAIN=customserver.com

# Configure gradle
RUN echo "appIdentifierSuffix=${APP_IDENTIFIER_SUFFIX}" > gradle.properties && \
    echo "customDomainSuffix=${CUSTOM_DOMAIN}" >> gradle.properties && \
    echo "org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=512m" >> gradle.properties && \
    echo "org.gradle.daemon=false" >> gradle.properties && \
    echo "org.gradle.parallel=true" >> gradle.properties && \
    echo "android.useAndroidX=true" >> gradle.properties
RUN chmod +x ./gradlew

# Build
RUN ./gradlew assemblePlayProdRelease --no-daemon --stacktrace

# Copy APK to known location
RUN find /signal/app/build/outputs/apk -name "*.apk" -type f -exec cp {} /signal-custom.apk \;

# Export stage
FROM scratch AS export

# Copy the built APK to root
COPY --from=build-env /signal-custom.apk /signal-custom.apk
