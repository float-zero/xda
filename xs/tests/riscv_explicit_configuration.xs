import target from "../xda/core/target";
import diagnostic from "../xda/core/diagnostic";
import features from "../xda/gen/riscv/features";

func configuration(bits:USize):target.Config {
    let config = target.a64();
    config.arch = target.RISCV;
    config.bits = bits;
    config
};

func select(config:target.Config, name:StrView) {
    let feature = features.by_name(name);
    assert(feature != target.RiscVFeature.Unknown, 1);
    config.enable(target.Extension.RiscV(feature));
};

func rejected(config:target.Config, id:ISize) {
    match target.validate(config) do {
        diagnostic.Diagnostic.None => { assert(false, id); },
        diagnostic.Diagnostic.Failure(detail) => {
            assert(detail.cause == diagnostic.Cause.InvalidExtension and
                detail.site == diagnostic.Site.Configuration and detail.offset == 0u and
                detail.length == config.extensions.len, id);
        },
    };
};

func main():USize {
    let config = configuration(64u);
    config.all_features = true;
    assert(target.supported(config), 2);
    config.all_features = false;
    select(config, "zcf");
    rejected(config, 3);
    config.bits = 32u;
    assert(target.supported(config), 4);

    config = configuration(64u);
    select(config, "zfinx");
    assert(target.supported(config), 5);
    select(config, "d");
    rejected(config, 6);
    config.all_features = true;
    rejected(config, 7);

    config = configuration(32u);
    select(config, "experimental-zvbb");
    rejected(config, 8);
    select(config, "zve32x");
    assert(target.supported(config), 9);

    config = configuration(64u);
    select(config, "experimental-zvbc");
    select(config, "zve32x");
    rejected(config, 10);
    select(config, "zve64x");
    assert(target.supported(config), 11);

    config = configuration(64u);
    select(config, "experimental-zvkn");
    select(config, "zve32x");
    rejected(config, 12);
    select(config, "zve64x");
    assert(target.supported(config), 13);

    config = configuration(32u);
    select(config, "zvl256b");
    rejected(config, 14);
    select(config, "zve32x");
    assert(target.supported(config), 15);

    config = configuration(64u);
    select(config, "zcmt");
    select(config, "c");
    assert(target.supported(config), 16);
    select(config, "d");
    rejected(config, 17);

    config = configuration(32u);
    select(config, "zce");
    select(config, "zcd");
    assert(target.supported(config), 18);
    select(config, "d");
    rejected(config, 19);

    write_str("RISC-V explicit extension configuration agrees with LLVM 17\n");
    0u
};
