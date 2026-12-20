import std;
import io_rewind from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let src: const u8[:] = "abcdefgh";
    for cap in 1..4 {
        for consumed in 0..6 {
            for steps in -1..5 {
                var s = io_rewind::RewindStream { history_cap: cap, .. };
                io_rewind::feed(s, src);
                var tmp: u8[>..] = [];
                let _ = io_rewind::read_bytes(s, consumed, tmp);
                let oldest = if consumed > cap { consumed - cap } else { 0 };
                let max_back = consumed - oldest;
                let want = steps >= 0 && steps <= max_back;
                let rc = io_rewind::rewind_by(s, steps);
                var ok = true;
                if want {
                    if rc != 0 || s.cursor != consumed - steps { ok = false; }
                    var again: u8[>..] = [];
                    let _ = io_rewind::read_bytes(s, steps, again);
                    if again[..] != src[consumed - steps..consumed] { ok = false; }
                } else {
                    if rc == 0 || s.cursor != consumed { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
