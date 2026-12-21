namespace binaryfmt_macho;

import std;
import .internal.binaryfmt_macho_core;

struct MachoInfo {
    ok:              bool = false,
    rc:              i64  = 0,
    ncmds:           i64  = 0,
    total_cmd_bytes: i64  = 0,
}

inline fn macho_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid Mach-O 64-bit magic header"; }
    return "truncated or out-of-bounds Mach-O load command";
}

// Compact Mach-O64: [magic LE 0xCF,0xFA,0xED,0xFE (4), cputype(4), ncmds(4), sizeofcmds(4), cmds...]
inline fn read_commands(b: const u8[:]) -> MachoInfo {
    if b.len < 16 || b[0] != 207 || b[1] != 250 || b[2] != 237 || b[3] != 254 {
        return MachoInfo { ok: false, rc: 1, .. };
    }
    let ncmds = binaryfmt_macho_core::u32_le(b, 8);
    let szcmds = binaryfmt_macho_core::u32_le(b, 12);
    if ncmds < 0 || !binaryfmt_macho_core::fits(b.len, 16, szcmds) {
        return MachoInfo { ok: false, rc: 2, .. };
    }
    var pos: i64 = 16;
    for _ in 0..ncmds {
        if !binaryfmt_macho_core::fits(b.len, pos, 8) {
            return MachoInfo { ok: false, rc: 2, .. };
        }
        let csize = binaryfmt_macho_core::u32_le(b, pos + 4);
        if csize < 8 || !binaryfmt_macho_core::fits(b.len, pos, csize) {
            return MachoInfo { ok: false, rc: 2, .. };
        }
        pos += csize;
    }
    if pos - 16 != szcmds {
        return MachoInfo { ok: false, rc: 2, .. };
    }
    return MachoInfo { ok: true, rc: 0, ncmds: ncmds, total_cmd_bytes: szcmds };
}
