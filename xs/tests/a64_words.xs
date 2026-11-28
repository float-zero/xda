# Test-vector conversion only; runtime APIs accept instruction bytes.
class Words {};
impl Words {
    func bytes(word:USize):Dsa[UByte] {
        let bytes = Dsa[UByte; 4u]; let i = 0u;
        while i < 4u do { bytes[i] = ((word >> (i * 8u)) & 255u) as UByte; i = i + 1u; };
        bytes
    };
    func word(bytes:Dsa[UByte]):USize {
        assert(bytes.len >= 4u, 970);
        bytes[0u] as USize | (bytes[1u] as USize << 8u) |
            (bytes[2u] as USize << 16u) | (bytes[3u] as USize << 24u)
    };
};
