import std;
import format_vcard from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for has_end in 2 {
        for ver_i in 3 {
            for has_fn in 2 {
                for has_email in 2 {
                    var s = str("BEGIN:VCARD\n");
                    if ver_i == 0 { s.append("VERSION:4.0\n"); }
                    else if ver_i == 1 { s.append("VERSION:3.0\n"); }
                    else { s.append("VERSION:1.0\n"); }
                    if has_fn == 1 { s.append("FN:Roy\n"); }
                    if has_email == 1 { s.append("EMAIL:r@k.dev\n"); }
                    if has_end == 1 { s.append("END:VCARD"); }
                    let expected = has_end == 1 && ver_i < 2 && has_fn == 1;
                    var c = format_vcard::Contact { .. };
                    let rc = format_vcard::parse_contact(s[..], c);
                    let actual = rc == 0;
                    let post = if expected { c.has_fn && c.fn_name[..] == "Roy" } else { !c.has_fn && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    var c2 = format_vcard::Contact { version: "4.0", fn_name: "Ada", email: "a@b.c", has_fn: true };
    var buf: u8[..255] = "";
    let rcf = format_vcard::format_contact(c2, buf);
    var rt = format_vcard::Contact { .. };
    let rcp = format_vcard::parse_contact(buf[..], rt);
    law(idx, true, rcf == 0 && rcp == 0, rt.fn_name[..] == "Ada" && rt.email[..] == "a@b.c");
    idx += 1;

    var prop: u8[..127] = "";
    let ok_p = format_vcard::get_property("BEGIN:VCARD\nTEL;TYPE=cell:123\nEND:VCARD\nBEGIN:VCARD\nFN:X\nEND:VCARD", "TEL", prop);
    let cnt = format_vcard::count_contacts("BEGIN:VCARD\nEND:VCARD\nBEGIN:VCARD\nEND:VCARD");
    law(idx, true, ok_p, prop[..] == "123" && cnt == 2);
}
