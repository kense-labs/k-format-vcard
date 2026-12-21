namespace format_vcard_core;

import std;

inline fn strip_cr(s: const u8[:]) -> const u8[:] {
    if s.len > 0 && s[s.len - 1] == 13 {
        return s[..s.len - 1];
    }
    return s;
}

inline fn find_byte(s: const u8[:], start: i64, end: i64, target: u8) -> i64 {
    var i = start;
    while i < end {
        if s[i] == target {
            return i;
        }
        i += 1;
    }
    return -1;
}
