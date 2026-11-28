import reader_ns from "../xda/obj/common/reader";
import { ByteReader } from "../xda/obj/common/reader";

func main(): USize {
    let bytes = Dsa[UByte; 4];
    bytes[0] = 65ub;
    bytes[1] = 0ub;
    bytes[2] = 66ub;
    bytes[3] = 0ub;

    let region = ByteReader.region(bytes, 2u, 2u, true);
    assert(region.valid(), 1i);
    assert(region.cstring() == Str("B"), 2i);
    region.seek(0u);
    assert(not region.valid(), 3i);
    assert(region.cstring().len == 0u, 4i);

    let invalid = ByteReader.region(bytes, 8u, 1u, true);
    assert(not invalid.valid(), 5i);
    invalid.seek(0u);
    assert(invalid.cstring().len == 0u, 6i);
    assert(not invalid.valid(), 7i);

    let zero_width = ByteReader.little(bytes);
    let ignored_zero = zero_width.leb(0u, false);
    assert(not zero_width.valid(), 8i);
    assert(zero_width.position() == 0u, 9i);
    let wide = ByteReader.little(bytes);
    let ignored_wide = wide.leb(65u, true);
    assert(not wide.valid(), 10i);
    assert(wide.position() == 0u, 11i);

    let empty = ByteReader.region(bytes, bytes.len, 0u, true);
    assert(empty.valid(), 12i);
    assert(empty.u1() == 0u, 13i);
    assert(not empty.valid(), 14i);
    0u
}
