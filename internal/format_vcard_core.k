namespace format_vcard_core;

import std;

inline fn strip_cr(s: const u8[:]) -> const u8[:] {
    if s.len > 0 && s[s.len - 1] == 13 {
        return s[..s.len - 1];
    }
    return s;
}
