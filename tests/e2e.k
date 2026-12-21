import std;
import io_rewind from "..";

fn main() {
    var s = io_rewind::RewindStream { history_cap: 4, .. };
    io_rewind::feed(s, "abcdef");
    var buf: u8[>..] = [];
    assert(io_rewind::read_bytes(s, 5, buf) == 0 && buf[..] == "abcde");
    // 01: rewind full 4-byte window and replay
    assert(io_rewind::rewind_by(s, 4) == 0 && s.cursor == 1);
    var replay: u8[>..] = [];
    assert(io_rewind::read_bytes(s, 5, replay) == 0 && replay[..] == "bcdef");
    // 02: rewind beyond window fails cleanly
    let rc_fail = io_rewind::rewind_by(s, 5);
    assert(rc_fail == 2 && s.cursor == 6);
    assert(io_rewind::rewind_diagnostic(rc_fail) == "rewind exceeds history window");
    // 03: isolated instance
    var s2 = io_rewind::RewindStream { history_cap: 2, .. };
    io_rewind::feed(s2, "xy");
    var b2: u8[>..] = [];
    assert(io_rewind::read_bytes(s2, 2, b2) == 0 && io_rewind::rewind_by(s2, 2) == 0 && s2.cursor == 0);
    // 04: invalid rewind steps & diagnostics
    let rc_inv = io_rewind::rewind_by(s2, -1);
    assert(rc_inv == 1);
    assert(io_rewind::rewind_diagnostic(0) == "ok");
    assert(io_rewind::rewind_diagnostic(rc_inv) == "invalid rewind stream or steps");
    // 05: available_rewind, remaining, peek_bytes, seek_to, reset
    assert(io_rewind::available_rewind(s) == 4 && io_rewind::remaining(s) == 0);
    assert(io_rewind::seek_to(s, 3) == 0 && s.cursor == 3 && io_rewind::remaining(s) == 3);
    assert(io_rewind::seek_to(s, 1) == 2);
    var pk: u8[>..] = [];
    assert(io_rewind::peek_bytes(s, 2, pk) == 0 && pk[..] == "de" && s.cursor == 3);
    io_rewind::reset(s);
    assert(s.data.len == 0 && s.cursor == 0 && s.high_water == 0);
    print("E2E OK");
}
