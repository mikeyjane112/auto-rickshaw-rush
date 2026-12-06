# Auto Rickshaw Rush — How to build the app (APK for testing, AAB for Google Play)

This is the step-by-step guide for **this game only** — Auto
Rickshaw Rush, a 3D Godot endless runner. No APK or AAB was
built here: Godot is not installed on the workspace this was
written on, so these are instructions + a ready export preset,
not a tested build. Follow them in order on your own computer.

**Package name (do not change it after your first Play upload):**
`com.mikeyjane112.autorickshawrush`
**Version now:** 1.0.0, version code 1. Increase the version code
by 1 for every new upload to Play, even for a tiny fix.

**Build this game second.** Chai Stall Puzzle is the #1
recommendation and the retention test that decides whether
this runner ever gets a full 3D launch (see its README).
Use this guide to make a test APK and prove it on a cheap
phone — do not launch the 3D runner before the puzzle test.

---

## 1. What you need installed first

Install these on your computer (Windows, Mac or Linux). Do it
once, then skip this section forever.

### 1a. Godot — use a new version, not 4.4

- Download **Godot 4.6 or 4.7 stable** from
  https://godotengine.org/download — the normal (non-C#) version.
- Why not 4.4? This project was written against the 4.4 API, so
  it will open in 4.4, but Google Play now needs two things 4.4
  does not do well:
  - **Target API 36 (Android 16)** — required for new apps and
    updates since 31 Aug 2026. Godot 4.7 targets API 36 by
    default; 4.5.1 targets API 35 and needs a manual override.
  - **16 KB memory pages** — Godot has supported them since
    4.5, and from 1 Feb 2027 Play will not accept updates that
    do not support them. Use **Godot 4.5.1 or later** at minimum,
    4.6/4.7 if you can. This matters more for a 3D game, because
    it has more native code (Jolt physics, 3D rendering).
- Check the Play requirement again on the day you upload —
  Google moves these dates. The preset in this repo already
  sets target SDK 36.

### 1b. Android export templates — must match your Godot version exactly

- In Godot: **Editor → Manage Export Templates → Download**
  (or download the `export_templates.tpz` for your exact version
  from godotengine.org and install it from that same menu).
- Wrong version = export fails with a confusing error. If you
  update Godot, update the templates too, on the same day.

### 1c. Android SDK + JDK 17

Easiest way: install **Android Studio**, then in Android Studio:
- **SDK Manager → SDK Platforms:** install Android API 36
  (Android 16) — and API 24 as well, because min SDK is 24.
- **SDK Manager → SDK Tools:** tick **Android SDK Build-Tools**,
  **Android SDK Platform-Tools**, **Android SDK Command-line
  Tools**, and **NDK (Side by side)** — NDK r28 or newer
  (r28 is the one that builds 16 KB-aligned libraries by default).
- **Java: JDK 17.** Godot 4.6+ needs JDK 17 — JDK 11 will not
  work, JDK 21 usually works but 17 is the safe choice.
  Android Studio ships a JDK; you can use that one.

Then in Godot: **Editor → Editor Settings → Export → Android**
and set:
- **Android SDK Path** → your SDK folder, e.g.
  `C:\Users\<you>\AppData\Local\Android\Sdk` (Windows) or
  `~/Android/Sdk` (Linux) or `~/Library/Android/sdk` (Mac).
- **JDK Path** → your JDK 17 folder.
- **Debug Keystore** → Godot can make a debug keystore for you
  (see step 3). Leave the release keystore blank for now.

### 1d. A release keystore — make it ONCE, back it up, never lose it

A keystore is the file that proves the app is yours. **If you
lose it, you can never update this app on Google Play again —
you would have to publish a brand-new app and lose all your
users.** So:

- Make it with Android Studio (**Build → Generate Signed App
  Bundle / APK → Create new**) or with this command (change the
  names, keep the file somewhere safe, NOT in this repo).
  Use a **different keystore file from Chai Stall Puzzle** —
  one keystore per app, so losing one does not lose both:
  ```bash
  keytool -genkeypair -v -keystore auto-rickshaw-rush-release.keystore \
    -alias rickshaw -keyalg RSA -keysize 2048 -validity 10000
  ```
- Store it in **two places**: your computer + a USB drive / a
  password manager's file storage. Write down the keystore
  password, the alias and the alias password on paper / in a
  password manager.
- **NEVER paste a keystore password in chat, in an email, or in
  a file in this repo.** `.gitignore` already blocks
  `*.keystore` and `*.jks` from being committed. If you ever
  paste it by mistake, make a new keystore before your first
  Play upload.
- For testing you do **not** need the release keystore — the
  debug APK in step 3 uses a debug keystore Godot makes for you.

### 1e. A Google Play developer account ($25, one-time)

- Sign up at https://play.google.com/console — $25 one-time fee,
  paid with a card. Use the same Google account you want the app
  under. This is separate from your GitHub account.
- If you already made one for Chai Stall Puzzle, **use the same
  account** — do not pay $25 twice.
- Personal accounts: Play usually asks you to run a **closed
  test with at least 12 testers for 14 days** before you can go
  to production. Check what Play Console tells you when you
  create the app — the rule changes, and Console is the truth.

---

## 2. Open the project and run it on desktop (quick test)

1. Open Godot → **Import** → pick this folder
   (`auto-rickshaw-rush/`) → **Import & Edit**.
2. Wait for the import to finish. The first open creates a
   `.godot/` folder — that is normal, it is git-ignored.
3. Press **F5** (or the ▶ Play button, top-right). The main
   scene should run on your computer.
4. Use arrow keys / mouse to change lanes, jump and slide.
   Touch is emulated from the mouse (set in `project.godot`),
   so desktop testing works for swipe as well.
5. If Godot shows errors on first open, read them one by one —
   usually it is a missing import or a preset key for your
   Godot version. Fix it in the editor, do not edit
   `project.godot` by hand unless you know the setting.

**Quick test checklist (desktop):** the rickshaw moves, lanes
change, jump / slide work, traffic spawns, a crash ends the
run, fares add up, speed rises over time. If any of these fail
on desktop, do not export yet — fix the game first, it will
not fix itself on a phone. **Desktop fps means nothing here:**
a 3D runner that is smooth on a laptop can stutter on a Helio
phone. The phone test in step 3 is the real test.

---

## 3. Export an APK for testing (debug APK, sideload on your phone)

This is the APK you send to friends / testers. It is **not**
for Google Play — Play only takes AAB for new apps (step 4).

1. In Godot: **Project → Export…**
2. Select the **Android** preset (already in
   `export_presets.cfg` in this repo).
3. In the preset, under **Gradle Build**, set:
   - **Use Gradle Build:** ON
   - **Export Format:** **Export APK** (change it from AAB
     for this test build — the preset file defaults to AAB).
   - **Min SDK:** 24, **Target SDK:** 36 (already set).
   - **Architectures:** only **arm64-v8a** ticked. Untick
     armeabi-v7a — it adds ~15 MB and almost no Indian phone
     in 2026 needs it.
4. **Do not fill in the release keystore here.** Leave the
   keystore fields blank for a debug build — Godot signs it
   with a debug key.
5. Click **Export Project…**, save as
   `export/auto-rickshaw-rush-debug.apk`
   (the `export/` folder is git-ignored, so it will not be
   committed by mistake).
6. **Install it on your phone — two ways:**
   - **USB (best):** plug the phone in, turn on **Developer
     options → USB debugging**, then in Godot use
     **Project → Export… → Android → One-Click Deploy**,
     or from a terminal: `adb install -r export/auto-rickshaw-rush-debug.apk`
   - **Send the file:** send the APK to your phone on
     WhatsApp / Drive / USB, tap it on the phone, allow
     **Install unknown apps** for that app when Android asks.
7. **What to check on the phone** (do this on a cheap phone,
   not a flagship — see `docs/OPTIMISATION.md`):
   - It installs, opens, no black screen, no crash on start.
   - Swipe left / right changes lane, jump clears a
     speed-breaker, slide goes under a barrier.
   - Play 5 minutes and survive to high speed: smooth
     (target 60 fps, accept 30 fps minimum with **no
     stutter when new road pieces spawn** — hitches on
     spawn mean a pooling / loading problem).
   - Phone does not get hot in 15 minutes. 3D + 60 fps is
     the hottest combination in these two games. If it
     overheats, cap the game at 30 fps on low-end phones
     before you ship — a smooth 30 is better than a hot 60.
   - Press Home, come back — the run is still there / ends
     cleanly, no crash.
   - Turn on aeroplane mode — the game still plays fully.
   - Settings → Apps → Auto Rickshaw Rush: check the install
     size. Download target is **<40 MB**.

**If the APK will not install:** it is usually (a) the phone
already has a version signed with a different key — uninstall
the old one first; (b) "Install unknown apps" not allowed for
the app you used to open the file; or (c) the APK is for the
wrong architecture — check arm64-v8a is the only one ticked.

---

## 4. Export an AAB for Google Play (release build, signed)

Play only accepts **AAB** for new apps. An AAB is not installed
directly on a phone — Play turns it into an APK for each phone.

1. **Bump the version first.** In the Android preset:
   - **Version Code:** increase by 1 (1 → 2 → 3…) for **every**
     new upload, even a tiny fix. Play rejects a re-used code.
   - **Version Name:** `1.0.0` → `1.0.1`, `1.1.0`, etc. — this
     is what users see.
2. In **Project → Export… → Android**, set:
   - **Use Gradle Build:** ON (AAB is impossible without it).
   - **Export Format:** **Export AAB**.
   - **Min SDK:** 24, **Target SDK:** 36.
   - **Architectures:** arm64-v8a only.
3. **Signing — fill in your release keystore here:**
   - **Keystore → Release:** pick your `.keystore` file
     (the one from step 1d — the **runner's own** keystore,
     not the puzzle's).
   - **Release User / Alias:** the alias you chose.
   - **Release Password:** the keystore password. Type it in
     Godot only — **never paste it in chat, never save it in
     a file in this repo.**
4. Click **Export Project…**, save as
   `export/auto-rickshaw-rush-release.aab`
5. **Check the AAB before you upload it:**
   - Size: **<40 MB** is the target for this game.
   - From a terminal, if you have the Android SDK:
     ```bash
     jarsigner -verify -verbose export/auto-rickshaw-rush-release.aab
     ```
     It should say the file is signed. If it is not signed,
     Play will reject it — go back and check the keystore
     fields in step 3.
6. **Do not rename the package name after this.** The package
   `com.mikeyjane112.autorickshawrush` is permanent once the
   app is created in Play Console. If you want a different
   name, change it **before** you create the app in Console.

---

## 5. Internal testing on Play Console (before real users)

1. Go to https://play.google.com/console → **Create app**.
   - App name: **Auto Rickshaw Rush**
   - Default language: English (India).
   - App or game: **Game**. Free.
   - Fill in the store listing, the privacy policy URL, and
     the content rating questionnaire. The game has no ads
     in v1 and no real-money features — answer honestly.
   - **Do not copy Subway Surfers art, name or screenshots.**
     The store listing must be your own game, or Play can
     reject it.
2. **Testing → Internal testing → Create new release.**
   Upload your signed `.aab` from step 4.
3. **Add testers:** Internal testing → Testers → Create an
   email list (your own Gmail + a few friends / family).
   They get an opt-in link. They must open it and accept.
4. Wait for Play to process the build (minutes to a few
   hours). Testers install it from the Play Store link, like
   a normal app — no sideloading.
5. **Ask testers to actually play it** and tell you: does it
   open, do swipes work, does it crash at high speed, is it
   fun for 5 minutes, would they come back tomorrow — and
   does it feel different enough from Subway Surfers?
6. **Check Play Console → Monitor → Android Vitals:**
   - **Crashes:** target 0 crashes in internal testing.
   - **ANR (App Not Responding):** target 0.
   - **Size:** Console shows the download size per device.
     Check it is <40 MB on a low-end phone.
7. Fix, bump the version code, upload a new AAB to the same
   internal track, and repeat until testers report no crash.
8. **Then** move to Closed testing (Play may require at
   least 12 testers for 14 days for a new personal account —
   check Console), then Production. Do not skip internal
   testing to go straight to Production.
9. **Retention gate — the honest one for this game:** only
   go to Production if this runner's D1/D7 in testing beats
   the Chai Stall Puzzle prototype in the same test. If it
   does not, kill the 3D launch and keep the puzzle as the
   main game. A runner that loses the retention test will
   lose on the store too.

---

## 6. How to check size, fps and crashes after launch

- **Size:** Play Console → Release → App bundle explorer →
  Downloads tab. Check the size for a low-end device.
- **fps:** Godot has no built-in Play fps report. Measure on
  a real phone before launch (see `docs/OPTIMISATION.md`).
  After launch, a low fps shows up as bad reviews and
  uninstalls, not as a number in Console — so test it before.
- **Crashes / ANR:** Play Console → Monitor → Android Vitals
  → Crashes and ANRs. Fix the top crash first, always.
  For a 3D runner, the top crash is usually a physics /
  spawn crash at high speed — check `traffic.gd` and
  `spawner.gd` first.
- **Uninstalls:** Play Console → Statistics → User
  acquisition / uninstalls. A spike on day 1 usually means
  the game is too big, crashes on start, or the first 90
  seconds are confusing.

---

## 7. Troubleshooting (most common export errors)

| Problem | What it usually is | Fix |
|---|---|---|
| Export button greyed out / "No export template" | Templates missing or wrong version | Editor → Manage Export Templates, install the templates for your **exact** Godot version |
| "ETC2/ASTC texture compression is required" | `import_etc2_astc` is off | It is ON in `project.godot` — if you see this, the setting was lost on import; turn it on in Project Settings → Rendering → Textures → VRAM Compression → Import ETC2/ASTC |
| "SDK not found" / "JDK not found" | Godot cannot find the SDK / JDK | Editor → Editor Settings → Export → Android: set the SDK and JDK 17 paths again (step 1c). Close and reopen Godot after changing them |
| Gradle build fails, long Java error | Wrong JDK (11 or 21) or no internet for Gradle download | Use JDK 17, check internet, delete `android/` build folder in the project and retry (it is regenerated) |
| "Target SDK 36 required" / Play rejects the AAB | Godot version too old, or target SDK not set | Use Godot 4.6/4.7, check the preset Target SDK is 36, rebuild |
| "16 KB page size" warning / Play rejects the update | Native libraries not 16 KB-aligned | Use Godot **4.5.1 or later** (4.6/4.7 is best) and NDK r28+. Do not add old native plugins / ad SDKs built with an old NDK — check each plugin, including any Effekseer / Terrain3D GDExtension |
| Game stutters when new road pieces appear | Spawning / loading on the main thread, or no pooling | Pool road segments and traffic cars (reuse them, do not create + free every time), preload the next segment before it is visible — see `scripts/road.gd` and `scripts/spawner.gd` |
| "Version code already used" | You uploaded this code before | Increase Version Code by 1 in the preset, rebuild, re-upload |
| "App not installed" on the phone | Old version signed with a different key, or wrong architecture | Uninstall the old app first; check only arm64-v8a is ticked |
| AAB is huge (>40 MB) | Both architectures, or a big model / texture | Check arm64 only; decimate models, compress textures to 512×512 — see `docs/OPTIMISATION.md` |
| Black screen on phone, works on desktop | Renderer / texture problem on that GPU, or a 3D model that failed to load | Check you are on `gl_compatibility`, ETC2/ASTC is on, and test on a different phone to see if it is one device or all devices |
| Keystore lost / password forgotten | — | There is no fix. You cannot update the app. Publish as a new app with a new package name and lose your users. **Back it up now** (step 1d) |

**Rule for every error:** read the first 5 lines of the
error, not the last 50. Godot and Gradle put the real cause
at the top. Search that exact first line — someone has hit
it before.

---

## 8. Quick command reference (once the GUI works)

```bash
# Run on desktop (from the project folder)
godot --path .

# Export a debug APK from the terminal (Godot must be set up first)
godot --headless --path . --export-debug "Android" export/auto-rickshaw-rush-debug.apk

# Export a release AAB from the terminal
godot --headless --path . --export-release "Android" export/auto-rickshaw-rush-release.aab

# Install the debug APK on a plugged-in phone
adb install -r export/auto-rickshaw-rush-debug.apk

# Check memory while the game is running
adb shell dumpsys meminfo com.mikeyjane112.autorickshawrush
```

The GUI steps in sections 3–4 do the same thing — use the
terminal only when the GUI export works and you want it faster.

---

---

## 9. Flutter version (APK / AAB via Flutter + Codemagic)

There is a second, complete version of this game in
`flutter/` — **2D side-view**, Flutter + Flame instead of
Godot 3D. Pratik chose Flutter for both games (6 Dec 2026):
one stack, native mobile performance, Flutter is his core
skill, and Codemagic builds the APK/AAB directly. The Godot
3D instructions above still work — this is the alternative,
not a replacement. Remember: Flutter + Flame is 2D-only, so
the Flutter version is a side-view runner; a proper 3D runner
stays in the Godot project.

### 9a. What you need

- **Flutter SDK 3.22+** — https://flutter.dev/docs/get-started/install.
  Check it with `flutter doctor`.
- **Android Studio** (same install as step 1c above — SDK,
  JDK 17, NDK). Run `flutter doctor --android-licenses` once.
- No export templates, no Godot needed for this version.

### 9b. Run it

```bash
cd flutter
flutter pub get
flutter run            # debug on a plugged-in phone / emulator
flutter test           # state + spawner tests
```

### 9c. APK for testing (Flutter)

```bash
cd flutter
flutter build apk --release --split-per-abi
```

This makes `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.
Install it the same way as in step 3 (`adb install -r <file>`
or send it to the phone and tap it). Debug APK, no keystore
needed: `flutter build apk --debug`.

### 9d. AAB for Google Play (Flutter)

1. **Keystore first** — same keystore rules as step 1d, and
   use a **different keystore file from Chai Stall Puzzle**
   (one per app). Create `flutter/android/key.properties`
   (git-ignored) with the keystore path, alias and passwords.
   Never paste the passwords in chat or in the repo.
2. **Bump the version** in `flutter/pubspec.yaml`
   (`version: 1.0.0+1` — the `+1` is the version code).
3. Build:
   ```bash
   cd flutter
   flutter build appbundle --release
   ```
   This makes `build/app/outputs/bundle/release/app-release.aab`.
   Upload it in Play Console → Internal testing, exactly as in
   step 5 above. Same package name as the Godot version
   (`com.mikeyjane112.autorickshawrush`) — **do not use both
   versions for the same Play app**; pick one stack per app.

### 9e. Codemagic (build in the cloud, no local Android SDK)

1. Sign in at https://codemagic.io with GitHub, connect this repo.
2. Add app → pick **Flutter App**, workflow **Flutter Workflow**.
3. Set the working directory to `auto-rickshaw-rush/flutter/`.
4. Codemagic builds the APK/AAB on its machines — download the
   file from the build page. For a signed release build, add the
   keystore in Codemagic → Code signing.
5. Codemagic is a **builder**, not a code viewer and not a
   Godot builder — for the Godot 3D version, use the steps above.

*Last updated 6 Dec 2026. Play requirements (target API, 16 KB
pages, closed-testing rules) change — check Play Console and
the Godot release notes for your exact version on the day you
upload. No APK/AAB was built on this workspace; Godot is not
installed here. No Flutter APK/AAB was built here either —
Flutter is not installed on this workspace.*
