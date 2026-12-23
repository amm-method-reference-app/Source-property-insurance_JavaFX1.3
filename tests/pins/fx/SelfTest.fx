// PINS FX self-test: pure rules only (no UI, no network). Run with: javafx -cp build pins.fx.SelfTest. NOT compiled, NOT run.
package pins.fx;

var failures = 0;
var checks = 0;

function check(name: String, ok: Boolean): Void {
    checks++;
    if (not ok) { failures++; java.lang.System.out.println("FAIL {name}"); }
}

function throws(f: function(): Void): Boolean {
    try { f(); } catch (e: java.lang.IllegalArgumentException) { return true; }
    return false;
}

check("money parse", Money.parse("1,234.5", "x") == 123450);
check("money zero frac", Money.parse("10", "x") == 1000);
check("money bad", throws(function(): Void { Money.parse("1.234", "x"); }));
check("money positive", throws(function(): Void { Money.parsePositive("0.00", "x"); }));
check("money decimal", Money.decimal(5) == "0.05");
check("money display", Money.display(123456789) == "1,234,567.89");
check("date leap", Rules.dateKey("2024-02-29") == 20240229);
check("date non leap", Rules.dateKey("2023-02-29") == -1);
check("date format", Rules.dateKey("2023/02/10") == -1);
check("future date", throws(function(): Void { Rules.pastOrToday("2999-01-01", "d"); }));
check("construction", Rules.construction(" brick ") == "BRICK");
check("construction bad", throws(function(): Void { Rules.construction("straw"); }));
check("estimate basic", Rules.estimate(25000000, 250000, "BRICK", 1995, 2010, false, Rules.DEFAULT_REFERRAL_THRESHOLD).premium == 83125);
check("estimate flood", Rules.estimate(25000000, 250000, "BRICK", 1995, 2010, true, Rules.DEFAULT_REFERRAL_THRESHOLD).premium == 103906);
check("referral threshold", Rules.estimate(50000000, 0, "STEEL", 2005, 2010, false, Rules.DEFAULT_REFERRAL_THRESHOLD).referral);
check("deductible >= sum", throws(function(): Void { Rules.deductibleCredit(100, 100); }));
check("sum > 120%", throws(function(): Void { Rules.checkSumInsured(121, 100); }));
check("claim open->settled", Rules.canMove("OPEN", "SETTLED"));
check("claim closed terminal", not Rules.canMove("CLOSED", "OPEN"));
check("claim settled->closed", Rules.canMove("SETTLED", "CLOSED"));
check("payable denied", not Rules.isPayable("DENIED"));
check("json round trip", Json.str(Json.parse("\{\"a\":\"x\\ny\"\}"), "a") == "x\ny");
check("json number", Json.lng(Json.parse("\{\"n\":42\}"), "n") == 42);
check("json quote", Json.quote("a\"b") == "\"a\\\"b\"");
check("json object", Json.object(["k", "v", "n", 3]) == "\{\"k\":\"v\",\"n\":3\}");
check("fnol empty", throws(function(): Void { Rules.checkFnol("2020-01-01", " "); }));

java.lang.System.out.println("{checks} checks, {failures} failures");
java.lang.System.exit(if (failures == 0) 0 else 1);
