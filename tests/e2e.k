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
    print("E2E OK");
}
