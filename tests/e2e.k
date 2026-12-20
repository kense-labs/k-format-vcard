import std;
import format_vcard from "..";

fn main() {
    var c = format_vcard::Contact { .. };
    let card = "BEGIN:VCARD\r\nVERSION:4.0\r\nFN:Ada Lovelace\r\nEMAIL:ada@example.org\r\nEND:VCARD";
    assert(format_vcard::parse_contact(card, c) == 0);
    assert(c.version[..] == "4.0" && c.fn_name[..] == "Ada Lovelace" && c.email[..] == "ada@example.org");

    let rc_fn = format_vcard::parse_contact("BEGIN:VCARD\nVERSION:4.0\nEND:VCARD", c);
    assert(rc_fn == 3 && format_vcard::vcard_diagnostic(rc_fn) == "missing_required_fn");
    print("E2E OK");
}
