import std;
import binaryfmt_macho from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let cszs: u8[4] = [4, 8, 12, 16];
    let szs:  u8[3] = [8, 12, 20];
    for mag in 0..2 {
        for ci in 0..4 {
            for si in 0..3 {
                let m0: u8 = if mag == 1 { 207 } else { 0 };
                let csz = cszs[ci];
                let szc = szs[si];
                let buf: u8[28] = [
                    m0, 250, 237, 254, 7, 0, 0, 1, 1, 0, 0, 0, szc, 0, 0, 0,
                    25, 0, 0, 0, csz, 0, 0, 0, 0, 0, 0, 0,
                ];
                let ci_v: i64 = csz;
                let si_v: i64 = szc;
                let exp = mag == 1 && si_v <= 12 && ci_v >= 8 && ci_v <= 12 && ci_v == si_v;
                let r = binaryfmt_macho::read_commands(buf[..]);
                let post = if exp { r.rc == 0 && r.ncmds == 1 && r.total_cmd_bytes == si_v } else { r.rc > 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
