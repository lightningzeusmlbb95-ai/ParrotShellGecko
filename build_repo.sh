#!/usr/bin/env bash
set -euo pipefail

mkdir -p .github/workflows \
  gradle/wrapper \
  app/src/main/assets/extensions/lenso_helper \
  app/src/main/assets/extensions/chameleon_bridge \
  app/src/main/java/com/parrotshell/gecko/profile \
  app/src/main/java/com/parrotshell/gecko/metrics \
  app/src/main/java/com/parrotshell/gecko/tools \
  app/src/main/res/layout \
  app/src/main/res/values

cat <<'YAML' > .github/workflows/build-apk.yml
name: Build ParrotShellGecko APK
on:
  workflow_dispatch:
  push:
    branches: [ main ]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - uses: gradle/actions/setup-gradle@v4
      - uses: gradle/actions/wrapper-validation@v4
      - run: ./gradlew :app:assembleDebug --stacktrace
      - uses: actions/upload-artifact@v4
        with:
          name: ParrotShellGecko-arm64-v8a-debug
          path: app/build/outputs/apk/debug/app-debug.apk
YAML

cat <<'PROP' > gradle/wrapper/gradle-wrapper.properties
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.9-bin.zip
networkTimeout=10000
validateDistributionUrl=true
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
PROP

cat <<'KTS' > settings.gradle.kts
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://maven.mozilla.org/maven2/") }
    }
}
rootProject.name = "ParrotShellGecko"
include(":app")
KTS

cat <<'KTS' > build.gradle.kts
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
KTS

cat <<'KTS' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.parrotshell.gecko"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.parrotshell.gecko"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
        ndk { abiFilters += listOf("arm64-v8a") }
    }
    buildFeatures { viewBinding = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a")
            isUniversalApk = false
        }
    }
}
dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.2.0")
    implementation("org.mozilla.geckoview:geckoview-arm64-v8a:153.0.20260727124451")
}
KTS

cat <<'XML' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <application
        android:allowBackup="false"
        android:label="ParrotShellGecko"
        android:theme="@style/Theme.ParrotShell"
        android:usesCleartextTraffic="false">
        <activity
            android:name=".MainActivity"
            android:configChanges="orientation|screenSize|screenLayout|keyboardHidden"
            android:exported="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
XML

cat <<'XML' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.ParrotShell" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">#25E6A3</item>
        <item name="android:statusBarColor">#0B1117</item>
        <item name="android:navigationBarColor">#0B1117</item>
    </style>
</resources>
XML

cat <<'XML' > app/src/main/res/layout/activity_main.xml
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#0B1117">

    <LinearLayout
        android:id="@+id/topTelemetryBar"
        android:layout_width="0dp"
        android:layout_height="28dp"
        android:background="#101923"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="10dp"
        app:layout_constraintTop_toTopOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent">

        <TextView
            android:id="@+id/tvNetSpeed"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:fontFamily="monospace"
            android:text="↓0K ↑0K"
            android:textColor="#25E6A3"
            android:textSize="11sp" />

        <TextView
            android:id="@+id/tvBattery"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:fontFamily="monospace"
            android:text="--%"
            android:textColor="#8FA8B8"
            android:textSize="11sp" />
    </LinearLayout>

    <LinearLayout
        android:id="@+id/navBar"
        android:layout_width="0dp"
        android:layout_height="44dp"
        android:background="#131E29"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="6dp"
        app:layout_constraintTop_toBottomOf="@id/topTelemetryBar"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent">

        <EditText
            android:id="@+id/etUrl"
            android:layout_width="0dp"
            android:layout_height="34dp"
            android:layout_weight="1"
            android:background="#0B1117"
            android:fontFamily="monospace"
            android:hint="https://"
            android:imeOptions="actionGo"
            android:inputType="textUri"
            android:paddingHorizontal="8dp"
            android:singleLine="true"
            android:textColor="#E2F1F8"
            android:textColorHint="#536B7D"
            android:textSize="12sp" />

        <ImageButton
            android:id="@+id/btnProfile"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Profile"
            android:src="@android:drawable/ic_menu_manage"
            app:tint="#25E6A3" />

        <ImageButton
            android:id="@+id/btnTools"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Tools"
            android:src="@android:drawable/ic_menu_edit"

cd ~ && rm -rf ~/ParrotShellGecko && mkdir -p ~/ParrotShellGecko && cd ~/ParrotShellGecko && git init -b main

cat <<'EOF' > init_parrot.sh
#!/usr/bin/env bash
set -euo pipefail

mkdir -p .github/workflows gradle/wrapper \
  app/src/main/assets/extensions/lenso_helper \
  app/src/main/assets/extensions/chameleon_bridge \
  app/src/main/java/com/parrotshell/gecko/{profile,metrics,tools} \
  app/src/main/res/{layout,values}

cat <<'YAML' > .github/workflows/build-apk.yml
name: Build ParrotShellGecko APK
on:
  workflow_dispatch:
  push:
    branches: [ main ]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: '17'
          distribution: 'temurin'
      - uses: gradle/actions/setup-gradle@v4
      - uses: gradle/actions/wrapper-validation@v4
      - run: ./gradlew :app:assembleDebug --stacktrace
      - uses: actions/upload-artifact@v4
        with:
          name: ParrotShellGecko-arm64-v8a-debug
          path: app/build/outputs/apk/debug/app-debug.apk
YAML

cat <<'PROP' > gradle/wrapper/gradle-wrapper.properties
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.9-bin.zip
networkTimeout=10000
validateDistributionUrl=true
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
PROP

cat <<'KTS' > settings.gradle.kts
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://maven.mozilla.org/maven2/") }
    }
}
rootProject.name = "ParrotShellGecko"
include(":app")
KTS

cat <<'KTS' > build.gradle.kts
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
}
KTS

cat <<'KTS' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.parrotshell.gecko"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.parrotshell.gecko"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "0.1.0"
        ndk { abiFilters += listOf("arm64-v8a") }
    }
    buildFeatures { viewBinding = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a")
            isUniversalApk = false
        }
    }
}
dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.constraintlayout:constraintlayout:2.2.0")
    implementation("org.mozilla.geckoview:geckoview-arm64-v8a:153.0.20260727124451")
}
KTS

cat <<'XML' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <application
        android:allowBackup="false"
        android:label="ParrotShellGecko"
        android:theme="@style/Theme.ParrotShell"
        android:usesCleartextTraffic="false">
        <activity
            android:name=".MainActivity"
            android:configChanges="orientation|screenSize|screenLayout|keyboardHidden"
            android:exported="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
XML

cat <<'XML' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.ParrotShell" parent="Theme.Material3.Dark.NoActionBar">
        <item name="colorPrimary">#25E6A3</item>
        <item name="android:statusBarColor">#0B1117</item>
        <item name="android:navigationBarColor">#0B1117</item>
    </style>
</resources>
XML

cat <<'XML' > app/src/main/res/layout/activity_main.xml
<androidx.constraintlayout.widget.ConstraintLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="#0B1117">

    <LinearLayout
        android:id="@+id/topTelemetryBar"
        android:layout_width="0dp"
        android:layout_height="28dp"
        android:background="#101923"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="10dp"
        app:layout_constraintTop_toTopOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent">

        <TextView
            android:id="@+id/tvNetSpeed"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:fontFamily="monospace"
            android:text="↓0K ↑0K"
            android:textColor="#25E6A3"
            android:textSize="11sp" />

        <TextView
            android:id="@+id/tvBattery"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:fontFamily="monospace"
            android:text="--%"
            android:textColor="#8FA8B8"
            android:textSize="11sp" />
    </LinearLayout>

    <LinearLayout
        android:id="@+id/navBar"
        android:layout_width="0dp"
        android:layout_height="44dp"
        android:background="#131E29"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingHorizontal="6dp"
        app:layout_constraintTop_toBottomOf="@id/topTelemetryBar"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent">

        <EditText
            android:id="@+id/etUrl"
            android:layout_width="0dp"
            android:layout_height="34dp"
            android:layout_weight="1"
            android:background="#0B1117"
            android:fontFamily="monospace"
            android:hint="https://"
            android:imeOptions="actionGo"
            android:inputType="textUri"
            android:paddingHorizontal="8dp"
            android:singleLine="true"
            android:textColor="#E2F1F8"
            android:textColorHint="#536B7D"
            android:textSize="12sp" />

        <ImageButton
            android:id="@+id/btnProfile"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Profile"
            android:src="@android:drawable/ic_menu_manage"
            app:tint="#25E6A3" />

        <ImageButton
            android:id="@+id/btnTools"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="?attr/selectableItemBackgroundBorderless"
            android:contentDescription="Tools"
            android:src="@android:drawable/ic_menu_edit"
            app:tint="#68D8FF" />
    </LinearLayout>

    <org.mozilla.geckoview.GeckoView
        android:id="@+id/geckoView"
        android:layout_width="0dp"
        android:layout_height="0dp"
        app:layout_constraintTop_toBottomOf="@id/navBar"
        app:layout_constraintBottom_toBottomOf="parent"
        app:layout_constraintStart_toStartOf="parent"
        app:layout_constraintEnd_toEndOf="parent" />
</androidx.constraintlayout.widget.ConstraintLayout>
XML

cat <<'XML' > app/src/main/res/layout/sheet_tools.xml
<LinearLayout
    xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="#101923"
    android:orientation="vertical"
    android:padding="12dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="horizontal">

        <Button android:id="@+id/btnInspectPick" android:layout_width="0dp" android:layout_height="40dp" android:layout_weight="1" android:text="Inspect" android:textSize="12sp" />
        <Button android:id="@+id/btnReadSource" android:layout_width="0dp" android:layout_height="40dp" android:layout_weight="1" android:layout_marginStart="6dp" android:text="Source" android:textSize="12sp" />
        <Button android:id="@+id/btnPixisetScrape" android:layout_width="0dp" android:layout_height="40dp" android:layout_weight="1" android:layout_marginStart="6dp" android:text="Pixiset" android:textSize="12sp" />
    </LinearLayout>

    <EditText
        android:id="@+id/etHtmlBuffer"
        android:layout_width="match_parent"
        android:layout_height="160dp"
        android:layout_marginTop="8dp"
        android:background="#0B1117"
        android:fontFamily="monospace"
        android:gravity="top|start"
        android:hint="outerHTML / patch / SmugMug URL..."
        android:padding="8dp"
        android:textColor="#E2F1F8"
        android:textColorHint="#536B7D"
        android:textSize="11sp" />

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="8dp"
        android:orientation="horizontal">

        <Button android:id="@+id/btnInjectHtml" android:layout_width="0dp" android:layout_height="40dp" android:layout_weight="1" android:text="Inject HTML" android:textSize="12sp" />
        <Button android:id="@+id/btnSmugMug" android:layout_width="0dp" android:layout_height="40dp" android:layout_weight="1" android:layout_marginStart="6dp" android:text="SmugMug Key" android:textSize="12sp" />
    </LinearLayout>
</LinearLayout>
XML

cat <<'JSON' > app/src/main/assets/extensions/lenso_helper/manifest.json
{
  "manifest_version": 2,
  "name": "lenso_helper",
  "version": "0.1.0",
  "content_scripts": [
    {
      "matches": ["*://*.lenso.ai/*"],
      "js": ["content.js"],
      "run_at": "document_idle"
    }
  ]
}
JSON

cat <<'JS' > app/src/main/assets/extensions/lenso_helper/content.js
(() => {
  const style = document.createElement("style");
  style.id = "parrotshell-lenso-style";
  style.textContent = "[class*='blur'], [style*='blur'] { filter: none !important; }";
  document.documentElement.appendChild(style);
})();
JSON

cat <<'JSON' > app/src/main/assets/extensions/chameleon_bridge/manifest.json
{
  "manifest_version": 2,
  "name": "chameleon_bridge",
  "version": "0.1.0",
  "background": { "scripts": ["background.js"] },
  "permissions": ["webRequest", "webRequestBlocking", "<all_urls>"]
}
JSON

cat <<'JS' > app/src/main/assets/extensions/chameleon_bridge/background.js
let spoofUserAgent = null;
browser.runtime.onMessage.addListener((msg) => {
  if (msg && msg.type === "SET_UA") spoofUserAgent = msg.userAgent || null;
});
browser.webRequest.onBeforeSendHeaders.addListener(
  (details) => {
    if (!spoofUserAgent) return {};
    const headers = details.requestHeaders.filter(h => h.name.toLowerCase() !== "user-agent");
    headers.push({ name: "User-Agent", value: spoofUserAgent });
    return { requestHeaders: headers };
  },
  { urls: ["<all_urls>"] },
  ["blocking", "requestHeaders"]
);
