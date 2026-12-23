# Unverified APIs and facts (JavaFX 1.3 edition)

No SDK or compiler was available; nothing was compiled. Everything below was written **from memory** and is marked UNVERIFIED in the source.

| Item | Where | What was assumed |
| --- | --- | --- |
| `javafxc` Ant task class and attributes | `build.xml` | names from memory |
| `javafx.async.JavaTaskBase`, `RunnableFuture`, `onDone` | `Session.fx` | threading model |
| `TextBox`, `PasswordBox`, `ListView`, `CheckBox`, `Button`, `VBox`, `HBox`, `Group` properties (`items`, `selectedIndex`, `action`, `content`, `spacing`, `disable`, `columns`) | `Main.fx` | property names and bind semantics |
| `java.net.HttpURLConnection` use from JavaFX Script, `try/catch/finally`, `as` casts | `ApiClient.fx`, `Json.fx` | syntax details |
| String escaping of `{` as `\{` and string interpolation `{expr}` | all | syntax details |
| `mod` operator, `for ... where`, `sizeof`, `if` as expression | all | syntax details |
