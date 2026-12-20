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
    assert(video_demux::demux_diagnostic(0) == "ok");
    assert(video_demux::demux_diagnostic(1) == "demux_at_eof");
    assert(video_demux::demux_diagnostic(2) == "invalid_packet_size");
    assert(video_demux::demux_diagnostic(3) == "invalid_dts_pts_order");
    assert(video_demux::demux_diagnostic(99) == "unknown_error");
    var cov_eof = video_demux::DemuxState { last_dts: 100, samples_read: 1, eof: true };
    let cov_e1 = video_demux::next_sample(cov_eof, pkt);
    assert(!cov_e1.ok && cov_e1.rc == 1);
    var cov_sz0 = video_demux::PacketSpec { dts: 200, pts: 200, size: 0 };
    let cov_e2 = video_demux::next_sample(st, cov_sz0);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    print("E2E OK");
}
