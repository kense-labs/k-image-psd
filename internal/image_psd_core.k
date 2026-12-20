namespace image_psd_core;

import std;

fn u16_be(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) * 256 + (b[off + 1] as i64);
}

fn u32_be(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) * 16777216 + (b[off + 1] as i64) * 65536 + (b[off + 2] as i64) * 256 + (b[off + 3] as i64);
}

fn push_u16_be(out: u8[>..]&, v: i64) {
    out.push(((v / 256) % 256) as u8);
    out.push((v % 256) as u8);
}

fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v / 16777216) % 256) as u8);
    out.push(((v / 65536) % 256) as u8);
    out.push(((v / 256) % 256) as u8);
    out.push((v % 256) as u8);
}

fn valid_depth(d: i64) -> bool {
    return d == 1 || d == 8 || d == 16 || d == 32;
}

fn build_psd(version: i64, channels: i64, height: i64, width: i64, depth: i64, color_mode: i64, layer_count: i64, vis_mask: i64) -> u8[>..] {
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
        let bit = (vis_mask / (1 << i)) % 2;
        out.push(if bit == 1 { 0 } else { 2 });
    }
    return out;
}
