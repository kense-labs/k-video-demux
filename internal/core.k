namespace core;

import std;

fn cts_offset(pts: i64, dts: i64) -> i64 {
    return pts - dts;
}
