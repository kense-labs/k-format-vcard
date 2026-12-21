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

fn parse_contact(src: const u8[:], out: Contact&) -> i64 {
    var next = Contact { .. };
    var saw_begin = false;
    var saw_end = false;
    for raw in split(src, '\n') {
        let line = format_vcard_core::strip_cr(raw);
        if line.len == 0 {
            continue;
        }
        if line == "BEGIN:VCARD" {
            saw_begin = true;
            continue;
        }
        if line == "END:VCARD" {
            saw_end = true;
            break;
        }
        if !saw_begin {
            return 1;
        }
        let k, v, ok = split_once(line, ':');
        if !ok {
            continue;
        }
        if k == "VERSION" {
            if v != "3.0" && v != "4.0" {
                return 2;
            }
            next.version = v;
        } else if k == "FN" && v.len > 0 && v.len <= 63 {
            next.fn_name = v;
            next.has_fn = true;
        } else if starts_with(k, "EMAIL") && v.len <= 63 {
            next.email = v;
        }
    }
    if !saw_begin || !saw_end {
        return 1;
    }
    if next.version.len == 0 {
        return 2;
    }
    if !next.has_fn {
        return 3;
    }
    out = next;
    return 0;
}
