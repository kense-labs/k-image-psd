import std;
import image_psd from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let vers:   i64[3] = [1, 2, 3];
    let depths: i64[3] = [8, 12, 16];
    for vi in 0..3 {
        for di in 0..3 {
            for lc in 0..2 {
                for ch_ok in 0..2 {
                    let v = vers[vi];
                    let d = depths[di];
                    let ch: i64 = if ch_ok == 1 { 4 } else { 0 };
                    let layers = lc + 1;
                    let buf = image_psd::build_psd_fixture(v, ch, 32, 32, d, 3, layers, 1);
                    let res = image_psd::list_layers(buf[..]);
                    let exp = (v == 1 || v == 2) && (d == 8 || d == 16) && (ch >= 1);
                    let post = if exp {
                        res.rc == 0 && res.layer_count == layers && res.visible_layers == 1
                    } else {
                        res.rc > 0 && res.layer_count == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
