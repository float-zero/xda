# GENERATED target-local feature identities and LLVM implication closure.
const FEATURE_COUNT:USize = 223u;
const MODEL_SHA256:Array[USize] = [1892928449u, 1469730135u, 3212902049u, 821772488u, 1173001178u, 3604939011u, 4113788760u, 2397127076u];
@repr(USize) enum FeatureAtom {
    Reserved = 0,
    ARMv4 = 1,
    ARMv4t = 2,
    ARMv5t = 3,
    ARMv5te = 4,
    ARMv5tej = 5,
    ARMv6 = 6,
    ARMv6j = 7,
    ARMv6k = 8,
    ARMv6kz = 9,
    ARMv6m = 10,
    ARMv6sm = 11,
    ARMv6t2 = 12,
    ARMv7a = 13,
    ARMv7em = 14,
    ARMv7k = 15,
    ARMv7m = 16,
    ARMv7r = 17,
    ARMv7s = 18,
    ARMv7ve = 19,
    ARMv81a = 20,
    ARMv81mMainline = 21,
    ARMv82a = 22,
    ARMv83a = 23,
    ARMv84a = 24,
    ARMv85a = 25,
    ARMv86a = 26,
    ARMv87a = 27,
    ARMv88a = 28,
    ARMv89a = 29,
    ARMv8a = 30,
    ARMv8mBaseline = 31,
    ARMv8mMainline = 32,
    ARMv8r = 33,
    ARMv91a = 34,
    ARMv92a = 35,
    ARMv93a = 36,
    ARMv94a = 37,
    ARMv9a = 38,
    Feature8MSecExt = 39,
    FeatureAAPCSFrameChain = 40,
    FeatureAAPCSFrameChainLeaf = 41,
    FeatureAClass = 42,
    FeatureAES = 43,
    FeatureAcquireRelease = 44,
    FeatureAtomics32 = 45,
    FeatureAvoidMOVsShOp = 46,
    FeatureAvoidPartialCPSR = 47,
    FeatureBF16 = 48,
    FeatureCLRBHB = 49,
    FeatureCRC = 50,
    FeatureCheapPredicableCPSR = 51,
    FeatureCheckVLDnAlign = 52,
    FeatureCoprocCDE0 = 53,
    FeatureCoprocCDE1 = 54,
    FeatureCoprocCDE2 = 55,
    FeatureCoprocCDE3 = 56,
    FeatureCoprocCDE4 = 57,
    FeatureCoprocCDE5 = 58,
    FeatureCoprocCDE6 = 59,
    FeatureCoprocCDE7 = 60,
    FeatureCrypto = 61,
    FeatureD32 = 62,
    FeatureDB = 63,
    FeatureDFB = 64,
    FeatureDSP = 65,
    FeatureDontWidenVMOVS = 66,
    FeatureDotProd = 67,
    FeatureExecuteOnly = 68,
    FeatureExpandMLx = 69,
    FeatureFP16 = 70,
    FeatureFP16FML = 71,
    FeatureFP64 = 72,
    FeatureFPAO = 73,
    FeatureFPARMv8 = 74,
    FeatureFPARMv8_D16 = 75,
    FeatureFPARMv8_D16_SP = 76,
    FeatureFPARMv8_SP = 77,
    FeatureFPRegs = 78,
    FeatureFPRegs16 = 79,
    FeatureFPRegs64 = 80,
    FeatureFixCMSE_CVE_2021_35465 = 81,
    FeatureFixCortexA57AES1742098 = 82,
    FeatureFullFP16 = 83,
    FeatureFuseAES = 84,
    FeatureFuseLiterals = 85,
    FeatureHWDivARM = 86,
    FeatureHWDivThumb = 87,
    FeatureHardenSlsBlr = 88,
    FeatureHardenSlsNoComdat = 89,
    FeatureHardenSlsRetBr = 90,
    FeatureHasNoBranchPredictor = 91,
    FeatureHasRetAddrStack = 92,
    FeatureHasSlowFPVFMx = 93,
    FeatureHasSlowFPVMLx = 94,
    FeatureHasVMLxHazards = 95,
    FeatureLOB = 96,
    FeatureLongCalls = 97,
    FeatureMClass = 98,
    FeatureMP = 99,
    FeatureMVEVectorCostFactor1 = 100,
    FeatureMVEVectorCostFactor2 = 101,
    FeatureMVEVectorCostFactor4 = 102,
    FeatureMatMulInt8 = 103,
    FeatureMuxedUnits = 104,
    FeatureNEON = 105,
    FeatureNEONForFP = 106,
    FeatureNEONForFPMovs = 107,
    FeatureNaClTrap = 108,
    FeatureNoARM = 109,
    FeatureNoBTIAtReturnTwice = 110,
    FeatureNoMovt = 111,
    FeatureNoNegativeImmediates = 112,
    FeatureNoPostRASched = 113,
    FeatureNonpipelinedVFP = 114,
    FeaturePACBTI = 115,
    FeaturePerfMon = 116,
    FeaturePref32BitThumb = 117,
    FeaturePrefISHSTBarrier = 118,
    FeaturePrefLoopAlign32 = 119,
    FeaturePreferVMOVSR = 120,
    FeatureProfUnpredicate = 121,
    FeatureRAS = 122,
    FeatureRClass = 123,
    FeatureReadTpTPIDRPRW = 124,
    FeatureReadTpTPIDRURO = 125,
    FeatureReadTpTPIDRURW = 126,
    FeatureReserveR9 = 127,
    FeatureSB = 128,
    FeatureSHA2 = 129,
    FeatureSlowFPBrcc = 130,
    FeatureSlowLoadDSubreg = 131,
    FeatureSlowOddRegister = 132,
    FeatureSlowVDUP32 = 133,
    FeatureSlowVGETLNi32 = 134,
    FeatureSplatVFPToNeon = 135,
    FeatureStrictAlign = 136,
    FeatureThumb2 = 137,
    FeatureTrustZone = 138,
    FeatureUseMIPipeliner = 139,
    FeatureUseMISched = 140,
    FeatureUseWideStrideVFP = 141,
    FeatureV7Clrex = 142,
    FeatureVFP2 = 143,
    FeatureVFP2_SP = 144,
    FeatureVFP3 = 145,
    FeatureVFP3_D16 = 146,
    FeatureVFP3_D16_SP = 147,
    FeatureVFP3_SP = 148,
    FeatureVFP4 = 149,
    FeatureVFP4_D16 = 150,
    FeatureVFP4_D16_SP = 151,
    FeatureVFP4_SP = 152,
    FeatureVMLxForwarding = 153,
    FeatureVirtualization = 154,
    FeatureZCZeroing = 155,
    HasCDEOps = 156,
    HasMVEFloatOps = 157,
    HasMVEIntegerOps = 158,
    HasV4TOps = 159,
    HasV5TEOps = 160,
    HasV5TOps = 161,
    HasV6KOps = 162,
    HasV6MOps = 163,
    HasV6Ops = 164,
    HasV6T2Ops = 165,
    HasV7Ops = 166,
    HasV8MBaselineOps = 167,
    HasV8MMainlineOps = 168,
    HasV8Ops = 169,
    HasV8_1MMainlineOps = 170,
    HasV8_1aOps = 171,
    HasV8_2aOps = 172,
    HasV8_3aOps = 173,
    HasV8_4aOps = 174,
    HasV8_5aOps = 175,
    HasV8_6aOps = 176,
    HasV8_7aOps = 177,
    HasV8_8aOps = 178,
    HasV8_9aOps = 179,
    HasV9_0aOps = 180,
    HasV9_1aOps = 181,
    HasV9_2aOps = 182,
    HasV9_3aOps = 183,
    HasV9_4aOps = 184,
    IWMMXT = 185,
    IWMMXT2 = 186,
    ModeBigEndianInstructions = 187,
    ModeSoftFloat = 188,
    ModeThumb = 189,
    ProcA12 = 190,
    ProcA15 = 191,
    ProcA17 = 192,
    ProcA32 = 193,
    ProcA35 = 194,
    ProcA5 = 195,
    ProcA53 = 196,
    ProcA55 = 197,
    ProcA57 = 198,
    ProcA7 = 199,
    ProcA710 = 200,
    ProcA72 = 201,
    ProcA73 = 202,
    ProcA75 = 203,
    ProcA76 = 204,
    ProcA77 = 205,
    ProcA78 = 206,
    ProcA78C = 207,
    ProcA8 = 208,
    ProcA9 = 209,
    ProcExynos = 210,
    ProcKrait = 211,
    ProcKryo = 212,
    ProcM3 = 213,
    ProcM7 = 214,
    ProcR4 = 215,
    ProcR5 = 216,
    ProcR52 = 217,
    ProcR7 = 218,
    ProcSwift = 219,
    ProcV1 = 220,
    ProcX1 = 221,
    ProcX1C = 222,
    XScale = 223,
    Unknown = 2147483647,
};
impl FeatureAtom {
    func name(self):Str {
        match self do {
            FeatureAtom.Reserved => {
                Str("")
            },
            FeatureAtom.ARMv4 => {
                Str("ARMv4")
            },
            FeatureAtom.ARMv4t => {
                Str("ARMv4t")
            },
            FeatureAtom.ARMv5t => {
                Str("ARMv5t")
            },
            FeatureAtom.ARMv5te => {
                Str("ARMv5te")
            },
            FeatureAtom.ARMv5tej => {
                Str("ARMv5tej")
            },
            FeatureAtom.ARMv6 => {
                Str("ARMv6")
            },
            FeatureAtom.ARMv6j => {
                Str("ARMv6j")
            },
            FeatureAtom.ARMv6k => {
                Str("ARMv6k")
            },
            FeatureAtom.ARMv6kz => {
                Str("ARMv6kz")
            },
            FeatureAtom.ARMv6m => {
                Str("ARMv6m")
            },
            FeatureAtom.ARMv6sm => {
                Str("ARMv6sm")
            },
            FeatureAtom.ARMv6t2 => {
                Str("ARMv6t2")
            },
            FeatureAtom.ARMv7a => {
                Str("ARMv7a")
            },
            FeatureAtom.ARMv7em => {
                Str("ARMv7em")
            },
            FeatureAtom.ARMv7k => {
                Str("ARMv7k")
            },
            FeatureAtom.ARMv7m => {
                Str("ARMv7m")
            },
            FeatureAtom.ARMv7r => {
                Str("ARMv7r")
            },
            FeatureAtom.ARMv7s => {
                Str("ARMv7s")
            },
            FeatureAtom.ARMv7ve => {
                Str("ARMv7ve")
            },
            FeatureAtom.ARMv81a => {
                Str("ARMv81a")
            },
            FeatureAtom.ARMv81mMainline => {
                Str("ARMv81mMainline")
            },
            FeatureAtom.ARMv82a => {
                Str("ARMv82a")
            },
            FeatureAtom.ARMv83a => {
                Str("ARMv83a")
            },
            FeatureAtom.ARMv84a => {
                Str("ARMv84a")
            },
            FeatureAtom.ARMv85a => {
                Str("ARMv85a")
            },
            FeatureAtom.ARMv86a => {
                Str("ARMv86a")
            },
            FeatureAtom.ARMv87a => {
                Str("ARMv87a")
            },
            FeatureAtom.ARMv88a => {
                Str("ARMv88a")
            },
            FeatureAtom.ARMv89a => {
                Str("ARMv89a")
            },
            FeatureAtom.ARMv8a => {
                Str("ARMv8a")
            },
            FeatureAtom.ARMv8mBaseline => {
                Str("ARMv8mBaseline")
            },
            FeatureAtom.ARMv8mMainline => {
                Str("ARMv8mMainline")
            },
            FeatureAtom.ARMv8r => {
                Str("ARMv8r")
            },
            FeatureAtom.ARMv91a => {
                Str("ARMv91a")
            },
            FeatureAtom.ARMv92a => {
                Str("ARMv92a")
            },
            FeatureAtom.ARMv93a => {
                Str("ARMv93a")
            },
            FeatureAtom.ARMv94a => {
                Str("ARMv94a")
            },
            FeatureAtom.ARMv9a => {
                Str("ARMv9a")
            },
            FeatureAtom.Feature8MSecExt => {
                Str("Feature8MSecExt")
            },
            FeatureAtom.FeatureAAPCSFrameChain => {
                Str("FeatureAAPCSFrameChain")
            },
            FeatureAtom.FeatureAAPCSFrameChainLeaf => {
                Str("FeatureAAPCSFrameChainLeaf")
            },
            FeatureAtom.FeatureAClass => {
                Str("FeatureAClass")
            },
            FeatureAtom.FeatureAES => {
                Str("FeatureAES")
            },
            FeatureAtom.FeatureAcquireRelease => {
                Str("FeatureAcquireRelease")
            },
            FeatureAtom.FeatureAtomics32 => {
                Str("FeatureAtomics32")
            },
            FeatureAtom.FeatureAvoidMOVsShOp => {
                Str("FeatureAvoidMOVsShOp")
            },
            FeatureAtom.FeatureAvoidPartialCPSR => {
                Str("FeatureAvoidPartialCPSR")
            },
            FeatureAtom.FeatureBF16 => {
                Str("FeatureBF16")
            },
            FeatureAtom.FeatureCLRBHB => {
                Str("FeatureCLRBHB")
            },
            FeatureAtom.FeatureCRC => {
                Str("FeatureCRC")
            },
            FeatureAtom.FeatureCheapPredicableCPSR => {
                Str("FeatureCheapPredicableCPSR")
            },
            FeatureAtom.FeatureCheckVLDnAlign => {
                Str("FeatureCheckVLDnAlign")
            },
            FeatureAtom.FeatureCoprocCDE0 => {
                Str("FeatureCoprocCDE0")
            },
            FeatureAtom.FeatureCoprocCDE1 => {
                Str("FeatureCoprocCDE1")
            },
            FeatureAtom.FeatureCoprocCDE2 => {
                Str("FeatureCoprocCDE2")
            },
            FeatureAtom.FeatureCoprocCDE3 => {
                Str("FeatureCoprocCDE3")
            },
            FeatureAtom.FeatureCoprocCDE4 => {
                Str("FeatureCoprocCDE4")
            },
            FeatureAtom.FeatureCoprocCDE5 => {
                Str("FeatureCoprocCDE5")
            },
            FeatureAtom.FeatureCoprocCDE6 => {
                Str("FeatureCoprocCDE6")
            },
            FeatureAtom.FeatureCoprocCDE7 => {
                Str("FeatureCoprocCDE7")
            },
            FeatureAtom.FeatureCrypto => {
                Str("FeatureCrypto")
            },
            FeatureAtom.FeatureD32 => {
                Str("FeatureD32")
            },
            FeatureAtom.FeatureDB => {
                Str("FeatureDB")
            },
            FeatureAtom.FeatureDFB => {
                Str("FeatureDFB")
            },
            FeatureAtom.FeatureDSP => {
                Str("FeatureDSP")
            },
            FeatureAtom.FeatureDontWidenVMOVS => {
                Str("FeatureDontWidenVMOVS")
            },
            FeatureAtom.FeatureDotProd => {
                Str("FeatureDotProd")
            },
            FeatureAtom.FeatureExecuteOnly => {
                Str("FeatureExecuteOnly")
            },
            FeatureAtom.FeatureExpandMLx => {
                Str("FeatureExpandMLx")
            },
            FeatureAtom.FeatureFP16 => {
                Str("FeatureFP16")
            },
            FeatureAtom.FeatureFP16FML => {
                Str("FeatureFP16FML")
            },
            FeatureAtom.FeatureFP64 => {
                Str("FeatureFP64")
            },
            FeatureAtom.FeatureFPAO => {
                Str("FeatureFPAO")
            },
            FeatureAtom.FeatureFPARMv8 => {
                Str("FeatureFPARMv8")
            },
            FeatureAtom.FeatureFPARMv8_D16 => {
                Str("FeatureFPARMv8_D16")
            },
            FeatureAtom.FeatureFPARMv8_D16_SP => {
                Str("FeatureFPARMv8_D16_SP")
            },
            FeatureAtom.FeatureFPARMv8_SP => {
                Str("FeatureFPARMv8_SP")
            },
            FeatureAtom.FeatureFPRegs => {
                Str("FeatureFPRegs")
            },
            FeatureAtom.FeatureFPRegs16 => {
                Str("FeatureFPRegs16")
            },
            FeatureAtom.FeatureFPRegs64 => {
                Str("FeatureFPRegs64")
            },
            FeatureAtom.FeatureFixCMSE_CVE_2021_35465 => {
                Str("FeatureFixCMSE_CVE_2021_35465")
            },
            FeatureAtom.FeatureFixCortexA57AES1742098 => {
                Str("FeatureFixCortexA57AES1742098")
            },
            FeatureAtom.FeatureFullFP16 => {
                Str("FeatureFullFP16")
            },
            FeatureAtom.FeatureFuseAES => {
                Str("FeatureFuseAES")
            },
            FeatureAtom.FeatureFuseLiterals => {
                Str("FeatureFuseLiterals")
            },
            FeatureAtom.FeatureHWDivARM => {
                Str("FeatureHWDivARM")
            },
            FeatureAtom.FeatureHWDivThumb => {
                Str("FeatureHWDivThumb")
            },
            FeatureAtom.FeatureHardenSlsBlr => {
                Str("FeatureHardenSlsBlr")
            },
            FeatureAtom.FeatureHardenSlsNoComdat => {
                Str("FeatureHardenSlsNoComdat")
            },
            FeatureAtom.FeatureHardenSlsRetBr => {
                Str("FeatureHardenSlsRetBr")
            },
            FeatureAtom.FeatureHasNoBranchPredictor => {
                Str("FeatureHasNoBranchPredictor")
            },
            FeatureAtom.FeatureHasRetAddrStack => {
                Str("FeatureHasRetAddrStack")
            },
            FeatureAtom.FeatureHasSlowFPVFMx => {
                Str("FeatureHasSlowFPVFMx")
            },
            FeatureAtom.FeatureHasSlowFPVMLx => {
                Str("FeatureHasSlowFPVMLx")
            },
            FeatureAtom.FeatureHasVMLxHazards => {
                Str("FeatureHasVMLxHazards")
            },
            FeatureAtom.FeatureLOB => {
                Str("FeatureLOB")
            },
            FeatureAtom.FeatureLongCalls => {
                Str("FeatureLongCalls")
            },
            FeatureAtom.FeatureMClass => {
                Str("FeatureMClass")
            },
            FeatureAtom.FeatureMP => {
                Str("FeatureMP")
            },
            FeatureAtom.FeatureMVEVectorCostFactor1 => {
                Str("FeatureMVEVectorCostFactor1")
            },
            FeatureAtom.FeatureMVEVectorCostFactor2 => {
                Str("FeatureMVEVectorCostFactor2")
            },
            FeatureAtom.FeatureMVEVectorCostFactor4 => {
                Str("FeatureMVEVectorCostFactor4")
            },
            FeatureAtom.FeatureMatMulInt8 => {
                Str("FeatureMatMulInt8")
            },
            FeatureAtom.FeatureMuxedUnits => {
                Str("FeatureMuxedUnits")
            },
            FeatureAtom.FeatureNEON => {
                Str("FeatureNEON")
            },
            FeatureAtom.FeatureNEONForFP => {
                Str("FeatureNEONForFP")
            },
            FeatureAtom.FeatureNEONForFPMovs => {
                Str("FeatureNEONForFPMovs")
            },
            FeatureAtom.FeatureNaClTrap => {
                Str("FeatureNaClTrap")
            },
            FeatureAtom.FeatureNoARM => {
                Str("FeatureNoARM")
            },
            FeatureAtom.FeatureNoBTIAtReturnTwice => {
                Str("FeatureNoBTIAtReturnTwice")
            },
            FeatureAtom.FeatureNoMovt => {
                Str("FeatureNoMovt")
            },
            FeatureAtom.FeatureNoNegativeImmediates => {
                Str("FeatureNoNegativeImmediates")
            },
            FeatureAtom.FeatureNoPostRASched => {
                Str("FeatureNoPostRASched")
            },
            FeatureAtom.FeatureNonpipelinedVFP => {
                Str("FeatureNonpipelinedVFP")
            },
            FeatureAtom.FeaturePACBTI => {
                Str("FeaturePACBTI")
            },
            FeatureAtom.FeaturePerfMon => {
                Str("FeaturePerfMon")
            },
            FeatureAtom.FeaturePref32BitThumb => {
                Str("FeaturePref32BitThumb")
            },
            FeatureAtom.FeaturePrefISHSTBarrier => {
                Str("FeaturePrefISHSTBarrier")
            },
            FeatureAtom.FeaturePrefLoopAlign32 => {
                Str("FeaturePrefLoopAlign32")
            },
            FeatureAtom.FeaturePreferVMOVSR => {
                Str("FeaturePreferVMOVSR")
            },
            FeatureAtom.FeatureProfUnpredicate => {
                Str("FeatureProfUnpredicate")
            },
            FeatureAtom.FeatureRAS => {
                Str("FeatureRAS")
            },
            FeatureAtom.FeatureRClass => {
                Str("FeatureRClass")
            },
            FeatureAtom.FeatureReadTpTPIDRPRW => {
                Str("FeatureReadTpTPIDRPRW")
            },
            FeatureAtom.FeatureReadTpTPIDRURO => {
                Str("FeatureReadTpTPIDRURO")
            },
            FeatureAtom.FeatureReadTpTPIDRURW => {
                Str("FeatureReadTpTPIDRURW")
            },
            FeatureAtom.FeatureReserveR9 => {
                Str("FeatureReserveR9")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            FeatureAtom.FeatureSB => {
                Str("FeatureSB")
            },
            FeatureAtom.FeatureSHA2 => {
                Str("FeatureSHA2")
            },
            FeatureAtom.FeatureSlowFPBrcc => {
                Str("FeatureSlowFPBrcc")
            },
            FeatureAtom.FeatureSlowLoadDSubreg => {
                Str("FeatureSlowLoadDSubreg")
            },
            FeatureAtom.FeatureSlowOddRegister => {
                Str("FeatureSlowOddRegister")
            },
            FeatureAtom.FeatureSlowVDUP32 => {
                Str("FeatureSlowVDUP32")
            },
            FeatureAtom.FeatureSlowVGETLNi32 => {
                Str("FeatureSlowVGETLNi32")
            },
            FeatureAtom.FeatureSplatVFPToNeon => {
                Str("FeatureSplatVFPToNeon")
            },
            FeatureAtom.FeatureStrictAlign => {
                Str("FeatureStrictAlign")
            },
            FeatureAtom.FeatureThumb2 => {
                Str("FeatureThumb2")
            },
            FeatureAtom.FeatureTrustZone => {
                Str("FeatureTrustZone")
            },
            FeatureAtom.FeatureUseMIPipeliner => {
                Str("FeatureUseMIPipeliner")
            },
            FeatureAtom.FeatureUseMISched => {
                Str("FeatureUseMISched")
            },
            FeatureAtom.FeatureUseWideStrideVFP => {
                Str("FeatureUseWideStrideVFP")
            },
            FeatureAtom.FeatureV7Clrex => {
                Str("FeatureV7Clrex")
            },
            FeatureAtom.FeatureVFP2 => {
                Str("FeatureVFP2")
            },
            FeatureAtom.FeatureVFP2_SP => {
                Str("FeatureVFP2_SP")
            },
            FeatureAtom.FeatureVFP3 => {
                Str("FeatureVFP3")
            },
            FeatureAtom.FeatureVFP3_D16 => {
                Str("FeatureVFP3_D16")
            },
            FeatureAtom.FeatureVFP3_D16_SP => {
                Str("FeatureVFP3_D16_SP")
            },
            FeatureAtom.FeatureVFP3_SP => {
                Str("FeatureVFP3_SP")
            },
            FeatureAtom.FeatureVFP4 => {
                Str("FeatureVFP4")
            },
            FeatureAtom.FeatureVFP4_D16 => {
                Str("FeatureVFP4_D16")
            },
            FeatureAtom.FeatureVFP4_D16_SP => {
                Str("FeatureVFP4_D16_SP")
            },
            FeatureAtom.FeatureVFP4_SP => {
                Str("FeatureVFP4_SP")
            },
            FeatureAtom.FeatureVMLxForwarding => {
                Str("FeatureVMLxForwarding")
            },
            FeatureAtom.FeatureVirtualization => {
                Str("FeatureVirtualization")
            },
            FeatureAtom.FeatureZCZeroing => {
                Str("FeatureZCZeroing")
            },
            FeatureAtom.HasCDEOps => {
                Str("HasCDEOps")
            },
            FeatureAtom.HasMVEFloatOps => {
                Str("HasMVEFloatOps")
            },
            FeatureAtom.HasMVEIntegerOps => {
                Str("HasMVEIntegerOps")
            },
            FeatureAtom.HasV4TOps => {
                Str("HasV4TOps")
            },
            FeatureAtom.HasV5TEOps => {
                Str("HasV5TEOps")
            },
            FeatureAtom.HasV5TOps => {
                Str("HasV5TOps")
            },
            FeatureAtom.HasV6KOps => {
                Str("HasV6KOps")
            },
            FeatureAtom.HasV6MOps => {
                Str("HasV6MOps")
            },
            FeatureAtom.HasV6Ops => {
                Str("HasV6Ops")
            },
            FeatureAtom.HasV6T2Ops => {
                Str("HasV6T2Ops")
            },
            FeatureAtom.HasV7Ops => {
                Str("HasV7Ops")
            },
            FeatureAtom.HasV8MBaselineOps => {
                Str("HasV8MBaselineOps")
            },
            FeatureAtom.HasV8MMainlineOps => {
                Str("HasV8MMainlineOps")
            },
            FeatureAtom.HasV8Ops => {
                Str("HasV8Ops")
            },
            FeatureAtom.HasV8_1MMainlineOps => {
                Str("HasV8_1MMainlineOps")
            },
            FeatureAtom.HasV8_1aOps => {
                Str("HasV8_1aOps")
            },
            FeatureAtom.HasV8_2aOps => {
                Str("HasV8_2aOps")
            },
            FeatureAtom.HasV8_3aOps => {
                Str("HasV8_3aOps")
            },
            FeatureAtom.HasV8_4aOps => {
                Str("HasV8_4aOps")
            },
            FeatureAtom.HasV8_5aOps => {
                Str("HasV8_5aOps")
            },
            FeatureAtom.HasV8_6aOps => {
                Str("HasV8_6aOps")
            },
            FeatureAtom.HasV8_7aOps => {
                Str("HasV8_7aOps")
            },
            FeatureAtom.HasV8_8aOps => {
                Str("HasV8_8aOps")
            },
            FeatureAtom.HasV8_9aOps => {
                Str("HasV8_9aOps")
            },
            FeatureAtom.HasV9_0aOps => {
                Str("HasV9_0aOps")
            },
            FeatureAtom.HasV9_1aOps => {
                Str("HasV9_1aOps")
            },
            FeatureAtom.HasV9_2aOps => {
                Str("HasV9_2aOps")
            },
            FeatureAtom.HasV9_3aOps => {
                Str("HasV9_3aOps")
            },
            FeatureAtom.HasV9_4aOps => {
                Str("HasV9_4aOps")
            },
            FeatureAtom.IWMMXT => {
                Str("IWMMXT")
            },
            FeatureAtom.IWMMXT2 => {
                Str("IWMMXT2")
            },
            FeatureAtom.ModeBigEndianInstructions => {
                Str("ModeBigEndianInstructions")
            },
            FeatureAtom.ModeSoftFloat => {
                Str("ModeSoftFloat")
            },
            FeatureAtom.ModeThumb => {
                Str("ModeThumb")
            },
            FeatureAtom.ProcA12 => {
                Str("ProcA12")
            },
            FeatureAtom.ProcA15 => {
                Str("ProcA15")
            },
            FeatureAtom.ProcA17 => {
                Str("ProcA17")
            },
            FeatureAtom.ProcA32 => {
                Str("ProcA32")
            },
            FeatureAtom.ProcA35 => {
                Str("ProcA35")
            },
            FeatureAtom.ProcA5 => {
                Str("ProcA5")
            },
            FeatureAtom.ProcA53 => {
                Str("ProcA53")
            },
            FeatureAtom.ProcA55 => {
                Str("ProcA55")
            },
            FeatureAtom.ProcA57 => {
                Str("ProcA57")
            },
            FeatureAtom.ProcA7 => {
                Str("ProcA7")
            },
            FeatureAtom.ProcA710 => {
                Str("ProcA710")
            },
            FeatureAtom.ProcA72 => {
                Str("ProcA72")
            },
            FeatureAtom.ProcA73 => {
                Str("ProcA73")
            },
            FeatureAtom.ProcA75 => {
                Str("ProcA75")
            },
            FeatureAtom.ProcA76 => {
                Str("ProcA76")
            },
            FeatureAtom.ProcA77 => {
                Str("ProcA77")
            },
            FeatureAtom.ProcA78 => {
                Str("ProcA78")
            },
            FeatureAtom.ProcA78C => {
                Str("ProcA78C")
            },
            FeatureAtom.ProcA8 => {
                Str("ProcA8")
            },
            FeatureAtom.ProcA9 => {
                Str("ProcA9")
            },
            FeatureAtom.ProcExynos => {
                Str("ProcExynos")
            },
            FeatureAtom.ProcKrait => {
                Str("ProcKrait")
            },
            FeatureAtom.ProcKryo => {
                Str("ProcKryo")
            },
            FeatureAtom.ProcM3 => {
                Str("ProcM3")
            },
            FeatureAtom.ProcM7 => {
                Str("ProcM7")
            },
            FeatureAtom.ProcR4 => {
                Str("ProcR4")
            },
            FeatureAtom.ProcR5 => {
                Str("ProcR5")
            },
            FeatureAtom.ProcR52 => {
                Str("ProcR52")
            },
            FeatureAtom.ProcR7 => {
                Str("ProcR7")
            },
            FeatureAtom.ProcSwift => {
                Str("ProcSwift")
            },
            FeatureAtom.ProcV1 => {
                Str("ProcV1")
            },
            FeatureAtom.ProcX1 => {
                Str("ProcX1")
            },
            FeatureAtom.ProcX1C => {
                Str("ProcX1C")
            },
            FeatureAtom.XScale => {
                Str("XScale")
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
            FeatureAtom.ARMv4
        },
        2u => {
            FeatureAtom.ARMv4t
        },
        3u => {
            FeatureAtom.ARMv5t
        },
        4u => {
            FeatureAtom.ARMv5te
        },
        5u => {
            FeatureAtom.ARMv5tej
        },
        6u => {
            FeatureAtom.ARMv6
        },
        7u => {
            FeatureAtom.ARMv6j
        },
        8u => {
            FeatureAtom.ARMv6k
        },
        9u => {
            FeatureAtom.ARMv6kz
        },
        10u => {
            FeatureAtom.ARMv6m
        },
        11u => {
            FeatureAtom.ARMv6sm
        },
        12u => {
            FeatureAtom.ARMv6t2
        },
        13u => {
            FeatureAtom.ARMv7a
        },
        14u => {
            FeatureAtom.ARMv7em
        },
        15u => {
            FeatureAtom.ARMv7k
        },
        16u => {
            FeatureAtom.ARMv7m
        },
        17u => {
            FeatureAtom.ARMv7r
        },
        18u => {
            FeatureAtom.ARMv7s
        },
        19u => {
            FeatureAtom.ARMv7ve
        },
        20u => {
            FeatureAtom.ARMv81a
        },
        21u => {
            FeatureAtom.ARMv81mMainline
        },
        22u => {
            FeatureAtom.ARMv82a
        },
        23u => {
            FeatureAtom.ARMv83a
        },
        24u => {
            FeatureAtom.ARMv84a
        },
        25u => {
            FeatureAtom.ARMv85a
        },
        26u => {
            FeatureAtom.ARMv86a
        },
        27u => {
            FeatureAtom.ARMv87a
        },
        28u => {
            FeatureAtom.ARMv88a
        },
        29u => {
            FeatureAtom.ARMv89a
        },
        30u => {
            FeatureAtom.ARMv8a
        },
        31u => {
            FeatureAtom.ARMv8mBaseline
        },
        32u => {
            FeatureAtom.ARMv8mMainline
        },
        33u => {
            FeatureAtom.ARMv8r
        },
        34u => {
            FeatureAtom.ARMv91a
        },
        35u => {
            FeatureAtom.ARMv92a
        },
        36u => {
            FeatureAtom.ARMv93a
        },
        37u => {
            FeatureAtom.ARMv94a
        },
        38u => {
            FeatureAtom.ARMv9a
        },
        39u => {
            FeatureAtom.Feature8MSecExt
        },
        40u => {
            FeatureAtom.FeatureAAPCSFrameChain
        },
        41u => {
            FeatureAtom.FeatureAAPCSFrameChainLeaf
        },
        42u => {
            FeatureAtom.FeatureAClass
        },
        43u => {
            FeatureAtom.FeatureAES
        },
        44u => {
            FeatureAtom.FeatureAcquireRelease
        },
        45u => {
            FeatureAtom.FeatureAtomics32
        },
        46u => {
            FeatureAtom.FeatureAvoidMOVsShOp
        },
        47u => {
            FeatureAtom.FeatureAvoidPartialCPSR
        },
        48u => {
            FeatureAtom.FeatureBF16
        },
        49u => {
            FeatureAtom.FeatureCLRBHB
        },
        50u => {
            FeatureAtom.FeatureCRC
        },
        51u => {
            FeatureAtom.FeatureCheapPredicableCPSR
        },
        52u => {
            FeatureAtom.FeatureCheckVLDnAlign
        },
        53u => {
            FeatureAtom.FeatureCoprocCDE0
        },
        54u => {
            FeatureAtom.FeatureCoprocCDE1
        },
        55u => {
            FeatureAtom.FeatureCoprocCDE2
        },
        56u => {
            FeatureAtom.FeatureCoprocCDE3
        },
        57u => {
            FeatureAtom.FeatureCoprocCDE4
        },
        58u => {
            FeatureAtom.FeatureCoprocCDE5
        },
        59u => {
            FeatureAtom.FeatureCoprocCDE6
        },
        60u => {
            FeatureAtom.FeatureCoprocCDE7
        },
        61u => {
            FeatureAtom.FeatureCrypto
        },
        62u => {
            FeatureAtom.FeatureD32
        },
        63u => {
            FeatureAtom.FeatureDB
        },
        64u => {
            FeatureAtom.FeatureDFB
        },
        65u => {
            FeatureAtom.FeatureDSP
        },
        66u => {
            FeatureAtom.FeatureDontWidenVMOVS
        },
        67u => {
            FeatureAtom.FeatureDotProd
        },
        68u => {
            FeatureAtom.FeatureExecuteOnly
        },
        69u => {
            FeatureAtom.FeatureExpandMLx
        },
        70u => {
            FeatureAtom.FeatureFP16
        },
        71u => {
            FeatureAtom.FeatureFP16FML
        },
        72u => {
            FeatureAtom.FeatureFP64
        },
        73u => {
            FeatureAtom.FeatureFPAO
        },
        74u => {
            FeatureAtom.FeatureFPARMv8
        },
        75u => {
            FeatureAtom.FeatureFPARMv8_D16
        },
        76u => {
            FeatureAtom.FeatureFPARMv8_D16_SP
        },
        77u => {
            FeatureAtom.FeatureFPARMv8_SP
        },
        78u => {
            FeatureAtom.FeatureFPRegs
        },
        79u => {
            FeatureAtom.FeatureFPRegs16
        },
        80u => {
            FeatureAtom.FeatureFPRegs64
        },
        81u => {
            FeatureAtom.FeatureFixCMSE_CVE_2021_35465
        },
        82u => {
            FeatureAtom.FeatureFixCortexA57AES1742098
        },
        83u => {
            FeatureAtom.FeatureFullFP16
        },
        84u => {
            FeatureAtom.FeatureFuseAES
        },
        85u => {
            FeatureAtom.FeatureFuseLiterals
        },
        86u => {
            FeatureAtom.FeatureHWDivARM
        },
        87u => {
            FeatureAtom.FeatureHWDivThumb
        },
        88u => {
            FeatureAtom.FeatureHardenSlsBlr
        },
        89u => {
            FeatureAtom.FeatureHardenSlsNoComdat
        },
        90u => {
            FeatureAtom.FeatureHardenSlsRetBr
        },
        91u => {
            FeatureAtom.FeatureHasNoBranchPredictor
        },
        92u => {
            FeatureAtom.FeatureHasRetAddrStack
        },
        93u => {
            FeatureAtom.FeatureHasSlowFPVFMx
        },
        94u => {
            FeatureAtom.FeatureHasSlowFPVMLx
        },
        95u => {
            FeatureAtom.FeatureHasVMLxHazards
        },
        96u => {
            FeatureAtom.FeatureLOB
        },
        97u => {
            FeatureAtom.FeatureLongCalls
        },
        98u => {
            FeatureAtom.FeatureMClass
        },
        99u => {
            FeatureAtom.FeatureMP
        },
        100u => {
            FeatureAtom.FeatureMVEVectorCostFactor1
        },
        101u => {
            FeatureAtom.FeatureMVEVectorCostFactor2
        },
        102u => {
            FeatureAtom.FeatureMVEVectorCostFactor4
        },
        103u => {
            FeatureAtom.FeatureMatMulInt8
        },
        104u => {
            FeatureAtom.FeatureMuxedUnits
        },
        105u => {
            FeatureAtom.FeatureNEON
        },
        106u => {
            FeatureAtom.FeatureNEONForFP
        },
        107u => {
            FeatureAtom.FeatureNEONForFPMovs
        },
        108u => {
            FeatureAtom.FeatureNaClTrap
        },
        109u => {
            FeatureAtom.FeatureNoARM
        },
        110u => {
            FeatureAtom.FeatureNoBTIAtReturnTwice
        },
        111u => {
            FeatureAtom.FeatureNoMovt
        },
        112u => {
            FeatureAtom.FeatureNoNegativeImmediates
        },
        113u => {
            FeatureAtom.FeatureNoPostRASched
        },
        114u => {
            FeatureAtom.FeatureNonpipelinedVFP
        },
        115u => {
            FeatureAtom.FeaturePACBTI
        },
        116u => {
            FeatureAtom.FeaturePerfMon
        },
        117u => {
            FeatureAtom.FeaturePref32BitThumb
        },
        118u => {
            FeatureAtom.FeaturePrefISHSTBarrier
        },
        119u => {
            FeatureAtom.FeaturePrefLoopAlign32
        },
        120u => {
            FeatureAtom.FeaturePreferVMOVSR
        },
        121u => {
            FeatureAtom.FeatureProfUnpredicate
        },
        122u => {
            FeatureAtom.FeatureRAS
        },
        123u => {
            FeatureAtom.FeatureRClass
        },
        124u => {
            FeatureAtom.FeatureReadTpTPIDRPRW
        },
        125u => {
            FeatureAtom.FeatureReadTpTPIDRURO
        },
        126u => {
            FeatureAtom.FeatureReadTpTPIDRURW
        },
        127u => {
            FeatureAtom.FeatureReserveR9
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
func featureatom_from_id_page1(value:USize):FeatureAtom {
    match value do {
        128u => {
            FeatureAtom.FeatureSB
        },
        129u => {
            FeatureAtom.FeatureSHA2
        },
        130u => {
            FeatureAtom.FeatureSlowFPBrcc
        },
        131u => {
            FeatureAtom.FeatureSlowLoadDSubreg
        },
        132u => {
            FeatureAtom.FeatureSlowOddRegister
        },
        133u => {
            FeatureAtom.FeatureSlowVDUP32
        },
        134u => {
            FeatureAtom.FeatureSlowVGETLNi32
        },
        135u => {
            FeatureAtom.FeatureSplatVFPToNeon
        },
        136u => {
            FeatureAtom.FeatureStrictAlign
        },
        137u => {
            FeatureAtom.FeatureThumb2
        },
        138u => {
            FeatureAtom.FeatureTrustZone
        },
        139u => {
            FeatureAtom.FeatureUseMIPipeliner
        },
        140u => {
            FeatureAtom.FeatureUseMISched
        },
        141u => {
            FeatureAtom.FeatureUseWideStrideVFP
        },
        142u => {
            FeatureAtom.FeatureV7Clrex
        },
        143u => {
            FeatureAtom.FeatureVFP2
        },
        144u => {
            FeatureAtom.FeatureVFP2_SP
        },
        145u => {
            FeatureAtom.FeatureVFP3
        },
        146u => {
            FeatureAtom.FeatureVFP3_D16
        },
        147u => {
            FeatureAtom.FeatureVFP3_D16_SP
        },
        148u => {
            FeatureAtom.FeatureVFP3_SP
        },
        149u => {
            FeatureAtom.FeatureVFP4
        },
        150u => {
            FeatureAtom.FeatureVFP4_D16
        },
        151u => {
            FeatureAtom.FeatureVFP4_D16_SP
        },
        152u => {
            FeatureAtom.FeatureVFP4_SP
        },
        153u => {
            FeatureAtom.FeatureVMLxForwarding
        },
        154u => {
            FeatureAtom.FeatureVirtualization
        },
        155u => {
            FeatureAtom.FeatureZCZeroing
        },
        156u => {
            FeatureAtom.HasCDEOps
        },
        157u => {
            FeatureAtom.HasMVEFloatOps
        },
        158u => {
            FeatureAtom.HasMVEIntegerOps
        },
        159u => {
            FeatureAtom.HasV4TOps
        },
        160u => {
            FeatureAtom.HasV5TEOps
        },
        161u => {
            FeatureAtom.HasV5TOps
        },
        162u => {
            FeatureAtom.HasV6KOps
        },
        163u => {
            FeatureAtom.HasV6MOps
        },
        164u => {
            FeatureAtom.HasV6Ops
        },
        165u => {
            FeatureAtom.HasV6T2Ops
        },
        166u => {
            FeatureAtom.HasV7Ops
        },
        167u => {
            FeatureAtom.HasV8MBaselineOps
        },
        168u => {
            FeatureAtom.HasV8MMainlineOps
        },
        169u => {
            FeatureAtom.HasV8Ops
        },
        170u => {
            FeatureAtom.HasV8_1MMainlineOps
        },
        171u => {
            FeatureAtom.HasV8_1aOps
        },
        172u => {
            FeatureAtom.HasV8_2aOps
        },
        173u => {
            FeatureAtom.HasV8_3aOps
        },
        174u => {
            FeatureAtom.HasV8_4aOps
        },
        175u => {
            FeatureAtom.HasV8_5aOps
        },
        176u => {
            FeatureAtom.HasV8_6aOps
        },
        177u => {
            FeatureAtom.HasV8_7aOps
        },
        178u => {
            FeatureAtom.HasV8_8aOps
        },
        179u => {
            FeatureAtom.HasV8_9aOps
        },
        180u => {
            FeatureAtom.HasV9_0aOps
        },
        181u => {
            FeatureAtom.HasV9_1aOps
        },
        182u => {
            FeatureAtom.HasV9_2aOps
        },
        183u => {
            FeatureAtom.HasV9_3aOps
        },
        184u => {
            FeatureAtom.HasV9_4aOps
        },
        185u => {
            FeatureAtom.IWMMXT
        },
        186u => {
            FeatureAtom.IWMMXT2
        },
        187u => {
            FeatureAtom.ModeBigEndianInstructions
        },
        188u => {
            FeatureAtom.ModeSoftFloat
        },
        189u => {
            FeatureAtom.ModeThumb
        },
        190u => {
            FeatureAtom.ProcA12
        },
        191u => {
            FeatureAtom.ProcA15
        },
        192u => {
            FeatureAtom.ProcA17
        },
        193u => {
            FeatureAtom.ProcA32
        },
        194u => {
            FeatureAtom.ProcA35
        },
        195u => {
            FeatureAtom.ProcA5
        },
        196u => {
            FeatureAtom.ProcA53
        },
        197u => {
            FeatureAtom.ProcA55
        },
        198u => {
            FeatureAtom.ProcA57
        },
        199u => {
            FeatureAtom.ProcA7
        },
        200u => {
            FeatureAtom.ProcA710
        },
        201u => {
            FeatureAtom.ProcA72
        },
        202u => {
            FeatureAtom.ProcA73
        },
        203u => {
            FeatureAtom.ProcA75
        },
        204u => {
            FeatureAtom.ProcA76
        },
        205u => {
            FeatureAtom.ProcA77
        },
        206u => {
            FeatureAtom.ProcA78
        },
        207u => {
            FeatureAtom.ProcA78C
        },
        208u => {
            FeatureAtom.ProcA8
        },
        209u => {
            FeatureAtom.ProcA9
        },
        210u => {
            FeatureAtom.ProcExynos
        },
        211u => {
            FeatureAtom.ProcKrait
        },
        212u => {
            FeatureAtom.ProcKryo
        },
        213u => {
            FeatureAtom.ProcM3
        },
        214u => {
            FeatureAtom.ProcM7
        },
        215u => {
            FeatureAtom.ProcR4
        },
        216u => {
            FeatureAtom.ProcR5
        },
        217u => {
            FeatureAtom.ProcR52
        },
        218u => {
            FeatureAtom.ProcR7
        },
        219u => {
            FeatureAtom.ProcSwift
        },
        220u => {
            FeatureAtom.ProcV1
        },
        221u => {
            FeatureAtom.ProcX1
        },
        222u => {
            FeatureAtom.ProcX1C
        },
        223u => {
            FeatureAtom.XScale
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
    DFB = 0,
    NACL_TRAP = 1,
    NO_NEGATIVE_IMMEDIATES = 2,
    AES = 3,
    BF16 = 4,
    CRC = 5,
    CDECP0 = 6,
    CDECP1 = 7,
    CDECP2 = 8,
    CDECP3 = 9,
    CDECP4 = 10,
    CDECP5 = 11,
    CDECP6 = 12,
    CDECP7 = 13,
    CRYPTO = 14,
    DSP = 15,
    DOTPROD = 16,
    FP16 = 17,
    FP16FML = 18,
    FP_x2D_ARMV8 = 19,
    FP_x2D_ARMV8D16 = 20,
    FP_x2D_ARMV8D16SP = 21,
    FP_x2D_ARMV8SP = 22,
    FULLFP16 = 23,
    HWDIV_x2D_ARM = 24,
    HWDIV = 25,
    LOB = 26,
    MP = 27,
    I8MM = 28,
    NEON = 29,
    PACBTI = 30,
    RAS = 31,
    SB = 32,
    SHA2 = 33,
    TRUSTZONE = 34,
    VFP2 = 35,
    VFP2SP = 36,
    VFP3 = 37,
    VFP3D16 = 38,
    VFP3D16SP = 39,
    VFP3SP = 40,
    VFP4 = 41,
    VFP4D16 = 42,
    VFP4D16SP = 43,
    VFP4SP = 44,
    VIRTUALIZATION = 45,
    MVE_x2E_FP = 46,
    MVE = 47,
    Unknown = 2147483647,
};
impl Feature {
    func name(self):Str {
        match self do {
            Feature.DFB => {
                Str("dfb")
            },
            Feature.NACL_TRAP => {
                Str("nacl-trap")
            },
            Feature.NO_NEGATIVE_IMMEDIATES => {
                Str("no-neg-immediates")
            },
            Feature.AES => {
                Str("aes")
            },
            Feature.BF16 => {
                Str("bf16")
            },
            Feature.CRC => {
                Str("crc")
            },
            Feature.CDECP0 => {
                Str("cdecp0")
            },
            Feature.CDECP1 => {
                Str("cdecp1")
            },
            Feature.CDECP2 => {
                Str("cdecp2")
            },
            Feature.CDECP3 => {
                Str("cdecp3")
            },
            Feature.CDECP4 => {
                Str("cdecp4")
            },
            Feature.CDECP5 => {
                Str("cdecp5")
            },
            Feature.CDECP6 => {
                Str("cdecp6")
            },
            Feature.CDECP7 => {
                Str("cdecp7")
            },
            Feature.CRYPTO => {
                Str("crypto")
            },
            Feature.DSP => {
                Str("dsp")
            },
            Feature.DOTPROD => {
                Str("dotprod")
            },
            Feature.FP16 => {
                Str("fp16")
            },
            Feature.FP16FML => {
                Str("fp16fml")
            },
            Feature.FP_x2D_ARMV8 => {
                Str("fp-armv8")
            },
            Feature.FP_x2D_ARMV8D16 => {
                Str("fp-armv8d16")
            },
            Feature.FP_x2D_ARMV8D16SP => {
                Str("fp-armv8d16sp")
            },
            Feature.FP_x2D_ARMV8SP => {
                Str("fp-armv8sp")
            },
            Feature.FULLFP16 => {
                Str("fullfp16")
            },
            Feature.HWDIV_x2D_ARM => {
                Str("hwdiv-arm")
            },
            Feature.HWDIV => {
                Str("hwdiv")
            },
            Feature.LOB => {
                Str("lob")
            },
            Feature.MP => {
                Str("mp")
            },
            Feature.I8MM => {
                Str("i8mm")
            },
            Feature.NEON => {
                Str("neon")
            },
            Feature.PACBTI => {
                Str("pacbti")
            },
            Feature.RAS => {
                Str("ras")
            },
            Feature.SB => {
                Str("sb")
            },
            Feature.SHA2 => {
                Str("sha2")
            },
            Feature.TRUSTZONE => {
                Str("trustzone")
            },
            Feature.VFP2 => {
                Str("vfp2")
            },
            Feature.VFP2SP => {
                Str("vfp2sp")
            },
            Feature.VFP3 => {
                Str("vfp3")
            },
            Feature.VFP3D16 => {
                Str("vfp3d16")
            },
            Feature.VFP3D16SP => {
                Str("vfp3d16sp")
            },
            Feature.VFP3SP => {
                Str("vfp3sp")
            },
            Feature.VFP4 => {
                Str("vfp4")
            },
            Feature.VFP4D16 => {
                Str("vfp4d16")
            },
            Feature.VFP4D16SP => {
                Str("vfp4d16sp")
            },
            Feature.VFP4SP => {
                Str("vfp4sp")
            },
            Feature.VIRTUALIZATION => {
                Str("virtualization")
            },
            Feature.MVE_x2E_FP => {
                Str("mve.fp")
            },
            Feature.MVE => {
                Str("mve")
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
            Feature.DFB
        },
        1u => {
            Feature.NACL_TRAP
        },
        2u => {
            Feature.NO_NEGATIVE_IMMEDIATES
        },
        3u => {
            Feature.AES
        },
        4u => {
            Feature.BF16
        },
        5u => {
            Feature.CRC
        },
        6u => {
            Feature.CDECP0
        },
        7u => {
            Feature.CDECP1
        },
        8u => {
            Feature.CDECP2
        },
        9u => {
            Feature.CDECP3
        },
        10u => {
            Feature.CDECP4
        },
        11u => {
            Feature.CDECP5
        },
        12u => {
            Feature.CDECP6
        },
        13u => {
            Feature.CDECP7
        },
        14u => {
            Feature.CRYPTO
        },
        15u => {
            Feature.DSP
        },
        16u => {
            Feature.DOTPROD
        },
        17u => {
            Feature.FP16
        },
        18u => {
            Feature.FP16FML
        },
        19u => {
            Feature.FP_x2D_ARMV8
        },
        20u => {
            Feature.FP_x2D_ARMV8D16
        },
        21u => {
            Feature.FP_x2D_ARMV8D16SP
        },
        22u => {
            Feature.FP_x2D_ARMV8SP
        },
        23u => {
            Feature.FULLFP16
        },
        24u => {
            Feature.HWDIV_x2D_ARM
        },
        25u => {
            Feature.HWDIV
        },
        26u => {
            Feature.LOB
        },
        27u => {
            Feature.MP
        },
        28u => {
            Feature.I8MM
        },
        29u => {
            Feature.NEON
        },
        30u => {
            Feature.PACBTI
        },
        31u => {
            Feature.RAS
        },
        32u => {
            Feature.SB
        },
        33u => {
            Feature.SHA2
        },
        34u => {
            Feature.TRUSTZONE
        },
        35u => {
            Feature.VFP2
        },
        36u => {
            Feature.VFP2SP
        },
        37u => {
            Feature.VFP3
        },
        38u => {
            Feature.VFP3D16
        },
        39u => {
            Feature.VFP3D16SP
        },
        40u => {
            Feature.VFP3SP
        },
        41u => {
            Feature.VFP4
        },
        42u => {
            Feature.VFP4D16
        },
        43u => {
            Feature.VFP4D16SP
        },
        44u => {
            Feature.VFP4SP
        },
        45u => {
            Feature.VIRTUALIZATION
        },
        46u => {
            Feature.MVE_x2E_FP
        },
        47u => {
            Feature.MVE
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
    if text == "dfb"[..] then {
        return Feature.DFB;
    };
    if text == "nacl-trap"[..] then {
        return Feature.NACL_TRAP;
    };
    if text == "no-neg-immediates"[..] then {
        return Feature.NO_NEGATIVE_IMMEDIATES;
    };
    if text == "aes"[..] then {
        return Feature.AES;
    };
    if text == "bf16"[..] then {
        return Feature.BF16;
    };
    if text == "crc"[..] then {
        return Feature.CRC;
    };
    if text == "cdecp0"[..] then {
        return Feature.CDECP0;
    };
    if text == "cdecp1"[..] then {
        return Feature.CDECP1;
    };
    if text == "cdecp2"[..] then {
        return Feature.CDECP2;
    };
    if text == "cdecp3"[..] then {
        return Feature.CDECP3;
    };
    if text == "cdecp4"[..] then {
        return Feature.CDECP4;
    };
    if text == "cdecp5"[..] then {
        return Feature.CDECP5;
    };
    if text == "cdecp6"[..] then {
        return Feature.CDECP6;
    };
    if text == "cdecp7"[..] then {
        return Feature.CDECP7;
    };
    if text == "crypto"[..] then {
        return Feature.CRYPTO;
    };
    if text == "dsp"[..] then {
        return Feature.DSP;
    };
    if text == "dotprod"[..] then {
        return Feature.DOTPROD;
    };
    if text == "fp16"[..] then {
        return Feature.FP16;
    };
    if text == "fp16fml"[..] then {
        return Feature.FP16FML;
    };
    if text == "fp-armv8"[..] then {
        return Feature.FP_x2D_ARMV8;
    };
    if text == "fp-armv8d16"[..] then {
        return Feature.FP_x2D_ARMV8D16;
    };
    if text == "fp-armv8d16sp"[..] then {
        return Feature.FP_x2D_ARMV8D16SP;
    };
    if text == "fp-armv8sp"[..] then {
        return Feature.FP_x2D_ARMV8SP;
    };
    if text == "fullfp16"[..] then {
        return Feature.FULLFP16;
    };
    if text == "hwdiv-arm"[..] then {
        return Feature.HWDIV_x2D_ARM;
    };
    if text == "hwdiv"[..] then {
        return Feature.HWDIV;
    };
    if text == "lob"[..] then {
        return Feature.LOB;
    };
    if text == "mp"[..] then {
        return Feature.MP;
    };
    if text == "i8mm"[..] then {
        return Feature.I8MM;
    };
    if text == "neon"[..] then {
        return Feature.NEON;
    };
    if text == "pacbti"[..] then {
        return Feature.PACBTI;
    };
    if text == "ras"[..] then {
        return Feature.RAS;
    };
    if text == "sb"[..] then {
        return Feature.SB;
    };
    if text == "sha2"[..] then {
        return Feature.SHA2;
    };
    if text == "trustzone"[..] then {
        return Feature.TRUSTZONE;
    };
    if text == "vfp2"[..] then {
        return Feature.VFP2;
    };
    if text == "vfp2sp"[..] then {
        return Feature.VFP2SP;
    };
    if text == "vfp3"[..] then {
        return Feature.VFP3;
    };
    if text == "vfp3d16"[..] then {
        return Feature.VFP3D16;
    };
    if text == "vfp3d16sp"[..] then {
        return Feature.VFP3D16SP;
    };
    if text == "vfp3sp"[..] then {
        return Feature.VFP3SP;
    };
    if text == "vfp4"[..] then {
        return Feature.VFP4;
    };
    if text == "vfp4d16"[..] then {
        return Feature.VFP4D16;
    };
    if text == "vfp4d16sp"[..] then {
        return Feature.VFP4D16SP;
    };
    if text == "vfp4sp"[..] then {
        return Feature.VFP4SP;
    };
    if text == "virtualization"[..] then {
        return Feature.VIRTUALIZATION;
    };
    if text == "mve.fp"[..] then {
        return Feature.MVE_x2E_FP;
    };
    if text == "mve"[..] then {
        return Feature.MVE;
    };
    Feature.Unknown
};
@repr(USize) enum Profile {
    V4T = 0,
    V5T = 1,
    V5TE = 2,
    V6 = 3,
    V6K = 4,
    V6T2 = 5,
    V7A = 6,
    V4 = 7,
    V5TEJ = 8,
    V6J = 9,
    V6KZ = 10,
    V6M = 11,
    V6SM = 12,
    V7EM = 13,
    V7K = 14,
    V7M = 15,
    V7R = 16,
    V7S = 17,
    V7VE = 18,
    V81A = 19,
    V81MMAINLINE = 20,
    V82A = 21,
    V83A = 22,
    V84A = 23,
    V85A = 24,
    V86A = 25,
    V87A = 26,
    V88A = 27,
    V89A = 28,
    V8A = 29,
    V8MBASELINE = 30,
    V8MMAINLINE = 31,
    V8R = 32,
    V91A = 33,
    V92A = 34,
    V93A = 35,
    V94A = 36,
    V9A = 37,
    IWMMXT = 38,
    IWMMXT2 = 39,
    XSCALE = 40,
    Unknown = 2147483647,
};
impl Profile {
    func name(self):Str {
        match self do {
            Profile.V4T => {
                Str("armv4t")
            },
            Profile.V5T => {
                Str("armv5t")
            },
            Profile.V5TE => {
                Str("armv5te")
            },
            Profile.V6 => {
                Str("armv6")
            },
            Profile.V6K => {
                Str("armv6k")
            },
            Profile.V6T2 => {
                Str("armv6t2")
            },
            Profile.V7A => {
                Str("armv7-a")
            },
            Profile.V4 => {
                Str("armv4")
            },
            Profile.V5TEJ => {
                Str("armv5tej")
            },
            Profile.V6J => {
                Str("armv6j")
            },
            Profile.V6KZ => {
                Str("armv6kz")
            },
            Profile.V6M => {
                Str("armv6-m")
            },
            Profile.V6SM => {
                Str("armv6s-m")
            },
            Profile.V7EM => {
                Str("armv7e-m")
            },
            Profile.V7K => {
                Str("armv7k")
            },
            Profile.V7M => {
                Str("armv7-m")
            },
            Profile.V7R => {
                Str("armv7-r")
            },
            Profile.V7S => {
                Str("armv7s")
            },
            Profile.V7VE => {
                Str("armv7ve")
            },
            Profile.V81A => {
                Str("armv8.1-a")
            },
            Profile.V81MMAINLINE => {
                Str("armv8.1-m.main")
            },
            Profile.V82A => {
                Str("armv8.2-a")
            },
            Profile.V83A => {
                Str("armv8.3-a")
            },
            Profile.V84A => {
                Str("armv8.4-a")
            },
            Profile.V85A => {
                Str("armv8.5-a")
            },
            Profile.V86A => {
                Str("armv8.6-a")
            },
            Profile.V87A => {
                Str("armv8.7-a")
            },
            Profile.V88A => {
                Str("armv8.8-a")
            },
            Profile.V89A => {
                Str("armv8.9-a")
            },
            Profile.V8A => {
                Str("armv8-a")
            },
            Profile.V8MBASELINE => {
                Str("armv8-m.base")
            },
            Profile.V8MMAINLINE => {
                Str("armv8-m.main")
            },
            Profile.V8R => {
                Str("armv8-r")
            },
            Profile.V91A => {
                Str("armv9.1-a")
            },
            Profile.V92A => {
                Str("armv9.2-a")
            },
            Profile.V93A => {
                Str("armv9.3-a")
            },
            Profile.V94A => {
                Str("armv9.4-a")
            },
            Profile.V9A => {
                Str("armv9-a")
            },
            Profile.IWMMXT => {
                Str("iwmmxt")
            },
            Profile.IWMMXT2 => {
                Str("iwmmxt2")
            },
            Profile.XSCALE => {
                Str("xscale")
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
            Profile.V4T
        },
        1u => {
            Profile.V5T
        },
        2u => {
            Profile.V5TE
        },
        3u => {
            Profile.V6
        },
        4u => {
            Profile.V6K
        },
        5u => {
            Profile.V6T2
        },
        6u => {
            Profile.V7A
        },
        7u => {
            Profile.V4
        },
        8u => {
            Profile.V5TEJ
        },
        9u => {
            Profile.V6J
        },
        10u => {
            Profile.V6KZ
        },
        11u => {
            Profile.V6M
        },
        12u => {
            Profile.V6SM
        },
        13u => {
            Profile.V7EM
        },
        14u => {
            Profile.V7K
        },
        15u => {
            Profile.V7M
        },
        16u => {
            Profile.V7R
        },
        17u => {
            Profile.V7S
        },
        18u => {
            Profile.V7VE
        },
        19u => {
            Profile.V81A
        },
        20u => {
            Profile.V81MMAINLINE
        },
        21u => {
            Profile.V82A
        },
        22u => {
            Profile.V83A
        },
        23u => {
            Profile.V84A
        },
        24u => {
            Profile.V85A
        },
        25u => {
            Profile.V86A
        },
        26u => {
            Profile.V87A
        },
        27u => {
            Profile.V88A
        },
        28u => {
            Profile.V89A
        },
        29u => {
            Profile.V8A
        },
        30u => {
            Profile.V8MBASELINE
        },
        31u => {
            Profile.V8MMAINLINE
        },
        32u => {
            Profile.V8R
        },
        33u => {
            Profile.V91A
        },
        34u => {
            Profile.V92A
        },
        35u => {
            Profile.V93A
        },
        36u => {
            Profile.V94A
        },
        37u => {
            Profile.V9A
        },
        38u => {
            Profile.IWMMXT
        },
        39u => {
            Profile.IWMMXT2
        },
        40u => {
            Profile.XSCALE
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
    if text == "armv4t"[..] then {
        return Profile.V4T;
    };
    if text == "armv5t"[..] then {
        return Profile.V5T;
    };
    if text == "armv5te"[..] then {
        return Profile.V5TE;
    };
    if text == "armv6"[..] then {
        return Profile.V6;
    };
    if text == "armv6k"[..] then {
        return Profile.V6K;
    };
    if text == "armv6t2"[..] then {
        return Profile.V6T2;
    };
    if text == "armv7-a"[..] then {
        return Profile.V7A;
    };
    if text == "armv4"[..] then {
        return Profile.V4;
    };
    if text == "armv5tej"[..] then {
        return Profile.V5TEJ;
    };
    if text == "armv6j"[..] then {
        return Profile.V6J;
    };
    if text == "armv6kz"[..] then {
        return Profile.V6KZ;
    };
    if text == "armv6-m"[..] then {
        return Profile.V6M;
    };
    if text == "armv6s-m"[..] then {
        return Profile.V6SM;
    };
    if text == "armv7e-m"[..] then {
        return Profile.V7EM;
    };
    if text == "armv7k"[..] then {
        return Profile.V7K;
    };
    if text == "armv7-m"[..] then {
        return Profile.V7M;
    };
    if text == "armv7-r"[..] then {
        return Profile.V7R;
    };
    if text == "armv7s"[..] then {
        return Profile.V7S;
    };
    if text == "armv7ve"[..] then {
        return Profile.V7VE;
    };
    if text == "armv8.1-a"[..] then {
        return Profile.V81A;
    };
    if text == "armv8.1-m.main"[..] then {
        return Profile.V81MMAINLINE;
    };
    if text == "armv8.2-a"[..] then {
        return Profile.V82A;
    };
    if text == "armv8.3-a"[..] then {
        return Profile.V83A;
    };
    if text == "armv8.4-a"[..] then {
        return Profile.V84A;
    };
    if text == "armv8.5-a"[..] then {
        return Profile.V85A;
    };
    if text == "armv8.6-a"[..] then {
        return Profile.V86A;
    };
    if text == "armv8.7-a"[..] then {
        return Profile.V87A;
    };
    if text == "armv8.8-a"[..] then {
        return Profile.V88A;
    };
    if text == "armv8.9-a"[..] then {
        return Profile.V89A;
    };
    if text == "armv8-a"[..] then {
        return Profile.V8A;
    };
    if text == "armv8-m.base"[..] then {
        return Profile.V8MBASELINE;
    };
    if text == "armv8-m.main"[..] then {
        return Profile.V8MMAINLINE;
    };
    if text == "armv8-r"[..] then {
        return Profile.V8R;
    };
    if text == "armv9.1-a"[..] then {
        return Profile.V91A;
    };
    if text == "armv9.2-a"[..] then {
        return Profile.V92A;
    };
    if text == "armv9.3-a"[..] then {
        return Profile.V93A;
    };
    if text == "armv9.4-a"[..] then {
        return Profile.V94A;
    };
    if text == "armv9-a"[..] then {
        return Profile.V9A;
    };
    if text == "iwmmxt"[..] then {
        return Profile.IWMMXT;
    };
    if text == "iwmmxt2"[..] then {
        return Profile.IWMMXT2;
    };
    if text == "xscale"[..] then {
        return Profile.XSCALE;
    };
    Profile.Unknown
};
func profile_supports_mode(profile:Profile, thumb:Bool):Bool {
    match profile do {
        Profile.V4T => {
            true
        },
        Profile.V5T => {
            true
        },
        Profile.V5TE => {
            true
        },
        Profile.V6 => {
            true
        },
        Profile.V6K => {
            true
        },
        Profile.V6T2 => {
            true
        },
        Profile.V7A => {
            true
        },
        Profile.V4 => {
            not thumb
        },
        Profile.V5TEJ => {
            true
        },
        Profile.V6J => {
            true
        },
        Profile.V6KZ => {
            true
        },
        Profile.V6M => {
            thumb
        },
        Profile.V6SM => {
            thumb
        },
        Profile.V7EM => {
            thumb
        },
        Profile.V7K => {
            true
        },
        Profile.V7M => {
            thumb
        },
        Profile.V7R => {
            true
        },
        Profile.V7S => {
            true
        },
        Profile.V7VE => {
            true
        },
        Profile.V81A => {
            true
        },
        Profile.V81MMAINLINE => {
            thumb
        },
        Profile.V82A => {
            true
        },
        Profile.V83A => {
            true
        },
        Profile.V84A => {
            true
        },
        Profile.V85A => {
            true
        },
        Profile.V86A => {
            true
        },
        Profile.V87A => {
            true
        },
        Profile.V88A => {
            true
        },
        Profile.V89A => {
            true
        },
        Profile.V8A => {
            true
        },
        Profile.V8MBASELINE => {
            thumb
        },
        Profile.V8MMAINLINE => {
            thumb
        },
        Profile.V8R => {
            true
        },
        Profile.V91A => {
            true
        },
        Profile.V92A => {
            true
        },
        Profile.V93A => {
            true
        },
        Profile.V94A => {
            true
        },
        Profile.V9A => {
            true
        },
        Profile.IWMMXT => {
            true
        },
        Profile.IWMMXT2 => {
            true
        },
        Profile.XSCALE => {
            true
        },
        Profile.Unknown => {
            false
        },
    }
};
export {
    profile_supports_mode
};
class Active {
    flags:Dsa[UByte],
};
impl Active {
    func has(self, feature:Feature):Bool {
        match feature do {
            Feature.DFB => {
                self.flags[64u] != 0ub
            },
            Feature.NACL_TRAP => {
                self.flags[108u] != 0ub
            },
            Feature.NO_NEGATIVE_IMMEDIATES => {
                self.flags[112u] != 0ub
            },
            Feature.AES => {
                self.flags[43u] != 0ub
            },
            Feature.BF16 => {
                self.flags[48u] != 0ub
            },
            Feature.CRC => {
                self.flags[50u] != 0ub
            },
            Feature.CDECP0 => {
                self.flags[53u] != 0ub
            },
            Feature.CDECP1 => {
                self.flags[54u] != 0ub
            },
            Feature.CDECP2 => {
                self.flags[55u] != 0ub
            },
            Feature.CDECP3 => {
                self.flags[56u] != 0ub
            },
            Feature.CDECP4 => {
                self.flags[57u] != 0ub
            },
            Feature.CDECP5 => {
                self.flags[58u] != 0ub
            },
            Feature.CDECP6 => {
                self.flags[59u] != 0ub
            },
            Feature.CDECP7 => {
                self.flags[60u] != 0ub
            },
            Feature.CRYPTO => {
                self.flags[61u] != 0ub
            },
            Feature.DSP => {
                self.flags[65u] != 0ub
            },
            Feature.DOTPROD => {
                self.flags[67u] != 0ub
            },
            Feature.FP16 => {
                self.flags[70u] != 0ub
            },
            Feature.FP16FML => {
                self.flags[71u] != 0ub
            },
            Feature.FP_x2D_ARMV8 => {
                self.flags[74u] != 0ub
            },
            Feature.FP_x2D_ARMV8D16 => {
                self.flags[75u] != 0ub
            },
            Feature.FP_x2D_ARMV8D16SP => {
                self.flags[76u] != 0ub
            },
            Feature.FP_x2D_ARMV8SP => {
                self.flags[77u] != 0ub
            },
            Feature.FULLFP16 => {
                self.flags[83u] != 0ub
            },
            Feature.HWDIV_x2D_ARM => {
                self.flags[86u] != 0ub
            },
            Feature.HWDIV => {
                self.flags[87u] != 0ub
            },
            Feature.LOB => {
                self.flags[96u] != 0ub
            },
            Feature.MP => {
                self.flags[99u] != 0ub
            },
            Feature.I8MM => {
                self.flags[103u] != 0ub
            },
            Feature.NEON => {
                self.flags[105u] != 0ub
            },
            Feature.PACBTI => {
                self.flags[115u] != 0ub
            },
            Feature.RAS => {
                self.flags[122u] != 0ub
            },
            Feature.SB => {
                self.flags[128u] != 0ub
            },
            Feature.SHA2 => {
                self.flags[129u] != 0ub
            },
            Feature.TRUSTZONE => {
                self.flags[138u] != 0ub
            },
            Feature.VFP2 => {
                self.flags[143u] != 0ub
            },
            Feature.VFP2SP => {
                self.flags[144u] != 0ub
            },
            Feature.VFP3 => {
                self.flags[145u] != 0ub
            },
            Feature.VFP3D16 => {
                self.flags[146u] != 0ub
            },
            Feature.VFP3D16SP => {
                self.flags[147u] != 0ub
            },
            Feature.VFP3SP => {
                self.flags[148u] != 0ub
            },
            Feature.VFP4 => {
                self.flags[149u] != 0ub
            },
            Feature.VFP4D16 => {
                self.flags[150u] != 0ub
            },
            Feature.VFP4D16SP => {
                self.flags[151u] != 0ub
            },
            Feature.VFP4SP => {
                self.flags[152u] != 0ub
            },
            Feature.VIRTUALIZATION => {
                self.flags[154u] != 0ub
            },
            Feature.MVE_x2E_FP => {
                self.flags[157u] != 0ub
            },
            Feature.MVE => {
                self.flags[158u] != 0ub
            },
            Feature.Unknown => {
                false
            },
        }
    };
    func thumb2(self):Bool {
        self.flags[137u] != 0ub
    };
};
func enable(flags:Dsa[UByte], feature:Feature) {
    match feature do {
        Feature.DFB => {
            flags[64u] = 1ub;
        },
        Feature.NACL_TRAP => {
            flags[108u] = 1ub;
        },
        Feature.NO_NEGATIVE_IMMEDIATES => {
            flags[112u] = 1ub;
        },
        Feature.AES => {
            flags[43u] = 1ub;
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.BF16 => {
            flags[48u] = 1ub;
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.CRC => {
            flags[50u] = 1ub;
        },
        Feature.CDECP0 => {
            flags[53u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP1 => {
            flags[54u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP2 => {
            flags[55u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP3 => {
            flags[56u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP4 => {
            flags[57u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP5 => {
            flags[58u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP6 => {
            flags[59u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CDECP7 => {
            flags[60u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[156u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.CRYPTO => {
            flags[43u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[129u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.DSP => {
            flags[65u] = 1ub;
        },
        Feature.DOTPROD => {
            flags[62u] = 1ub;
            flags[67u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.FP16 => {
            flags[70u] = 1ub;
        },
        Feature.FP16FML => {
            flags[70u] = 1ub;
            flags[71u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[79u] = 1ub;
            flags[83u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.FP_x2D_ARMV8 => {
            flags[62u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.FP_x2D_ARMV8D16 => {
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.FP_x2D_ARMV8D16SP => {
            flags[70u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.FP_x2D_ARMV8SP => {
            flags[62u] = 1ub;
            flags[70u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.FULLFP16 => {
            flags[70u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[79u] = 1ub;
            flags[83u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.HWDIV_x2D_ARM => {
            flags[86u] = 1ub;
        },
        Feature.HWDIV => {
            flags[87u] = 1ub;
        },
        Feature.LOB => {
            flags[96u] = 1ub;
        },
        Feature.MP => {
            flags[99u] = 1ub;
        },
        Feature.I8MM => {
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.NEON => {
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.PACBTI => {
            flags[115u] = 1ub;
        },
        Feature.RAS => {
            flags[122u] = 1ub;
        },
        Feature.SB => {
            flags[128u] = 1ub;
        },
        Feature.SHA2 => {
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[129u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.TRUSTZONE => {
            flags[138u] = 1ub;
        },
        Feature.VFP2 => {
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
        },
        Feature.VFP2SP => {
            flags[78u] = 1ub;
            flags[144u] = 1ub;
        },
        Feature.VFP3 => {
            flags[62u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.VFP3D16 => {
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
        },
        Feature.VFP3D16SP => {
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
        },
        Feature.VFP3SP => {
            flags[62u] = 1ub;
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
        },
        Feature.VFP4 => {
            flags[62u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.VFP4D16 => {
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.VFP4D16SP => {
            flags[70u] = 1ub;
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[151u] = 1ub;
        },
        Feature.VFP4SP => {
            flags[62u] = 1ub;
            flags[70u] = 1ub;
            flags[78u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.VIRTUALIZATION => {
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[154u] = 1ub;
        },
        Feature.MVE_x2E_FP => {
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[79u] = 1ub;
            flags[80u] = 1ub;
            flags[83u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[144u] = 1ub;
            flags[147u] = 1ub;
            flags[151u] = 1ub;
            flags[157u] = 1ub;
            flags[158u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
            flags[170u] = 1ub;
        },
        Feature.MVE => {
            flags[65u] = 1ub;
            flags[78u] = 1ub;
            flags[79u] = 1ub;
            flags[80u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[158u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
            flags[170u] = 1ub;
        },
        Feature.Unknown => {
        },
    }
};
func initialize(selected:Dsa[Feature], profile:Profile, all_features:Bool):Active {
    let flags = Dsa[UByte; 224u];
    match profile do {
        Profile.V4T => {
            flags[2u] = 1ub;
            flags[159u] = 1ub;
        },
        Profile.V5T => {
            flags[3u] = 1ub;
            flags[159u] = 1ub;
            flags[161u] = 1ub;
        },
        Profile.V5TE => {
            flags[4u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
        },
        Profile.V6 => {
            flags[6u] = 1ub;
            flags[65u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[164u] = 1ub;
        },
        Profile.V6K => {
            flags[8u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[164u] = 1ub;
        },
        Profile.V6T2 => {
            flags[12u] = 1ub;
            flags[65u] = 1ub;
            flags[137u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V7A => {
            flags[13u] = 1ub;
            flags[42u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V4 => {
            flags[1u] = 1ub;
        },
        Profile.V5TEJ => {
            flags[5u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
        },
        Profile.V6J => {
            flags[6u] = 1ub;
            flags[7u] = 1ub;
            flags[65u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[164u] = 1ub;
        },
        Profile.V6KZ => {
            flags[9u] = 1ub;
            flags[138u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[164u] = 1ub;
        },
        Profile.V6M => {
            flags[10u] = 1ub;
            flags[63u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[136u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V6SM => {
            flags[11u] = 1ub;
            flags[63u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[136u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V7EM => {
            flags[14u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[87u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V7K => {
            flags[13u] = 1ub;
            flags[15u] = 1ub;
            flags[42u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V7M => {
            flags[16u] = 1ub;
            flags[63u] = 1ub;
            flags[87u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V7R => {
            flags[17u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[87u] = 1ub;
            flags[116u] = 1ub;
            flags[123u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V7S => {
            flags[13u] = 1ub;
            flags[18u] = 1ub;
            flags[42u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V7VE => {
            flags[19u] = 1ub;
            flags[42u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[72u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
        },
        Profile.V81A => {
            flags[20u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
        },
        Profile.V81MMAINLINE => {
            flags[21u] = 1ub;
            flags[39u] = 1ub;
            flags[44u] = 1ub;
            flags[63u] = 1ub;
            flags[87u] = 1ub;
            flags[96u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[122u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
            flags[170u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V82A => {
            flags[22u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
        },
        Profile.V83A => {
            flags[23u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
        },
        Profile.V84A => {
            flags[24u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
        },
        Profile.V85A => {
            flags[25u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V86A => {
            flags[26u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
        },
        Profile.V87A => {
            flags[27u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
        },
        Profile.V88A => {
            flags[28u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
        },
        Profile.V89A => {
            flags[29u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[49u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[179u] = 1ub;
        },
        Profile.V8A => {
            flags[30u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
        },
        Profile.V8MBASELINE => {
            flags[31u] = 1ub;
            flags[39u] = 1ub;
            flags[44u] = 1ub;
            flags[63u] = 1ub;
            flags[87u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[136u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[167u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V8MMAINLINE => {
            flags[32u] = 1ub;
            flags[39u] = 1ub;
            flags[44u] = 1ub;
            flags[63u] = 1ub;
            flags[87u] = 1ub;
            flags[98u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[168u] = 1ub;
            flags[189u] = 1ub;
        },
        Profile.V8R => {
            flags[33u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[64u] = 1ub;
            flags[65u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[123u] = 1ub;
            flags[137u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
        },
        Profile.V91A => {
            flags[34u] = 1ub;
            flags[42u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[180u] = 1ub;
            flags[181u] = 1ub;
        },
        Profile.V92A => {
            flags[35u] = 1ub;
            flags[42u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[180u] = 1ub;
            flags[181u] = 1ub;
            flags[182u] = 1ub;
        },
        Profile.V93A => {
            flags[36u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[50u] = 1ub;
            flags[61u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[129u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[180u] = 1ub;
            flags[181u] = 1ub;
            flags[182u] = 1ub;
            flags[183u] = 1ub;
        },
        Profile.V94A => {
            flags[37u] = 1ub;
            flags[42u] = 1ub;
            flags[44u] = 1ub;
            flags[48u] = 1ub;
            flags[49u] = 1ub;
            flags[50u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[103u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[179u] = 1ub;
            flags[180u] = 1ub;
            flags[181u] = 1ub;
            flags[182u] = 1ub;
            flags[183u] = 1ub;
            flags[184u] = 1ub;
        },
        Profile.V9A => {
            flags[38u] = 1ub;
            flags[42u] = 1ub;
            flags[44u] = 1ub;
            flags[50u] = 1ub;
            flags[62u] = 1ub;
            flags[63u] = 1ub;
            flags[65u] = 1ub;
            flags[67u] = 1ub;
            flags[70u] = 1ub;
            flags[72u] = 1ub;
            flags[74u] = 1ub;
            flags[75u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[99u] = 1ub;
            flags[105u] = 1ub;
            flags[116u] = 1ub;
            flags[122u] = 1ub;
            flags[128u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[145u] = 1ub;
            flags[146u] = 1ub;
            flags[147u] = 1ub;
            flags[148u] = 1ub;
            flags[149u] = 1ub;
            flags[150u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[154u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[162u] = 1ub;
            flags[163u] = 1ub;
            flags[164u] = 1ub;
            flags[165u] = 1ub;
            flags[166u] = 1ub;
            flags[167u] = 1ub;
            flags[169u] = 1ub;
            flags[171u] = 1ub;
            flags[172u] = 1ub;
            flags[173u] = 1ub;
            flags[174u] = 1ub;
            flags[175u] = 1ub;
            flags[180u] = 1ub;
        },
        Profile.IWMMXT => {
            flags[4u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[185u] = 1ub;
        },
        Profile.IWMMXT2 => {
            flags[4u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[186u] = 1ub;
        },
        Profile.XSCALE => {
            flags[4u] = 1ub;
            flags[159u] = 1ub;
            flags[160u] = 1ub;
            flags[161u] = 1ub;
            flags[223u] = 1ub;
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
        enable(flags, Feature.DFB);
        enable(flags, Feature.AES);
        enable(flags, Feature.BF16);
        enable(flags, Feature.CRC);
        enable(flags, Feature.CDECP0);
        enable(flags, Feature.CDECP1);
        enable(flags, Feature.CDECP2);
        enable(flags, Feature.CDECP3);
        enable(flags, Feature.CDECP4);
        enable(flags, Feature.CDECP5);
        enable(flags, Feature.CDECP6);
        enable(flags, Feature.CDECP7);
        enable(flags, Feature.CRYPTO);
        enable(flags, Feature.DSP);
        enable(flags, Feature.DOTPROD);
        enable(flags, Feature.FP16);
        enable(flags, Feature.FP16FML);
        enable(flags, Feature.FP_x2D_ARMV8);
        enable(flags, Feature.FP_x2D_ARMV8D16);
        enable(flags, Feature.FP_x2D_ARMV8D16SP);
        enable(flags, Feature.FP_x2D_ARMV8SP);
        enable(flags, Feature.FULLFP16);
        enable(flags, Feature.HWDIV_x2D_ARM);
        enable(flags, Feature.HWDIV);
        enable(flags, Feature.LOB);
        enable(flags, Feature.MP);
        enable(flags, Feature.I8MM);
        enable(flags, Feature.NEON);
        enable(flags, Feature.PACBTI);
        enable(flags, Feature.RAS);
        enable(flags, Feature.SB);
        enable(flags, Feature.SHA2);
        enable(flags, Feature.TRUSTZONE);
        enable(flags, Feature.VFP2);
        enable(flags, Feature.VFP2SP);
        enable(flags, Feature.VFP3);
        enable(flags, Feature.VFP3D16);
        enable(flags, Feature.VFP3D16SP);
        enable(flags, Feature.VFP3SP);
        enable(flags, Feature.VFP4);
        enable(flags, Feature.VFP4D16);
        enable(flags, Feature.VFP4D16SP);
        enable(flags, Feature.VFP4SP);
        enable(flags, Feature.VIRTUALIZATION);
        enable(flags, Feature.MVE_x2E_FP);
        enable(flags, Feature.MVE);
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
# ARM shifter identities from LLVM ARMAddressingModes.h.
enum ArmShiftKind {
    Lsl,
    Lsr,
    Asr,
    Ror,
    Unknown
};
impl ArmShiftKind {
    func name(self):Str {
        match self do {
            ArmShiftKind.Lsl => {
                Str("lsl")
            },
            ArmShiftKind.Lsr => {
                Str("lsr")
            },
            ArmShiftKind.Asr => {
                Str("asr")
            },
            ArmShiftKind.Ror => {
                Str("ror")
            },
            ArmShiftKind.Unknown => {
                Str("?")
            },
        }
    };
    func encoding(self):USize {
        match self do {
            ArmShiftKind.Lsl => {
                0u
            },
            ArmShiftKind.Lsr => {
                1u
            },
            ArmShiftKind.Asr => {
                2u
            },
            ArmShiftKind.Ror => {
                3u
            },
            ArmShiftKind.Unknown => {
                4u
            },
        }
    };
};
func arm_shift_kind_from_bits(bits:USize):ArmShiftKind {
    match bits do {
        0u => {
            ArmShiftKind.Lsl
        },
        1u => {
            ArmShiftKind.Lsr
        },
        2u => {
            ArmShiftKind.Asr
        },
        3u => {
            ArmShiftKind.Ror
        },
        _ => {
            ArmShiftKind.Unknown
        },
    }
};
func arm_shift_kind_by_name(text:StrView):ArmShiftKind {
    if text == "lsl"[..] then {
        return ArmShiftKind.Lsl;
    };
    if text == "lsr"[..] then {
        return ArmShiftKind.Lsr;
    };
    if text == "asr"[..] then {
        return ArmShiftKind.Asr;
    };
    if text == "ror"[..] then {
        return ArmShiftKind.Ror;
    };
    if text == "asl"[..] then {
        return ArmShiftKind.Lsl;
    };
    ArmShiftKind.Unknown
};
func arm_rrx():Str {
    Str("rrx")
};
export {
    ArmShiftKind,
    arm_shift_kind_from_bits,
    arm_shift_kind_by_name,
    arm_rrx
};
