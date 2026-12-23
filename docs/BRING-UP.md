# Bring-up guide (JavaFX 1.3 edition)

Nothing here has been compiled or run on this edition's toolchain. **Send the first real compiler/linker/IDE error back** so fixes use real output.

## 1. Start the backend (verified)
```powershell
$env:PINS_DEMO_PASSWORD = '<choose a 10+ character password with letters and digits>'
./scripts/setup.ps1
./scripts/run.ps1
```
The server binds to the PC's loopback only. A JavaFX 1.x desktop app on the same PC reaches `http://127.0.0.1:8085` directly (it is the default `ApiClient.baseUrl`; editable on the login screen). That is a design assumption, not an observed connection.

## 2. Toolchain (original profile; none installed here)
| Need | Notes |
| --- | --- |
| JavaFX SDK 1.3 (or 1.3.1) | Sun/Oracle product, end-of-life; contains `javafxc`, `javafx` launcher and runtime |
| JDK 6 (Java SE 6) | JavaFX 1.x ran on Java SE 6 (version detail unverified) |
| NetBeans 6.9 with the JavaFX plug-in, or Ant | NetBeans IDE for JavaFX was the supported IDE (from the fetched page: NetBeans plug-in first appeared for 6.1) |

## 3. Build and first run
1. Install JDK 6 and the JavaFX 1.3 SDK; set `javafx.sdk` in `build.xml` (or open `src/` as a NetBeans JavaFX project).
2. `ant build`, then `ant selftest` (expect `26 checks, 0 failures`; never run) and `ant run`.
3. Sign in as `demo05` with the password you set in `PINS_DEMO_PASSWORD`.

## 4. Likely failure points
* `javafxc` task class name and attributes in `build.xml` (from memory).
* `Session.fx`: `JavaTaskBase`/`RunnableFuture` usage and `public-init` function-typed vars.
* `Main.fx`: `TextBox`, `PasswordBox`, `ListView.items`/`selectedIndex`, `Button.action`, `Group { content: bind [...] }` property names.
* `Json.fx`: `charAt` comparisons against integers, escaping of `{` in string literals (`"\{"`).
* Money comparison/`mod` operators and `Long`/`Integer` mixing.
