# Bounded stdin byte input. No table envelopes or legacy text formats.
class In {
    data:Dsa[UByte],
    used:USize,
};

const CHUNK:USize = 65536;

func read_all():In {
    let out = In { data = Dsa[UByte; CHUNK], used = 0u };
    let buf = Dsa[UByte; CHUNK];
    let running = true;
    while running do {
        let n = read(buf[..]);
        if n == 0u then {
            running = false;
        } else {
            if out.used + n > out.data.len then {
                let need = out.used + n;
                let doubled = out.data.len * 2u;
                let next_cap = if doubled < need then { need } else { doubled };
                let next = Dsa[UByte; next_cap];
                let i = 0u;
                while i < out.used do { next[i] = out.data[i]; i = i + 1u; };
                out.data = next;
            } else { };
            let i = 0u;
            while i < n do { out.data[out.used + i] = buf[i]; i = i + 1u; };
            out.used = out.used + n;
        };
    };
    out
};
