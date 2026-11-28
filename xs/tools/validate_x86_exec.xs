import input from "./tbl/packv1";
import x86 from "./tbl/x86_exec_pack";

func main():USize {
    let input = input.read_input();
    let data = Dsa[UByte; input.used];
    let i = 0u;
    while i < data.len do { data[i] = input.data[i]; i = i + 1u; };
    x86.validate(data);
    write_str("validated canonical X86 execution pack\n");
    0u
};
