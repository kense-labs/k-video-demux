namespace video_demux;

import std;
import .internal.video_demux_core;

struct DemuxState {
    last_dts:     i64  = 0,
    samples_read: i64  = 0,
    eof:          bool = false,
}

struct PacketSpec {
    dts:  i64 = 100,
    pts:  i64 = 100,
    size: i64 = 512,
}

struct DemuxResult {
    ok:           bool = false,
    rc:           i64  = 0,
    cts_offset:   i64  = 0,
    samples_read: i64  = 0,
}

inline fn demux_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "demux_at_eof"; }
    if rc == 2 { return "invalid_packet_size"; }
    if rc == 3 { return "invalid_dts_pts_order"; }
    return "unknown_error";
}

inline fn next_sample(st: DemuxState&, req: PacketSpec&) -> DemuxResult {
    if st.eof {
        return DemuxResult { ok: false, rc: 1, .. };
    }
    if req.size <= 0 {
        return DemuxResult { ok: false, rc: 2, .. };
    }
    if req.dts < st.last_dts || req.pts < req.dts {
        return DemuxResult { ok: false, rc: 3, .. };
    }
    st.last_dts = req.dts;
    st.samples_read += 1;
    return DemuxResult { ok: true, rc: 0, cts_offset: video_demux_core::cts_offset(req.pts, req.dts), samples_read: st.samples_read };
}
