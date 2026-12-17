# laetus.awk: extra colours for Kakoune that VS Code gets from its language server.
#   awk -v sv=0|1 -f laetus.awk FILE   prints one Kakoune command setting laetus_ranges.
# All languages: rainbow brackets (gold, orchid, sky). Only matched pairs are coloured and counted
#   for depth; a stray closing bracket is red. SystemVerilog also pairs begin/end, module/endmodule, ...
# C/C++ only: parameters (orange), class members and member access (blue), lambda init-captures
#   (blue), enumerators (orange, like every other constant), function-pointer stars (white),
#   functions used by name without a call (green), and overloaded operators (green): stream << >>,
#   -> and == on smart pointers, string ==/+, and operators your own classes overload.
# All languages: macro parameters are orange in the macro body too.
# Written for mawk and POSIX awk; run with LC_ALL=C so columns are bytes, like Kakoune's.

function tok(ln, col, txt, kind) {
    nt++; Tln[nt] = ln; Tcol[nt] = col; Ttxt[nt] = txt; Tkind[nt] = kind
    Tpp[nt] = inpp; Tface[nt] = ""; Tmate[nt] = 0
}
function push(k, want) { sp++; stk[sp] = k; swant[sp] = want }
function closeit(k, want, isword,    j) {
    for (j = sp; j >= 1; j--) if (swant[j] == want) break
    if (j < 1) { if (!isword) Tface[k] = "laetus_bad_bracket"; return }
    Tmate[k] = stk[j]; Tmate[stk[j]] = k; sp = j - 1
}
# ---- helpers over the list S of non-preprocessor tokens (positions 1..ns) ----
function tx(q) { return (q >= 1 && q <= ns) ? Ttxt[S[q]] : "" }
function isid(q) { return q >= 1 && q <= ns && Tkind[S[q]] == "id" }
function mate(q,    m) { m = Tmate[S[q]]; return m ? Spos[m] : 0 }
function setf(q, f) { if (q >= 1 && q <= ns) Tface[S[q]] = f }
function qualified(q) { return tx(q - 1) == "." || tx(q - 1) == "->" || tx(q - 1) == "::" || tx(q + 1) == "::" }
# from a "<" at q, return the position of its closing ">" (0 if none)
function angle_close(q,    d, t) {
    d = 0
    for (; q <= ns; q++) {
        t = tx(q)
        if (t == "<") d++
        else if (t == ">") { d--; if (d == 0) return q }
        else if (t == ">>") { d -= 2; if (d <= 0) return q }
        else if (t == ";" || t == "{" || t == "}") return 0
        else if ((t == "(" || t == "[") && mate(q)) q = mate(q)
    }
    return 0
}
# Name of one declaration [a, b] such as "const std::vector<int>& values = {}" ("" if unnamed).
# Sets fnptr to the star's position for "int (*op)(int)".
function decl_name(a, b,    q, t, d, segs, last, lastq) {
    fnptr = 0
    for (q = a; q < b; q++)
        if (tx(q) == "(" && tx(q + 1) == "*" && isid(q + 2) && tx(q + 3) == ")") { fnptr = q + 1; return q + 2 }
    segs = 0; last = ""; d = 0
    for (q = a; q <= b; q++) {
        t = tx(q)
        if (d == 0 && (t == "=" || t == "[" || t == "{" || t == ":")) break
        if (t == "<") { d++; continue }
        if (t == ">") { d--; continue }
        if (t == ">>") { d -= 2; continue }
        if (t == "(" && mate(q)) { q = mate(q); continue }
        if (d > 0 || !isid(q) || (t in CV)) continue
        if (tx(q - 1) == "::") { last = ""; continue }   # part of a qualified type name
        segs++; last = t; lastq = q
    }
    if (segs < 2 || last == "" || (last in BUILTIN) || tx(lastq + 1) == "::") return 0
    return lastq
}
# split [a, b] at top-level commas and collect each declared name into NAMES (also returns count)
function collect_names(a, b,    q, s, d, t, n, p) {
    s = a; d = 0; n = 0
    for (q = a; q <= b + 1; q++) {
        t = (q <= b) ? tx(q) : ","
        if ((t == "(" || t == "[" || t == "{") && mate(q)) { q = mate(q); continue }
        if (t == "<") d++
        else if (t == ">") d--
        else if (t == ">>") d -= 2
        else if (t == "," && d <= 0) {
            if (q > s) { p = decl_name(s, q - 1); if (p) { NAMES[tx(p)] = 1; n++ } if (fnptr) setf(fnptr, "laetus_plain") }
            s = q + 1; d = 0
        }
    }
    return n
}
BEGIN {
    OPENKW["begin"] = "end"; OPENKW["case"] = "endcase"; OPENKW["casex"] = "endcase"; OPENKW["casez"] = "endcase"
    OPENKW["checker"] = "endchecker"; OPENKW["class"] = "endclass"; OPENKW["clocking"] = "endclocking"
    OPENKW["function"] = "endfunction"; OPENKW["generate"] = "endgenerate"; OPENKW["covergroup"] = "endgroup"
    OPENKW["interface"] = "endinterface"; OPENKW["module"] = "endmodule"; OPENKW["package"] = "endpackage"
    OPENKW["primitive"] = "endprimitive"; OPENKW["program"] = "endprogram"; OPENKW["property"] = "endproperty"
    OPENKW["sequence"] = "endsequence"; OPENKW["specify"] = "endspecify"; OPENKW["table"] = "endtable"; OPENKW["task"] = "endtask"
    for (k in OPENKW) CLOSEKW[OPENKW[k]] = 1
    n = split("if for while switch catch return sizeof alignof alignas decltype noexcept static_assert throw new delete typeid requires co_await co_yield co_return and or not case else do", a, " ")
    for (i = 1; i <= n; i++) NOTFN[a[i]] = 1
    n = split("void bool char wchar_t char8_t char16_t char32_t short int long float double signed unsigned auto", a, " ")
    for (i = 1; i <= n; i++) { BUILTIN[a[i]] = 1; NOTFN[a[i]] = 1 }
    n = split("const volatile constexpr consteval constinit static inline extern mutable register thread_local struct class typename enum union virtual explicit friend", a, " ")
    for (i = 1; i <= n; i++) CV[a[i]] = 1
    n = split(":: -> << >> == != <= >= && || ++ -- += -= *= /= %= &= |= ^= .* ##", a, " ")
    for (i = 1; i <= n; i++) OP2[a[i]] = 1
    n = split("<<= >>= ... ->* <=>", a, " ")
    for (i = 1; i <= n; i++) OP3[a[i]] = 1
    n = split("cout cerr clog cin wcout wcerr wclog wcin", a, " ")
    for (i = 1; i <= n; i++) STREAM[a[i]] = 1
    n = split("= ; , ) { ( [", a, " ")
    for (i = 1; i <= n; i++) DECLEND[a[i]] = 1
    n = split("= , ( & return :", a, " ")
    for (i = 1; i <= n; i++) REFBEFORE[a[i]] = 1
    n = split(", ) ;", a, " ")
    for (i = 1; i <= n; i++) REFAFTER[a[i]] = 1
    n = split(". -> [ ( ::", a, " ")
    for (i = 1; i <= n; i++) POSTFIX[a[i]] = 1
    n = split("+ - * / % ^ & | < > <= >= == != += -= *= /= %= ^= &= |= << >> <<= >>= && || <=>", a, " ")
    for (i = 1; i <= n; i++) OVLOP[a[i]] = 1
    n = split("using typedef friend static_assert template enum class struct union namespace return", a, " ")
    for (i = 1; i <= n; i++) SKIPSTMT[a[i]] = 1
    blk = 0; raw = ""; inpp = 0; ppcont = 0
}
# ---------------- tokenizer ----------------
{
    line = $0; n = length(line); i = 1
    if (!sv) {
        if (ppcont) inpp = 1
        else inpp = (!blk && raw == "" && line ~ /^[ \t]*#/)
        ppcont = (inpp && line ~ /\\$/)
    }
    CONT[NR] = (line ~ /\\$/)
    while (i <= n) {
        if (raw != "") {
            p = index(substr(line, i), raw)
            if (p == 0) { i = n + 1; break }
            i += p - 1 + length(raw); raw = ""; continue
        }
        c = substr(line, i, 1); two = substr(line, i, 2)
        if (blk) { if (two == "*/") { blk = 0; i += 2 } else i++; continue }
        if (c == " " || c == "\t" || c == "\r") { i++; continue }
        if (two == "//") break
        if (two == "/*") { blk = 1; i += 2; continue }
        if (c == "\"") {
            for (i++; i <= n; i++) { d = substr(line, i, 1); if (d == "\\") i++; else if (d == "\"") { i++; break } }
            continue
        }
        if (!sv && c == "'") {
            j = i + 1; if (substr(line, j, 1) == "\\") j += 2; else j++
            while (j <= n && j < i + 12 && substr(line, j, 1) != "'") j++
            if (substr(line, j, 1) == "'") { i = j + 1; continue }
        }
        if (c ~ /[0-9]/ || (c == "." && substr(line, i + 1, 1) ~ /[0-9]/)) {
            j = i + 1
            while (j <= n) {
                d = substr(line, j, 1)
                if (d ~ /[0-9A-Za-z_.']/) j++
                else if (d ~ /[-+]/ && substr(line, j - 1, 1) ~ /[eEpP]/ && substr(line, i, 2) !~ /^0[xX]/) j++
                else break
            }
            tok(NR, i, substr(line, i, j - i), "num"); i = j; continue
        }
        if (c ~ /[A-Za-z_$`]/) {
            j = i + 1
            while (j <= n && substr(line, j, 1) ~ /[A-Za-z0-9_$]/) j++
            w = substr(line, i, j - i)
            if (!sv && substr(line, j, 1) == "\"" && w ~ /^(R|u8R|uR|UR|LR)$/) {
                k = index(substr(line, j + 1), "(")
                if (k) { raw = ")" substr(line, j + 1, k - 1) "\""; i = j + k + 1; continue }
            }
            if (!sv && substr(line, j, 1) == "\"" && w ~ /^(u8|u|U|L)$/) { i = j; continue }
            tok(NR, i, w, "id"); i = j; continue
        }
        if (c ~ /[][(){}]/) { tok(NR, i, c, "br"); i++; continue }
        if (substr(line, i, 3) in OP3) { tok(NR, i, substr(line, i, 3), "op"); i += 3; continue }
        if (two in OP2) { tok(NR, i, two, "op"); i += 2; continue }
        tok(NR, i, c, "op"); i++
    }
}
END {
    # ---------------- bracket pairs ----------------
    sp = 0
    for (k = 1; k <= nt; k++) {
        t = Ttxt[k]
        if (Tkind[k] == "br") {
            if (t == "(") push(k, ")"); else if (t == "[") push(k, "]"); else if (t == "{") push(k, "}")
            else closeit(k, t, 0)
        } else if (sv && Tkind[k] == "id" && !(k > 1 && Ttxt[k - 1] == "." && Tln[k - 1] == Tln[k])) {
            if (t in OPENKW) push(k, OPENKW[t])
            else if (t in CLOSEKW) closeit(k, t, 1)
        }
    }
    depth = 0
    for (k = 1; k <= nt; k++) {
        if (!Tmate[k]) continue
        if (Tmate[k] > k) { Tface[k] = "rainbow" (depth % 3 + 1); depth++ }
        else { depth--; Tface[k] = Tface[Tmate[k]] }
    }
    if (!sv) semantic()
    macro_params()
    printf "set-option buffer laetus_ranges %%val{timestamp}"
    for (k = 1; k <= nt; k++)
        if (Tface[k] != "") printf " %d.%d+%d|%s", Tln[k], Tcol[k], length(Ttxt[k]), Tface[k]
    printf "\n"
}
function semantic(    k, q, m, j, t, b, be, cs, ce, a, s, d, n, r, first, sd, sb, pd, bd, instream) {
    ns = 0
    for (k = 1; k <= nt; k++) if (!Tpp[k]) { ns++; S[ns] = k; Spos[k] = ns }

    for (q = 1; q <= ns; q++) {
        t = tx(q)
        # ---- class / struct / union bodies: members are blue inside the body ----
        if ((t == "class" || t == "struct" || t == "union") && tx(q - 1) != "enum" && isid(q + 1)) {
            j = q + 1
            while (j <= ns && (isid(j) || tx(j) == "::")) j++
            if (tx(j) == "<") j = angle_close(j) + 1
            if (tx(j) == "final") j++
            if (tx(j) == ":") {
                for (j++; j <= ns; j++) {
                    if (tx(j) == "<") { j = angle_close(j); if (!j) break; continue }
                    if (tx(j) == "{" || tx(j) == ";" || tx(j) == ")" || tx(j) == ">") break
                }
            }
            if (j && tx(j) == "{" && mate(j)) {
                b = j; be = mate(j); split("", NAMES); s = b + 1; cname = tx(q + 1); CLASSNAME[cname] = 1
                for (r = b + 1; r < be; r++) if (tx(r) == "operator" && Tkind[S[r + 1]] == "op") OVL[cname SUBSEP tx(r + 1)] = 1
                for (r = b + 1; r < be; r++) {
                    t = tx(r)
                    if ((t == "public" || t == "private" || t == "protected") && tx(r + 1) == ":") { r++; s = r + 1; continue }
                    if (t == "(" && mate(r)) { r = mate(r); continue }
                    if (t == "[" && mate(r)) { r = mate(r); continue }
                    if (t == "{" && mate(r)) {
                        # a function body ends the statement; a brace initializer does not
                        for (j = s; j < r; j++) if (tx(j) == "(") break
                        r = mate(r); if (j < r && tx(j) == "(") s = r + 1
                        continue
                    }
                    if (t == ";") {
                        first = tx(s)
                        if (r > s && !(first in SKIPSTMT)) {
                            for (j = s; j < r; j++) if (tx(j) == "(" || tx(j) == "=") break
                            if (tx(j) != "(") collect_names(s, r - 1)
                        }
                        s = r + 1
                    }
                }
                for (r = b + 1; r < be; r++)
                    if (isid(r) && (tx(r) in NAMES) && !qualified(r) && tx(r + 1) != "(") setf(r, "laetus_class")
            }
        }
        # ---- enumerators are white ----
        if (t == "enum") {
            for (j = q + 1; j <= ns && tx(j) != "{" && tx(j) != ";"; j++) ;
            if (tx(j) == "{" && mate(j)) {
                be = mate(j)
                for (r = j + 1; r < be; r++) {
                    if ((tx(r - 1) == "{" || tx(r - 1) == ",") && isid(r)) setf(r, "value")
                    if ((tx(r) == "(" || tx(r) == "{" || tx(r) == "[") && mate(r)) r = mate(r)
                }
            }
        }
        # ---- member access: x.y and p->y (not calls) ----
        if (isid(q) && (tx(q - 1) == "." || tx(q - 1) == "->") && tx(q + 1) != "(" && tx(q + 1) != "<" && tx(q + 1) != "{" && tx(q + 1) != "::" && !(t in BUILTIN) && !(t in CV)) setf(q, "laetus_class")
        # ---- smart pointer and string variables ----
        if (isid(q) && tx(q - 1) == "auto" && tx(q + 1) == "=" && tx(q + 2) == "std" && tx(q + 4) ~ /^make_(unique|shared)$/) PTR[t] = 1
        if (isid(q) && tx(q - 1) == ">" && tx(q + 1) != "(") {
            for (j = q - 2; j > q - 40 && j >= 1 && tx(j) != "<"; j--) ;
            if (tx(j - 1) ~ /^(unique_ptr|shared_ptr)$/) PTR[t] = 1
        }
        if (isid(q) && (tx(q - 1) == "string" || tx(q - 1) == "string_view") && tx(q - 2) == "::" && tx(q + 1) != "(") STR[t] = 1
        # ---- variables holding a lambda ----
        if (isid(q) && tx(q - 1) == "auto" && tx(q + 1) == "=" && tx(q + 2) == "[") { setf(q, "function"); FNDEF[t] = 1 }
        # ---- function definitions and lambdas: parameters ----
        if (t == "(" && mate(q)) {
            m = mate(q); a = q - 1; isl = (tx(a) == "]")
            if (!isl && !(isid(a) && !(tx(a) in NOTFN)) && tx(a - 1) != "operator") continue
            body = 0; j = m + 1
            while (j <= ns) {
                t = tx(j)
                if (t == "const" || t == "override" || t == "final" || t == "volatile" || t == "mutable" || t == "constexpr" || t == "&" || t == "&&") { j++; continue }
                if (t == "noexcept") { j++; if (tx(j) == "(" && mate(j)) j = mate(j) + 1; continue }
                if (t == "->") {
                    for (j++; j <= ns; j++) {
                        if (tx(j) == "<") { j = angle_close(j); if (!j) break; continue }
                        if (!(isid(j) || tx(j) == "::" || tx(j) == "*" || tx(j) == "&" || tx(j) == "&&")) break
                    }
                    if (!j) break
                    continue
                }
                if (t == ":" && !isl) {
                    ok = 0
                    for (j++; j <= ns; ) {
                        while (j <= ns && (isid(j) || tx(j) == "::")) j++
                        if (tx(j) == "<") { j = angle_close(j); if (!j) break; j++ }
                        if ((tx(j) == "(" || tx(j) == "{") && mate(j)) { j = mate(j) + 1; ok = 1 } else { ok = 0; break }
                        if (tx(j) == ",") { j++; continue }
                        break
                    }
                    if (!ok) break
                    continue
                }
                if (t == "{" && mate(j)) body = j
                break
            }
            if (!body) continue
            be = mate(body)
            if (!isl && isid(a)) FNDEF[tx(a)] = 1
            # an operator overload: remember which of this file's classes it applies to
            if (tx(a - 1) == "operator" && Tkind[S[a]] == "op")
                for (r = q + 1; r < m; r++) if (isid(r) && (tx(r) in CLASSNAME)) OVL[tx(r) SUBSEP tx(a)] = 1
            split("", NAMES); collect_names(q + 1, m - 1)
            for (r = q + 1; r < be; r++) if (isid(r) && (tx(r) in NAMES) && !qualified(r)) setf(r, "value")
            if (isl && mate(a)) {
                # init-captures [x = 1] are blue
                split("", NAMES); cs = mate(a)
                for (r = cs + 1; r < a; r++) if (isid(r) && tx(r + 1) == "=" && (tx(r - 1) == "[" || tx(r - 1) == ",")) NAMES[tx(r)] = 1
                for (r = cs + 1; r < be; r++) if (isid(r) && (tx(r) in NAMES) && !qualified(r)) setf(r, "laetus_class")
            }
        }
    }
    # ---- variables whose type is one of this file's classes: "Vec a, b;", "const Vec& o" ----
    for (q = 1; q <= ns; q++) {
        if (!isid(q) || !(tx(q) in CLASSNAME)) continue
        for (j = q + 1; tx(j) == "&" || tx(j) == "&&" || tx(j) == "*" || tx(j) == "const"; j++) ;
        while (isid(j) && !(tx(j) in CLASSNAME) && (tx(j + 1) in DECLEND)) {
            VARTYPE[tx(j)] = tx(q)
            if (tx(j + 1) == "," && isid(j + 2)) j += 2; else break
        }
    }
    # ---- functions used by name (passed, assigned, address taken) are green like calls ----
    for (q = 1; q <= ns; q++)
        if (isid(q) && (tx(q) in FNDEF) && Tface[S[q]] == "" && tx(q + 1) != "(" && !qualified(q) && (tx(q - 1) in REFBEFORE) && (tx(q + 1) in REFAFTER)) setf(q, "function")
    # ---- second pass: overloaded operators and stream << >> ----
    pd = 0; bd = 0; instream = 0
    for (q = 1; q <= ns; q++) {
        t = tx(q)
        if (t == "(") pd++
        else if (t == ")") pd--
        else if (t == "{") bd++
        else if (t == "}") bd--
        else if (isid(q) && (t in STREAM) && !instream) { instream = 1; sd = pd; sb = bd }
        else if (t == ";" && instream && pd == sd && bd == sb) instream = 0
        else if ((t == "<<" || t == ">>") && instream && pd == sd && bd == sb) setf(q, "function")
        else if (t == "->" && (tx(q - 1) in PTR)) setf(q, "function")
        else if ((t == "==" || t == "!=") && ((tx(q - 1) in PTR) || (tx(q + 1) in PTR) || (tx(q - 1) in STR) || (tx(q + 1) in STR))) setf(q, "function")
        else if ((t == "+" || t == "+=") && ((tx(q - 1) in STR) || (tx(q + 1) in STR))) setf(q, "function")
        else if (Tkind[S[q]] == "op" && (t in OVLOP)) {
            lt = (isid(q - 1) && tx(q - 2) != "." && tx(q - 2) != "->") ? VARTYPE[tx(q - 1)] : ""
            rt = (isid(q + 1) && !(tx(q + 2) in POSTFIX)) ? VARTYPE[tx(q + 1)] : ""
            if (((lt SUBSEP t) in OVL) || ((rt SUBSEP t) in OVL)) setf(q, "function")
        }
    }
}

# Consistent mode: macro parameters are orange in the macro body too, not only in "NAME(a, b)".
function macro_params(    k, n0, p, e, j, last) {
    for (k = 1; k < nt; k++) {
        if (!sv && Ttxt[k] == "#" && Ttxt[k + 1] == "define" && Tln[k + 1] == Tln[k]) n0 = k + 2
        else if (sv && Ttxt[k] == "`define") n0 = k + 1
        else continue
        p = n0 + 1
        if (Tkind[n0] != "id" || Ttxt[p] != "(" || Tln[p] != Tln[n0] || Tcol[p] != Tcol[n0] + length(Ttxt[n0]) || !Tmate[p]) continue
        split("", MP); e = Tmate[p]
        for (j = p + 1; j < e; j++) if (Tkind[j] == "id") MP[Ttxt[j]] = 1
        last = Tln[k]; while (CONT[last]) last++
        for (j = e + 1; j <= nt && Tln[j] <= last; j++)
            if (Tkind[j] == "id" && (Ttxt[j] in MP) && Ttxt[j - 1] != "." && Ttxt[j - 1] != "->") Tface[j] = "value"
    }
}
