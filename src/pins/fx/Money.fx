// PINS FX (JavaFX 1.3 edition) - money is whole cents (Long). No Number/Float arithmetic on money.
package pins.fx;

public class RuleError extends java.lang.RuntimeException {
}

public function fail(msg: String): Void {
    throw new java.lang.IllegalArgumentException(msg);
}

function digits(t: String): Boolean {
    for (k in [0..t.length() - 1]) {
        def c = t.charAt(k);
        if (c < 48 or c > 57) { return false; }
    }
    return true;
}

public function stripCommas(t: String): String {
    def sb = new java.lang.StringBuilder();
    for (k in [0..t.length() - 1]) {
        if (t.charAt(k) != 44) { sb.append(java.lang.Character.toString(t.charAt(k))); }
    }
    return sb.toString();
}

public function parse(text: String, label: String): Long {
    if (text == null or text.trim().length() == 0) { fail("{label} is required"); }
    def t = stripCommas(text.trim());
    def dot = t.indexOf(".");
    def whole = if (dot < 0) t else t.substring(0, dot);
    def frac = if (dot < 0) "" else t.substring(dot + 1);
    if (whole.length() < 1 or whole.length() > 13 or frac.length() > 2 or (dot >= 0 and frac.length() == 0)
        or not digits(whole) or not digits(frac)) {
        fail("{label} is not a valid amount");
    }
    var cents: Long = java.lang.Long.parseLong(whole) * 100;
    if (frac.length() > 0) { cents += java.lang.Long.parseLong("{frac}0".substring(0, 2)); }
    return cents;
}

public function parsePositive(text: String, label: String): Long {
    def c = parse(text, label);
    if (c <= 0) { fail("{label} must be greater than zero"); }
    return c;
}

public function decimal(cents: Long): String {
    def sign = if (cents < 0) "-" else "";
    def c = if (cents < 0) -cents else cents;
    def rest = c mod 100;
    return "{sign}{c / 100}.{if (rest < 10) "0" else ""}{rest}";
}

public function display(cents: Long): String {
    def sign = if (cents < 0) "-" else "";
    def c = if (cents < 0) -cents else cents;
    def whole = "{c / 100}";
    def sb = new java.lang.StringBuilder();
    for (k in [0..whole.length() - 1]) {
        if (k > 0 and (whole.length() - k) mod 3 == 0) { sb.append(","); }
        sb.append(java.lang.Character.toString(whole.charAt(k)));
    }
    def rest = c mod 100;
    return "{sign}{sb.toString()}.{if (rest < 10) "0" else ""}{rest}";
}
