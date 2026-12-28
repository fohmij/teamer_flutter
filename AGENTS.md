# AGENTS.md – Mobiler Entwicklungs- und Release-Workflow

Dieses Repository ist für einen vollständig mobilen Entwicklungs- und Release-Workflow über GitHub und GitHub Actions eingerichtet. Halte dich bei **allen** zukünftigen Feature-, Änderungs- und Bugfix-Chats verbindlich an den folgenden Ablauf:

## Fester Ablauf pro Aufgabe

### 1. Feature-Abstimmung (max. 1 Rückfrage)
- Stimme die Anforderungen kurz mit der Nutzerin / dem Nutzer ab.
- Stelle bei Unklarheiten **maximal eine gebündelte Rückfrage**.
- Sobald alles klar ist, setze die Änderung direkt um.

### 2. Implementierung & Prüfung
- Setze die Änderung sauber und konsistent zum bestehenden Codebase-Stil um.
- Führe anschließend immer `flutter analyze` und `flutter test` aus.
- Behebe alle dabei auftretenden Fehler, bevor du weitergehst.

### 3. Versionierung & README
- Erhöhe die Version in `pubspec.yaml` im Format `X.Y.Z+N`:
  - **Patch (`+0.0.1`)** für Bugfixes und kleine Anpassungen
  - **Minor (`+0.1.0`)** für neue Features (Patch dabei auf `0` zurücksetzen)
  - **Build-Nummer (`+N`)** bei jedem Release immer um mindestens `1` erhöhen
- Halte `README.md` aktuell, wenn sich sichtbare Funktionen, Screenshots oder Hinweise ändern.

### 4. Push, Release-Tag & Download-Link
- Committe und pushe alle Änderungen direkt auf `main`.
- Erstelle den passenden Git-Tag `vX.Y.Z` (passend zu `version: X.Y.Z+N` in `pubspec.yaml`) und pushe ihn (`git tag vX.Y.Z && git push origin vX.Y.Z`).
- Warte mit `gh run watch` (bzw. dem konkreten Run aus `gh run list --workflow release.yml`), bis der GitHub-Actions-Build vollständig grün durchläuft. Bei Build-Fehlern (z. B. Flutter/Gradle/R8) analysiere die Logs, behebe das Problem und prüfe erneut.
- Prüfe das erzeugte Release mit:
  ```bash
  gh release view vX.Y.Z --json url,assets
  ```
- Schicke am Ende der Antwort **immer direkt**:
  1. den **direkten APK-Download-Link** (`browser_download_url` des `.apk`-Assets)
  2. den **Link zur GitHub-Release-Seite** (`url`)

## Technische Projekthinweise
- **Android Release-Signing:** Erfolgt über `android/key.properties` (konfiguriert in `android/app/build.gradle.kts`). Lokal wird ohne `android/key.properties` automatisch auf das `debug`-Signing zurückgefallen. `key.properties`, `*.jks` und `*.keystore` dürfen niemals eingecheckt werden.
- **CI/CD Workflow:** `.github/workflows/release.yml` baut die signierte Release-APK (`teamer-vX.Y.Z.apk`) automatisch bei Tags `v*` und unterstützt manuelle Test-Builds über `workflow_dispatch` (ohne GitHub Release).
- **Flutter-Version in CI:** In `.github/workflows/release.yml` gepinnt (passend zu `pubspec.lock`, Gradle 8.12 und AGP 8.9.1), um Gradle-Inkompatibilitäten zu vermeiden.
