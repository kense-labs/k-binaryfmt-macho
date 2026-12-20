import std;
import binaryfmt_macho from "..";

fn main() {
    let img: u8[24] = [
        207, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, 8, 0, 0, 0,
        25, 0, 0, 0, 8, 0, 0, 0,
    ];
    let r = binaryfmt_macho::read_commands(img[..]);
    assert(r.ok && r.ncmds == 1 && r.total_cmd_bytes == 8);

    let bad: u8[24] = [
        207, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, 8, 0, 0, 0,
        25, 0, 0, 0, 16, 0, 0, 0,
    ];
    let br = binaryfmt_macho::read_commands(bad[..]);
    assert(!br.ok && br.rc == 2);
    assert(binaryfmt_macho::macho_diagnostic(br.rc) == "truncated or out-of-bounds Mach-O load command");
    print("E2E OK");
}
