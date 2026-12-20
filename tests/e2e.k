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
    let bad_m: u8[4] = [0, 0, 0, 0];
    let e1 = binaryfmt_macho::read_commands(bad_m[..]);
    assert(!e1.ok && e1.rc == 1);
    let bad_sz: u8[16] = [207, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, 20, 0, 0, 0];
    let e2a = binaryfmt_macho::read_commands(bad_sz[..]);
    assert(!e2a.ok && e2a.rc == 2);
    let short_cmd: u8[20] = [207, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, 4, 0, 0, 0, 1, 0, 0, 0];
    let e2b = binaryfmt_macho::read_commands(short_cmd[..]);
    assert(!e2b.ok && e2b.rc == 2);
    let mismatch_sz: u8[24] = [207, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, 4, 0, 0, 0, 25, 0, 0, 0, 8, 0, 0, 0];
    let e2c = binaryfmt_macho::read_commands(mismatch_sz[..]);
    assert(!e2c.ok && e2c.rc == 2);
    print("E2E OK");
}
