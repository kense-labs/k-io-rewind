namespace io_rewind_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn min_i64(a: i64, b: i64) -> i64 {
    return if a < b { a } else { b };
}

inline fn ring_slot(pos: i64, cap: i64) -> i64 {
    return pos % cap;
}
