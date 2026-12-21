namespace image_psd;

import std;
import .internal.image_psd_core;

struct PsdLayers {
    ok:             bool = false,
    rc:             i64  = 0,
    is_psb:         bool = false,
    width:          i64  = 0,
    height:         i64  = 0,
    channels:       i64  = 0,
    depth:          i64  = 0,
    layer_count:    i64  = 0,
    visible_layers: i64  = 0,
}

inline fn psd_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_8bps_header"; }
    if rc == 2 { return "unsupported_depth_or_channels"; }
    if rc == 3 { return "invalid_dimensions_or_color_mode"; }
    if rc == 4 { return "truncated_layer_records"; }
    return "unknown_error";
}

inline fn build_psd_fixture(version: i64, channels: i64, height: i64, width: i64, depth: i64, color_mode: i64, layer_count: i64, vis_mask: i64) -> u8[>..] {
    return image_psd_core::build_psd(version, channels, height, width, depth, color_mode, layer_count, vis_mask);
}

inline fn list_layers(data: const u8[:]) -> PsdLayers {
    if data.len < 28 || data[0] != 56 || data[1] != 66 || data[2] != 80 || data[3] != 83 {
        return PsdLayers { ok: false, rc: 1, .. };
    }
    let version = image_psd_core::u16_be(data, 4);
    if version != 1 && version != 2 {
        return PsdLayers { ok: false, rc: 1, .. };
    }
    let channels = image_psd_core::u16_be(data, 12);
    let height = image_psd_core::u32_be(data, 14);
    let width = image_psd_core::u32_be(data, 18);
    let depth = image_psd_core::u16_be(data, 22);
    let color_mode = image_psd_core::u16_be(data, 24);
    if !image_psd_core::valid_depth(depth) || channels < 1 || channels > 56 {
        return PsdLayers { ok: false, rc: 2, .. };
    }
    let max_dim: i64 = if version == 2 { 300000 } else { 30000 };
    if width <= 0 || height <= 0 || width > max_dim || height > max_dim || color_mode > 9 {
        return PsdLayers { ok: false, rc: 3, .. };
    }
    let lc = image_psd_core::u16_be(data, 26);
    if 28 + lc > data.len {
        return PsdLayers { ok: false, rc: 4, .. };
    }
    var vis: i64 = 0;
    for i in 0..lc {
        let k = 28 + i;
        let flags: i64 = if k >= 0 && k < data.len { data[k] } else { 0 };
        if ((flags >> 1) & 1) == 0 {
            vis += 1;
        }
    }
    return PsdLayers {
        ok:             true,
        rc:             0,
        is_psb:         version == 2,
        width:          width,
        height:         height,
        channels:       channels,
        depth:          depth,
        layer_count:    lc,
        visible_layers: vis,
    };
}
