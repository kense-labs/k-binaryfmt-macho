namespace binaryfmt_macho_core;

import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn fits(total: i64, off: i64, sz: i64) -> bool {
    return off >= 0 && sz >= 0 && off <= total && sz <= total - off;
}

inline fn u32_le(b: const u8[:], pos: i64) -> i64 {
    let b0: i64 = _k_at(b[..], pos);
    let b1: i64 = _k_at(b[..], pos + 1);
    let b2: i64 = _k_at(b[..], pos + 2);
    let b3: i64 = _k_at(b[..], pos + 3);
    return b0 + b1 * 256 + b2 * 65536 + b3 * 16777216;
}
