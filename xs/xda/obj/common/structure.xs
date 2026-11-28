import reader_ns from "./reader";
import word64_ns from "../../isa/common/word64";
import { ByteReader } from "./reader";
import { Word64 } from "../../isa/common/word64";

# Detailed parsers retain every field's source range. Unknown payloads have
# known=false and remain accessible through offset/length in the original file.
class BinaryNode {
    valid: Bool, known: Bool, name: Str, text: Str,
    offset: USize, length: USize, value: USize, wide: Word64,
    children: Dsa[BinaryNode],
};
impl BinaryNode {
    func leaf(name: StrView, offset: USize): BinaryNode {
        BinaryNode { valid = true, known = true, name = Str(name), text = Str(""),
            offset = offset, length = 0u, value = 0u, wide = Word64.zero(),
            children = Dsa[BinaryNode; 0] }
    }
    func group(name: StrView, offset: USize, count: USize): BinaryNode {
        let n = BinaryNode.leaf(name, offset);
        n.children = Dsa[BinaryNode; count]; let i = 0u;
        while i < count do {
            n.children[i] = BinaryNode.leaf("", offset); i = i + 1u;
        };
        n
    }
    func bad(name: StrView, offset: USize): BinaryNode {
        let n = BinaryNode.leaf(name, offset); n.valid = false; n
    }
    func number(r: ByteReader, name: StrView, width: USize): BinaryNode {
        let n = BinaryNode.leaf(name, r.position());
        if width == 1u then { n.value = r.u1(); }
        else if width == 2u then { n.value = r.u2(); }
        else if width == 4u then { n.value = r.u4(); }
        else if width == 8u then { n.wide = r.u8(); }
        else { r.fail(); };
        if width != 8u then { n.wide = Word64.make(0u, n.value); } else { };
        n.length = width; n.valid = r.valid(); n
    }
    func bytes(r: ByteReader, name: StrView, length: USize): BinaryNode {
        let n = BinaryNode.leaf(name, r.position());
        r.skip(length); n.length = length; n.valid = r.valid(); n
    }
    func finish(self, r: ByteReader): BinaryNode {
        self.length = r.position() - self.offset;
        self.valid = self.valid and r.valid(); let i = 0u;
        while i < self.children.len do {
            if not self.children[i].valid then { self.valid = false; } else { };
            i = i + 1u;
        };
        self
    }
    # Missing fields return valid=false rather than a fabricated zero value.
    func child(self, name: StrView): BinaryNode {
        let i = 0u;
        while i < self.children.len do {
            if self.children[i].name == Str(name) then { return self.children[i]; } else { };
            i = i + 1u;
        };
        BinaryNode.bad(name, self.offset)
    }
    func append(self, value: BinaryNode) {
        let children = Dsa[BinaryNode; self.children.len + 1u]; let i = 0u;
        while i < self.children.len do { children[i] = self.children[i]; i = i + 1u; };
        children[i] = value; self.children = children;
        self.valid = self.valid and value.valid;
    }
};
