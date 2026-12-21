import std;
import format_vcard from "..";

fn main() {
    var c = format_vcard::Contact { .. };
    let card = "BEGIN:VCARD\r\nVERSION:4.0\r\nFN:Ada Lovelace\r\nEMAIL:ada@example.org\r\nEND:VCARD";
    assert(format_vcard::parse_contact(card, c) == 0);
    assert(c.version[..] == "4.0" && c.fn_name[..] == "Ada Lovelace" && c.email[..] == "ada@example.org");

    let rc_fn = format_vcard::parse_contact("BEGIN:VCARD\nVERSION:4.0\nEND:VCARD", c);
    assert(rc_fn == 3 && format_vcard::vcard_diagnostic(rc_fn) == "missing_required_fn");

    // Orphan line, blank/no-colon lines, unsupported/missing version, unclosed card
    assert(format_vcard::parse_contact("FN:Orphan\nEND:VCARD", c) == 1);
    assert(format_vcard::parse_contact("BEGIN:VCARD\n\nnocolon\nVERSION:2.1\nEND:VCARD", c) == 2);
    assert(format_vcard::parse_contact("BEGIN:VCARD\nVERSION:4.0\nFN:A", c) == 1);
    assert(format_vcard::parse_contact("BEGIN:VCARD\nFN:A\nEND:VCARD", c) == 2);

    // Format contact round-trip
    assert(format_vcard::parse_contact(card, c) == 0);
    var out_buf: u8[..255] = "";
    assert(format_vcard::format_contact(c, out_buf) == 0);
    var rt = format_vcard::Contact { .. };
    assert(format_vcard::parse_contact(out_buf[..], rt) == 0);
    assert(rt.version[..] == "4.0" && rt.fn_name[..] == "Ada Lovelace" && rt.email[..] == "ada@example.org");

    // Property lookup & multi-card count
    let multi = "BEGIN:VCARD\nVERSION:4.0\nFN:Ada\nTEL;TYPE=work:555-0100\nEND:VCARD\nBEGIN:VCARD\nVERSION:3.0\nFN:Bob\nEND:VCARD";
    var tel: u8[..127] = "";
    assert(format_vcard::get_property(multi, "TEL", tel) && tel[..] == "555-0100");
    assert(!format_vcard::get_property(multi, "ORG", tel));
    assert(format_vcard::count_contacts(multi) == 2);

    print("E2E OK");
}
