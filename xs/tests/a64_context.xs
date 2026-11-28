# Internal A64 test fixture using the generated baseline and legacy bridge.
import a64 from "../xda/isa/aarch64/context";
import features from "../xda/gen/aarch64/features";

func create(all_features:Bool):a64.AArch64 {
    let active = features.initialize(Dsa[features.Feature; 0u], features.Profile.Baseline, all_features);
    a64.AArch64.create(active, all_features)
};

export { create };
