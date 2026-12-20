import std;
import video_demux from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let dtss: i64[2] = [80, 120];
    let ptss: i64[2] = [110, 150];
    for di in 0..2 {
        for pi in 0..2 {
            for eof_i in 0..2 {
                let dts = dtss[di];
                let pts = ptss[pi];
                var st = video_demux::DemuxState { last_dts: 100, samples_read: 1, eof: eof_i == 1 };
                var pkt = video_demux::PacketSpec { dts: dts, pts: pts, size: 64 };
                let res = video_demux::next_sample(st, pkt);
                let exp = (eof_i == 0) && (dts >= 100) && (pts >= dts);
                let post = if exp {
                    res.rc == 0 && res.cts_offset == pts - dts && st.samples_read == 2
                } else {
                    res.rc > 0 && st.samples_read == 1
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
