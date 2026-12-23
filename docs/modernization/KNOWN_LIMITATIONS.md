# Known limitations (JavaFX 1.3 edition)

* **Never compiled or run.** Every client file, project file and build script is unverified; first real build errors are expected (Session.fx Job/JavaTaskBase, Main.fx control property names, ApiClient.fx HttpURLConnection use, build.xml task names).
* Online only: no offline cache, no outbox, no conflict handling.
* Premium estimate on the client is display only and uses a fixed construction/year for the quote screen estimate; the server premium is authoritative.
* The backend is a demo: loopback only, session token in a header, no TLS, demo-grade password policy. Do not expose it to a network.
* Money is whole cents (64-bit integers) on the wire to the client; the client never uses floating point for money.
* The Customers view has no add-property form; `ApiClient.addProperty` exists but is unused by the UI (the contract check still proves its argument names).
* The quote form estimates with a fixed BRICK/1990 profile (display only).
* Era statement is approximate: it comes from a secondary source (Wikipedia) fetched without a search tool.
* Direct writers to the SQLite file bypass application checks.
