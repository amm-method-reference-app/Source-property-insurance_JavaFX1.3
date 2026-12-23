// PINS FX (JavaFX 1.3 edition) - hand-written JSON reader/writer. Objects become java.util.HashMap, arrays java.util.ArrayList.
// Written from memory of JavaFX Script 1.x syntax; NOT compiled (no JavaFX SDK 1.3 on the authoring machine).
package pins.fx;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.util.List;

class Parser {
    var s: String;
    var i: Integer = 0;

    function skip(): Void {
        while (i < s.length() and s.charAt(i) <= 32) { i++; }
    }

    function fail(msg: String): Void {
        throw new java.lang.IllegalArgumentException("JSON: {msg} at {i}");
    }

    function value(): Object {
        skip();
        if (i >= s.length()) { fail("unexpected end"); }
        def c = s.charAt(i);
        if (c == 123) { return readObject(); }
        if (c == 91) { return readArray(); }
        if (c == 34) { return readString(); }
        if (s.startsWith("true", i)) { i += 4; return java.lang.Boolean.TRUE; }
        if (s.startsWith("false", i)) { i += 5; return java.lang.Boolean.FALSE; }
        if (s.startsWith("null", i)) { i += 4; return null; }
        return readNumber();
    }

    function readObject(): Object {
        def m = new HashMap();
        i++;
        skip();
        if (s.charAt(i) == 125) { i++; return m; }
        while (true) {
            skip();
            def k = readString();
            skip();
            if (s.charAt(i) != 58) { fail("colon expected"); }
            i++;
            m.put(k, value());
            skip();
            def c = s.charAt(i);
            i++;
            if (c == 125) { return m; }
            if (c != 44) { fail("comma expected"); }
        }
        return m;
    }

    function readArray(): Object {
        def a = new ArrayList();
        i++;
        skip();
        if (s.charAt(i) == 93) { i++; return a; }
        while (true) {
            a.add(value());
            skip();
            def c = s.charAt(i);
            i++;
            if (c == 93) { return a; }
            if (c != 44) { fail("comma expected"); }
        }
        return a;
    }

    function readString(): String {
        if (s.charAt(i) != 34) { fail("string expected"); }
        i++;
        def sb = new java.lang.StringBuilder();
        while (i < s.length() and s.charAt(i) != 34) {
            var c = s.charAt(i);
            if (c == 92) {
                i++;
                def e = s.charAt(i);
                if (e == 110) { sb.append("\n"); }
                else if (e == 116) { sb.append("\t"); }
                else if (e == 117) { sb.append(java.lang.Character.toString(java.lang.Integer.parseInt(s.substring(i + 1, i + 5), 16) as Character)); i += 4; }
                else { sb.append(java.lang.Character.toString(e)); }
            } else {
                sb.append(java.lang.Character.toString(c));
            }
            i++;
        }
        i++;
        return sb.toString();
    }

    function readNumber(): Object {
        def start = i;
        while (i < s.length() and "-+.eE0123456789".indexOf(s.charAt(i)) >= 0) { i++; }
        if (i == start) { fail("value expected"); }
        return java.lang.Long.valueOf(java.lang.Long.parseLong(s.substring(start, i)));
    }
}

public function parse(text: String): Object {
    def p = Parser { s: text };
    def v = p.value();
    p.skip();
    if (p.i < text.length()) { p.fail("trailing text"); }
    return v;
}

function member(o: Object, key: String): Object {
    if (o instanceof Map) { return (o as Map).get(key); }
    return null;
}

public function str(o: Object, key: String): String {
    def v = member(o, key);
    if (v == null) { return null; }
    return v.toString();
}

public function lng(o: Object, key: String): Long {
    def v = member(o, key);
    if (v instanceof java.lang.Number) { return (v as java.lang.Number).longValue(); }
    return 0;
}

public function bool(o: Object, key: String): Boolean {
    def v = member(o, key);
    return java.lang.Boolean.TRUE.equals(v);
}

public function arr(o: Object, key: String): Object[] {
    def v = member(o, key);
    if (v instanceof List) { return for (x in (v as List).toArray()) x; }
    return [];
}

public function elements(o: Object): Object[] {
    if (o instanceof List) { return for (x in (o as List).toArray()) x; }
    return [];
}

/** Quote and escape a string for a JSON body. */
public function quote(t: String): String {
    def sb = new java.lang.StringBuilder("\"");
    for (k in [0..t.length() - 1]) {
        def c = t.charAt(k);
        if (c == 34) { sb.append("\\\""); }
        else if (c == 92) { sb.append("\\\\"); }
        else if (c == 10) { sb.append("\\n"); }
        else if (c < 32) { sb.append(" "); }
        else { sb.append(java.lang.Character.toString(c)); }
    }
    sb.append("\"");
    return sb.toString();
}

/** Builds {"a":v,...} from alternating name, value pairs. Value kinds: String (quoted), Boolean, Number (bare), null. */
public function object(pairs: Object[]): String {
    def sb = new java.lang.StringBuilder("\{");
    var n = 0;
    while (n + 1 < sizeof pairs) {
        if (n > 0) { sb.append(","); }
        sb.append(quote(pairs[n].toString()));
        sb.append(":");
        def v = pairs[n + 1];
        if (v == null) { sb.append("null"); }
        else if (v instanceof java.lang.String) { sb.append(quote(v.toString())); }
        else { sb.append(v.toString()); }
        n += 2;
    }
    sb.append("\}");
    return sb.toString();
}
