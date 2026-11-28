# GENERATED target-local feature identities and LLVM implication closure.
const FEATURE_COUNT:USize = 157u;
const MODEL_SHA256:Array[USize] = [3340446371u, 4209738534u, 2099927447u, 686855850u, 1845968443u, 2313462932u, 2332054101u, 1234827089u];
@repr(USize) enum FeatureAtom {
    Reserved = 0,
    Feature32Bit = 1,
    Feature64Bit = 2,
    FeatureForcedAtomics = 3,
    FeatureNoRVCHints = 4,
    FeatureRVE = 5,
    FeatureRelax = 6,
    FeatureReserveX1 = 7,
    FeatureReserveX10 = 8,
    FeatureReserveX11 = 9,
    FeatureReserveX12 = 10,
    FeatureReserveX13 = 11,
    FeatureReserveX14 = 12,
    FeatureReserveX15 = 13,
    FeatureReserveX16 = 14,
    FeatureReserveX17 = 15,
    FeatureReserveX18 = 16,
    FeatureReserveX19 = 17,
    FeatureReserveX2 = 18,
    FeatureReserveX20 = 19,
    FeatureReserveX21 = 20,
    FeatureReserveX22 = 21,
    FeatureReserveX23 = 22,
    FeatureReserveX24 = 23,
    FeatureReserveX25 = 24,
    FeatureReserveX26 = 25,
    FeatureReserveX27 = 26,
    FeatureReserveX28 = 27,
    FeatureReserveX29 = 28,
    FeatureReserveX3 = 29,
    FeatureReserveX30 = 30,
    FeatureReserveX31 = 31,
    FeatureReserveX4 = 32,
    FeatureReserveX5 = 33,
    FeatureReserveX6 = 34,
    FeatureReserveX7 = 35,
    FeatureReserveX8 = 36,
    FeatureReserveX9 = 37,
    FeatureSaveRestore = 38,
    FeatureStdExtA = 39,
    FeatureStdExtC = 40,
    FeatureStdExtD = 41,
    FeatureStdExtF = 42,
    FeatureStdExtH = 43,
    FeatureStdExtM = 44,
    FeatureStdExtSmaia = 45,
    FeatureStdExtSsaia = 46,
    FeatureStdExtSvinval = 47,
    FeatureStdExtSvnapot = 48,
    FeatureStdExtSvpbmt = 49,
    FeatureStdExtV = 50,
    FeatureStdExtZacas = 51,
    FeatureStdExtZawrs = 52,
    FeatureStdExtZba = 53,
    FeatureStdExtZbb = 54,
    FeatureStdExtZbc = 55,
    FeatureStdExtZbkb = 56,
    FeatureStdExtZbkc = 57,
    FeatureStdExtZbkx = 58,
    FeatureStdExtZbs = 59,
    FeatureStdExtZca = 60,
    FeatureStdExtZcb = 61,
    FeatureStdExtZcd = 62,
    FeatureStdExtZce = 63,
    FeatureStdExtZcf = 64,
    FeatureStdExtZcmp = 65,
    FeatureStdExtZcmt = 66,
    FeatureStdExtZdinx = 67,
    FeatureStdExtZfa = 68,
    FeatureStdExtZfbfmin = 69,
    FeatureStdExtZfh = 70,
    FeatureStdExtZfhmin = 71,
    FeatureStdExtZfinx = 72,
    FeatureStdExtZhinx = 73,
    FeatureStdExtZhinxmin = 74,
    FeatureStdExtZicbom = 75,
    FeatureStdExtZicbop = 76,
    FeatureStdExtZicboz = 77,
    FeatureStdExtZicntr = 78,
    FeatureStdExtZicond = 79,
    FeatureStdExtZicsr = 80,
    FeatureStdExtZifencei = 81,
    FeatureStdExtZihintntl = 82,
    FeatureStdExtZihintpause = 83,
    FeatureStdExtZihpm = 84,
    FeatureStdExtZk = 85,
    FeatureStdExtZkn = 86,
    FeatureStdExtZknd = 87,
    FeatureStdExtZkne = 88,
    FeatureStdExtZknh = 89,
    FeatureStdExtZkr = 90,
    FeatureStdExtZks = 91,
    FeatureStdExtZksed = 92,
    FeatureStdExtZksh = 93,
    FeatureStdExtZkt = 94,
    FeatureStdExtZmmul = 95,
    FeatureStdExtZtso = 96,
    FeatureStdExtZvbb = 97,
    FeatureStdExtZvbc = 98,
    FeatureStdExtZve32f = 99,
    FeatureStdExtZve32x = 100,
    FeatureStdExtZve64d = 101,
    FeatureStdExtZve64f = 102,
    FeatureStdExtZve64x = 103,
    FeatureStdExtZvfbfmin = 104,
    FeatureStdExtZvfbfwma = 105,
    FeatureStdExtZvfh = 106,
    FeatureStdExtZvkg = 107,
    FeatureStdExtZvkn = 108,
    FeatureStdExtZvknc = 109,
    FeatureStdExtZvkned = 110,
    FeatureStdExtZvkng = 111,
    FeatureStdExtZvknha = 112,
    FeatureStdExtZvknhb = 113,
    FeatureStdExtZvks = 114,
    FeatureStdExtZvksc = 115,
    FeatureStdExtZvksed = 116,
    FeatureStdExtZvksg = 117,
    FeatureStdExtZvksh = 118,
    FeatureStdExtZvkt = 119,
    FeatureStdExtZvl1024b = 120,
    FeatureStdExtZvl128b = 121,
    FeatureStdExtZvl16384b = 122,
    FeatureStdExtZvl2048b = 123,
    FeatureStdExtZvl256b = 124,
    FeatureStdExtZvl32768b = 125,
    FeatureStdExtZvl32b = 126,
    FeatureStdExtZvl4096b = 127,
    FeatureStdExtZvl512b = 128,
    FeatureStdExtZvl64b = 129,
    FeatureStdExtZvl65536b = 130,
    FeatureStdExtZvl8192b = 131,
    FeatureTaggedGlobals = 132,
    FeatureTrailingSeqCstFence = 133,
    FeatureUnalignedScalarMem = 134,
    FeatureUnalignedVectorMem = 135,
    FeatureVendorXCVbitmanip = 136,
    FeatureVendorXCVmac = 137,
    FeatureVendorXSfcie = 138,
    FeatureVendorXSfvcp = 139,
    FeatureVendorXTHeadBa = 140,
    FeatureVendorXTHeadBb = 141,
    FeatureVendorXTHeadBs = 142,
    FeatureVendorXTHeadCmo = 143,
    FeatureVendorXTHeadCondMov = 144,
    FeatureVendorXTHeadFMemIdx = 145,
    FeatureVendorXTHeadMac = 146,
    FeatureVendorXTHeadMemIdx = 147,
    FeatureVendorXTHeadMemPair = 148,
    FeatureVendorXTHeadSync = 149,
    FeatureVendorXTHeadVdot = 150,
    FeatureVendorXVentanaCondOps = 151,
    TuneDLenFactor2 = 152,
    TuneLUIADDIFusion = 153,
    TuneNoDefaultUnroll = 154,
    TuneNoOptimizedZeroStrideLoad = 155,
    TuneShortForwardBranchOpt = 156,
    TuneSiFive7 = 157,
    Unknown = 2147483647,
};
impl FeatureAtom {
    func name(self):Str {
        match self do {
            FeatureAtom.Reserved => {
                Str("")
            },
            FeatureAtom.Feature32Bit => {
                Str("Feature32Bit")
            },
            FeatureAtom.Feature64Bit => {
                Str("Feature64Bit")
            },
            FeatureAtom.FeatureForcedAtomics => {
                Str("FeatureForcedAtomics")
            },
            FeatureAtom.FeatureNoRVCHints => {
                Str("FeatureNoRVCHints")
            },
            FeatureAtom.FeatureRVE => {
                Str("FeatureRVE")
            },
            FeatureAtom.FeatureRelax => {
                Str("FeatureRelax")
            },
            FeatureAtom.FeatureReserveX1 => {
                Str("FeatureReserveX1")
            },
            FeatureAtom.FeatureReserveX10 => {
                Str("FeatureReserveX10")
            },
            FeatureAtom.FeatureReserveX11 => {
                Str("FeatureReserveX11")
            },
            FeatureAtom.FeatureReserveX12 => {
                Str("FeatureReserveX12")
            },
            FeatureAtom.FeatureReserveX13 => {
                Str("FeatureReserveX13")
            },
            FeatureAtom.FeatureReserveX14 => {
                Str("FeatureReserveX14")
            },
            FeatureAtom.FeatureReserveX15 => {
                Str("FeatureReserveX15")
            },
            FeatureAtom.FeatureReserveX16 => {
                Str("FeatureReserveX16")
            },
            FeatureAtom.FeatureReserveX17 => {
                Str("FeatureReserveX17")
            },
            FeatureAtom.FeatureReserveX18 => {
                Str("FeatureReserveX18")
            },
            FeatureAtom.FeatureReserveX19 => {
                Str("FeatureReserveX19")
            },
            FeatureAtom.FeatureReserveX2 => {
                Str("FeatureReserveX2")
            },
            FeatureAtom.FeatureReserveX20 => {
                Str("FeatureReserveX20")
            },
            FeatureAtom.FeatureReserveX21 => {
                Str("FeatureReserveX21")
            },
            FeatureAtom.FeatureReserveX22 => {
                Str("FeatureReserveX22")
            },
            FeatureAtom.FeatureReserveX23 => {
                Str("FeatureReserveX23")
            },
            FeatureAtom.FeatureReserveX24 => {
                Str("FeatureReserveX24")
            },
            FeatureAtom.FeatureReserveX25 => {
                Str("FeatureReserveX25")
            },
            FeatureAtom.FeatureReserveX26 => {
                Str("FeatureReserveX26")
            },
            FeatureAtom.FeatureReserveX27 => {
                Str("FeatureReserveX27")
            },
            FeatureAtom.FeatureReserveX28 => {
                Str("FeatureReserveX28")
            },
            FeatureAtom.FeatureReserveX29 => {
                Str("FeatureReserveX29")
            },
            FeatureAtom.FeatureReserveX3 => {
                Str("FeatureReserveX3")
            },
            FeatureAtom.FeatureReserveX30 => {
                Str("FeatureReserveX30")
            },
            FeatureAtom.FeatureReserveX31 => {
                Str("FeatureReserveX31")
            },
            FeatureAtom.FeatureReserveX4 => {
                Str("FeatureReserveX4")
            },
            FeatureAtom.FeatureReserveX5 => {
                Str("FeatureReserveX5")
            },
            FeatureAtom.FeatureReserveX6 => {
                Str("FeatureReserveX6")
            },
            FeatureAtom.FeatureReserveX7 => {
                Str("FeatureReserveX7")
            },
            FeatureAtom.FeatureReserveX8 => {
                Str("FeatureReserveX8")
            },
            FeatureAtom.FeatureReserveX9 => {
                Str("FeatureReserveX9")
            },
            FeatureAtom.FeatureSaveRestore => {
                Str("FeatureSaveRestore")
            },
            FeatureAtom.FeatureStdExtA => {
                Str("FeatureStdExtA")
            },
            FeatureAtom.FeatureStdExtC => {
                Str("FeatureStdExtC")
            },
            FeatureAtom.FeatureStdExtD => {
                Str("FeatureStdExtD")
            },
            FeatureAtom.FeatureStdExtF => {
                Str("FeatureStdExtF")
            },
            FeatureAtom.FeatureStdExtH => {
                Str("FeatureStdExtH")
            },
            FeatureAtom.FeatureStdExtM => {
                Str("FeatureStdExtM")
            },
            FeatureAtom.FeatureStdExtSmaia => {
                Str("FeatureStdExtSmaia")
            },
            FeatureAtom.FeatureStdExtSsaia => {
                Str("FeatureStdExtSsaia")
            },
            FeatureAtom.FeatureStdExtSvinval => {
                Str("FeatureStdExtSvinval")
            },
            FeatureAtom.FeatureStdExtSvnapot => {
                Str("FeatureStdExtSvnapot")
            },
            FeatureAtom.FeatureStdExtSvpbmt => {
                Str("FeatureStdExtSvpbmt")
            },
            FeatureAtom.FeatureStdExtV => {
                Str("FeatureStdExtV")
            },
            FeatureAtom.FeatureStdExtZacas => {
                Str("FeatureStdExtZacas")
            },
            FeatureAtom.FeatureStdExtZawrs => {
                Str("FeatureStdExtZawrs")
            },
            FeatureAtom.FeatureStdExtZba => {
                Str("FeatureStdExtZba")
            },
            FeatureAtom.FeatureStdExtZbb => {
                Str("FeatureStdExtZbb")
            },
            FeatureAtom.FeatureStdExtZbc => {
                Str("FeatureStdExtZbc")
            },
            FeatureAtom.FeatureStdExtZbkb => {
                Str("FeatureStdExtZbkb")
            },
            FeatureAtom.FeatureStdExtZbkc => {
                Str("FeatureStdExtZbkc")
            },
            FeatureAtom.FeatureStdExtZbkx => {
                Str("FeatureStdExtZbkx")
            },
            FeatureAtom.FeatureStdExtZbs => {
                Str("FeatureStdExtZbs")
            },
            FeatureAtom.FeatureStdExtZca => {
                Str("FeatureStdExtZca")
            },
            FeatureAtom.FeatureStdExtZcb => {
                Str("FeatureStdExtZcb")
            },
            FeatureAtom.FeatureStdExtZcd => {
                Str("FeatureStdExtZcd")
            },
            FeatureAtom.FeatureStdExtZce => {
                Str("FeatureStdExtZce")
            },
            FeatureAtom.FeatureStdExtZcf => {
                Str("FeatureStdExtZcf")
            },
            FeatureAtom.FeatureStdExtZcmp => {
                Str("FeatureStdExtZcmp")
            },
            FeatureAtom.FeatureStdExtZcmt => {
                Str("FeatureStdExtZcmt")
            },
            FeatureAtom.FeatureStdExtZdinx => {
                Str("FeatureStdExtZdinx")
            },
            FeatureAtom.FeatureStdExtZfa => {
                Str("FeatureStdExtZfa")
            },
            FeatureAtom.FeatureStdExtZfbfmin => {
                Str("FeatureStdExtZfbfmin")
            },
            FeatureAtom.FeatureStdExtZfh => {
                Str("FeatureStdExtZfh")
            },
            FeatureAtom.FeatureStdExtZfhmin => {
                Str("FeatureStdExtZfhmin")
            },
            FeatureAtom.FeatureStdExtZfinx => {
                Str("FeatureStdExtZfinx")
            },
            FeatureAtom.FeatureStdExtZhinx => {
                Str("FeatureStdExtZhinx")
            },
            FeatureAtom.FeatureStdExtZhinxmin => {
                Str("FeatureStdExtZhinxmin")
            },
            FeatureAtom.FeatureStdExtZicbom => {
                Str("FeatureStdExtZicbom")
            },
            FeatureAtom.FeatureStdExtZicbop => {
                Str("FeatureStdExtZicbop")
            },
            FeatureAtom.FeatureStdExtZicboz => {
                Str("FeatureStdExtZicboz")
            },
            FeatureAtom.FeatureStdExtZicntr => {
                Str("FeatureStdExtZicntr")
            },
            FeatureAtom.FeatureStdExtZicond => {
                Str("FeatureStdExtZicond")
            },
            FeatureAtom.FeatureStdExtZicsr => {
                Str("FeatureStdExtZicsr")
            },
            FeatureAtom.FeatureStdExtZifencei => {
                Str("FeatureStdExtZifencei")
            },
            FeatureAtom.FeatureStdExtZihintntl => {
                Str("FeatureStdExtZihintntl")
            },
            FeatureAtom.FeatureStdExtZihintpause => {
                Str("FeatureStdExtZihintpause")
            },
            FeatureAtom.FeatureStdExtZihpm => {
                Str("FeatureStdExtZihpm")
            },
            FeatureAtom.FeatureStdExtZk => {
                Str("FeatureStdExtZk")
            },
            FeatureAtom.FeatureStdExtZkn => {
                Str("FeatureStdExtZkn")
            },
            FeatureAtom.FeatureStdExtZknd => {
                Str("FeatureStdExtZknd")
            },
            FeatureAtom.FeatureStdExtZkne => {
                Str("FeatureStdExtZkne")
            },
            FeatureAtom.FeatureStdExtZknh => {
                Str("FeatureStdExtZknh")
            },
            FeatureAtom.FeatureStdExtZkr => {
                Str("FeatureStdExtZkr")
            },
            FeatureAtom.FeatureStdExtZks => {
                Str("FeatureStdExtZks")
            },
            FeatureAtom.FeatureStdExtZksed => {
                Str("FeatureStdExtZksed")
            },
            FeatureAtom.FeatureStdExtZksh => {
                Str("FeatureStdExtZksh")
            },
            FeatureAtom.FeatureStdExtZkt => {
                Str("FeatureStdExtZkt")
            },
            FeatureAtom.FeatureStdExtZmmul => {
                Str("FeatureStdExtZmmul")
            },
            FeatureAtom.FeatureStdExtZtso => {
                Str("FeatureStdExtZtso")
            },
            FeatureAtom.FeatureStdExtZvbb => {
                Str("FeatureStdExtZvbb")
            },
            FeatureAtom.FeatureStdExtZvbc => {
                Str("FeatureStdExtZvbc")
            },
            FeatureAtom.FeatureStdExtZve32f => {
                Str("FeatureStdExtZve32f")
            },
            FeatureAtom.FeatureStdExtZve32x => {
                Str("FeatureStdExtZve32x")
            },
            FeatureAtom.FeatureStdExtZve64d => {
                Str("FeatureStdExtZve64d")
            },
            FeatureAtom.FeatureStdExtZve64f => {
                Str("FeatureStdExtZve64f")
            },
            FeatureAtom.FeatureStdExtZve64x => {
                Str("FeatureStdExtZve64x")
            },
            FeatureAtom.FeatureStdExtZvfbfmin => {
                Str("FeatureStdExtZvfbfmin")
            },
            FeatureAtom.FeatureStdExtZvfbfwma => {
                Str("FeatureStdExtZvfbfwma")
            },
            FeatureAtom.FeatureStdExtZvfh => {
                Str("FeatureStdExtZvfh")
            },
            FeatureAtom.FeatureStdExtZvkg => {
                Str("FeatureStdExtZvkg")
            },
            FeatureAtom.FeatureStdExtZvkn => {
                Str("FeatureStdExtZvkn")
            },
            FeatureAtom.FeatureStdExtZvknc => {
                Str("FeatureStdExtZvknc")
            },
            FeatureAtom.FeatureStdExtZvkned => {
                Str("FeatureStdExtZvkned")
            },
            FeatureAtom.FeatureStdExtZvkng => {
                Str("FeatureStdExtZvkng")
            },
            FeatureAtom.FeatureStdExtZvknha => {
                Str("FeatureStdExtZvknha")
            },
            FeatureAtom.FeatureStdExtZvknhb => {
                Str("FeatureStdExtZvknhb")
            },
            FeatureAtom.FeatureStdExtZvks => {
                Str("FeatureStdExtZvks")
            },
            FeatureAtom.FeatureStdExtZvksc => {
                Str("FeatureStdExtZvksc")
            },
            FeatureAtom.FeatureStdExtZvksed => {
                Str("FeatureStdExtZvksed")
            },
            FeatureAtom.FeatureStdExtZvksg => {
                Str("FeatureStdExtZvksg")
            },
            FeatureAtom.FeatureStdExtZvksh => {
                Str("FeatureStdExtZvksh")
            },
            FeatureAtom.FeatureStdExtZvkt => {
                Str("FeatureStdExtZvkt")
            },
            FeatureAtom.FeatureStdExtZvl1024b => {
                Str("FeatureStdExtZvl1024b")
            },
            FeatureAtom.FeatureStdExtZvl128b => {
                Str("FeatureStdExtZvl128b")
            },
            FeatureAtom.FeatureStdExtZvl16384b => {
                Str("FeatureStdExtZvl16384b")
            },
            FeatureAtom.FeatureStdExtZvl2048b => {
                Str("FeatureStdExtZvl2048b")
            },
            FeatureAtom.FeatureStdExtZvl256b => {
                Str("FeatureStdExtZvl256b")
            },
            FeatureAtom.FeatureStdExtZvl32768b => {
                Str("FeatureStdExtZvl32768b")
            },
            FeatureAtom.FeatureStdExtZvl32b => {
                Str("FeatureStdExtZvl32b")
            },
            FeatureAtom.FeatureStdExtZvl4096b => {
                Str("FeatureStdExtZvl4096b")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            FeatureAtom.FeatureStdExtZvl512b => {
                Str("FeatureStdExtZvl512b")
            },
            FeatureAtom.FeatureStdExtZvl64b => {
                Str("FeatureStdExtZvl64b")
            },
            FeatureAtom.FeatureStdExtZvl65536b => {
                Str("FeatureStdExtZvl65536b")
            },
            FeatureAtom.FeatureStdExtZvl8192b => {
                Str("FeatureStdExtZvl8192b")
            },
            FeatureAtom.FeatureTaggedGlobals => {
                Str("FeatureTaggedGlobals")
            },
            FeatureAtom.FeatureTrailingSeqCstFence => {
                Str("FeatureTrailingSeqCstFence")
            },
            FeatureAtom.FeatureUnalignedScalarMem => {
                Str("FeatureUnalignedScalarMem")
            },
            FeatureAtom.FeatureUnalignedVectorMem => {
                Str("FeatureUnalignedVectorMem")
            },
            FeatureAtom.FeatureVendorXCVbitmanip => {
                Str("FeatureVendorXCVbitmanip")
            },
            FeatureAtom.FeatureVendorXCVmac => {
                Str("FeatureVendorXCVmac")
            },
            FeatureAtom.FeatureVendorXSfcie => {
                Str("FeatureVendorXSfcie")
            },
            FeatureAtom.FeatureVendorXSfvcp => {
                Str("FeatureVendorXSfvcp")
            },
            FeatureAtom.FeatureVendorXTHeadBa => {
                Str("FeatureVendorXTHeadBa")
            },
            FeatureAtom.FeatureVendorXTHeadBb => {
                Str("FeatureVendorXTHeadBb")
            },
            FeatureAtom.FeatureVendorXTHeadBs => {
                Str("FeatureVendorXTHeadBs")
            },
            FeatureAtom.FeatureVendorXTHeadCmo => {
                Str("FeatureVendorXTHeadCmo")
            },
            FeatureAtom.FeatureVendorXTHeadCondMov => {
                Str("FeatureVendorXTHeadCondMov")
            },
            FeatureAtom.FeatureVendorXTHeadFMemIdx => {
                Str("FeatureVendorXTHeadFMemIdx")
            },
            FeatureAtom.FeatureVendorXTHeadMac => {
                Str("FeatureVendorXTHeadMac")
            },
            FeatureAtom.FeatureVendorXTHeadMemIdx => {
                Str("FeatureVendorXTHeadMemIdx")
            },
            FeatureAtom.FeatureVendorXTHeadMemPair => {
                Str("FeatureVendorXTHeadMemPair")
            },
            FeatureAtom.FeatureVendorXTHeadSync => {
                Str("FeatureVendorXTHeadSync")
            },
            FeatureAtom.FeatureVendorXTHeadVdot => {
                Str("FeatureVendorXTHeadVdot")
            },
            FeatureAtom.FeatureVendorXVentanaCondOps => {
                Str("FeatureVendorXVentanaCondOps")
            },
            FeatureAtom.TuneDLenFactor2 => {
                Str("TuneDLenFactor2")
            },
            FeatureAtom.TuneLUIADDIFusion => {
                Str("TuneLUIADDIFusion")
            },
            FeatureAtom.TuneNoDefaultUnroll => {
                Str("TuneNoDefaultUnroll")
            },
            FeatureAtom.TuneNoOptimizedZeroStrideLoad => {
                Str("TuneNoOptimizedZeroStrideLoad")
            },
            FeatureAtom.TuneShortForwardBranchOpt => {
                Str("TuneShortForwardBranchOpt")
            },
            FeatureAtom.TuneSiFive7 => {
                Str("TuneSiFive7")
            },
            _ => {
                Str("?")
            },
        }
    };
    func to_str(self):Str {
        self.name()
    };
};
func featureatom_from_id_page0(value:USize):FeatureAtom {
    match value do {
        0u => {
            FeatureAtom.Reserved
        },
        1u => {
            FeatureAtom.Feature32Bit
        },
        2u => {
            FeatureAtom.Feature64Bit
        },
        3u => {
            FeatureAtom.FeatureForcedAtomics
        },
        4u => {
            FeatureAtom.FeatureNoRVCHints
        },
        5u => {
            FeatureAtom.FeatureRVE
        },
        6u => {
            FeatureAtom.FeatureRelax
        },
        7u => {
            FeatureAtom.FeatureReserveX1
        },
        8u => {
            FeatureAtom.FeatureReserveX10
        },
        9u => {
            FeatureAtom.FeatureReserveX11
        },
        10u => {
            FeatureAtom.FeatureReserveX12
        },
        11u => {
            FeatureAtom.FeatureReserveX13
        },
        12u => {
            FeatureAtom.FeatureReserveX14
        },
        13u => {
            FeatureAtom.FeatureReserveX15
        },
        14u => {
            FeatureAtom.FeatureReserveX16
        },
        15u => {
            FeatureAtom.FeatureReserveX17
        },
        16u => {
            FeatureAtom.FeatureReserveX18
        },
        17u => {
            FeatureAtom.FeatureReserveX19
        },
        18u => {
            FeatureAtom.FeatureReserveX2
        },
        19u => {
            FeatureAtom.FeatureReserveX20
        },
        20u => {
            FeatureAtom.FeatureReserveX21
        },
        21u => {
            FeatureAtom.FeatureReserveX22
        },
        22u => {
            FeatureAtom.FeatureReserveX23
        },
        23u => {
            FeatureAtom.FeatureReserveX24
        },
        24u => {
            FeatureAtom.FeatureReserveX25
        },
        25u => {
            FeatureAtom.FeatureReserveX26
        },
        26u => {
            FeatureAtom.FeatureReserveX27
        },
        27u => {
            FeatureAtom.FeatureReserveX28
        },
        28u => {
            FeatureAtom.FeatureReserveX29
        },
        29u => {
            FeatureAtom.FeatureReserveX3
        },
        30u => {
            FeatureAtom.FeatureReserveX30
        },
        31u => {
            FeatureAtom.FeatureReserveX31
        },
        32u => {
            FeatureAtom.FeatureReserveX4
        },
        33u => {
            FeatureAtom.FeatureReserveX5
        },
        34u => {
            FeatureAtom.FeatureReserveX6
        },
        35u => {
            FeatureAtom.FeatureReserveX7
        },
        36u => {
            FeatureAtom.FeatureReserveX8
        },
        37u => {
            FeatureAtom.FeatureReserveX9
        },
        38u => {
            FeatureAtom.FeatureSaveRestore
        },
        39u => {
            FeatureAtom.FeatureStdExtA
        },
        40u => {
            FeatureAtom.FeatureStdExtC
        },
        41u => {
            FeatureAtom.FeatureStdExtD
        },
        42u => {
            FeatureAtom.FeatureStdExtF
        },
        43u => {
            FeatureAtom.FeatureStdExtH
        },
        44u => {
            FeatureAtom.FeatureStdExtM
        },
        45u => {
            FeatureAtom.FeatureStdExtSmaia
        },
        46u => {
            FeatureAtom.FeatureStdExtSsaia
        },
        47u => {
            FeatureAtom.FeatureStdExtSvinval
        },
        48u => {
            FeatureAtom.FeatureStdExtSvnapot
        },
        49u => {
            FeatureAtom.FeatureStdExtSvpbmt
        },
        50u => {
            FeatureAtom.FeatureStdExtV
        },
        51u => {
            FeatureAtom.FeatureStdExtZacas
        },
        52u => {
            FeatureAtom.FeatureStdExtZawrs
        },
        53u => {
            FeatureAtom.FeatureStdExtZba
        },
        54u => {
            FeatureAtom.FeatureStdExtZbb
        },
        55u => {
            FeatureAtom.FeatureStdExtZbc
        },
        56u => {
            FeatureAtom.FeatureStdExtZbkb
        },
        57u => {
            FeatureAtom.FeatureStdExtZbkc
        },
        58u => {
            FeatureAtom.FeatureStdExtZbkx
        },
        59u => {
            FeatureAtom.FeatureStdExtZbs
        },
        60u => {
            FeatureAtom.FeatureStdExtZca
        },
        61u => {
            FeatureAtom.FeatureStdExtZcb
        },
        62u => {
            FeatureAtom.FeatureStdExtZcd
        },
        63u => {
            FeatureAtom.FeatureStdExtZce
        },
        64u => {
            FeatureAtom.FeatureStdExtZcf
        },
        65u => {
            FeatureAtom.FeatureStdExtZcmp
        },
        66u => {
            FeatureAtom.FeatureStdExtZcmt
        },
        67u => {
            FeatureAtom.FeatureStdExtZdinx
        },
        68u => {
            FeatureAtom.FeatureStdExtZfa
        },
        69u => {
            FeatureAtom.FeatureStdExtZfbfmin
        },
        70u => {
            FeatureAtom.FeatureStdExtZfh
        },
        71u => {
            FeatureAtom.FeatureStdExtZfhmin
        },
        72u => {
            FeatureAtom.FeatureStdExtZfinx
        },
        73u => {
            FeatureAtom.FeatureStdExtZhinx
        },
        74u => {
            FeatureAtom.FeatureStdExtZhinxmin
        },
        75u => {
            FeatureAtom.FeatureStdExtZicbom
        },
        76u => {
            FeatureAtom.FeatureStdExtZicbop
        },
        77u => {
            FeatureAtom.FeatureStdExtZicboz
        },
        78u => {
            FeatureAtom.FeatureStdExtZicntr
        },
        79u => {
            FeatureAtom.FeatureStdExtZicond
        },
        80u => {
            FeatureAtom.FeatureStdExtZicsr
        },
        81u => {
            FeatureAtom.FeatureStdExtZifencei
        },
        82u => {
            FeatureAtom.FeatureStdExtZihintntl
        },
        83u => {
            FeatureAtom.FeatureStdExtZihintpause
        },
        84u => {
            FeatureAtom.FeatureStdExtZihpm
        },
        85u => {
            FeatureAtom.FeatureStdExtZk
        },
        86u => {
            FeatureAtom.FeatureStdExtZkn
        },
        87u => {
            FeatureAtom.FeatureStdExtZknd
        },
        88u => {
            FeatureAtom.FeatureStdExtZkne
        },
        89u => {
            FeatureAtom.FeatureStdExtZknh
        },
        90u => {
            FeatureAtom.FeatureStdExtZkr
        },
        91u => {
            FeatureAtom.FeatureStdExtZks
        },
        92u => {
            FeatureAtom.FeatureStdExtZksed
        },
        93u => {
            FeatureAtom.FeatureStdExtZksh
        },
        94u => {
            FeatureAtom.FeatureStdExtZkt
        },
        95u => {
            FeatureAtom.FeatureStdExtZmmul
        },
        96u => {
            FeatureAtom.FeatureStdExtZtso
        },
        97u => {
            FeatureAtom.FeatureStdExtZvbb
        },
        98u => {
            FeatureAtom.FeatureStdExtZvbc
        },
        99u => {
            FeatureAtom.FeatureStdExtZve32f
        },
        100u => {
            FeatureAtom.FeatureStdExtZve32x
        },
        101u => {
            FeatureAtom.FeatureStdExtZve64d
        },
        102u => {
            FeatureAtom.FeatureStdExtZve64f
        },
        103u => {
            FeatureAtom.FeatureStdExtZve64x
        },
        104u => {
            FeatureAtom.FeatureStdExtZvfbfmin
        },
        105u => {
            FeatureAtom.FeatureStdExtZvfbfwma
        },
        106u => {
            FeatureAtom.FeatureStdExtZvfh
        },
        107u => {
            FeatureAtom.FeatureStdExtZvkg
        },
        108u => {
            FeatureAtom.FeatureStdExtZvkn
        },
        109u => {
            FeatureAtom.FeatureStdExtZvknc
        },
        110u => {
            FeatureAtom.FeatureStdExtZvkned
        },
        111u => {
            FeatureAtom.FeatureStdExtZvkng
        },
        112u => {
            FeatureAtom.FeatureStdExtZvknha
        },
        113u => {
            FeatureAtom.FeatureStdExtZvknhb
        },
        114u => {
            FeatureAtom.FeatureStdExtZvks
        },
        115u => {
            FeatureAtom.FeatureStdExtZvksc
        },
        116u => {
            FeatureAtom.FeatureStdExtZvksed
        },
        117u => {
            FeatureAtom.FeatureStdExtZvksg
        },
        118u => {
            FeatureAtom.FeatureStdExtZvksh
        },
        119u => {
            FeatureAtom.FeatureStdExtZvkt
        },
        120u => {
            FeatureAtom.FeatureStdExtZvl1024b
        },
        121u => {
            FeatureAtom.FeatureStdExtZvl128b
        },
        122u => {
            FeatureAtom.FeatureStdExtZvl16384b
        },
        123u => {
            FeatureAtom.FeatureStdExtZvl2048b
        },
        124u => {
            FeatureAtom.FeatureStdExtZvl256b
        },
        125u => {
            FeatureAtom.FeatureStdExtZvl32768b
        },
        126u => {
            FeatureAtom.FeatureStdExtZvl32b
        },
        127u => {
            FeatureAtom.FeatureStdExtZvl4096b
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
func featureatom_from_id_page1(value:USize):FeatureAtom {
    match value do {
        128u => {
            FeatureAtom.FeatureStdExtZvl512b
        },
        129u => {
            FeatureAtom.FeatureStdExtZvl64b
        },
        130u => {
            FeatureAtom.FeatureStdExtZvl65536b
        },
        131u => {
            FeatureAtom.FeatureStdExtZvl8192b
        },
        132u => {
            FeatureAtom.FeatureTaggedGlobals
        },
        133u => {
            FeatureAtom.FeatureTrailingSeqCstFence
        },
        134u => {
            FeatureAtom.FeatureUnalignedScalarMem
        },
        135u => {
            FeatureAtom.FeatureUnalignedVectorMem
        },
        136u => {
            FeatureAtom.FeatureVendorXCVbitmanip
        },
        137u => {
            FeatureAtom.FeatureVendorXCVmac
        },
        138u => {
            FeatureAtom.FeatureVendorXSfcie
        },
        139u => {
            FeatureAtom.FeatureVendorXSfvcp
        },
        140u => {
            FeatureAtom.FeatureVendorXTHeadBa
        },
        141u => {
            FeatureAtom.FeatureVendorXTHeadBb
        },
        142u => {
            FeatureAtom.FeatureVendorXTHeadBs
        },
        143u => {
            FeatureAtom.FeatureVendorXTHeadCmo
        },
        144u => {
            FeatureAtom.FeatureVendorXTHeadCondMov
        },
        145u => {
            FeatureAtom.FeatureVendorXTHeadFMemIdx
        },
        146u => {
            FeatureAtom.FeatureVendorXTHeadMac
        },
        147u => {
            FeatureAtom.FeatureVendorXTHeadMemIdx
        },
        148u => {
            FeatureAtom.FeatureVendorXTHeadMemPair
        },
        149u => {
            FeatureAtom.FeatureVendorXTHeadSync
        },
        150u => {
            FeatureAtom.FeatureVendorXTHeadVdot
        },
        151u => {
            FeatureAtom.FeatureVendorXVentanaCondOps
        },
        152u => {
            FeatureAtom.TuneDLenFactor2
        },
        153u => {
            FeatureAtom.TuneLUIADDIFusion
        },
        154u => {
            FeatureAtom.TuneNoDefaultUnroll
        },
        155u => {
            FeatureAtom.TuneNoOptimizedZeroStrideLoad
        },
        156u => {
            FeatureAtom.TuneShortForwardBranchOpt
        },
        157u => {
            FeatureAtom.TuneSiFive7
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
func featureatom_from_id(value:USize):FeatureAtom {
    match value / 128u do {
        0u => {
            featureatom_from_id_page0(value)
        },
        1u => {
            featureatom_from_id_page1(value)
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
impl FeatureAtom {
    func record_name(self):Str {
        self.name()
    };
    func id(self):USize {
        self as USize
    };
};
func atom_from_id(value:USize):FeatureAtom {
    featureatom_from_id(value)
};
@repr(USize) enum Feature {
    M = 0,
    A = 1,
    F = 2,
    D = 3,
    C = 4,
    ZBA = 5,
    ZBB = 6,
    ZBC = 7,
    ZBS = 8,
    ZICOND = 9,
    ZBKX = 10,
    ZBKB = 11,
    ZMMUL = 12,
    NO_RVC_HINTS = 13,
    H = 14,
    EXPERIMENTAL_x2D_SMAIA = 15,
    EXPERIMENTAL_x2D_SSAIA = 16,
    SVINVAL = 17,
    SVNAPOT = 18,
    SVPBMT = 19,
    V = 20,
    EXPERIMENTAL_x2D_ZACAS = 21,
    ZAWRS = 22,
    ZBKC = 23,
    ZCA = 24,
    ZCB = 25,
    ZCD = 26,
    ZCE = 27,
    ZCF = 28,
    ZCMP = 29,
    ZCMT = 30,
    ZDINX = 31,
    EXPERIMENTAL_x2D_ZFA = 32,
    EXPERIMENTAL_x2D_ZFBFMIN = 33,
    ZFH = 34,
    ZFHMIN = 35,
    ZFINX = 36,
    ZHINX = 37,
    ZHINXMIN = 38,
    ZICBOM = 39,
    ZICBOP = 40,
    ZICBOZ = 41,
    ZICNTR = 42,
    ZICSR = 43,
    ZIFENCEI = 44,
    EXPERIMENTAL_x2D_ZIHINTNTL = 45,
    ZIHINTPAUSE = 46,
    ZIHPM = 47,
    ZK = 48,
    ZKN = 49,
    ZKND = 50,
    ZKNE = 51,
    ZKNH = 52,
    ZKR = 53,
    ZKS = 54,
    ZKSED = 55,
    ZKSH = 56,
    ZKT = 57,
    EXPERIMENTAL_x2D_ZTSO = 58,
    EXPERIMENTAL_x2D_ZVBB = 59,
    EXPERIMENTAL_x2D_ZVBC = 60,
    ZVE32F = 61,
    ZVE32X = 62,
    ZVE64D = 63,
    ZVE64F = 64,
    ZVE64X = 65,
    EXPERIMENTAL_x2D_ZVFBFMIN = 66,
    EXPERIMENTAL_x2D_ZVFBFWMA = 67,
    ZVFH = 68,
    EXPERIMENTAL_x2D_ZVKG = 69,
    EXPERIMENTAL_x2D_ZVKN = 70,
    EXPERIMENTAL_x2D_ZVKNC = 71,
    EXPERIMENTAL_x2D_ZVKNED = 72,
    EXPERIMENTAL_x2D_ZVKNG = 73,
    EXPERIMENTAL_x2D_ZVKNHA = 74,
    EXPERIMENTAL_x2D_ZVKNHB = 75,
    EXPERIMENTAL_x2D_ZVKS = 76,
    EXPERIMENTAL_x2D_ZVKSC = 77,
    EXPERIMENTAL_x2D_ZVKSED = 78,
    EXPERIMENTAL_x2D_ZVKSG = 79,
    EXPERIMENTAL_x2D_ZVKSH = 80,
    EXPERIMENTAL_x2D_ZVKT = 81,
    ZVL1024B = 82,
    ZVL128B = 83,
    ZVL16384B = 84,
    ZVL2048B = 85,
    ZVL256B = 86,
    ZVL32768B = 87,
    ZVL32B = 88,
    ZVL4096B = 89,
    ZVL512B = 90,
    ZVL64B = 91,
    ZVL65536B = 92,
    ZVL8192B = 93,
    XCVBITMANIP = 94,
    XCVMAC = 95,
    XSFCIE = 96,
    XSFVCP = 97,
    XTHEADBA = 98,
    XTHEADBB = 99,
    XTHEADBS = 100,
    XTHEADCMO = 101,
    XTHEADCONDMOV = 102,
    XTHEADFMEMIDX = 103,
    XTHEADMAC = 104,
    XTHEADMEMIDX = 105,
    XTHEADMEMPAIR = 106,
    XTHEADSYNC = 107,
    XTHEADVDOT = 108,
    XVENTANACONDOPS = 109,
    Unknown = 2147483647,
};
impl Feature {
    func name(self):Str {
        match self do {
            Feature.M => {
                Str("m")
            },
            Feature.A => {
                Str("a")
            },
            Feature.F => {
                Str("f")
            },
            Feature.D => {
                Str("d")
            },
            Feature.C => {
                Str("c")
            },
            Feature.ZBA => {
                Str("zba")
            },
            Feature.ZBB => {
                Str("zbb")
            },
            Feature.ZBC => {
                Str("zbc")
            },
            Feature.ZBS => {
                Str("zbs")
            },
            Feature.ZICOND => {
                Str("experimental-zicond")
            },
            Feature.ZBKX => {
                Str("zbkx")
            },
            Feature.ZBKB => {
                Str("zbkb")
            },
            Feature.ZMMUL => {
                Str("zmmul")
            },
            Feature.NO_RVC_HINTS => {
                Str("no-rvc-hints")
            },
            Feature.H => {
                Str("h")
            },
            Feature.EXPERIMENTAL_x2D_SMAIA => {
                Str("experimental-smaia")
            },
            Feature.EXPERIMENTAL_x2D_SSAIA => {
                Str("experimental-ssaia")
            },
            Feature.SVINVAL => {
                Str("svinval")
            },
            Feature.SVNAPOT => {
                Str("svnapot")
            },
            Feature.SVPBMT => {
                Str("svpbmt")
            },
            Feature.V => {
                Str("v")
            },
            Feature.EXPERIMENTAL_x2D_ZACAS => {
                Str("experimental-zacas")
            },
            Feature.ZAWRS => {
                Str("zawrs")
            },
            Feature.ZBKC => {
                Str("zbkc")
            },
            Feature.ZCA => {
                Str("zca")
            },
            Feature.ZCB => {
                Str("zcb")
            },
            Feature.ZCD => {
                Str("zcd")
            },
            Feature.ZCE => {
                Str("zce")
            },
            Feature.ZCF => {
                Str("zcf")
            },
            Feature.ZCMP => {
                Str("zcmp")
            },
            Feature.ZCMT => {
                Str("zcmt")
            },
            Feature.ZDINX => {
                Str("zdinx")
            },
            Feature.EXPERIMENTAL_x2D_ZFA => {
                Str("experimental-zfa")
            },
            Feature.EXPERIMENTAL_x2D_ZFBFMIN => {
                Str("experimental-zfbfmin")
            },
            Feature.ZFH => {
                Str("zfh")
            },
            Feature.ZFHMIN => {
                Str("zfhmin")
            },
            Feature.ZFINX => {
                Str("zfinx")
            },
            Feature.ZHINX => {
                Str("zhinx")
            },
            Feature.ZHINXMIN => {
                Str("zhinxmin")
            },
            Feature.ZICBOM => {
                Str("zicbom")
            },
            Feature.ZICBOP => {
                Str("zicbop")
            },
            Feature.ZICBOZ => {
                Str("zicboz")
            },
            Feature.ZICNTR => {
                Str("zicntr")
            },
            Feature.ZICSR => {
                Str("zicsr")
            },
            Feature.ZIFENCEI => {
                Str("zifencei")
            },
            Feature.EXPERIMENTAL_x2D_ZIHINTNTL => {
                Str("experimental-zihintntl")
            },
            Feature.ZIHINTPAUSE => {
                Str("zihintpause")
            },
            Feature.ZIHPM => {
                Str("zihpm")
            },
            Feature.ZK => {
                Str("zk")
            },
            Feature.ZKN => {
                Str("zkn")
            },
            Feature.ZKND => {
                Str("zknd")
            },
            Feature.ZKNE => {
                Str("zkne")
            },
            Feature.ZKNH => {
                Str("zknh")
            },
            Feature.ZKR => {
                Str("zkr")
            },
            Feature.ZKS => {
                Str("zks")
            },
            Feature.ZKSED => {
                Str("zksed")
            },
            Feature.ZKSH => {
                Str("zksh")
            },
            Feature.ZKT => {
                Str("zkt")
            },
            Feature.EXPERIMENTAL_x2D_ZTSO => {
                Str("experimental-ztso")
            },
            Feature.EXPERIMENTAL_x2D_ZVBB => {
                Str("experimental-zvbb")
            },
            Feature.EXPERIMENTAL_x2D_ZVBC => {
                Str("experimental-zvbc")
            },
            Feature.ZVE32F => {
                Str("zve32f")
            },
            Feature.ZVE32X => {
                Str("zve32x")
            },
            Feature.ZVE64D => {
                Str("zve64d")
            },
            Feature.ZVE64F => {
                Str("zve64f")
            },
            Feature.ZVE64X => {
                Str("zve64x")
            },
            Feature.EXPERIMENTAL_x2D_ZVFBFMIN => {
                Str("experimental-zvfbfmin")
            },
            Feature.EXPERIMENTAL_x2D_ZVFBFWMA => {
                Str("experimental-zvfbfwma")
            },
            Feature.ZVFH => {
                Str("zvfh")
            },
            Feature.EXPERIMENTAL_x2D_ZVKG => {
                Str("experimental-zvkg")
            },
            Feature.EXPERIMENTAL_x2D_ZVKN => {
                Str("experimental-zvkn")
            },
            Feature.EXPERIMENTAL_x2D_ZVKNC => {
                Str("experimental-zvknc")
            },
            Feature.EXPERIMENTAL_x2D_ZVKNED => {
                Str("experimental-zvkned")
            },
            Feature.EXPERIMENTAL_x2D_ZVKNG => {
                Str("experimental-zvkng")
            },
            Feature.EXPERIMENTAL_x2D_ZVKNHA => {
                Str("experimental-zvknha")
            },
            Feature.EXPERIMENTAL_x2D_ZVKNHB => {
                Str("experimental-zvknhb")
            },
            Feature.EXPERIMENTAL_x2D_ZVKS => {
                Str("experimental-zvks")
            },
            Feature.EXPERIMENTAL_x2D_ZVKSC => {
                Str("experimental-zvksc")
            },
            Feature.EXPERIMENTAL_x2D_ZVKSED => {
                Str("experimental-zvksed")
            },
            Feature.EXPERIMENTAL_x2D_ZVKSG => {
                Str("experimental-zvksg")
            },
            Feature.EXPERIMENTAL_x2D_ZVKSH => {
                Str("experimental-zvksh")
            },
            Feature.EXPERIMENTAL_x2D_ZVKT => {
                Str("experimental-zvkt")
            },
            Feature.ZVL1024B => {
                Str("zvl1024b")
            },
            Feature.ZVL128B => {
                Str("zvl128b")
            },
            Feature.ZVL16384B => {
                Str("zvl16384b")
            },
            Feature.ZVL2048B => {
                Str("zvl2048b")
            },
            Feature.ZVL256B => {
                Str("zvl256b")
            },
            Feature.ZVL32768B => {
                Str("zvl32768b")
            },
            Feature.ZVL32B => {
                Str("zvl32b")
            },
            Feature.ZVL4096B => {
                Str("zvl4096b")
            },
            Feature.ZVL512B => {
                Str("zvl512b")
            },
            Feature.ZVL64B => {
                Str("zvl64b")
            },
            Feature.ZVL65536B => {
                Str("zvl65536b")
            },
            Feature.ZVL8192B => {
                Str("zvl8192b")
            },
            Feature.XCVBITMANIP => {
                Str("xcvbitmanip")
            },
            Feature.XCVMAC => {
                Str("xcvmac")
            },
            Feature.XSFCIE => {
                Str("xsfcie")
            },
            Feature.XSFVCP => {
                Str("xsfvcp")
            },
            Feature.XTHEADBA => {
                Str("xtheadba")
            },
            Feature.XTHEADBB => {
                Str("xtheadbb")
            },
            Feature.XTHEADBS => {
                Str("xtheadbs")
            },
            Feature.XTHEADCMO => {
                Str("xtheadcmo")
            },
            Feature.XTHEADCONDMOV => {
                Str("xtheadcondmov")
            },
            Feature.XTHEADFMEMIDX => {
                Str("xtheadfmemidx")
            },
            Feature.XTHEADMAC => {
                Str("xtheadmac")
            },
            Feature.XTHEADMEMIDX => {
                Str("xtheadmemidx")
            },
            Feature.XTHEADMEMPAIR => {
                Str("xtheadmempair")
            },
            Feature.XTHEADSYNC => {
                Str("xtheadsync")
            },
            Feature.XTHEADVDOT => {
                Str("xtheadvdot")
            },
            Feature.XVENTANACONDOPS => {
                Str("xventanacondops")
            },
            _ => {
                Str("?")
            },
        }
    };
    func to_str(self):Str {
        self.name()
    };
};
func feature_from_id_page0(value:USize):Feature {
    match value do {
        0u => {
            Feature.M
        },
        1u => {
            Feature.A
        },
        2u => {
            Feature.F
        },
        3u => {
            Feature.D
        },
        4u => {
            Feature.C
        },
        5u => {
            Feature.ZBA
        },
        6u => {
            Feature.ZBB
        },
        7u => {
            Feature.ZBC
        },
        8u => {
            Feature.ZBS
        },
        9u => {
            Feature.ZICOND
        },
        10u => {
            Feature.ZBKX
        },
        11u => {
            Feature.ZBKB
        },
        12u => {
            Feature.ZMMUL
        },
        13u => {
            Feature.NO_RVC_HINTS
        },
        14u => {
            Feature.H
        },
        15u => {
            Feature.EXPERIMENTAL_x2D_SMAIA
        },
        16u => {
            Feature.EXPERIMENTAL_x2D_SSAIA
        },
        17u => {
            Feature.SVINVAL
        },
        18u => {
            Feature.SVNAPOT
        },
        19u => {
            Feature.SVPBMT
        },
        20u => {
            Feature.V
        },
        21u => {
            Feature.EXPERIMENTAL_x2D_ZACAS
        },
        22u => {
            Feature.ZAWRS
        },
        23u => {
            Feature.ZBKC
        },
        24u => {
            Feature.ZCA
        },
        25u => {
            Feature.ZCB
        },
        26u => {
            Feature.ZCD
        },
        27u => {
            Feature.ZCE
        },
        28u => {
            Feature.ZCF
        },
        29u => {
            Feature.ZCMP
        },
        30u => {
            Feature.ZCMT
        },
        31u => {
            Feature.ZDINX
        },
        32u => {
            Feature.EXPERIMENTAL_x2D_ZFA
        },
        33u => {
            Feature.EXPERIMENTAL_x2D_ZFBFMIN
        },
        34u => {
            Feature.ZFH
        },
        35u => {
            Feature.ZFHMIN
        },
        36u => {
            Feature.ZFINX
        },
        37u => {
            Feature.ZHINX
        },
        38u => {
            Feature.ZHINXMIN
        },
        39u => {
            Feature.ZICBOM
        },
        40u => {
            Feature.ZICBOP
        },
        41u => {
            Feature.ZICBOZ
        },
        42u => {
            Feature.ZICNTR
        },
        43u => {
            Feature.ZICSR
        },
        44u => {
            Feature.ZIFENCEI
        },
        45u => {
            Feature.EXPERIMENTAL_x2D_ZIHINTNTL
        },
        46u => {
            Feature.ZIHINTPAUSE
        },
        47u => {
            Feature.ZIHPM
        },
        48u => {
            Feature.ZK
        },
        49u => {
            Feature.ZKN
        },
        50u => {
            Feature.ZKND
        },
        51u => {
            Feature.ZKNE
        },
        52u => {
            Feature.ZKNH
        },
        53u => {
            Feature.ZKR
        },
        54u => {
            Feature.ZKS
        },
        55u => {
            Feature.ZKSED
        },
        56u => {
            Feature.ZKSH
        },
        57u => {
            Feature.ZKT
        },
        58u => {
            Feature.EXPERIMENTAL_x2D_ZTSO
        },
        59u => {
            Feature.EXPERIMENTAL_x2D_ZVBB
        },
        60u => {
            Feature.EXPERIMENTAL_x2D_ZVBC
        },
        61u => {
            Feature.ZVE32F
        },
        62u => {
            Feature.ZVE32X
        },
        63u => {
            Feature.ZVE64D
        },
        64u => {
            Feature.ZVE64F
        },
        65u => {
            Feature.ZVE64X
        },
        66u => {
            Feature.EXPERIMENTAL_x2D_ZVFBFMIN
        },
        67u => {
            Feature.EXPERIMENTAL_x2D_ZVFBFWMA
        },
        68u => {
            Feature.ZVFH
        },
        69u => {
            Feature.EXPERIMENTAL_x2D_ZVKG
        },
        70u => {
            Feature.EXPERIMENTAL_x2D_ZVKN
        },
        71u => {
            Feature.EXPERIMENTAL_x2D_ZVKNC
        },
        72u => {
            Feature.EXPERIMENTAL_x2D_ZVKNED
        },
        73u => {
            Feature.EXPERIMENTAL_x2D_ZVKNG
        },
        74u => {
            Feature.EXPERIMENTAL_x2D_ZVKNHA
        },
        75u => {
            Feature.EXPERIMENTAL_x2D_ZVKNHB
        },
        76u => {
            Feature.EXPERIMENTAL_x2D_ZVKS
        },
        77u => {
            Feature.EXPERIMENTAL_x2D_ZVKSC
        },
        78u => {
            Feature.EXPERIMENTAL_x2D_ZVKSED
        },
        79u => {
            Feature.EXPERIMENTAL_x2D_ZVKSG
        },
        80u => {
            Feature.EXPERIMENTAL_x2D_ZVKSH
        },
        81u => {
            Feature.EXPERIMENTAL_x2D_ZVKT
        },
        82u => {
            Feature.ZVL1024B
        },
        83u => {
            Feature.ZVL128B
        },
        84u => {
            Feature.ZVL16384B
        },
        85u => {
            Feature.ZVL2048B
        },
        86u => {
            Feature.ZVL256B
        },
        87u => {
            Feature.ZVL32768B
        },
        88u => {
            Feature.ZVL32B
        },
        89u => {
            Feature.ZVL4096B
        },
        90u => {
            Feature.ZVL512B
        },
        91u => {
            Feature.ZVL64B
        },
        92u => {
            Feature.ZVL65536B
        },
        93u => {
            Feature.ZVL8192B
        },
        94u => {
            Feature.XCVBITMANIP
        },
        95u => {
            Feature.XCVMAC
        },
        96u => {
            Feature.XSFCIE
        },
        97u => {
            Feature.XSFVCP
        },
        98u => {
            Feature.XTHEADBA
        },
        99u => {
            Feature.XTHEADBB
        },
        100u => {
            Feature.XTHEADBS
        },
        101u => {
            Feature.XTHEADCMO
        },
        102u => {
            Feature.XTHEADCONDMOV
        },
        103u => {
            Feature.XTHEADFMEMIDX
        },
        104u => {
            Feature.XTHEADMAC
        },
        105u => {
            Feature.XTHEADMEMIDX
        },
        106u => {
            Feature.XTHEADMEMPAIR
        },
        107u => {
            Feature.XTHEADSYNC
        },
        108u => {
            Feature.XTHEADVDOT
        },
        109u => {
            Feature.XVENTANACONDOPS
        },
        _ => {
            Feature.Unknown
        },
    }
};
func feature_from_id(value:USize):Feature {
    match value / 128u do {
        0u => {
            feature_from_id_page0(value)
        },
        _ => {
            Feature.Unknown
        },
    }
};
func by_name(text:StrView):Feature {
    if text == "m"[..] then {
        return Feature.M;
    };
    if text == "a"[..] then {
        return Feature.A;
    };
    if text == "f"[..] then {
        return Feature.F;
    };
    if text == "d"[..] then {
        return Feature.D;
    };
    if text == "c"[..] then {
        return Feature.C;
    };
    if text == "zba"[..] then {
        return Feature.ZBA;
    };
    if text == "zbb"[..] then {
        return Feature.ZBB;
    };
    if text == "zbc"[..] then {
        return Feature.ZBC;
    };
    if text == "zbs"[..] then {
        return Feature.ZBS;
    };
    if text == "experimental-zicond"[..] then {
        return Feature.ZICOND;
    };
    if text == "zbkx"[..] then {
        return Feature.ZBKX;
    };
    if text == "zbkb"[..] then {
        return Feature.ZBKB;
    };
    if text == "zmmul"[..] then {
        return Feature.ZMMUL;
    };
    if text == "no-rvc-hints"[..] then {
        return Feature.NO_RVC_HINTS;
    };
    if text == "h"[..] then {
        return Feature.H;
    };
    if text == "experimental-smaia"[..] then {
        return Feature.EXPERIMENTAL_x2D_SMAIA;
    };
    if text == "experimental-ssaia"[..] then {
        return Feature.EXPERIMENTAL_x2D_SSAIA;
    };
    if text == "svinval"[..] then {
        return Feature.SVINVAL;
    };
    if text == "svnapot"[..] then {
        return Feature.SVNAPOT;
    };
    if text == "svpbmt"[..] then {
        return Feature.SVPBMT;
    };
    if text == "v"[..] then {
        return Feature.V;
    };
    if text == "experimental-zacas"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZACAS;
    };
    if text == "zawrs"[..] then {
        return Feature.ZAWRS;
    };
    if text == "zbkc"[..] then {
        return Feature.ZBKC;
    };
    if text == "zca"[..] then {
        return Feature.ZCA;
    };
    if text == "zcb"[..] then {
        return Feature.ZCB;
    };
    if text == "zcd"[..] then {
        return Feature.ZCD;
    };
    if text == "zce"[..] then {
        return Feature.ZCE;
    };
    if text == "zcf"[..] then {
        return Feature.ZCF;
    };
    if text == "zcmp"[..] then {
        return Feature.ZCMP;
    };
    if text == "zcmt"[..] then {
        return Feature.ZCMT;
    };
    if text == "zdinx"[..] then {
        return Feature.ZDINX;
    };
    if text == "experimental-zfa"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZFA;
    };
    if text == "experimental-zfbfmin"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZFBFMIN;
    };
    if text == "zfh"[..] then {
        return Feature.ZFH;
    };
    if text == "zfhmin"[..] then {
        return Feature.ZFHMIN;
    };
    if text == "zfinx"[..] then {
        return Feature.ZFINX;
    };
    if text == "zhinx"[..] then {
        return Feature.ZHINX;
    };
    if text == "zhinxmin"[..] then {
        return Feature.ZHINXMIN;
    };
    if text == "zicbom"[..] then {
        return Feature.ZICBOM;
    };
    if text == "zicbop"[..] then {
        return Feature.ZICBOP;
    };
    if text == "zicboz"[..] then {
        return Feature.ZICBOZ;
    };
    if text == "zicntr"[..] then {
        return Feature.ZICNTR;
    };
    if text == "zicsr"[..] then {
        return Feature.ZICSR;
    };
    if text == "zifencei"[..] then {
        return Feature.ZIFENCEI;
    };
    if text == "experimental-zihintntl"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZIHINTNTL;
    };
    if text == "zihintpause"[..] then {
        return Feature.ZIHINTPAUSE;
    };
    if text == "zihpm"[..] then {
        return Feature.ZIHPM;
    };
    if text == "zk"[..] then {
        return Feature.ZK;
    };
    if text == "zkn"[..] then {
        return Feature.ZKN;
    };
    if text == "zknd"[..] then {
        return Feature.ZKND;
    };
    if text == "zkne"[..] then {
        return Feature.ZKNE;
    };
    if text == "zknh"[..] then {
        return Feature.ZKNH;
    };
    if text == "zkr"[..] then {
        return Feature.ZKR;
    };
    if text == "zks"[..] then {
        return Feature.ZKS;
    };
    if text == "zksed"[..] then {
        return Feature.ZKSED;
    };
    if text == "zksh"[..] then {
        return Feature.ZKSH;
    };
    if text == "zkt"[..] then {
        return Feature.ZKT;
    };
    if text == "experimental-ztso"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZTSO;
    };
    if text == "experimental-zvbb"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVBB;
    };
    if text == "experimental-zvbc"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVBC;
    };
    if text == "zve32f"[..] then {
        return Feature.ZVE32F;
    };
    if text == "zve32x"[..] then {
        return Feature.ZVE32X;
    };
    if text == "zve64d"[..] then {
        return Feature.ZVE64D;
    };
    if text == "zve64f"[..] then {
        return Feature.ZVE64F;
    };
    if text == "zve64x"[..] then {
        return Feature.ZVE64X;
    };
    if text == "experimental-zvfbfmin"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVFBFMIN;
    };
    if text == "experimental-zvfbfwma"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVFBFWMA;
    };
    if text == "zvfh"[..] then {
        return Feature.ZVFH;
    };
    if text == "experimental-zvkg"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKG;
    };
    if text == "experimental-zvkn"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKN;
    };
    if text == "experimental-zvknc"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKNC;
    };
    if text == "experimental-zvkned"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKNED;
    };
    if text == "experimental-zvkng"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKNG;
    };
    if text == "experimental-zvknha"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKNHA;
    };
    if text == "experimental-zvknhb"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKNHB;
    };
    if text == "experimental-zvks"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKS;
    };
    if text == "experimental-zvksc"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKSC;
    };
    if text == "experimental-zvksed"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKSED;
    };
    if text == "experimental-zvksg"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKSG;
    };
    if text == "experimental-zvksh"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKSH;
    };
    if text == "experimental-zvkt"[..] then {
        return Feature.EXPERIMENTAL_x2D_ZVKT;
    };
    if text == "zvl1024b"[..] then {
        return Feature.ZVL1024B;
    };
    if text == "zvl128b"[..] then {
        return Feature.ZVL128B;
    };
    if text == "zvl16384b"[..] then {
        return Feature.ZVL16384B;
    };
    if text == "zvl2048b"[..] then {
        return Feature.ZVL2048B;
    };
    if text == "zvl256b"[..] then {
        return Feature.ZVL256B;
    };
    if text == "zvl32768b"[..] then {
        return Feature.ZVL32768B;
    };
    if text == "zvl32b"[..] then {
        return Feature.ZVL32B;
    };
    if text == "zvl4096b"[..] then {
        return Feature.ZVL4096B;
    };
    if text == "zvl512b"[..] then {
        return Feature.ZVL512B;
    };
    if text == "zvl64b"[..] then {
        return Feature.ZVL64B;
    };
    if text == "zvl65536b"[..] then {
        return Feature.ZVL65536B;
    };
    if text == "zvl8192b"[..] then {
        return Feature.ZVL8192B;
    };
    if text == "xcvbitmanip"[..] then {
        return Feature.XCVBITMANIP;
    };
    if text == "xcvmac"[..] then {
        return Feature.XCVMAC;
    };
    if text == "xsfcie"[..] then {
        return Feature.XSFCIE;
    };
    if text == "xsfvcp"[..] then {
        return Feature.XSFVCP;
    };
    if text == "xtheadba"[..] then {
        return Feature.XTHEADBA;
    };
    if text == "xtheadbb"[..] then {
        return Feature.XTHEADBB;
    };
    if text == "xtheadbs"[..] then {
        return Feature.XTHEADBS;
    };
    if text == "xtheadcmo"[..] then {
        return Feature.XTHEADCMO;
    };
    if text == "xtheadcondmov"[..] then {
        return Feature.XTHEADCONDMOV;
    };
    if text == "xtheadfmemidx"[..] then {
        return Feature.XTHEADFMEMIDX;
    };
    if text == "xtheadmac"[..] then {
        return Feature.XTHEADMAC;
    };
    if text == "xtheadmemidx"[..] then {
        return Feature.XTHEADMEMIDX;
    };
    if text == "xtheadmempair"[..] then {
        return Feature.XTHEADMEMPAIR;
    };
    if text == "xtheadsync"[..] then {
        return Feature.XTHEADSYNC;
    };
    if text == "xtheadvdot"[..] then {
        return Feature.XTHEADVDOT;
    };
    if text == "xventanacondops"[..] then {
        return Feature.XVENTANACONDOPS;
    };
    Feature.Unknown
};
@repr(USize) enum Profile {
    RV32I = 0,
    RV64I = 1,
    RV32E = 2,
    RV64E = 3,
    Unknown = 2147483647,
};
impl Profile {
    func name(self):Str {
        match self do {
            Profile.RV32I => {
                Str("rv32i")
            },
            Profile.RV64I => {
                Str("rv64i")
            },
            Profile.RV32E => {
                Str("rv32e")
            },
            Profile.RV64E => {
                Str("rv64e")
            },
            _ => {
                Str("?")
            },
        }
    };
    func to_str(self):Str {
        self.name()
    };
};
func profile_from_id_page0(value:USize):Profile {
    match value do {
        0u => {
            Profile.RV32I
        },
        1u => {
            Profile.RV64I
        },
        2u => {
            Profile.RV32E
        },
        3u => {
            Profile.RV64E
        },
        _ => {
            Profile.Unknown
        },
    }
};
func profile_from_id(value:USize):Profile {
    match value / 128u do {
        0u => {
            profile_from_id_page0(value)
        },
        _ => {
            Profile.Unknown
        },
    }
};
func profile_by_name(text:StrView):Profile {
    if text == "rv32i"[..] then {
        return Profile.RV32I;
    };
    if text == "rv64i"[..] then {
        return Profile.RV64I;
    };
    if text == "rv32e"[..] then {
        return Profile.RV32E;
    };
    if text == "rv64e"[..] then {
        return Profile.RV64E;
    };
    Profile.Unknown
};
class Active {
    flags:Dsa[UByte],
};
impl Active {
    func has(self, feature:Feature):Bool {
        match feature do {
            Feature.M => {
                self.flags[44u] != 0ub
            },
            Feature.A => {
                self.flags[39u] != 0ub
            },
            Feature.F => {
                self.flags[42u] != 0ub
            },
            Feature.D => {
                self.flags[41u] != 0ub
            },
            Feature.C => {
                self.flags[40u] != 0ub
            },
            Feature.ZBA => {
                self.flags[53u] != 0ub
            },
            Feature.ZBB => {
                self.flags[54u] != 0ub
            },
            Feature.ZBC => {
                self.flags[55u] != 0ub
            },
            Feature.ZBS => {
                self.flags[59u] != 0ub
            },
            Feature.ZICOND => {
                self.flags[79u] != 0ub
            },
            Feature.ZBKX => {
                self.flags[58u] != 0ub
            },
            Feature.ZBKB => {
                self.flags[56u] != 0ub
            },
            Feature.ZMMUL => {
                self.flags[95u] != 0ub
            },
            Feature.NO_RVC_HINTS => {
                self.flags[4u] != 0ub
            },
            Feature.H => {
                self.flags[43u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_SMAIA => {
                self.flags[45u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_SSAIA => {
                self.flags[46u] != 0ub
            },
            Feature.SVINVAL => {
                self.flags[47u] != 0ub
            },
            Feature.SVNAPOT => {
                self.flags[48u] != 0ub
            },
            Feature.SVPBMT => {
                self.flags[49u] != 0ub
            },
            Feature.V => {
                self.flags[50u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZACAS => {
                self.flags[51u] != 0ub
            },
            Feature.ZAWRS => {
                self.flags[52u] != 0ub
            },
            Feature.ZBKC => {
                self.flags[57u] != 0ub
            },
            Feature.ZCA => {
                self.flags[60u] != 0ub
            },
            Feature.ZCB => {
                self.flags[61u] != 0ub
            },
            Feature.ZCD => {
                self.flags[62u] != 0ub
            },
            Feature.ZCE => {
                self.flags[63u] != 0ub
            },
            Feature.ZCF => {
                self.flags[64u] != 0ub
            },
            Feature.ZCMP => {
                self.flags[65u] != 0ub
            },
            Feature.ZCMT => {
                self.flags[66u] != 0ub
            },
            Feature.ZDINX => {
                self.flags[67u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZFA => {
                self.flags[68u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZFBFMIN => {
                self.flags[69u] != 0ub
            },
            Feature.ZFH => {
                self.flags[70u] != 0ub
            },
            Feature.ZFHMIN => {
                self.flags[71u] != 0ub
            },
            Feature.ZFINX => {
                self.flags[72u] != 0ub
            },
            Feature.ZHINX => {
                self.flags[73u] != 0ub
            },
            Feature.ZHINXMIN => {
                self.flags[74u] != 0ub
            },
            Feature.ZICBOM => {
                self.flags[75u] != 0ub
            },
            Feature.ZICBOP => {
                self.flags[76u] != 0ub
            },
            Feature.ZICBOZ => {
                self.flags[77u] != 0ub
            },
            Feature.ZICNTR => {
                self.flags[78u] != 0ub
            },
            Feature.ZICSR => {
                self.flags[80u] != 0ub
            },
            Feature.ZIFENCEI => {
                self.flags[81u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZIHINTNTL => {
                self.flags[82u] != 0ub
            },
            Feature.ZIHINTPAUSE => {
                self.flags[83u] != 0ub
            },
            Feature.ZIHPM => {
                self.flags[84u] != 0ub
            },
            Feature.ZK => {
                self.flags[85u] != 0ub
            },
            Feature.ZKN => {
                self.flags[86u] != 0ub
            },
            Feature.ZKND => {
                self.flags[87u] != 0ub
            },
            Feature.ZKNE => {
                self.flags[88u] != 0ub
            },
            Feature.ZKNH => {
                self.flags[89u] != 0ub
            },
            Feature.ZKR => {
                self.flags[90u] != 0ub
            },
            Feature.ZKS => {
                self.flags[91u] != 0ub
            },
            Feature.ZKSED => {
                self.flags[92u] != 0ub
            },
            Feature.ZKSH => {
                self.flags[93u] != 0ub
            },
            Feature.ZKT => {
                self.flags[94u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZTSO => {
                self.flags[96u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVBB => {
                self.flags[97u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVBC => {
                self.flags[98u] != 0ub
            },
            Feature.ZVE32F => {
                self.flags[99u] != 0ub
            },
            Feature.ZVE32X => {
                self.flags[100u] != 0ub
            },
            Feature.ZVE64D => {
                self.flags[101u] != 0ub
            },
            Feature.ZVE64F => {
                self.flags[102u] != 0ub
            },
            Feature.ZVE64X => {
                self.flags[103u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVFBFMIN => {
                self.flags[104u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVFBFWMA => {
                self.flags[105u] != 0ub
            },
            Feature.ZVFH => {
                self.flags[106u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKG => {
                self.flags[107u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKN => {
                self.flags[108u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKNC => {
                self.flags[109u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKNED => {
                self.flags[110u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKNG => {
                self.flags[111u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKNHA => {
                self.flags[112u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKNHB => {
                self.flags[113u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKS => {
                self.flags[114u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKSC => {
                self.flags[115u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKSED => {
                self.flags[116u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKSG => {
                self.flags[117u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKSH => {
                self.flags[118u] != 0ub
            },
            Feature.EXPERIMENTAL_x2D_ZVKT => {
                self.flags[119u] != 0ub
            },
            Feature.ZVL1024B => {
                self.flags[120u] != 0ub
            },
            Feature.ZVL128B => {
                self.flags[121u] != 0ub
            },
            Feature.ZVL16384B => {
                self.flags[122u] != 0ub
            },
            Feature.ZVL2048B => {
                self.flags[123u] != 0ub
            },
            Feature.ZVL256B => {
                self.flags[124u] != 0ub
            },
            Feature.ZVL32768B => {
                self.flags[125u] != 0ub
            },
            Feature.ZVL32B => {
                self.flags[126u] != 0ub
            },
            Feature.ZVL4096B => {
                self.flags[127u] != 0ub
            },
            Feature.ZVL512B => {
                self.flags[128u] != 0ub
            },
            Feature.ZVL64B => {
                self.flags[129u] != 0ub
            },
            Feature.ZVL65536B => {
                self.flags[130u] != 0ub
            },
            Feature.ZVL8192B => {
                self.flags[131u] != 0ub
            },
            Feature.XCVBITMANIP => {
                self.flags[136u] != 0ub
            },
            Feature.XCVMAC => {
                self.flags[137u] != 0ub
            },
            Feature.XSFCIE => {
                self.flags[138u] != 0ub
            },
            Feature.XSFVCP => {
                self.flags[139u] != 0ub
            },
            Feature.XTHEADBA => {
                self.flags[140u] != 0ub
            },
            Feature.XTHEADBB => {
                self.flags[141u] != 0ub
            },
            Feature.XTHEADBS => {
                self.flags[142u] != 0ub
            },
            Feature.XTHEADCMO => {
                self.flags[143u] != 0ub
            },
            Feature.XTHEADCONDMOV => {
                self.flags[144u] != 0ub
            },
            Feature.XTHEADFMEMIDX => {
                self.flags[145u] != 0ub
            },
            Feature.XTHEADMAC => {
                self.flags[146u] != 0ub
            },
            Feature.XTHEADMEMIDX => {
                self.flags[147u] != 0ub
            },
            Feature.XTHEADMEMPAIR => {
                self.flags[148u] != 0ub
            },
            Feature.XTHEADSYNC => {
                self.flags[149u] != 0ub
            },
            Feature.XTHEADVDOT => {
                self.flags[150u] != 0ub
            },
            Feature.XVENTANACONDOPS => {
                self.flags[151u] != 0ub
            },
            Feature.Unknown => {
                false
            },
        }
    };
};
func enable(flags:Dsa[UByte], feature:Feature) {
    match feature do {
        Feature.M => {
            flags[44u] = 1ub;
        },
        Feature.A => {
            flags[39u] = 1ub;
        },
        Feature.F => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.D => {
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.C => {
            flags[40u] = 1ub;
        },
        Feature.ZBA => {
            flags[53u] = 1ub;
        },
        Feature.ZBB => {
            flags[54u] = 1ub;
        },
        Feature.ZBC => {
            flags[55u] = 1ub;
        },
        Feature.ZBS => {
            flags[59u] = 1ub;
        },
        Feature.ZICOND => {
            flags[79u] = 1ub;
        },
        Feature.ZBKX => {
            flags[58u] = 1ub;
        },
        Feature.ZBKB => {
            flags[56u] = 1ub;
        },
        Feature.ZMMUL => {
            flags[95u] = 1ub;
        },
        Feature.NO_RVC_HINTS => {
            flags[4u] = 1ub;
        },
        Feature.H => {
            flags[43u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_SMAIA => {
            flags[45u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_SSAIA => {
            flags[46u] = 1ub;
        },
        Feature.SVINVAL => {
            flags[47u] = 1ub;
        },
        Feature.SVNAPOT => {
            flags[48u] = 1ub;
        },
        Feature.SVPBMT => {
            flags[49u] = 1ub;
        },
        Feature.V => {
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[50u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[101u] = 1ub;
            flags[102u] = 1ub;
            flags[103u] = 1ub;
            flags[121u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZACAS => {
            flags[51u] = 1ub;
        },
        Feature.ZAWRS => {
            flags[52u] = 1ub;
        },
        Feature.ZBKC => {
            flags[57u] = 1ub;
        },
        Feature.ZCA => {
            flags[60u] = 1ub;
        },
        Feature.ZCB => {
            flags[60u] = 1ub;
            flags[61u] = 1ub;
        },
        Feature.ZCD => {
            flags[60u] = 1ub;
            flags[62u] = 1ub;
        },
        Feature.ZCE => {
            flags[60u] = 1ub;
            flags[61u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[66u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZCF => {
            flags[60u] = 1ub;
            flags[64u] = 1ub;
        },
        Feature.ZCMP => {
            flags[60u] = 1ub;
            flags[65u] = 1ub;
        },
        Feature.ZCMT => {
            flags[60u] = 1ub;
            flags[66u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZDINX => {
            flags[67u] = 1ub;
            flags[72u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZFA => {
            flags[42u] = 1ub;
            flags[68u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZFBFMIN => {
            flags[42u] = 1ub;
            flags[69u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZFH => {
            flags[42u] = 1ub;
            flags[70u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZFHMIN => {
            flags[42u] = 1ub;
            flags[71u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZFINX => {
            flags[72u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZHINX => {
            flags[72u] = 1ub;
            flags[73u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZHINXMIN => {
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZICBOM => {
            flags[75u] = 1ub;
        },
        Feature.ZICBOP => {
            flags[76u] = 1ub;
        },
        Feature.ZICBOZ => {
            flags[77u] = 1ub;
        },
        Feature.ZICNTR => {
            flags[78u] = 1ub;
            flags[80u] = 1ub;
        },
        Feature.ZICSR => {
            flags[80u] = 1ub;
        },
        Feature.ZIFENCEI => {
            flags[81u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZIHINTNTL => {
            flags[82u] = 1ub;
        },
        Feature.ZIHINTPAUSE => {
            flags[83u] = 1ub;
        },
        Feature.ZIHPM => {
            flags[80u] = 1ub;
            flags[84u] = 1ub;
        },
        Feature.ZK => {
            flags[56u] = 1ub;
            flags[57u] = 1ub;
            flags[58u] = 1ub;
            flags[85u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[94u] = 1ub;
        },
        Feature.ZKN => {
            flags[56u] = 1ub;
            flags[57u] = 1ub;
            flags[58u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.ZKND => {
            flags[87u] = 1ub;
        },
        Feature.ZKNE => {
            flags[88u] = 1ub;
        },
        Feature.ZKNH => {
            flags[89u] = 1ub;
        },
        Feature.ZKR => {
            flags[90u] = 1ub;
        },
        Feature.ZKS => {
            flags[56u] = 1ub;
            flags[57u] = 1ub;
            flags[58u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[93u] = 1ub;
        },
        Feature.ZKSED => {
            flags[92u] = 1ub;
        },
        Feature.ZKSH => {
            flags[93u] = 1ub;
        },
        Feature.ZKT => {
            flags[94u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZTSO => {
            flags[96u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVBB => {
            flags[97u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVBC => {
            flags[98u] = 1ub;
        },
        Feature.ZVE32F => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[126u] = 1ub;
        },
        Feature.ZVE32X => {
            flags[80u] = 1ub;
            flags[100u] = 1ub;
            flags[126u] = 1ub;
        },
        Feature.ZVE64D => {
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[101u] = 1ub;
            flags[102u] = 1ub;
            flags[103u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVE64F => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[102u] = 1ub;
            flags[103u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVE64X => {
            flags[80u] = 1ub;
            flags[100u] = 1ub;
            flags[103u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVFBFMIN => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[104u] = 1ub;
            flags[126u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVFBFWMA => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[105u] = 1ub;
            flags[126u] = 1ub;
        },
        Feature.ZVFH => {
            flags[42u] = 1ub;
            flags[71u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[106u] = 1ub;
            flags[126u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKG => {
            flags[107u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKN => {
            flags[108u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKNC => {
            flags[109u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKNED => {
            flags[110u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKNG => {
            flags[111u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKNHA => {
            flags[112u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKNHB => {
            flags[112u] = 1ub;
            flags[113u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKS => {
            flags[114u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKSC => {
            flags[115u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKSED => {
            flags[116u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKSG => {
            flags[117u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKSH => {
            flags[118u] = 1ub;
        },
        Feature.EXPERIMENTAL_x2D_ZVKT => {
            flags[119u] = 1ub;
        },
        Feature.ZVL1024B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL128B => {
            flags[121u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL16384B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[122u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[127u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[131u] = 1ub;
        },
        Feature.ZVL2048B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL256B => {
            flags[121u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL32768B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[122u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[125u] = 1ub;
            flags[126u] = 1ub;
            flags[127u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[131u] = 1ub;
        },
        Feature.ZVL32B => {
            flags[126u] = 1ub;
        },
        Feature.ZVL4096B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[127u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL512B => {
            flags[121u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL64B => {
            flags[126u] = 1ub;
            flags[129u] = 1ub;
        },
        Feature.ZVL65536B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[122u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[125u] = 1ub;
            flags[126u] = 1ub;
            flags[127u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[130u] = 1ub;
            flags[131u] = 1ub;
        },
        Feature.ZVL8192B => {
            flags[120u] = 1ub;
            flags[121u] = 1ub;
            flags[123u] = 1ub;
            flags[124u] = 1ub;
            flags[126u] = 1ub;
            flags[127u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[131u] = 1ub;
        },
        Feature.XCVBITMANIP => {
            flags[136u] = 1ub;
        },
        Feature.XCVMAC => {
            flags[137u] = 1ub;
        },
        Feature.XSFCIE => {
            flags[138u] = 1ub;
        },
        Feature.XSFVCP => {
            flags[80u] = 1ub;
            flags[100u] = 1ub;
            flags[126u] = 1ub;
            flags[139u] = 1ub;
        },
        Feature.XTHEADBA => {
            flags[140u] = 1ub;
        },
        Feature.XTHEADBB => {
            flags[141u] = 1ub;
        },
        Feature.XTHEADBS => {
            flags[142u] = 1ub;
        },
        Feature.XTHEADCMO => {
            flags[143u] = 1ub;
        },
        Feature.XTHEADCONDMOV => {
            flags[144u] = 1ub;
        },
        Feature.XTHEADFMEMIDX => {
            flags[42u] = 1ub;
            flags[80u] = 1ub;
            flags[145u] = 1ub;
        },
        Feature.XTHEADMAC => {
            flags[146u] = 1ub;
        },
        Feature.XTHEADMEMIDX => {
            flags[147u] = 1ub;
        },
        Feature.XTHEADMEMPAIR => {
            flags[148u] = 1ub;
        },
        Feature.XTHEADSYNC => {
            flags[149u] = 1ub;
        },
        Feature.XTHEADVDOT => {
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[50u] = 1ub;
            flags[80u] = 1ub;
            flags[99u] = 1ub;
            flags[100u] = 1ub;
            flags[101u] = 1ub;
            flags[102u] = 1ub;
            flags[103u] = 1ub;
            flags[121u] = 1ub;
            flags[126u] = 1ub;
            flags[129u] = 1ub;
            flags[150u] = 1ub;
        },
        Feature.XVENTANACONDOPS => {
            flags[151u] = 1ub;
        },
        Feature.Unknown => {
        },
    }
};
func initialize(selected:Dsa[Feature], profile:Profile, all_features:Bool):Active {
    let flags = Dsa[UByte; 158u];
    match profile do {
        Profile.RV32I => {
            flags[1u] = 1ub;
        },
        Profile.RV64I => {
            flags[2u] = 1ub;
        },
        Profile.RV32E => {
            flags[1u] = 1ub;
            flags[5u] = 1ub;
        },
        Profile.RV64E => {
            flags[2u] = 1ub;
            flags[5u] = 1ub;
        },
        Profile.Unknown => {
        },
    };
    let i = 0u;
    while i < selected.len do {
        enable(flags, selected[i]);
        i = i + 1u;
    };
    if all_features then {
        enable(flags, Feature.M);
        enable(flags, Feature.A);
        enable(flags, Feature.F);
        enable(flags, Feature.D);
        enable(flags, Feature.C);
        enable(flags, Feature.ZBA);
        enable(flags, Feature.ZBB);
        enable(flags, Feature.ZBC);
        enable(flags, Feature.ZBS);
        enable(flags, Feature.ZICOND);
        enable(flags, Feature.ZBKX);
        enable(flags, Feature.ZBKB);
        enable(flags, Feature.ZMMUL);
        enable(flags, Feature.H);
        enable(flags, Feature.EXPERIMENTAL_x2D_SMAIA);
        enable(flags, Feature.EXPERIMENTAL_x2D_SSAIA);
        enable(flags, Feature.SVINVAL);
        enable(flags, Feature.SVNAPOT);
        enable(flags, Feature.SVPBMT);
        enable(flags, Feature.V);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZACAS);
        enable(flags, Feature.ZAWRS);
        enable(flags, Feature.ZBKC);
        enable(flags, Feature.ZCA);
        enable(flags, Feature.ZCB);
        enable(flags, Feature.ZCD);
        enable(flags, Feature.ZCE);
        enable(flags, Feature.ZCF);
        enable(flags, Feature.ZCMP);
        enable(flags, Feature.ZCMT);
        enable(flags, Feature.ZDINX);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZFA);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZFBFMIN);
        enable(flags, Feature.ZFH);
        enable(flags, Feature.ZFHMIN);
        enable(flags, Feature.ZFINX);
        enable(flags, Feature.ZHINX);
        enable(flags, Feature.ZHINXMIN);
        enable(flags, Feature.ZICBOM);
        enable(flags, Feature.ZICBOP);
        enable(flags, Feature.ZICBOZ);
        enable(flags, Feature.ZICNTR);
        enable(flags, Feature.ZICSR);
        enable(flags, Feature.ZIFENCEI);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZIHINTNTL);
        enable(flags, Feature.ZIHINTPAUSE);
        enable(flags, Feature.ZIHPM);
        enable(flags, Feature.ZK);
        enable(flags, Feature.ZKN);
        enable(flags, Feature.ZKND);
        enable(flags, Feature.ZKNE);
        enable(flags, Feature.ZKNH);
        enable(flags, Feature.ZKR);
        enable(flags, Feature.ZKS);
        enable(flags, Feature.ZKSED);
        enable(flags, Feature.ZKSH);
        enable(flags, Feature.ZKT);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZTSO);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVBB);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVBC);
        enable(flags, Feature.ZVE32F);
        enable(flags, Feature.ZVE32X);
        enable(flags, Feature.ZVE64D);
        enable(flags, Feature.ZVE64F);
        enable(flags, Feature.ZVE64X);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVFBFMIN);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVFBFWMA);
        enable(flags, Feature.ZVFH);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKG);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKN);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKNC);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKNED);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKNG);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKNHA);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKNHB);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKS);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKSC);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKSED);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKSG);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKSH);
        enable(flags, Feature.EXPERIMENTAL_x2D_ZVKT);
        enable(flags, Feature.ZVL1024B);
        enable(flags, Feature.ZVL128B);
        enable(flags, Feature.ZVL16384B);
        enable(flags, Feature.ZVL2048B);
        enable(flags, Feature.ZVL256B);
        enable(flags, Feature.ZVL32768B);
        enable(flags, Feature.ZVL32B);
        enable(flags, Feature.ZVL4096B);
        enable(flags, Feature.ZVL512B);
        enable(flags, Feature.ZVL64B);
        enable(flags, Feature.ZVL65536B);
        enable(flags, Feature.ZVL8192B);
        enable(flags, Feature.XCVBITMANIP);
        enable(flags, Feature.XCVMAC);
        enable(flags, Feature.XSFCIE);
        enable(flags, Feature.XSFVCP);
        enable(flags, Feature.XTHEADBA);
        enable(flags, Feature.XTHEADBB);
        enable(flags, Feature.XTHEADBS);
        enable(flags, Feature.XTHEADCMO);
        enable(flags, Feature.XTHEADCONDMOV);
        enable(flags, Feature.XTHEADFMEMIDX);
        enable(flags, Feature.XTHEADMAC);
        enable(flags, Feature.XTHEADMEMIDX);
        enable(flags, Feature.XTHEADMEMPAIR);
        enable(flags, Feature.XTHEADSYNC);
        enable(flags, Feature.XTHEADVDOT);
        enable(flags, Feature.XVENTANACONDOPS);
    };
    Active {
        flags = flags
    }
};
export {
    Feature,
    Profile,
    by_name,
    profile_by_name,
    Active,
    initialize,
    FeatureAtom,
    FEATURE_COUNT,
    MODEL_SHA256,
    atom_from_id
};
func explicit_configuration_valid(selected:Dsa[Feature], bits:USize):Bool {
    if selected.len == 0u then {
        return true;
    };
    let active = initialize(selected, Profile.Unknown, false);
    let vector32 = active.flags[100u] != 0ub;
    let vector64 = active.flags[103u] != 0ub;
    if bits == 32u then {
        if active.flags[97u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[98u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[107u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[108u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[109u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[110u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[111u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[112u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[113u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[114u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[115u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[116u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[117u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[118u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[120u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[121u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[122u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[123u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[124u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[125u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[126u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[127u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[128u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[129u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[130u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[131u] != 0ub and not vector32 then {
            return false;
        };
    };
    if bits == 64u then {
        if active.flags[64u] != 0ub then {
            return false;
        };
        if active.flags[97u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[98u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[107u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[108u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[109u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[110u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[111u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[112u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[113u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[114u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[115u] != 0ub and not vector64 then {
            return false;
        };
        if active.flags[116u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[117u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[118u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[120u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[121u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[122u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[123u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[124u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[125u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[126u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[127u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[128u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[129u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[130u] != 0ub and not vector32 then {
            return false;
        };
        if active.flags[131u] != 0ub and not vector32 then {
            return false;
        };
    };
    if (active.flags[42u] != 0ub) and (active.flags[72u] != 0ub) then {
        return false;
    };
    if (active.flags[66u] != 0ub or active.flags[65u] != 0ub) and (active.flags[41u] != 0ub) and (active.flags[40u] != 0ub or active.flags[62u] != 0ub) then {
        return false;
    };
    true
};
export {
    explicit_configuration_valid
};
