# Build & Upload Guide - Quick Note

## 1. Prerequisites
- Flutter SDK installed & configured
- Android Studio / VS Code
- Google Play Console Account ($25 one-time fee)
- Key store file (for signing)

## 2. Generate Signed Bundle (AAB)
1. **Create Keystore** (If you don't have one):
   run this command in terminal:
   ```bash
   keytool -genkey -v -keystore search-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias search
   ```
   *Keep this file safe! If you lose it, you cannot update your app.*

2. **Configure Signing in `android/app/build.gradle`**:
   (See [Flutter Docs](https://docs.flutter.dev/deployment/android#configure-signing-in-gradle) for details)
   Or simply use the command line build with arguments.

3. **Build Command**:
   ```bash
   flutter build appbundle --release
   ```
   The output file will be at `build/app/outputs/bundle/release/app-release.aab`.

## 3. Google Play Console Setup
1. **Create App**:
   - Go to Play Console > **Create app**.
   - Name: "Quick Note – Daily Notes".
   - Select **App** and **Free**.
   - Accept declarations.

2. **Store Listing**:
   - Fill in Short & Long description from `play_store_content.md`.
   - Upload Icon (512x512) and Feature Graphic (1024x500).
   - Upload Screenshots (at least 2 phone screenshots).

3. **Data Safety**:
   - **Does your app collect or share any of the required user data types?** -> **No**.
   - **Is your app completely offline?** -> Yes (Technically "No" because you didn't block socket permissions explicitly in manifest, but logically yes. Select **No** for data collection).

4. **Privacy Policy**:
   - Host `privacy_policy.md` on a generic clear site (e.g., GitHub Pages, Google Sites, or Pastebin/Notion).
   - Paste the URL in Play Console.

5. **Releases**:
   - Go to **Production** or **Internal Testing**.
   - Create new release.
   - Upload `app-release.aab`.
   - Update release notes.
   - Save and **Start Rollout**.

## 4. Tips for Success
- **Testing**: Use "Internal Testing" track first to verify the app on your device.
- **Compliance**: Ensure "Data Safety" form is accurate (No data collected).
- **Updates**: Always increment `versionCode` in `pubspec.yaml` before building a new update.
