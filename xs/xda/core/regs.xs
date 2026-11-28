import { USIZE_MAX as BAD } from "builtins";
import names from "./names";
# Shared numeric register relations and enum display catalogs.
# Growable USize list used instead of std containers (class fields cannot
# hold generic std types).
class UList {
    data:Dsa[USize],
    used:USize,
};

func ulist(cap:USize):UList { UList { data = Dsa[USize; cap], used = 0u } };

# Wraps generated numeric data as a UList.
func ulist_of(data:Dsa[USize]):UList { UList { data = data, used = data.len } };

impl UList {
    func len(self):USize { self.used };
    func push(self, v:USize) {
        if self.used >= self.data.len then {
            let next = Dsa[USize; self.data.len * 2u + 1u];
            let i = 0u;
            while i < self.used do { next[i] = self.data[i]; i = i + 1u; };
            self.data = next;
        } else { };
        self.data[self.used] = v;
        self.used = self.used + 1u;
    };
    func get(self, i:USize):USize { self.data[i] };
};

class Regs {
    # Register enum, in enum order (index == enum value).
    names:names.Catalog,
    # Register classes: names plus contiguous member ranges in class_regs.
    class_names:names.Catalog,
    class_starts:UList,
    class_regs:UList,
    enc:UList,
    sub_starts:UList,
    sub_regs:UList,
};


impl Regs {
    func sub_count(self, reg:USize):USize {
        if self.sub_starts.used == 0u or reg >= self.sub_starts.used - 1u then { return 0u; };
        self.sub_starts.get(reg + 1u) - self.sub_starts.get(reg)
    };
    func sub_reg(self, reg:USize, index:USize):USize {
        if index >= self.sub_count(reg) then { return BAD; };
        self.sub_regs.get(self.sub_starts.get(reg) + index)
    };
    func class_size(self, ci:USize):USize {
        if ci >= self.class_names.used then { return 0u; };
        self.class_starts.data[ci + 1u] - self.class_starts.data[ci]
    };

    # class_regs[RegClass].getRegister(idx) equivalent.
    func class_reg(self, ci:USize, idx:USize):USize {
        if idx >= self.class_size(ci) then { return BAD; };
        self.class_regs.data[self.class_starts.data[ci] + idx]
    };

    func encoding(self, e:USize):USize {
        if e >= self.enc.used then { return 0u; };
        self.enc.data[e]
    };
};

export { BAD, UList, ulist, ulist_of, Regs };
