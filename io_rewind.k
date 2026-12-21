namespace io_rewind;
import std;
import .internal.io_rewind_core;

struct RewindStream {
    cursor:      i64     = 0,
    high_water:  i64     = 0,
    history_cap: i64     = 64,
    data:        u8[>..] = [],
}

inline fn rewind_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid rewind stream or steps"; }
    return "rewind exceeds history window";
}

inline fn feed(s: RewindStream&, chunk: const u8[:]) {
    s.data.append(chunk);
}

inline fn read_bytes(s: RewindStream&, n: i64, out: u8[>..]&) -> i64 {
    if n < 0 { return 1; }
    let rem = s.data.len - s.cursor;
    let take = io_rewind_core::min_i64(n, rem);
    if take > 0 {
        out.append(s.data[s.cursor..s.cursor + take]);
        s.cursor += take;
        if s.cursor > s.high_water {
            s.high_water = s.cursor;
        }
    }
    return 0;
}

inline fn rewind_by(s: RewindStream&, steps: i64) -> i64 {
    if s.history_cap < 1 || s.history_cap > 256 || steps < 0 || s.cursor < 0 || s.cursor > s.high_water {
        return 1;
    }
    let oldest = if s.high_water > s.history_cap { s.high_water - s.history_cap } else { 0 };
    let avail = s.cursor - oldest;
    if steps > avail {
        return 2;
    }
    s.cursor -= steps;
    return 0;
}

inline fn available_rewind(s: const RewindStream&) -> i64 {
    if s.history_cap < 1 || s.history_cap > 256 || s.cursor < 0 || s.cursor > s.high_water {
        return -1;
    }
    let oldest = if s.high_water > s.history_cap { s.high_water - s.history_cap } else { 0 };
    return s.cursor - oldest;
}

inline fn remaining(s: const RewindStream&) -> i64 {
    if s.cursor < 0 || s.cursor > s.data.len { return 0; }
    return s.data.len - s.cursor;
}

inline fn peek_bytes(s: const RewindStream&, n: i64, out: u8[>..]&) -> i64 {
    if n < 0 || s.cursor < 0 || s.cursor > s.data.len { return 1; }
    let rem = s.data.len - s.cursor;
    let take = io_rewind_core::min_i64(n, rem);
    if take > 0 {
        out.append(s.data[s.cursor..s.cursor + take]);
    }
    return 0;
}

inline fn seek_to(s: RewindStream&, pos: i64) -> i64 {
    if s.history_cap < 1 || s.history_cap > 256 || pos < 0 || pos > s.data.len || s.cursor < 0 || s.cursor > s.high_water {
        return 1;
    }
    let oldest = if s.high_water > s.history_cap { s.high_water - s.history_cap } else { 0 };
    if pos < oldest { return 2; }
    s.cursor = pos;
    if s.cursor > s.high_water { s.high_water = s.cursor; }
    return 0;
}

inline fn reset(s: RewindStream&) {
    s.data.resize(0);
    s.cursor = 0;
    s.high_water = 0;
}
