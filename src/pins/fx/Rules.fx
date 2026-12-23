// PINS FX (JavaFX 1.3 edition) - client-side validation, display-only premium estimate and status machines.
// Constants mirror backend/pins/rules.py (checked by tools/qa/contract-check.py). The server stays authoritative.
package pins.fx;

public def BASE_RATE_BP = 35;
public def WOOD = 130;
public def BRICK = 100;
public def CONCRETE = 90;
public def STEEL = 85;
public def DEFAULT_REFERRAL_THRESHOLD: Long = 50000000;

public function requireText(v: String, label: String, max: Integer): String {
    if (v == null or v.trim().length() == 0) { Money.fail("{label} is required"); }
    def t = v.trim();
    if (t.length() > max) { Money.fail("{label} is longer than {max} characters"); }
    return t;
}

public function optionalText(v: String, label: String, max: Integer): String {
    if (v == null or v.trim().length() == 0) { return null; }
    return requireText(v, label, max);
}

function isLeap(y: Integer): Boolean {
    return (y mod 4 == 0 and y mod 100 != 0) or y mod 400 == 0;
}

/** Returns yyyymmdd as an Integer, or -1 when the text is not a real calendar date in yyyy-MM-dd form. */
public function dateKey(t: String): Integer {
    if (t == null or t.length() != 10 or t.charAt(4) != 45 or t.charAt(7) != 45) { return -1; }
    def y = tryInt(t.substring(0, 4));
    def m = tryInt(t.substring(5, 7));
    def d = tryInt(t.substring(8, 10));
    if (y < 1 or m < 1 or m > 12 or d < 1) { return -1; }
    def dim = [31, if (isLeap(y)) 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (d > dim[m - 1]) { return -1; }
    return y * 10000 + m * 100 + d;
}

function tryInt(t: String): Integer {
    for (k in [0..t.length() - 1]) {
        if (t.charAt(k) < 48 or t.charAt(k) > 57) { return -1; }
    }
    return java.lang.Integer.parseInt(t);
}

public function todayKey(): Integer {
    def c = java.util.Calendar.getInstance();
    return c.get(java.util.Calendar.YEAR) * 10000 + (c.get(java.util.Calendar.MONTH) + 1) * 100 + c.get(java.util.Calendar.DAY_OF_MONTH);
}

public function currentYear(): Integer {
    return java.util.Calendar.getInstance().get(java.util.Calendar.YEAR);
}

public function pastOrToday(t: String, label: String): Integer {
    def k = dateKey(t);
    if (k < 0) { Money.fail("{label} must be a date in yyyy-MM-dd form"); }
    if (k > todayKey()) { Money.fail("{label} cannot be in the future"); }
    return k;
}

public function anyDate(t: String, label: String): Integer {
    def k = dateKey(t);
    if (k < 0) { Money.fail("{label} must be a date in yyyy-MM-dd form"); }
    return k;
}

public function yearBuilt(t: String): Integer {
    def v = tryInt(if (t == null) "" else t.trim());
    if (v < 1700 or v > currentYear()) { Money.fail("Year built must be between 1700 and the current year"); }
    return v;
}

public function construction(v: String): String {
    if (v == null) { Money.fail("Construction is required"); }
    def t = v.trim().toUpperCase();
    if (t != "WOOD" and t != "BRICK" and t != "CONCRETE" and t != "STEEL") { Money.fail("Unknown construction type: {v}"); }
    return t;
}

public function constructionFactor(c: String): Integer {
    def t = construction(c);
    if (t == "WOOD") { return WOOD; }
    if (t == "BRICK") { return BRICK; }
    if (t == "CONCRETE") { return CONCRETE; }
    return STEEL;
}

public function ageFactor(year: Integer, now: Integer): Integer {
    def age = now - year;
    if (age < 0) { Money.fail("Year built is in the future"); }
    if (age <= 10) { return 90; }
    if (age <= 40) { return 100; }
    if (age <= 70) { return 115; }
    return 135;
}

public function deductibleCredit(ded: Long, sum: Long): Integer {
    if (ded < 0 or ded >= sum) { Money.fail("Deductible must be between 0 and the sum insured"); }
    def pct = ded * 100 / sum;
    if (pct >= 2) { return 90; }
    if (pct >= 1) { return 95; }
    return 100;
}

public class Estimate {
    public var premium: Long;
    public var referral: Boolean;
    public var reason: String;
}

public function estimate(sum: Long, ded: Long, cons: String, year: Integer, now: Integer, flood: Boolean, threshold: Long): Estimate {
    if (sum <= 0) { Money.fail("Sum insured must be greater than zero"); }
    var p: Long = sum * BASE_RATE_BP / 10000;
    p = p * constructionFactor(cons) / 100;
    p = p * ageFactor(year, now) / 100;
    p = p * deductibleCredit(ded, sum) / 100;
    if (flood) { p = p * 125 / 100; }
    def e = Estimate { premium: p };
    if (sum >= threshold) { e.referral = true; e.reason = "Sum insured at or above referral threshold"; }
    else if (flood and ageFactor(year, now) >= 135) { e.referral = true; e.reason = "Old building in flood zone"; }
    return e;
}

public function checkSumInsured(sum: Long, replacement: Long): Void {
    if (sum > replacement * 120 / 100) { Money.fail("Sum insured exceeds 120% of replacement value"); }
}

public function isWorkable(s: String): Boolean { return s == "OPEN" or s == "INVESTIGATE"; }
public function isPayable(s: String): Boolean { return s == "OPEN" or s == "INVESTIGATE" or s == "SETTLED"; }

public function canMove(from: String, to: String): Boolean {
    if (from == "OPEN") { return to == "INVESTIGATE" or to == "SETTLED" or to == "DENIED"; }
    if (from == "INVESTIGATE") { return to == "SETTLED" or to == "DENIED"; }
    if (from == "SETTLED" or from == "DENIED") { return to == "CLOSED"; }
    return false;
}

public function canBind(s: String): Boolean { return s == "QUOTE"; }
public function canActivate(s: String): Boolean { return s == "BOUND"; }
public function canClaim(s: String): Boolean { return s == "ACTIVE"; }

public function checkFnol(lossDate: String, description: String): String {
    pastOrToday(lossDate, "Loss date");
    return requireText(description, "Description", 400);
}
