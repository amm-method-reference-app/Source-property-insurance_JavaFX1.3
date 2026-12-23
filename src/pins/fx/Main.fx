// PINS FX (JavaFX 1.3 edition) - scene graph UI: login, customers, policies, claims. Controls come from javafx.scene.control (1.2+).
// UNVERIFIED: control property names (TextBox.text, ListView.items, Button.action) written from memory of the 1.x API; NOT compiled.
package pins.fx;

import javafx.scene.Scene;
import javafx.scene.Group;
import javafx.scene.control.Button;
import javafx.scene.control.CheckBox;
import javafx.scene.control.Label;
import javafx.scene.control.ListView;
import javafx.scene.control.PasswordBox;
import javafx.scene.control.TextBox;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.scene.paint.Color;
import javafx.stage.Stage;

def GAP = 8;
var status: String = "Ready";
var signedIn: Boolean = false;
var activeTab: String = "customers";

// ---- login
var userBox = TextBox { columns: 18 };
var passBox = PasswordBox { columns: 18 };
var serverBox = TextBox { columns: 28, text: bind ApiClient.baseUrl with inverse };

function doLogin(): Void {
    def u = userBox.text;
    def p = passBox.text;
    status = "Signing in...";
    Session.runAsync(function(): Object { ApiClient.login(u, p) },
        function(r: Object): Void {
            Session.setUser(r);
            passBox.text = "";
            signedIn = true;
            status = "Signed in as {Session.describe()}";
        },
        function(m: String): Void { status = m; });
}

function doLogout(): Void {
    ApiClient.logout();
    Session.clear();
    signedIn = false;
    status = "Signed out";
}

// ---- customers
var searchBox = TextBox { columns: 20 };
var customerRows: Object[] = [];
var customerList = ListView { items: bind for (c in customerRows) "{Json.str(c, "customer_ref")}  {Json.str(c, "full_name")}  {Json.str(c, "email")}" };
var detail: String = "";

function searchCustomers(): Void {
    def t = searchBox.text;
    Session.runAsync(function(): Object { ApiClient.searchCustomers(t) },
        function(r: Object): Void { customerRows = Json.elements(r); status = "{sizeof customerRows} customer(s)"; },
        function(m: String): Void { status = m; });
}

function openCustomer(): Void {
    def i = customerList.selectedIndex;
    if (i < 0 or i >= sizeof customerRows) { status = "Select a customer first"; return; }
    def id = Json.lng(customerRows[i], "customer_id");
    Session.runAsync(function(): Object { ApiClient.getCustomer(id) },
        function(r: Object): Void {
            var s = "{Json.str(r, "full_name")} ({Json.str(r, "customer_ref")})\n";
            for (p in Json.arr(r, "properties")) {
                s = "{s}Property {Json.lng(p, "property_id")}: {Json.str(p, "address_line")}, {Json.str(p, "city")} {Json.str(p, "construction")} {Json.lng(p, "year_built")}\n";
            }
            for (p in Json.arr(r, "policies")) {
                s = "{s}Policy {Json.str(p, "policy_no")} {Json.str(p, "status")} premium {Money.display(Json.lng(p, "premium"))}\n";
            }
            detail = s;
        },
        function(m: String): Void { status = m; });
}

var newName = TextBox { columns: 20 };
var newEmail = TextBox { columns: 20 };
var newPhone = TextBox { columns: 12 };
var newDob = TextBox { columns: 10 };

function createCustomer(): Void {
    if (not Session.can("CUSTOMER_WRITE")) { status = "Your role cannot create customers"; return; }
    var name: String;
    var email: String;
    var phone: String;
    var dob: String;
    try {
        name = Rules.requireText(newName.text, "Name", 80);
        email = Rules.optionalText(newEmail.text, "Email", 80);
        phone = Rules.optionalText(newPhone.text, "Phone", 20);
        Rules.pastOrToday(newDob.text, "Date of birth");
        dob = newDob.text.trim();
    } catch (e: java.lang.IllegalArgumentException) { status = e.getMessage(); return; }
    Session.runAsync(function(): Object { ApiClient.createCustomer(name, email, phone, dob) },
        function(r: Object): Void { status = "Customer {r} created"; newName.text = ""; newEmail.text = ""; newPhone.text = ""; newDob.text = ""; },
        function(m: String): Void { status = m; });
}

// ---- policies
var policyStatus = TextBox { columns: 10 };
var policyRows: Object[] = [];
var policyList = ListView { items: bind for (p in policyRows) "{Json.str(p, "policy_no")}  {Json.str(p, "status")}  {Json.str(p, "customer")}  {Money.display(Json.lng(p, "premium"))}" };
var quoteProperty = TextBox { columns: 8 };
var quoteSum = TextBox { columns: 12 };
var quoteDed = TextBox { columns: 10 };
var quoteEff = TextBox { columns: 10 };
var quoteInfo: String = "";

function searchPolicies(): Void {
    def st = if (policyStatus.text.trim().length() == 0) null else policyStatus.text.trim().toUpperCase();
    Session.runAsync(function(): Object { ApiClient.searchPolicies(st, null) },
        function(r: Object): Void { policyRows = Json.elements(r); status = "{sizeof policyRows} policy(ies)"; },
        function(m: String): Void { status = m; });
}

function selectedPolicyId(): Long {
    def i = policyList.selectedIndex;
    if (i < 0 or i >= sizeof policyRows) { return 0; }
    return Json.lng(policyRows[i], "policy_id");
}

function advance(bindIt: Boolean): Void {
    def id = selectedPolicyId();
    if (id == 0) { status = "Select a policy first"; return; }
    def perm = Session.can("POLICY_BIND");
    if (not perm) { status = "Your role cannot bind or activate"; return; }
    Session.runAsync(function(): Object { if (bindIt) ApiClient.bind(id) else ApiClient.activate(id); null },
        function(r: Object): Void { status = if (bindIt) "Policy bound" else "Policy activated"; searchPolicies(); },
        function(m: String): Void { status = m; });
}

function submitQuote(): Void {
    if (not Session.can("POLICY_QUOTE")) { status = "Your role cannot quote"; return; }
    var pid: Long;
    var sum: String;
    var ded: String;
    try {
        pid = java.lang.Long.parseLong(quoteProperty.text.trim());
        Rules.anyDate(quoteEff.text, "Effective date");
        def s = Money.parsePositive(quoteSum.text, "Sum insured");
        def d = Money.parse(quoteDed.text, "Deductible");
        def e = Rules.estimate(s, d, "BRICK", 1990, Rules.currentYear(), false, Rules.DEFAULT_REFERRAL_THRESHOLD);
        quoteInfo = "Estimate only (server premium is authoritative): {Money.display(e.premium)}{if (e.referral) " - referral: {e.reason}" else ""}";
        sum = Money.decimal(s);
        ded = Money.decimal(d);
    } catch (e: java.lang.IllegalArgumentException) { status = e.getMessage(); return; }
    def eff = quoteEff.text.trim();
    Session.runAsync(function(): Object { ApiClient.quote(pid, sum, ded, eff) },
        function(r: Object): Void { status = "Quote policy id {r} created"; },
        function(m: String): Void { status = m; });
}

// ---- claims
var claimRows: Object[] = [];
var claimList = ListView { items: bind for (c in claimRows) "{Json.str(c, "claim_no")}  {Json.str(c, "status")}  reserve {Money.display(Json.lng(c, "reserve_amt"))}  paid {Money.display(Json.lng(c, "paid_amt"))}" };
var fraudOnly = CheckBox { text: "Fraud flagged only" };
var amountBox = TextBox { columns: 12 };
var fnolPolicy = TextBox { columns: 8 };
var fnolDate = TextBox { columns: 10 };
var fnolText = TextBox { columns: 30 };

function searchClaims(): Void {
    def fo = fraudOnly.selected;
    Session.runAsync(function(): Object { ApiClient.searchClaims(null, fo) },
        function(r: Object): Void { claimRows = Json.elements(r); status = "{sizeof claimRows} claim(s)"; },
        function(m: String): Void { status = m; });
}

function selectedClaim(): Object {
    def i = claimList.selectedIndex;
    if (i < 0 or i >= sizeof claimRows) { return null; }
    return claimRows[i];
}

function claimAction(kind: String): Void {
    def c = selectedClaim();
    if (c == null) { status = "Select a claim first"; return; }
    if (not Session.can("CLAIM_WRITE")) { status = "Your role cannot work claims"; return; }
    def id = Json.lng(c, "claim_id");
    def st = Json.str(c, "status");
    var amount: String = null;
    try {
        if (kind == "reserve") {
            if (not Rules.isWorkable(st)) { status = "Reserve only while OPEN or INVESTIGATE"; return; }
            amount = Money.decimal(Money.parse(amountBox.text, "Reserve"));
        } else if (kind == "pay") {
            if (not Session.can("CLAIM_PAY")) { status = "Your role cannot pay claims"; return; }
            if (not Rules.isPayable(st)) { status = "Claim status does not allow payment"; return; }
            amount = Money.decimal(Money.parsePositive(amountBox.text, "Payment"));
        } else if (kind == "settle" and not Rules.canMove(st, "SETTLED")) { status = "Cannot settle from {st}"; return; }
        else if (kind == "deny" and not Rules.canMove(st, "DENIED")) { status = "Cannot deny from {st}"; return; }
        else if (kind == "close" and not Rules.canMove(st, "CLOSED")) { status = "Cannot close from {st}"; return; }
    } catch (e: java.lang.IllegalArgumentException) { status = e.getMessage(); return; }
    def amt = amount;
    Session.runAsync(function(): Object {
            if (kind == "reserve") ApiClient.setReserve(id, amt)
            else if (kind == "pay") ApiClient.pay(id, amt)
            else if (kind == "settle") ApiClient.settle(id)
            else if (kind == "deny") ApiClient.deny(id)
            else if (kind == "close") ApiClient.closeClaim(id)
            else ApiClient.flagFraud(id, not Json.bool(c, "fraud_flag"));
            null },
        function(r: Object): Void { status = "Claim {kind} done"; searchClaims(); },
        function(m: String): Void { status = m; });
}

function submitFnol(): Void {
    if (not Session.can("CLAIM_WRITE")) { status = "Your role cannot lodge claims"; return; }
    var pid: Long;
    var text: String;
    try {
        pid = java.lang.Long.parseLong(fnolPolicy.text.trim());
        text = Rules.checkFnol(fnolDate.text, fnolText.text);
    } catch (e: java.lang.IllegalArgumentException) { status = e.getMessage(); return; }
    def d = fnolDate.text.trim();
    Session.runAsync(function(): Object { ApiClient.fnol(pid, d, text) },
        function(r: Object): Void { status = "Claim id {r} lodged"; },
        function(m: String): Void { status = m; });
}

// ---- layout
function row(nodes: javafx.scene.Node[]): HBox { HBox { spacing: GAP, content: nodes } }

def loginView = VBox { spacing: GAP, content: [
    Label { text: "PINS - Property Insurance (JavaFX 1.3 edition, synthetic data)" },
    row([Label { text: "User" }, userBox]), row([Label { text: "Password" }, passBox]), row([Label { text: "Server" }, serverBox]),
    Button { text: "Sign in", action: doLogin } ] };

def customersView = VBox { spacing: GAP, content: [
    row([searchBox, Button { text: "Search", action: searchCustomers }, Button { text: "Open", action: openCustomer }]),
    customerList, Label { text: bind detail },
    row([Label { text: "New:" }, newName, newEmail, newPhone, newDob, Button { text: "Create", action: createCustomer }]) ] };

def policiesView = VBox { spacing: GAP, content: [
    row([Label { text: "Status" }, policyStatus, Button { text: "Search", action: searchPolicies },
        Button { text: "Bind", action: function() { advance(true) } }, Button { text: "Activate", action: function() { advance(false) } }]),
    policyList,
    row([Label { text: "Quote: property id" }, quoteProperty, quoteSum, quoteDed, quoteEff, Button { text: "Quote", action: submitQuote }]),
    Label { text: bind quoteInfo } ] };

def claimsView = VBox { spacing: GAP, content: [
    row([fraudOnly, Button { text: "Search", action: searchClaims }, Label { text: "Amount" }, amountBox]),
    claimList,
    row([Button { text: "Reserve", action: function() { claimAction("reserve") } }, Button { text: "Pay", action: function() { claimAction("pay") } },
        Button { text: "Settle", action: function() { claimAction("settle") } }, Button { text: "Deny", action: function() { claimAction("deny") } },
        Button { text: "Close", action: function() { claimAction("close") } }, Button { text: "Toggle fraud", action: function() { claimAction("fraud") } }]),
    row([Label { text: "FNOL: policy id" }, fnolPolicy, fnolDate, fnolText, Button { text: "Lodge", action: submitFnol }]) ] };

Stage {
    title: "PINS FX"
    width: 1000
    height: 640
    scene: Scene {
        fill: Color.WHITE
        content: [
            VBox { translateX: 10, translateY: 10, spacing: GAP, content: [
                row([Button { text: "Customers", disable: bind not signedIn, action: function() { activeTab = "customers" } },
                     Button { text: "Policies", disable: bind not signedIn, action: function() { activeTab = "policies" } },
                     Button { text: "Claims", disable: bind not signedIn, action: function() { activeTab = "claims" } },
                     Button { text: "Sign out", disable: bind not signedIn, action: doLogout }]),
                Group { content: bind [
                    if (not signedIn) loginView else if (activeTab == "customers") customersView
                    else if (activeTab == "policies") policiesView else claimsView ] },
                Label { text: bind status } ] } ]
    }
}

Session.loadSettings();
