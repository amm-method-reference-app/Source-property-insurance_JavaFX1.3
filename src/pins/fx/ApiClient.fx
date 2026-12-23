// PINS FX (JavaFX 1.3 edition) - the only module that talks to the PINS backend (java.net.HttpURLConnection, desktop profile).
// Every backend call goes through invoke() as: invoke("group/method", ["arg", value, "arg", value]). Protocol: docs/CLIENT_SPEC.md section 2.
// NOT compiled: no JavaFX SDK 1.3 / JDK available when this was written.
package pins.fx;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

public class ApiError extends java.lang.RuntimeException {
    public var code: String;
    public var httpStatus: Integer;
    public var network: Boolean;
}

public var baseUrl: String = "http://127.0.0.1:8085";
public var timeoutMs: Integer = 15000;
var token: String = null;

public function isSignedIn(): Boolean { return token != null; }

function apiError(msg: String, status: Integer, code: String, net: Boolean): ApiError {
    def e = new ApiError(msg);
    e.httpStatus = status;
    e.code = code;
    e.network = net;
    return e;
}

function post(path: String, body: String, tok: String): Object {
    var conn: HttpURLConnection = null;
    try {
        conn = new URL("{baseUrl}{path}").openConnection() as HttpURLConnection;
        conn.setRequestMethod("POST");
        conn.setConnectTimeout(timeoutMs);
        conn.setReadTimeout(timeoutMs);
        conn.setDoOutput(true);
        conn.setRequestProperty("Content-Type", "application/json");
        if (tok != null) { conn.setRequestProperty("X-Pins-Token", tok); }
        def bytes = body.getBytes("UTF-8");
        conn.setRequestProperty("Content-Length", "{bytes.length}");
        def out = conn.getOutputStream();
        out.write(bytes);
        out.close();
        def status = conn.getResponseCode();
        def stream = if (status >= 400) conn.getErrorStream() else conn.getInputStream();
        def rd = new BufferedReader(new InputStreamReader(stream, "UTF-8"));
        def sb = new java.lang.StringBuilder();
        var line = rd.readLine();
        while (line != null) { sb.append(line); line = rd.readLine(); }
        rd.close();
        def reply = Json.parse(sb.toString());
        if (not Json.bool(reply, "ok")) {
            throw apiError(Json.str(reply, "message"), status, Json.str(reply, "code"), false);
        }
        return reply;
    } catch (e: java.io.IOException) {
        throw apiError("Cannot reach the PINS server at {baseUrl}", 0, "network", true);
    } finally {
        if (conn != null) { conn.disconnect(); }
    }
}

function data(reply: Object): Object {
    return (reply as java.util.Map).get("data");
}

public function login(userName: String, password: String): Object {
    def reply = post("/api/login", Json.object(["username", userName, "password", password]), null);
    token = Json.str(data(reply), "token");
    if (token == null) { throw apiError("The server did not return a session", 200, "protocol", false); }
    return whoAmI();
}

public function logout(): Void {
    if (token == null) { return; }
    try { post("/api/logout", "\{\}", token); } catch (e: ApiError) { }
    token = null;
}

public function forgetSession(): Void { token = null; }

function invoke(route: String, args: Object[]): Object {
    if (token == null) { throw apiError("Not signed in", 401, "auth_required", false); }
    try {
        return data(post("/api/{route}", Json.object(args), token));
    } catch (e: ApiError) {
        if (e.code == "auth_required") { token = null; }
        throw e;
    }
}

public function whoAmI(): Object {
    return invoke("auth/whoami", []);
}

public function searchCustomers(text: String): Object {
    return invoke("customers/search", ["text", text]);
}

public function getCustomer(customerId: Long): Object {
    return invoke("customers/get", ["customer_id", customerId]);
}

public function createCustomer(name: String, email: String, phone: String, dob: String): Long {
    return (invoke("customers/create", ["name", name, "email", email, "phone", phone, "dob", dob]) as java.lang.Number).longValue();
}

public function updateCustomer(customerId: Long, email: String, phone: String): Void {
    invoke("customers/update", ["customer_id", customerId, "email", email, "phone", phone]);
}

public function addProperty(customerId: Long, address: String, city: String, region: String, year: Integer,
                            construction: String, replacement: String, flood: Boolean): Long {
    return (invoke("customers/add_property", ["customer_id", customerId, "address", address, "city", city, "region", region,
        "year_built", year, "construction", construction, "replacement_value", replacement, "flood_zone", flood]) as java.lang.Number).longValue();
}

public function searchPolicies(status: String, text: String): Object {
    return invoke("policies/search", ["status", status, "text", text]);
}

public function getPolicy(policyId: Long): Object {
    return invoke("policies/get", ["policy_id", policyId]);
}

public function quote(propertyId: Long, sumInsured: String, deductible: String, effective: String): Long {
    return (invoke("policies/quote", ["property_id", propertyId, "sum_insured", sumInsured, "deductible", deductible,
        "effective", effective]) as java.lang.Number).longValue();
}

public function bind(policyId: Long): Void {
    invoke("policies/bind", ["policy_id", policyId]);
}

public function activate(policyId: Long): Void {
    invoke("policies/activate", ["policy_id", policyId]);
}

public function searchClaims(status: String, fraudOnly: Boolean): Object {
    return invoke("claims/search", ["status", status, "fraud_only", fraudOnly]);
}

public function getClaim(claimId: Long): Object {
    return invoke("claims/get", ["claim_id", claimId]);
}

public function fnol(policyId: Long, lossDate: String, description: String): Long {
    return (invoke("claims/fnol", ["policy_id", policyId, "loss_date", lossDate, "description", description]) as java.lang.Number).longValue();
}

public function setReserve(claimId: Long, reserve: String): Void {
    invoke("claims/set_reserve", ["claim_id", claimId, "reserve", reserve]);
}

public function pay(claimId: Long, amount: String): Long {
    return (invoke("claims/pay", ["claim_id", claimId, "amount", amount]) as java.lang.Number).longValue();
}

public function settle(claimId: Long): Void {
    invoke("claims/settle", ["claim_id", claimId]);
}

public function deny(claimId: Long): Void {
    invoke("claims/deny", ["claim_id", claimId]);
}

public function closeClaim(claimId: Long): Void {
    invoke("claims/close", ["claim_id", claimId]);
}

public function flagFraud(claimId: Long, flag: Boolean): Void {
    invoke("claims/flag_fraud", ["claim_id", claimId, "flag", flag]);
}
