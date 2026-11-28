# MUTF-8 consists of UTF-16 code units, encoded as one to three bytes.
# Keep unpaired surrogates as WTF-8; paired surrogates become ordinary UTF-8.
class Mutf8 { valid: Bool, text: Str, units: USize, ascii: Bool };
impl Mutf8 {
    func decode(bytes: Dsa[UByte]): Mutf8 {
        let units = Dsa[USize; bytes.len]; let count = 0u; let i = 0u;
        let good = true; let ascii = true;
        while i < bytes.len and good do {
            let a: USize = bytes[i]; i = i + 1u; let value = a;
            if a == 0u then { good = false; }
            else if a < 128u then { }
            else if a >= 192u and a < 224u then {
                if i >= bytes.len then { good = false; }
                else {
                    let b: USize = bytes[i]; i = i + 1u;
                    value = ((a & 31u) << 6u) | (b & 63u);
                    if (b & 192u) != 128u or (value < 128u and value != 0u) then { good = false; } else { };
                };
                ascii = false;
            } else if a >= 224u and a < 240u then {
                if bytes.len - i < 2u then { good = false; }
                else {
                    let b: USize = bytes[i]; let c: USize = bytes[i + 1u]; i = i + 2u;
                    value = ((a & 15u) << 12u) | ((b & 63u) << 6u) | (c & 63u);
                    if (b & 192u) != 128u or (c & 192u) != 128u or value < 2048u then { good = false; } else { };
                };
                ascii = false;
            } else { good = false; };
            if good then { units[count] = value; count = count + 1u; } else { };
        };
        let output = Dsa[UByte; bytes.len]; let used = 0u; i = 0u;
        while good and i < count do {
            let cp = units[i]; i = i + 1u;
            if cp >= 0xD800u and cp <= 0xDBFFu and i < count
                and units[i] >= 0xDC00u and units[i] <= 0xDFFFu then {
                cp = 0x10000u + ((cp - 0xD800u) << 10u) + units[i] - 0xDC00u;
                i = i + 1u;
            } else { };
            if cp < 128u then { output[used] = cp as UByte; used = used + 1u; }
            else if cp < 2048u then {
                output[used] = (192u | (cp >> 6u)) as UByte;
                output[used + 1u] = (128u | (cp & 63u)) as UByte; used = used + 2u;
            } else if cp < 65536u then {
                output[used] = (224u | (cp >> 12u)) as UByte;
                output[used + 1u] = (128u | ((cp >> 6u) & 63u)) as UByte;
                output[used + 2u] = (128u | (cp & 63u)) as UByte; used = used + 3u;
            } else {
                output[used] = (240u | (cp >> 18u)) as UByte;
                output[used + 1u] = (128u | ((cp >> 12u) & 63u)) as UByte;
                output[used + 2u] = (128u | ((cp >> 6u) & 63u)) as UByte;
                output[used + 3u] = (128u | (cp & 63u)) as UByte; used = used + 4u;
            };
        };
        Mutf8 { valid = good, text = Str(output[..used]), units = count, ascii = ascii }
    }
};
