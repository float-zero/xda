# Build-time structural pack validation only. Runtime code comes from TableGen.
import schema from "./tbl/packv1";
func run():USize {
    let input = schema.read_input(); let file = schema.validate(input);
    assert(file.error == 0u, file.error as ISize);
    write_str("validated structural pack\n"); 0u
};

func main():USize { run() };
