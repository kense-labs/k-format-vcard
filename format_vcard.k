namespace format_vcard;

import std;
import .internal.format_vcard_core;

struct Contact {
    version: u8[..7]  = "",
    fn_name: u8[..63] = "",
    email:   u8[..63] = "",
    has_fn:  bool     = false,
}

inline fn vcard_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_begin_or_end"; }
    if rc == 2 { return "unsupported_version"; }
    return "missing_required_fn";
}

inline fn parse_contact(src: const u8[:], out: Contact&) -> i64 {
    var saw_begin = false;
    var saw_end = false;
    var ver_s: i64 = -1;
    var ver_e: i64 = -1;
    var fn_s: i64 = -1;
    var fn_e: i64 = -1;
    var em_s: i64 = -1;
    var em_e: i64 = -1;

    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_vcard_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let line_len = eol - pos;
        if line_len > 0 {
            let line = src[pos..eol];
            if line_len == 11 && line == "BEGIN:VCARD" {
                saw_begin = true;
            } else if line_len == 9 && line == "END:VCARD" {
                saw_end = true;
                break;
            } else {
                if !saw_begin {
                    return 1;
                }
                let col = format_vcard_core::find_byte(src, pos, eol, 58);
                if col > pos {
                    let k = src[pos..col];
                    let v = src[col + 1..eol];
                    if k == "VERSION" {
                        if v != "3.0" && v != "4.0" {
                            return 2;
                        }
                        ver_s = col + 1;
                        ver_e = eol;
                    } else if k == "FN" && v.len > 0 && v.len <= 63 {
                        fn_s = col + 1;
                        fn_e = eol;
                    } else if k.len >= 5 && starts_with(k, "EMAIL") && v.len <= 63 {
                        em_s = col + 1;
                        em_e = eol;
                    }
                }
            }
        }
        pos = next_pos;
    }
    if !saw_begin || !saw_end {
        return 1;
    }
    if ver_s < 0 {
        return 2;
    }
    if fn_s < 0 {
        return 3;
    }
    out.version = src[ver_s..ver_e];
    out.fn_name = src[fn_s..fn_e];
    if em_s >= 0 {
        out.email = src[em_s..em_e];
    } else {
        out.email = "";
    }
    out.has_fn = true;
    return 0;
}

inline fn format_contact(c: Contact, out: u8[..255]&) -> i64 {
    if c.version[..] != "3.0" && c.version[..] != "4.0" {
        out = "";
        return 2;
    }
    if !c.has_fn || c.fn_name.len == 0 {
        out = "";
        return 3;
    }
    var s = str("BEGIN:VCARD\r\nVERSION:");
    s.append(c.version[..]);
    s.append("\r\nFN:");
    s.append(c.fn_name[..]);
    s.append("\r\n");
    if c.email.len > 0 {
        s.append("EMAIL:");
        s.append(c.email[..]);
        s.append("\r\n");
    }
    s.append("END:VCARD\r\n");
    if s.len > 255 {
        out = "";
        return 3;
    }
    out = s[..];
    return 0;
}

inline fn get_property(src: const u8[:], prop_name: const u8[:], out: u8[..127]&) -> bool {
    out = "";
    if prop_name.len == 0 {
        return false;
    }
    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_vcard_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let col = format_vcard_core::find_byte(src, pos, eol, 58);
        if col > pos {
            let k = src[pos..col];
            if k == prop_name || (k.len > prop_name.len && starts_with(k, prop_name) && k[prop_name.len] == 59) {
                let vlen = eol - (col + 1);
                if vlen <= 127 {
                    out = src[col + 1..eol];
                    return true;
                }
                return false;
            }
        }
        pos = next_pos;
    }
    return false;
}

inline fn count_contacts(src: const u8[:]) -> i64 {
    var count: i64 = 0;
    var in_card = false;
    let n = src.len;
    var pos: i64 = 0;
    while pos < n {
        var eol = format_vcard_core::find_byte(src, pos, n, 10);
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if eol < 0 {
            eol = n;
        }
        if eol > pos && src[eol - 1] == 13 {
            eol -= 1;
        }
        let line = src[pos..eol];
        if line == "BEGIN:VCARD" {
            in_card = true;
        } else if line == "END:VCARD" && in_card {
            count += 1;
            in_card = false;
        }
        pos = next_pos;
    }
    return count;
}
