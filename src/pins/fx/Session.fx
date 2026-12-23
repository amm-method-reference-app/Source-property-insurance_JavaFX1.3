// PINS FX (JavaFX 1.3 edition) - signed-in user, permission gating and a small off-EDT job runner.
// Settings are kept in a java.util.Properties file in the user's home folder (the applet/Web Start sandbox profile would use
// javafx.io.Storage instead; UNVERIFIED, see docs/modernization/UNVERIFIED_APIS.md).
package pins.fx;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.util.Properties;
import javafx.async.JavaTaskBase;
import javafx.async.RunnableFuture;

public var userName: String = "";
public var role: String = "";
public var permissions: String[] = [];

public function setUser(info: Object): Void {
    userName = Json.str(info, "username");
    role = Json.str(info, "role");
    permissions = for (p in Json.arr(info, "permissions")) p.toString();
}

public function clear(): Void {
    userName = "";
    role = "";
    permissions = [];
}

public function can(permission: String): Boolean {
    for (p in permissions where p == permission) { return true; }
    return false;
}

public function describe(): String {
    return if (ApiClient.isSignedIn()) "{userName} ({role}) @ {ApiClient.baseUrl}" else "Signed out";
}

// ---------------------------------------------------------------- settings
def FILE_NAME = ".pinsfx.properties";

function settingsFile(): File {
    return new File(java.lang.System.getProperty("user.home"), FILE_NAME);
}

public function loadSettings(): Void {
    def f = settingsFile();
    if (not f.exists()) { return; }
    def p = new Properties();
    def in = new FileInputStream(f);
    try { p.load(in); } finally { in.close(); }
    def url = p.getProperty("server_url");
    if (url != null and url.trim().length() > 0) { ApiClient.baseUrl = url.trim(); }
    def t = p.getProperty("timeout_seconds");
    if (t != null) { ApiClient.timeoutMs = java.lang.Math.max(5, java.lang.Integer.parseInt(t)) * 1000; }
}

public function saveSettings(url: String, seconds: Integer): Void {
    def p = new Properties();
    p.setProperty("server_url", url);
    p.setProperty("timeout_seconds", "{seconds}");
    def out = new FileOutputStream(settingsFile());
    try { p.store(out, "PINS FX settings (no password is ever stored)"); } finally { out.close(); }
    ApiClient.baseUrl = url;
    ApiClient.timeoutMs = seconds * 1000;
}

// ---------------------------------------------------------------- background work
// A JavaFX 1.x scene must only be touched on the EDT; network work runs inside a JavaTaskBase subclass.
public class Job extends RunnableFuture {
    public-init var work: function(): Object;
    public-init var done: function(result: Object): Void;
    public-init var failed: function(message: String): Void;
    var result: Object;
    var error: String = null;

    override public function run(): Void {
        try { result = work(); } catch (e: java.lang.Exception) { error = e.getMessage(); }
    }
}

var busy: Boolean = false;
public function isBusy(): Boolean { return busy; }

/** Runs work() off the UI thread, then calls done/failed back on the UI thread. A second submit while busy is ignored (no double submit). */
public function runAsync(work: function(): Object, done: function(r: Object): Void, failed: function(m: String): Void): Void {
    if (busy) { return; }
    busy = true;
    def job = Job { work: work, done: done, failed: failed };
    def task = javafx.async.JavaTaskBase {
        override function create(): RunnableFuture { job }
        override function onDone(): Void {
            busy = false;
            if (job.error != null) { failed(job.error); } else { done(job.result); }
        }
    };
    task.start();
}
