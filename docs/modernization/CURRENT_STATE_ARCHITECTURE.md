# Current-state architecture (JavaFX 1.3 edition)

```
JavaFX Script client (Scene) --HTTP POST JSON--> PINS Python server :8085 --> SQLite file
```
The client holds no persistent state except `~/.pinsfx.properties` (server URL and timeout; never a password). Passwords and tokens stay in memory.

| Area | Responsibility |
| --- | --- |
| Json.fx | hand-written parser and writer |
| Money.fx | whole-cent parsing and formatting |
| Rules.fx | validators, rating estimate, status machines |
| ApiClient.fx | the only module that does HTTP; one function per backend operation |
| Session.fx | user, permissions, settings file, background job runner |
| Main.fx | login, customers, policies, claims views |

Protocol, ports and dependencies: loopback HTTP on port 8085 (configurable `PINS_PORT`), JSON over POST, session token in `X-Pins-Token`; the backend uses Python 3 and SQLite only. No other network traffic.
