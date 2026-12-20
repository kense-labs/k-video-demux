import std;
import video_demux from "..";

fn main() {
    var st = video_demux::DemuxState { last_dts: 100, samples_read: 1, eof: false };
    var pkt = video_demux::PacketSpec { dts: 133, pts: 166, size: 512 };
    let r = video_demux::next_sample(st, pkt);
    assert(r.ok && r.cts_offset == 33 && r.samples_read == 2);

    var bad = video_demux::PacketSpec { dts: 150, pts: 140, size: 512 };
    let e = video_demux::next_sample(st, bad);
    assert(!e.ok && e.rc == 3 && st.samples_read == 2);
    assert(video_demux::demux_diagnostic(e.rc) == "invalid_dts_pts_order");
    print("E2E OK");
}
