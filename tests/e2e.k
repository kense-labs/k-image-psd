import std;
import image_psd from "..";

fn main() {
    let raw = image_psd::build_psd_fixture(1, 4, 128, 256, 8, 3, 3, 5);
    let r = image_psd::list_layers(raw[..]);
    assert(r.ok && r.rc == 0 && r.layer_count == 3 && r.visible_layers == 2 && !r.is_psb);

    let bad = image_psd::build_psd_fixture(1, 4, 128, 256, 12, 3, 2, 3);
    let e = image_psd::list_layers(bad[..]);
    assert(!e.ok && e.rc == 2);
    assert(image_psd::psd_diagnostic(e.rc) == "unsupported_depth_or_channels");

    let psb = image_psd::build_psd_fixture(2, 3, 64, 64, 16, 3, 2, 3);
    let r2 = image_psd::list_layers(psb[..]);
    assert(r2.ok && r2.is_psb && r2.visible_layers == 2);
    assert(image_psd::psd_diagnostic(0) == "ok");
    assert(image_psd::psd_diagnostic(1) == "invalid_8bps_header");
    assert(image_psd::psd_diagnostic(2) == "unsupported_depth_or_channels");
    assert(image_psd::psd_diagnostic(3) == "invalid_dimensions_or_color_mode");
    assert(image_psd::psd_diagnostic(4) == "truncated_layer_records");
    assert(image_psd::psd_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_psd::list_layers("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_v3 = image_psd::build_psd_fixture(3, 4, 16, 16, 8, 3, 1, 1);
    let cov_e1 = image_psd::list_layers(cov_v3[..]);
    assert(!cov_e1.ok && cov_e1.rc == 1);
    let cov_zh = image_psd::build_psd_fixture(1, 4, 0, 16, 8, 3, 1, 1);
    let cov_e3 = image_psd::list_layers(cov_zh[..]);
    assert(!cov_e3.ok && cov_e3.rc == 3);
    let cov_e4 = image_psd::list_layers(raw[0..29]);
    assert(!cov_e4.ok && cov_e4.rc == 4);
    print("E2E OK");
}
