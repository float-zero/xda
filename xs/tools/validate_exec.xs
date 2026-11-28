# Build-time validation only; XS source is emitted by the custom TableGen backend.
import schema from "./tbl/packv1";
import wire from "./tbl/exec_pack";
func run():USize {
 let input = schema.read_input(); let data = Dsa[UByte; input.used]; let i = 0u;
 while i < input.used do { data[i] = input.data[i]; i = i + 1u; };
 let validated = wire.load(data); assert(validated.rows.len > 0u, 70);
 let arch = match validated.arch do {
     2u => { "x86" },
     3u => { "arm" },
     4u => { "riscv" },
     _ => { assert(false, 71); "" },
 };
 write_str("validated execution pack: "); write_str(arch); write_str("\n"); 0u
};

func main():USize { run() };
