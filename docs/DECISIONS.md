# Decisions and sources (JavaFX 1.3 edition)

Web **search was unavailable** in the build session (the search tool returned an API error). Facts below come from pages fetched directly (Wikipedia, 2026-12-21): a secondary source only, nothing was checked against vendor documentation.

## Era and version facts used
| Fact | Source |
| --- | --- |
| JavaFX 1.0.2 on 2008-12-04; 1.1 on 2009-02-12 (first with mobile); 1.2 on 2009-06-02; 1.3 on 2010-04-22; 1.3.1 on 2010-08-21 | en.wikipedia.org/wiki/JavaFX |
| Pre-2.0 versions used statically typed JavaFX Script compiled to bytecode; 2.0 (2011-10-10) dropped it and JavaFX Mobile | same |
| NetBeans 6.1 plug-in preview in 2008-07; drag-to-install needed Java 6u10 | same |
| JDK build number, SDK folder name, `javafxc` Ant task, exact control class API | **Not confirmed by any fetched page** (written from memory) |

## Choices
| Choice | Reason |
| --- | --- |
| JavaFX Script (`.fx`), SDK 1.3, desktop profile | Matches the table row (JavaFX 1.x) and the era table |
| Plain `HttpURLConnection` and hand-written JSON | Era-typical; no JSON library existed in the SDK (from memory) |
| Scene-graph UI built from the 1.2+ `javafx.scene.control` classes | 1.3 era controls; skinned by CSS in later 1.3 (not used) |
| Long cents for money; `Number` never used for money | Same rule as the backend |
| Network on a `JavaTaskBase` worker | JavaFX 1.x scenes must be touched on the EDT (from memory) |

## Deviations
* The request row gives an era of 2008-2010 (JavaFX 1.0 Dec 2008, 1.3 Apr 2010); requested table row says 2000-2012; the repository implements only the span stated in the title.
* No SDK, IDE or compiler was available: **no claim that the project compiles or runs.**
* No offline cache or outbox (the BlackBerry and Windows Mobile editions have one); scope kept to a compact online client as the user left scope to feasibility.
* Backend reused unchanged from the other PINS editions (same Python + SQLite service; a server layer sits behind the thin client, as in those editions).
