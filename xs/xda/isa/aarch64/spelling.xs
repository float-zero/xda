# Closed spelling identities for target helper parameters; no string lists.
@repr(USize) enum Condition {
    EQ = 0,
    NE = 1,
    HS = 2,
    LO = 3,
    MI = 4,
    PL = 5,
    VS = 6,
    VC = 7,
    HI = 8,
    LS = 9,
    GE = 10,
    LT = 11,
    GT = 12,
    LE = 13,
    AL = 14,
    NV = 15,
    Invalid = 32,
};
impl Condition {
    func name(self):StrView {
        match self do {
            Condition.EQ => { "eq" },
            Condition.NE => { "ne" },
            Condition.HS => { "hs" },
            Condition.LO => { "lo" },
            Condition.MI => { "mi" },
            Condition.PL => { "pl" },
            Condition.VS => { "vs" },
            Condition.VC => { "vc" },
            Condition.HI => { "hi" },
            Condition.LS => { "ls" },
            Condition.GE => { "ge" },
            Condition.LT => { "lt" },
            Condition.GT => { "gt" },
            Condition.LE => { "le" },
            Condition.AL => { "al" },
            Condition.NV => { "nv" },
            _ => { "" },
        }
    };
    func to_str(self):Str { Str(self.name()) };
};

@repr(USize) enum Shift {
    LSL = 0,
    LSR = 1,
    ASR = 2,
    ROR = 3,
    MSL = 4,
    UXTB = 5,
    UXTH = 6,
    UXTW = 7,
    UXTX = 8,
    SXTB = 9,
    SXTH = 10,
    SXTW = 11,
    SXTX = 12,
    Invalid = 32,
};
impl Shift {
    func name(self):StrView {
        match self do {
            Shift.LSL => { "lsl" },
            Shift.LSR => { "lsr" },
            Shift.ASR => { "asr" },
            Shift.ROR => { "ror" },
            Shift.MSL => { "msl" },
            Shift.UXTB => { "uxtb" },
            Shift.UXTH => { "uxth" },
            Shift.UXTW => { "uxtw" },
            Shift.UXTX => { "uxtx" },
            Shift.SXTB => { "sxtb" },
            Shift.SXTH => { "sxth" },
            Shift.SXTW => { "sxtw" },
            Shift.SXTX => { "sxtx" },
            _ => { "" },
        }
    };
    func to_str(self):Str { Str(self.name()) };
};

@repr(USize) enum Prefetch {
    PLDL1KEEP = 0,
    PLDL1STRM = 1,
    PLDL2KEEP = 2,
    PLDL2STRM = 3,
    PLDL3KEEP = 4,
    PLDL3STRM = 5,
    PLSLCKEEP = 6,
    PLSLCSTRM = 7,
    PLIL1KEEP = 8,
    PLIL1STRM = 9,
    PLIL2KEEP = 10,
    PLIL2STRM = 11,
    PLIL3KEEP = 12,
    PLIL3STRM = 13,
    PSTL1KEEP = 14,
    PSTL1STRM = 15,
    Invalid = 32,
};
impl Prefetch {
    func name(self):StrView {
        match self do {
            Prefetch.PLDL1KEEP => { "pldl1keep" },
            Prefetch.PLDL1STRM => { "pldl1strm" },
            Prefetch.PLDL2KEEP => { "pldl2keep" },
            Prefetch.PLDL2STRM => { "pldl2strm" },
            Prefetch.PLDL3KEEP => { "pldl3keep" },
            Prefetch.PLDL3STRM => { "pldl3strm" },
            Prefetch.PLSLCKEEP => { "plslckeep" },
            Prefetch.PLSLCSTRM => { "plslcstrm" },
            Prefetch.PLIL1KEEP => { "plil1keep" },
            Prefetch.PLIL1STRM => { "plil1strm" },
            Prefetch.PLIL2KEEP => { "plil2keep" },
            Prefetch.PLIL2STRM => { "plil2strm" },
            Prefetch.PLIL3KEEP => { "plil3keep" },
            Prefetch.PLIL3STRM => { "plil3strm" },
            Prefetch.PSTL1KEEP => { "pstl1keep" },
            Prefetch.PSTL1STRM => { "pstl1strm" },
            _ => { "" },
        }
    };
    func to_str(self):Str { Str(self.name()) };
};

func condition(value:USize):Condition {
    match value do {
        0u => { Condition.EQ },
        1u => { Condition.NE },
        2u => { Condition.HS },
        3u => { Condition.LO },
        4u => { Condition.MI },
        5u => { Condition.PL },
        6u => { Condition.VS },
        7u => { Condition.VC },
        8u => { Condition.HI },
        9u => { Condition.LS },
        10u => { Condition.GE },
        11u => { Condition.LT },
        12u => { Condition.GT },
        13u => { Condition.LE },
        14u => { Condition.AL },
        15u => { Condition.NV },
        _ => { Condition.Invalid },
    }
};

func shift(value:USize):Shift {
    match value do {
        0u => { Shift.LSL },
        1u => { Shift.LSR },
        2u => { Shift.ASR },
        3u => { Shift.ROR },
        4u => { Shift.MSL },
        _ => { Shift.LSL },
    }
};

func extend(value:USize):Shift {
    match value do {
        0u => { Shift.UXTB },
        1u => { Shift.UXTH },
        2u => { Shift.UXTW },
        3u => { Shift.UXTX },
        4u => { Shift.SXTB },
        5u => { Shift.SXTH },
        6u => { Shift.SXTW },
        7u => { Shift.SXTX },
        8u => { Shift.LSL },
        9u => { Shift.LSR },
        10u => { Shift.ASR },
        11u => { Shift.ROR },
        12u => { Shift.MSL },
        _ => { Shift.LSL },
    }
};

func prefetch(value:USize):Prefetch {
    match value do {
        0u => { Prefetch.PLDL1KEEP },
        1u => { Prefetch.PLDL1STRM },
        2u => { Prefetch.PLDL2KEEP },
        3u => { Prefetch.PLDL2STRM },
        4u => { Prefetch.PLDL3KEEP },
        5u => { Prefetch.PLDL3STRM },
        6u => { Prefetch.PLSLCKEEP },
        7u => { Prefetch.PLSLCSTRM },
        8u => { Prefetch.PLIL1KEEP },
        9u => { Prefetch.PLIL1STRM },
        10u => { Prefetch.PLIL2KEEP },
        11u => { Prefetch.PLIL2STRM },
        12u => { Prefetch.PLIL3KEEP },
        13u => { Prefetch.PLIL3STRM },
        14u => { Prefetch.PSTL1KEEP },
        15u => { Prefetch.PSTL1STRM },
        _ => { Prefetch.Invalid },
    }
};

func parse_condition(text:StrView):Condition {
    if text == "eq" then { return Condition.EQ; };
    if text == "ne" then { return Condition.NE; };
    if text == "cs" then { return Condition.HS; };
    if text == "hs" then { return Condition.HS; };
    if text == "cc" then { return Condition.LO; };
    if text == "lo" then { return Condition.LO; };
    if text == "mi" then { return Condition.MI; };
    if text == "pl" then { return Condition.PL; };
    if text == "vs" then { return Condition.VS; };
    if text == "vc" then { return Condition.VC; };
    if text == "hi" then { return Condition.HI; };
    if text == "ls" then { return Condition.LS; };
    if text == "ge" then { return Condition.GE; };
    if text == "lt" then { return Condition.LT; };
    if text == "gt" then { return Condition.GT; };
    if text == "le" then { return Condition.LE; };
    if text == "al" then { return Condition.AL; };
    if text == "nv" then { return Condition.NV; };
    Condition.Invalid
};
