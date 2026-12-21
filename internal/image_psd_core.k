namespace image_psd_core;

import std;

inline fn u16_be(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; return (b0 << 8) | b1;
}

inline fn u32_be(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
}

inline fn push_u16_be(out: u8[>..]&, v: i64) {
    out.push(((v >> 8) & 255) as u8);
    out.push((v & 255) as u8);
}

inline fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v >> 24) & 255) as u8);
    out.push(((v >> 16) & 255) as u8);
    out.push(((v >> 8) & 255) as u8);
    out.push((v & 255) as u8);
}

inline fn valid_depth(d: i64) -> bool {
    return d == 1 || d == 8 || d == 16 || d == 32;
}

inline fn build_psd(version: i64, channels: i64, height: i64, width: i64, depth: i64, color_mode: i64, layer_count: i64, vis_mask: i64) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("8BPS");
    push_u16_be(out, version);
    for _ in 0..6 { out.push(0); }
    push_u16_be(out, channels);
    push_u32_be(out, height);
    push_u32_be(out, width);
    push_u16_be(out, depth);
    push_u16_be(out, color_mode);
    push_u16_be(out, layer_count);
    for i in 0..layer_count {
        let bit = (vis_mask >> i) & 1;
        out.push(if bit == 1 { 0 } else { 2 });
    }
    return out;
}
