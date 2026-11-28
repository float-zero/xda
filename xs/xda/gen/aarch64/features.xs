# GENERATED target-local feature identities and LLVM implication closure.
const FEATURE_COUNT:USize = 247u;
const MODEL_SHA256:Array[USize] = [460276247u, 3466315967u, 1078639702u, 819760134u, 3397148823u, 804748385u, 1215832428u, 2797584009u];
@repr(USize) enum FeatureAtom {
    Reserved = 0,
    FeatureAES = 1,
    FeatureAM = 2,
    FeatureAMVS = 3,
    FeatureAggressiveFMA = 4,
    FeatureAll = 5,
    FeatureAltFPCmp = 6,
    FeatureAlternateSExtLoadCVTF32Pattern = 7,
    FeatureAppleA7SysReg = 8,
    FeatureArithmeticBccFusion = 9,
    FeatureArithmeticCbzFusion = 10,
    FeatureAscendStoreAddress = 11,
    FeatureB16B16 = 12,
    FeatureBF16 = 13,
    FeatureBRBE = 14,
    FeatureBalanceFPOps = 15,
    FeatureBranchTargetId = 16,
    FeatureCCIDX = 17,
    FeatureCCPP = 18,
    FeatureCHK = 19,
    FeatureCLRBHB = 20,
    FeatureCONTEXTIDREL2 = 21,
    FeatureCRC = 22,
    FeatureCSSC = 23,
    FeatureCacheDeepPersist = 24,
    FeatureCallSavedX10 = 25,
    FeatureCallSavedX11 = 26,
    FeatureCallSavedX12 = 27,
    FeatureCallSavedX13 = 28,
    FeatureCallSavedX14 = 29,
    FeatureCallSavedX15 = 30,
    FeatureCallSavedX18 = 31,
    FeatureCallSavedX8 = 32,
    FeatureCallSavedX9 = 33,
    FeatureCmpBccFusion = 34,
    FeatureComplxNum = 35,
    FeatureCrypto = 36,
    FeatureCustomCheapAsMoveHandling = 37,
    FeatureD128 = 38,
    FeatureDIT = 39,
    FeatureDisableLatencySchedHeuristic = 40,
    FeatureDotProd = 41,
    FeatureEL2VMSA = 42,
    FeatureEL3 = 43,
    FeatureETE = 44,
    FeatureEnableSelectOptimize = 45,
    FeatureEnhancedCounterVirtualization = 46,
    FeatureExperimentalZeroingPseudos = 47,
    FeatureExynosCheapAsMoveHandling = 48,
    FeatureFMV = 49,
    FeatureFP16FML = 50,
    FeatureFPARMv8 = 51,
    FeatureFRInt3264 = 52,
    FeatureFineGrainedTraps = 53,
    FeatureFixCortexA53_835769 = 54,
    FeatureFlagM = 55,
    FeatureForce32BitJumpTables = 56,
    FeatureFullFP16 = 57,
    FeatureFuseAES = 58,
    FeatureFuseAddSub2RegAndConstOne = 59,
    FeatureFuseAddress = 60,
    FeatureFuseAdrpAdd = 61,
    FeatureFuseArithmeticLogic = 62,
    FeatureFuseCCSelect = 63,
    FeatureFuseCryptoEOR = 64,
    FeatureFuseLiterals = 65,
    FeatureGCS = 66,
    FeatureHBC = 67,
    FeatureHCX = 68,
    FeatureHardenSlsBlr = 69,
    FeatureHardenSlsNoComdat = 70,
    FeatureHardenSlsRetBr = 71,
    FeatureITE = 72,
    FeatureJS = 73,
    FeatureLOR = 74,
    FeatureLS64 = 75,
    FeatureLSE = 76,
    FeatureLSE128 = 77,
    FeatureLSE2 = 78,
    FeatureLSLFast = 79,
    FeatureMEC = 80,
    FeatureMOPS = 81,
    FeatureMPAM = 82,
    FeatureMTE = 83,
    FeatureMatMulFP32 = 84,
    FeatureMatMulFP64 = 85,
    FeatureMatMulInt8 = 86,
    FeatureNEON = 87,
    FeatureNMI = 88,
    FeatureNV = 89,
    FeatureNoBTIAtReturnTwice = 90,
    FeatureNoNegativeImmediates = 91,
    FeatureNoSVEFPLD1R = 92,
    FeatureNoZCZeroingFP = 93,
    FeatureOutlineAtomics = 94,
    FeaturePAN = 95,
    FeaturePAN_RWV = 96,
    FeaturePAuth = 97,
    FeaturePRFM_SLC = 98,
    FeaturePerfMon = 99,
    FeaturePostRAScheduler = 100,
    FeaturePredRes = 101,
    FeaturePredictableSelectIsExpensive = 102,
    FeaturePsUAO = 103,
    FeatureRAS = 104,
    FeatureRASv2 = 105,
    FeatureRCPC = 106,
    FeatureRCPC3 = 107,
    FeatureRCPC_IMMO = 108,
    FeatureRDM = 109,
    FeatureRME = 110,
    FeatureRandGen = 111,
    FeatureReserveX1 = 112,
    FeatureReserveX10 = 113,
    FeatureReserveX11 = 114,
    FeatureReserveX12 = 115,
    FeatureReserveX13 = 116,
    FeatureReserveX14 = 117,
    FeatureReserveX15 = 118,
    FeatureReserveX18 = 119,
    FeatureReserveX2 = 120,
    FeatureReserveX20 = 121,
    FeatureReserveX21 = 122,
    FeatureReserveX22 = 123,
    FeatureReserveX23 = 124,
    FeatureReserveX24 = 125,
    FeatureReserveX25 = 126,
    FeatureReserveX26 = 127,
    FeatureReserveX27 = 128,
    FeatureReserveX28 = 129,
    FeatureReserveX3 = 130,
    FeatureReserveX30 = 131,
    FeatureReserveX4 = 132,
    FeatureReserveX5 = 133,
    FeatureReserveX6 = 134,
    FeatureReserveX7 = 135,
    FeatureReserveX9 = 136,
    FeatureSB = 137,
    FeatureSEL2 = 138,
    FeatureSHA2 = 139,
    FeatureSHA3 = 140,
    FeatureSM4 = 141,
    FeatureSME = 142,
    FeatureSME2 = 143,
    FeatureSME2p1 = 144,
    FeatureSMEF16F16 = 145,
    FeatureSMEF64F64 = 146,
    FeatureSMEI16I64 = 147,
    FeatureSPE = 148,
    FeatureSPECRES2 = 149,
    FeatureSPE_EEF = 150,
    FeatureSSBS = 151,
    FeatureSVE = 152,
    FeatureSVE2 = 153,
    FeatureSVE2AES = 154,
    FeatureSVE2BitPerm = 155,
    FeatureSVE2SHA3 = 156,
    FeatureSVE2SM4 = 157,
    FeatureSVE2p1 = 158,
    FeatureSlowMisaligned128Store = 159,
    FeatureSlowPaired128 = 160,
    FeatureSlowSTRQro = 161,
    FeatureSpecRestrict = 162,
    FeatureStrictAlign = 163,
    FeatureTHE = 164,
    FeatureTLB_RMI = 165,
    FeatureTME = 166,
    FeatureTRACEV8_4 = 167,
    FeatureTRBE = 168,
    FeatureTaggedGlobals = 169,
    FeatureUseEL1ForTP = 170,
    FeatureUseEL2ForTP = 171,
    FeatureUseEL3ForTP = 172,
    FeatureUseROEL0ForTP = 173,
    FeatureUseRSqrt = 174,
    FeatureUseScalarIncVL = 175,
    FeatureVH = 176,
    FeatureWFxT = 177,
    FeatureXS = 178,
    FeatureZCRegMove = 179,
    FeatureZCZeroing = 180,
    FeatureZCZeroingFPWorkaround = 181,
    FeatureZCZeroingGP = 182,
    HasV8_0aOps = 183,
    HasV8_0rOps = 184,
    HasV8_1aOps = 185,
    HasV8_2aOps = 186,
    HasV8_3aOps = 187,
    HasV8_4aOps = 188,
    HasV8_5aOps = 189,
    HasV8_6aOps = 190,
    HasV8_7aOps = 191,
    HasV8_8aOps = 192,
    HasV8_9aOps = 193,
    HasV9_0aOps = 194,
    HasV9_1aOps = 195,
    HasV9_2aOps = 196,
    HasV9_3aOps = 197,
    HasV9_4aOps = 198,
    TuneA35 = 199,
    TuneA510 = 200,
    TuneA53 = 201,
    TuneA55 = 202,
    TuneA57 = 203,
    TuneA64FX = 204,
    TuneA65 = 205,
    TuneA710 = 206,
    TuneA715 = 207,
    TuneA72 = 208,
    TuneA73 = 209,
    TuneA75 = 210,
    TuneA76 = 211,
    TuneA77 = 212,
    TuneA78 = 213,
    TuneA78C = 214,
    TuneAmpere1 = 215,
    TuneAmpere1A = 216,
    TuneAppleA10 = 217,
    TuneAppleA11 = 218,
    TuneAppleA12 = 219,
    TuneAppleA13 = 220,
    TuneAppleA14 = 221,
    TuneAppleA15 = 222,
    TuneAppleA16 = 223,
    TuneAppleA7 = 224,
    TuneCarmel = 225,
    TuneExynosM3 = 226,
    TuneExynosM4 = 227,
    TuneFalkor = 228,
    TuneKryo = 229,
    TuneNeoverse512TVB = 230,
    TuneNeoverseE1 = 231,
    TuneNeoverseN1 = 232,
    TuneNeoverseN2 = 233,
    TuneNeoverseV1 = 234,
    TuneNeoverseV2 = 235,
    TuneR82 = 236,
    TuneSaphira = 237,
    TuneTSV110 = 238,
    TuneThunderX = 239,
    TuneThunderX2T99 = 240,
    TuneThunderX3T110 = 241,
    TuneThunderXT81 = 242,
    TuneThunderXT83 = 243,
    TuneThunderXT88 = 244,
    TuneX1 = 245,
    TuneX2 = 246,
    TuneX3 = 247,
    Unknown = 2147483647,
};
impl FeatureAtom {
    func name(self):Str {
        match self do {
            FeatureAtom.Reserved => {
                Str("")
            },
            FeatureAtom.FeatureAES => {
                Str("FeatureAES")
            },
            FeatureAtom.FeatureAM => {
                Str("FeatureAM")
            },
            FeatureAtom.FeatureAMVS => {
                Str("FeatureAMVS")
            },
            FeatureAtom.FeatureAggressiveFMA => {
                Str("FeatureAggressiveFMA")
            },
            FeatureAtom.FeatureAll => {
                Str("FeatureAll")
            },
            FeatureAtom.FeatureAltFPCmp => {
                Str("FeatureAltFPCmp")
            },
            FeatureAtom.FeatureAlternateSExtLoadCVTF32Pattern => {
                Str("FeatureAlternateSExtLoadCVTF32Pattern")
            },
            FeatureAtom.FeatureAppleA7SysReg => {
                Str("FeatureAppleA7SysReg")
            },
            FeatureAtom.FeatureArithmeticBccFusion => {
                Str("FeatureArithmeticBccFusion")
            },
            FeatureAtom.FeatureArithmeticCbzFusion => {
                Str("FeatureArithmeticCbzFusion")
            },
            FeatureAtom.FeatureAscendStoreAddress => {
                Str("FeatureAscendStoreAddress")
            },
            FeatureAtom.FeatureB16B16 => {
                Str("FeatureB16B16")
            },
            FeatureAtom.FeatureBF16 => {
                Str("FeatureBF16")
            },
            FeatureAtom.FeatureBRBE => {
                Str("FeatureBRBE")
            },
            FeatureAtom.FeatureBalanceFPOps => {
                Str("FeatureBalanceFPOps")
            },
            FeatureAtom.FeatureBranchTargetId => {
                Str("FeatureBranchTargetId")
            },
            FeatureAtom.FeatureCCIDX => {
                Str("FeatureCCIDX")
            },
            FeatureAtom.FeatureCCPP => {
                Str("FeatureCCPP")
            },
            FeatureAtom.FeatureCHK => {
                Str("FeatureCHK")
            },
            FeatureAtom.FeatureCLRBHB => {
                Str("FeatureCLRBHB")
            },
            FeatureAtom.FeatureCONTEXTIDREL2 => {
                Str("FeatureCONTEXTIDREL2")
            },
            FeatureAtom.FeatureCRC => {
                Str("FeatureCRC")
            },
            FeatureAtom.FeatureCSSC => {
                Str("FeatureCSSC")
            },
            FeatureAtom.FeatureCacheDeepPersist => {
                Str("FeatureCacheDeepPersist")
            },
            FeatureAtom.FeatureCallSavedX10 => {
                Str("FeatureCallSavedX10")
            },
            FeatureAtom.FeatureCallSavedX11 => {
                Str("FeatureCallSavedX11")
            },
            FeatureAtom.FeatureCallSavedX12 => {
                Str("FeatureCallSavedX12")
            },
            FeatureAtom.FeatureCallSavedX13 => {
                Str("FeatureCallSavedX13")
            },
            FeatureAtom.FeatureCallSavedX14 => {
                Str("FeatureCallSavedX14")
            },
            FeatureAtom.FeatureCallSavedX15 => {
                Str("FeatureCallSavedX15")
            },
            FeatureAtom.FeatureCallSavedX18 => {
                Str("FeatureCallSavedX18")
            },
            FeatureAtom.FeatureCallSavedX8 => {
                Str("FeatureCallSavedX8")
            },
            FeatureAtom.FeatureCallSavedX9 => {
                Str("FeatureCallSavedX9")
            },
            FeatureAtom.FeatureCmpBccFusion => {
                Str("FeatureCmpBccFusion")
            },
            FeatureAtom.FeatureComplxNum => {
                Str("FeatureComplxNum")
            },
            FeatureAtom.FeatureCrypto => {
                Str("FeatureCrypto")
            },
            FeatureAtom.FeatureCustomCheapAsMoveHandling => {
                Str("FeatureCustomCheapAsMoveHandling")
            },
            FeatureAtom.FeatureD128 => {
                Str("FeatureD128")
            },
            FeatureAtom.FeatureDIT => {
                Str("FeatureDIT")
            },
            FeatureAtom.FeatureDisableLatencySchedHeuristic => {
                Str("FeatureDisableLatencySchedHeuristic")
            },
            FeatureAtom.FeatureDotProd => {
                Str("FeatureDotProd")
            },
            FeatureAtom.FeatureEL2VMSA => {
                Str("FeatureEL2VMSA")
            },
            FeatureAtom.FeatureEL3 => {
                Str("FeatureEL3")
            },
            FeatureAtom.FeatureETE => {
                Str("FeatureETE")
            },
            FeatureAtom.FeatureEnableSelectOptimize => {
                Str("FeatureEnableSelectOptimize")
            },
            FeatureAtom.FeatureEnhancedCounterVirtualization => {
                Str("FeatureEnhancedCounterVirtualization")
            },
            FeatureAtom.FeatureExperimentalZeroingPseudos => {
                Str("FeatureExperimentalZeroingPseudos")
            },
            FeatureAtom.FeatureExynosCheapAsMoveHandling => {
                Str("FeatureExynosCheapAsMoveHandling")
            },
            FeatureAtom.FeatureFMV => {
                Str("FeatureFMV")
            },
            FeatureAtom.FeatureFP16FML => {
                Str("FeatureFP16FML")
            },
            FeatureAtom.FeatureFPARMv8 => {
                Str("FeatureFPARMv8")
            },
            FeatureAtom.FeatureFRInt3264 => {
                Str("FeatureFRInt3264")
            },
            FeatureAtom.FeatureFineGrainedTraps => {
                Str("FeatureFineGrainedTraps")
            },
            FeatureAtom.FeatureFixCortexA53_835769 => {
                Str("FeatureFixCortexA53_835769")
            },
            FeatureAtom.FeatureFlagM => {
                Str("FeatureFlagM")
            },
            FeatureAtom.FeatureForce32BitJumpTables => {
                Str("FeatureForce32BitJumpTables")
            },
            FeatureAtom.FeatureFullFP16 => {
                Str("FeatureFullFP16")
            },
            FeatureAtom.FeatureFuseAES => {
                Str("FeatureFuseAES")
            },
            FeatureAtom.FeatureFuseAddSub2RegAndConstOne => {
                Str("FeatureFuseAddSub2RegAndConstOne")
            },
            FeatureAtom.FeatureFuseAddress => {
                Str("FeatureFuseAddress")
            },
            FeatureAtom.FeatureFuseAdrpAdd => {
                Str("FeatureFuseAdrpAdd")
            },
            FeatureAtom.FeatureFuseArithmeticLogic => {
                Str("FeatureFuseArithmeticLogic")
            },
            FeatureAtom.FeatureFuseCCSelect => {
                Str("FeatureFuseCCSelect")
            },
            FeatureAtom.FeatureFuseCryptoEOR => {
                Str("FeatureFuseCryptoEOR")
            },
            FeatureAtom.FeatureFuseLiterals => {
                Str("FeatureFuseLiterals")
            },
            FeatureAtom.FeatureGCS => {
                Str("FeatureGCS")
            },
            FeatureAtom.FeatureHBC => {
                Str("FeatureHBC")
            },
            FeatureAtom.FeatureHCX => {
                Str("FeatureHCX")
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
            FeatureAtom.FeatureITE => {
                Str("FeatureITE")
            },
            FeatureAtom.FeatureJS => {
                Str("FeatureJS")
            },
            FeatureAtom.FeatureLOR => {
                Str("FeatureLOR")
            },
            FeatureAtom.FeatureLS64 => {
                Str("FeatureLS64")
            },
            FeatureAtom.FeatureLSE => {
                Str("FeatureLSE")
            },
            FeatureAtom.FeatureLSE128 => {
                Str("FeatureLSE128")
            },
            FeatureAtom.FeatureLSE2 => {
                Str("FeatureLSE2")
            },
            FeatureAtom.FeatureLSLFast => {
                Str("FeatureLSLFast")
            },
            FeatureAtom.FeatureMEC => {
                Str("FeatureMEC")
            },
            FeatureAtom.FeatureMOPS => {
                Str("FeatureMOPS")
            },
            FeatureAtom.FeatureMPAM => {
                Str("FeatureMPAM")
            },
            FeatureAtom.FeatureMTE => {
                Str("FeatureMTE")
            },
            FeatureAtom.FeatureMatMulFP32 => {
                Str("FeatureMatMulFP32")
            },
            FeatureAtom.FeatureMatMulFP64 => {
                Str("FeatureMatMulFP64")
            },
            FeatureAtom.FeatureMatMulInt8 => {
                Str("FeatureMatMulInt8")
            },
            FeatureAtom.FeatureNEON => {
                Str("FeatureNEON")
            },
            FeatureAtom.FeatureNMI => {
                Str("FeatureNMI")
            },
            FeatureAtom.FeatureNV => {
                Str("FeatureNV")
            },
            FeatureAtom.FeatureNoBTIAtReturnTwice => {
                Str("FeatureNoBTIAtReturnTwice")
            },
            FeatureAtom.FeatureNoNegativeImmediates => {
                Str("FeatureNoNegativeImmediates")
            },
            FeatureAtom.FeatureNoSVEFPLD1R => {
                Str("FeatureNoSVEFPLD1R")
            },
            FeatureAtom.FeatureNoZCZeroingFP => {
                Str("FeatureNoZCZeroingFP")
            },
            FeatureAtom.FeatureOutlineAtomics => {
                Str("FeatureOutlineAtomics")
            },
            FeatureAtom.FeaturePAN => {
                Str("FeaturePAN")
            },
            FeatureAtom.FeaturePAN_RWV => {
                Str("FeaturePAN_RWV")
            },
            FeatureAtom.FeaturePAuth => {
                Str("FeaturePAuth")
            },
            FeatureAtom.FeaturePRFM_SLC => {
                Str("FeaturePRFM_SLC")
            },
            FeatureAtom.FeaturePerfMon => {
                Str("FeaturePerfMon")
            },
            FeatureAtom.FeaturePostRAScheduler => {
                Str("FeaturePostRAScheduler")
            },
            FeatureAtom.FeaturePredRes => {
                Str("FeaturePredRes")
            },
            FeatureAtom.FeaturePredictableSelectIsExpensive => {
                Str("FeaturePredictableSelectIsExpensive")
            },
            FeatureAtom.FeaturePsUAO => {
                Str("FeaturePsUAO")
            },
            FeatureAtom.FeatureRAS => {
                Str("FeatureRAS")
            },
            FeatureAtom.FeatureRASv2 => {
                Str("FeatureRASv2")
            },
            FeatureAtom.FeatureRCPC => {
                Str("FeatureRCPC")
            },
            FeatureAtom.FeatureRCPC3 => {
                Str("FeatureRCPC3")
            },
            FeatureAtom.FeatureRCPC_IMMO => {
                Str("FeatureRCPC_IMMO")
            },
            FeatureAtom.FeatureRDM => {
                Str("FeatureRDM")
            },
            FeatureAtom.FeatureRME => {
                Str("FeatureRME")
            },
            FeatureAtom.FeatureRandGen => {
                Str("FeatureRandGen")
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
            FeatureAtom.FeatureReserveX18 => {
                Str("FeatureReserveX18")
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
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            FeatureAtom.FeatureReserveX27 => {
                Str("FeatureReserveX27")
            },
            FeatureAtom.FeatureReserveX28 => {
                Str("FeatureReserveX28")
            },
            FeatureAtom.FeatureReserveX3 => {
                Str("FeatureReserveX3")
            },
            FeatureAtom.FeatureReserveX30 => {
                Str("FeatureReserveX30")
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
            FeatureAtom.FeatureReserveX9 => {
                Str("FeatureReserveX9")
            },
            FeatureAtom.FeatureSB => {
                Str("FeatureSB")
            },
            FeatureAtom.FeatureSEL2 => {
                Str("FeatureSEL2")
            },
            FeatureAtom.FeatureSHA2 => {
                Str("FeatureSHA2")
            },
            FeatureAtom.FeatureSHA3 => {
                Str("FeatureSHA3")
            },
            FeatureAtom.FeatureSM4 => {
                Str("FeatureSM4")
            },
            FeatureAtom.FeatureSME => {
                Str("FeatureSME")
            },
            FeatureAtom.FeatureSME2 => {
                Str("FeatureSME2")
            },
            FeatureAtom.FeatureSME2p1 => {
                Str("FeatureSME2p1")
            },
            FeatureAtom.FeatureSMEF16F16 => {
                Str("FeatureSMEF16F16")
            },
            FeatureAtom.FeatureSMEF64F64 => {
                Str("FeatureSMEF64F64")
            },
            FeatureAtom.FeatureSMEI16I64 => {
                Str("FeatureSMEI16I64")
            },
            FeatureAtom.FeatureSPE => {
                Str("FeatureSPE")
            },
            FeatureAtom.FeatureSPECRES2 => {
                Str("FeatureSPECRES2")
            },
            FeatureAtom.FeatureSPE_EEF => {
                Str("FeatureSPE_EEF")
            },
            FeatureAtom.FeatureSSBS => {
                Str("FeatureSSBS")
            },
            FeatureAtom.FeatureSVE => {
                Str("FeatureSVE")
            },
            FeatureAtom.FeatureSVE2 => {
                Str("FeatureSVE2")
            },
            FeatureAtom.FeatureSVE2AES => {
                Str("FeatureSVE2AES")
            },
            FeatureAtom.FeatureSVE2BitPerm => {
                Str("FeatureSVE2BitPerm")
            },
            FeatureAtom.FeatureSVE2SHA3 => {
                Str("FeatureSVE2SHA3")
            },
            FeatureAtom.FeatureSVE2SM4 => {
                Str("FeatureSVE2SM4")
            },
            FeatureAtom.FeatureSVE2p1 => {
                Str("FeatureSVE2p1")
            },
            FeatureAtom.FeatureSlowMisaligned128Store => {
                Str("FeatureSlowMisaligned128Store")
            },
            FeatureAtom.FeatureSlowPaired128 => {
                Str("FeatureSlowPaired128")
            },
            FeatureAtom.FeatureSlowSTRQro => {
                Str("FeatureSlowSTRQro")
            },
            FeatureAtom.FeatureSpecRestrict => {
                Str("FeatureSpecRestrict")
            },
            FeatureAtom.FeatureStrictAlign => {
                Str("FeatureStrictAlign")
            },
            FeatureAtom.FeatureTHE => {
                Str("FeatureTHE")
            },
            FeatureAtom.FeatureTLB_RMI => {
                Str("FeatureTLB_RMI")
            },
            FeatureAtom.FeatureTME => {
                Str("FeatureTME")
            },
            FeatureAtom.FeatureTRACEV8_4 => {
                Str("FeatureTRACEV8_4")
            },
            FeatureAtom.FeatureTRBE => {
                Str("FeatureTRBE")
            },
            FeatureAtom.FeatureTaggedGlobals => {
                Str("FeatureTaggedGlobals")
            },
            FeatureAtom.FeatureUseEL1ForTP => {
                Str("FeatureUseEL1ForTP")
            },
            FeatureAtom.FeatureUseEL2ForTP => {
                Str("FeatureUseEL2ForTP")
            },
            FeatureAtom.FeatureUseEL3ForTP => {
                Str("FeatureUseEL3ForTP")
            },
            FeatureAtom.FeatureUseROEL0ForTP => {
                Str("FeatureUseROEL0ForTP")
            },
            FeatureAtom.FeatureUseRSqrt => {
                Str("FeatureUseRSqrt")
            },
            FeatureAtom.FeatureUseScalarIncVL => {
                Str("FeatureUseScalarIncVL")
            },
            FeatureAtom.FeatureVH => {
                Str("FeatureVH")
            },
            FeatureAtom.FeatureWFxT => {
                Str("FeatureWFxT")
            },
            FeatureAtom.FeatureXS => {
                Str("FeatureXS")
            },
            FeatureAtom.FeatureZCRegMove => {
                Str("FeatureZCRegMove")
            },
            FeatureAtom.FeatureZCZeroing => {
                Str("FeatureZCZeroing")
            },
            FeatureAtom.FeatureZCZeroingFPWorkaround => {
                Str("FeatureZCZeroingFPWorkaround")
            },
            FeatureAtom.FeatureZCZeroingGP => {
                Str("FeatureZCZeroingGP")
            },
            FeatureAtom.HasV8_0aOps => {
                Str("HasV8_0aOps")
            },
            FeatureAtom.HasV8_0rOps => {
                Str("HasV8_0rOps")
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
            FeatureAtom.TuneA35 => {
                Str("TuneA35")
            },
            FeatureAtom.TuneA510 => {
                Str("TuneA510")
            },
            FeatureAtom.TuneA53 => {
                Str("TuneA53")
            },
            FeatureAtom.TuneA55 => {
                Str("TuneA55")
            },
            FeatureAtom.TuneA57 => {
                Str("TuneA57")
            },
            FeatureAtom.TuneA64FX => {
                Str("TuneA64FX")
            },
            FeatureAtom.TuneA65 => {
                Str("TuneA65")
            },
            FeatureAtom.TuneA710 => {
                Str("TuneA710")
            },
            FeatureAtom.TuneA715 => {
                Str("TuneA715")
            },
            FeatureAtom.TuneA72 => {
                Str("TuneA72")
            },
            FeatureAtom.TuneA73 => {
                Str("TuneA73")
            },
            FeatureAtom.TuneA75 => {
                Str("TuneA75")
            },
            FeatureAtom.TuneA76 => {
                Str("TuneA76")
            },
            FeatureAtom.TuneA77 => {
                Str("TuneA77")
            },
            FeatureAtom.TuneA78 => {
                Str("TuneA78")
            },
            FeatureAtom.TuneA78C => {
                Str("TuneA78C")
            },
            FeatureAtom.TuneAmpere1 => {
                Str("TuneAmpere1")
            },
            FeatureAtom.TuneAmpere1A => {
                Str("TuneAmpere1A")
            },
            FeatureAtom.TuneAppleA10 => {
                Str("TuneAppleA10")
            },
            FeatureAtom.TuneAppleA11 => {
                Str("TuneAppleA11")
            },
            FeatureAtom.TuneAppleA12 => {
                Str("TuneAppleA12")
            },
            FeatureAtom.TuneAppleA13 => {
                Str("TuneAppleA13")
            },
            FeatureAtom.TuneAppleA14 => {
                Str("TuneAppleA14")
            },
            FeatureAtom.TuneAppleA15 => {
                Str("TuneAppleA15")
            },
            FeatureAtom.TuneAppleA16 => {
                Str("TuneAppleA16")
            },
            FeatureAtom.TuneAppleA7 => {
                Str("TuneAppleA7")
            },
            FeatureAtom.TuneCarmel => {
                Str("TuneCarmel")
            },
            FeatureAtom.TuneExynosM3 => {
                Str("TuneExynosM3")
            },
            FeatureAtom.TuneExynosM4 => {
                Str("TuneExynosM4")
            },
            FeatureAtom.TuneFalkor => {
                Str("TuneFalkor")
            },
            FeatureAtom.TuneKryo => {
                Str("TuneKryo")
            },
            FeatureAtom.TuneNeoverse512TVB => {
                Str("TuneNeoverse512TVB")
            },
            FeatureAtom.TuneNeoverseE1 => {
                Str("TuneNeoverseE1")
            },
            FeatureAtom.TuneNeoverseN1 => {
                Str("TuneNeoverseN1")
            },
            FeatureAtom.TuneNeoverseN2 => {
                Str("TuneNeoverseN2")
            },
            FeatureAtom.TuneNeoverseV1 => {
                Str("TuneNeoverseV1")
            },
            FeatureAtom.TuneNeoverseV2 => {
                Str("TuneNeoverseV2")
            },
            FeatureAtom.TuneR82 => {
                Str("TuneR82")
            },
            FeatureAtom.TuneSaphira => {
                Str("TuneSaphira")
            },
            FeatureAtom.TuneTSV110 => {
                Str("TuneTSV110")
            },
            FeatureAtom.TuneThunderX => {
                Str("TuneThunderX")
            },
            FeatureAtom.TuneThunderX2T99 => {
                Str("TuneThunderX2T99")
            },
            FeatureAtom.TuneThunderX3T110 => {
                Str("TuneThunderX3T110")
            },
            FeatureAtom.TuneThunderXT81 => {
                Str("TuneThunderXT81")
            },
            FeatureAtom.TuneThunderXT83 => {
                Str("TuneThunderXT83")
            },
            FeatureAtom.TuneThunderXT88 => {
                Str("TuneThunderXT88")
            },
            FeatureAtom.TuneX1 => {
                Str("TuneX1")
            },
            FeatureAtom.TuneX2 => {
                Str("TuneX2")
            },
            FeatureAtom.TuneX3 => {
                Str("TuneX3")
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
            FeatureAtom.FeatureAES
        },
        2u => {
            FeatureAtom.FeatureAM
        },
        3u => {
            FeatureAtom.FeatureAMVS
        },
        4u => {
            FeatureAtom.FeatureAggressiveFMA
        },
        5u => {
            FeatureAtom.FeatureAll
        },
        6u => {
            FeatureAtom.FeatureAltFPCmp
        },
        7u => {
            FeatureAtom.FeatureAlternateSExtLoadCVTF32Pattern
        },
        8u => {
            FeatureAtom.FeatureAppleA7SysReg
        },
        9u => {
            FeatureAtom.FeatureArithmeticBccFusion
        },
        10u => {
            FeatureAtom.FeatureArithmeticCbzFusion
        },
        11u => {
            FeatureAtom.FeatureAscendStoreAddress
        },
        12u => {
            FeatureAtom.FeatureB16B16
        },
        13u => {
            FeatureAtom.FeatureBF16
        },
        14u => {
            FeatureAtom.FeatureBRBE
        },
        15u => {
            FeatureAtom.FeatureBalanceFPOps
        },
        16u => {
            FeatureAtom.FeatureBranchTargetId
        },
        17u => {
            FeatureAtom.FeatureCCIDX
        },
        18u => {
            FeatureAtom.FeatureCCPP
        },
        19u => {
            FeatureAtom.FeatureCHK
        },
        20u => {
            FeatureAtom.FeatureCLRBHB
        },
        21u => {
            FeatureAtom.FeatureCONTEXTIDREL2
        },
        22u => {
            FeatureAtom.FeatureCRC
        },
        23u => {
            FeatureAtom.FeatureCSSC
        },
        24u => {
            FeatureAtom.FeatureCacheDeepPersist
        },
        25u => {
            FeatureAtom.FeatureCallSavedX10
        },
        26u => {
            FeatureAtom.FeatureCallSavedX11
        },
        27u => {
            FeatureAtom.FeatureCallSavedX12
        },
        28u => {
            FeatureAtom.FeatureCallSavedX13
        },
        29u => {
            FeatureAtom.FeatureCallSavedX14
        },
        30u => {
            FeatureAtom.FeatureCallSavedX15
        },
        31u => {
            FeatureAtom.FeatureCallSavedX18
        },
        32u => {
            FeatureAtom.FeatureCallSavedX8
        },
        33u => {
            FeatureAtom.FeatureCallSavedX9
        },
        34u => {
            FeatureAtom.FeatureCmpBccFusion
        },
        35u => {
            FeatureAtom.FeatureComplxNum
        },
        36u => {
            FeatureAtom.FeatureCrypto
        },
        37u => {
            FeatureAtom.FeatureCustomCheapAsMoveHandling
        },
        38u => {
            FeatureAtom.FeatureD128
        },
        39u => {
            FeatureAtom.FeatureDIT
        },
        40u => {
            FeatureAtom.FeatureDisableLatencySchedHeuristic
        },
        41u => {
            FeatureAtom.FeatureDotProd
        },
        42u => {
            FeatureAtom.FeatureEL2VMSA
        },
        43u => {
            FeatureAtom.FeatureEL3
        },
        44u => {
            FeatureAtom.FeatureETE
        },
        45u => {
            FeatureAtom.FeatureEnableSelectOptimize
        },
        46u => {
            FeatureAtom.FeatureEnhancedCounterVirtualization
        },
        47u => {
            FeatureAtom.FeatureExperimentalZeroingPseudos
        },
        48u => {
            FeatureAtom.FeatureExynosCheapAsMoveHandling
        },
        49u => {
            FeatureAtom.FeatureFMV
        },
        50u => {
            FeatureAtom.FeatureFP16FML
        },
        51u => {
            FeatureAtom.FeatureFPARMv8
        },
        52u => {
            FeatureAtom.FeatureFRInt3264
        },
        53u => {
            FeatureAtom.FeatureFineGrainedTraps
        },
        54u => {
            FeatureAtom.FeatureFixCortexA53_835769
        },
        55u => {
            FeatureAtom.FeatureFlagM
        },
        56u => {
            FeatureAtom.FeatureForce32BitJumpTables
        },
        57u => {
            FeatureAtom.FeatureFullFP16
        },
        58u => {
            FeatureAtom.FeatureFuseAES
        },
        59u => {
            FeatureAtom.FeatureFuseAddSub2RegAndConstOne
        },
        60u => {
            FeatureAtom.FeatureFuseAddress
        },
        61u => {
            FeatureAtom.FeatureFuseAdrpAdd
        },
        62u => {
            FeatureAtom.FeatureFuseArithmeticLogic
        },
        63u => {
            FeatureAtom.FeatureFuseCCSelect
        },
        64u => {
            FeatureAtom.FeatureFuseCryptoEOR
        },
        65u => {
            FeatureAtom.FeatureFuseLiterals
        },
        66u => {
            FeatureAtom.FeatureGCS
        },
        67u => {
            FeatureAtom.FeatureHBC
        },
        68u => {
            FeatureAtom.FeatureHCX
        },
        69u => {
            FeatureAtom.FeatureHardenSlsBlr
        },
        70u => {
            FeatureAtom.FeatureHardenSlsNoComdat
        },
        71u => {
            FeatureAtom.FeatureHardenSlsRetBr
        },
        72u => {
            FeatureAtom.FeatureITE
        },
        73u => {
            FeatureAtom.FeatureJS
        },
        74u => {
            FeatureAtom.FeatureLOR
        },
        75u => {
            FeatureAtom.FeatureLS64
        },
        76u => {
            FeatureAtom.FeatureLSE
        },
        77u => {
            FeatureAtom.FeatureLSE128
        },
        78u => {
            FeatureAtom.FeatureLSE2
        },
        79u => {
            FeatureAtom.FeatureLSLFast
        },
        80u => {
            FeatureAtom.FeatureMEC
        },
        81u => {
            FeatureAtom.FeatureMOPS
        },
        82u => {
            FeatureAtom.FeatureMPAM
        },
        83u => {
            FeatureAtom.FeatureMTE
        },
        84u => {
            FeatureAtom.FeatureMatMulFP32
        },
        85u => {
            FeatureAtom.FeatureMatMulFP64
        },
        86u => {
            FeatureAtom.FeatureMatMulInt8
        },
        87u => {
            FeatureAtom.FeatureNEON
        },
        88u => {
            FeatureAtom.FeatureNMI
        },
        89u => {
            FeatureAtom.FeatureNV
        },
        90u => {
            FeatureAtom.FeatureNoBTIAtReturnTwice
        },
        91u => {
            FeatureAtom.FeatureNoNegativeImmediates
        },
        92u => {
            FeatureAtom.FeatureNoSVEFPLD1R
        },
        93u => {
            FeatureAtom.FeatureNoZCZeroingFP
        },
        94u => {
            FeatureAtom.FeatureOutlineAtomics
        },
        95u => {
            FeatureAtom.FeaturePAN
        },
        96u => {
            FeatureAtom.FeaturePAN_RWV
        },
        97u => {
            FeatureAtom.FeaturePAuth
        },
        98u => {
            FeatureAtom.FeaturePRFM_SLC
        },
        99u => {
            FeatureAtom.FeaturePerfMon
        },
        100u => {
            FeatureAtom.FeaturePostRAScheduler
        },
        101u => {
            FeatureAtom.FeaturePredRes
        },
        102u => {
            FeatureAtom.FeaturePredictableSelectIsExpensive
        },
        103u => {
            FeatureAtom.FeaturePsUAO
        },
        104u => {
            FeatureAtom.FeatureRAS
        },
        105u => {
            FeatureAtom.FeatureRASv2
        },
        106u => {
            FeatureAtom.FeatureRCPC
        },
        107u => {
            FeatureAtom.FeatureRCPC3
        },
        108u => {
            FeatureAtom.FeatureRCPC_IMMO
        },
        109u => {
            FeatureAtom.FeatureRDM
        },
        110u => {
            FeatureAtom.FeatureRME
        },
        111u => {
            FeatureAtom.FeatureRandGen
        },
        112u => {
            FeatureAtom.FeatureReserveX1
        },
        113u => {
            FeatureAtom.FeatureReserveX10
        },
        114u => {
            FeatureAtom.FeatureReserveX11
        },
        115u => {
            FeatureAtom.FeatureReserveX12
        },
        116u => {
            FeatureAtom.FeatureReserveX13
        },
        117u => {
            FeatureAtom.FeatureReserveX14
        },
        118u => {
            FeatureAtom.FeatureReserveX15
        },
        119u => {
            FeatureAtom.FeatureReserveX18
        },
        120u => {
            FeatureAtom.FeatureReserveX2
        },
        121u => {
            FeatureAtom.FeatureReserveX20
        },
        122u => {
            FeatureAtom.FeatureReserveX21
        },
        123u => {
            FeatureAtom.FeatureReserveX22
        },
        124u => {
            FeatureAtom.FeatureReserveX23
        },
        125u => {
            FeatureAtom.FeatureReserveX24
        },
        126u => {
            FeatureAtom.FeatureReserveX25
        },
        127u => {
            FeatureAtom.FeatureReserveX26
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
func featureatom_from_id_page1(value:USize):FeatureAtom {
    match value do {
        128u => {
            FeatureAtom.FeatureReserveX27
        },
        129u => {
            FeatureAtom.FeatureReserveX28
        },
        130u => {
            FeatureAtom.FeatureReserveX3
        },
        131u => {
            FeatureAtom.FeatureReserveX30
        },
        132u => {
            FeatureAtom.FeatureReserveX4
        },
        133u => {
            FeatureAtom.FeatureReserveX5
        },
        134u => {
            FeatureAtom.FeatureReserveX6
        },
        135u => {
            FeatureAtom.FeatureReserveX7
        },
        136u => {
            FeatureAtom.FeatureReserveX9
        },
        137u => {
            FeatureAtom.FeatureSB
        },
        138u => {
            FeatureAtom.FeatureSEL2
        },
        139u => {
            FeatureAtom.FeatureSHA2
        },
        140u => {
            FeatureAtom.FeatureSHA3
        },
        141u => {
            FeatureAtom.FeatureSM4
        },
        142u => {
            FeatureAtom.FeatureSME
        },
        143u => {
            FeatureAtom.FeatureSME2
        },
        144u => {
            FeatureAtom.FeatureSME2p1
        },
        145u => {
            FeatureAtom.FeatureSMEF16F16
        },
        146u => {
            FeatureAtom.FeatureSMEF64F64
        },
        147u => {
            FeatureAtom.FeatureSMEI16I64
        },
        148u => {
            FeatureAtom.FeatureSPE
        },
        149u => {
            FeatureAtom.FeatureSPECRES2
        },
        150u => {
            FeatureAtom.FeatureSPE_EEF
        },
        151u => {
            FeatureAtom.FeatureSSBS
        },
        152u => {
            FeatureAtom.FeatureSVE
        },
        153u => {
            FeatureAtom.FeatureSVE2
        },
        154u => {
            FeatureAtom.FeatureSVE2AES
        },
        155u => {
            FeatureAtom.FeatureSVE2BitPerm
        },
        156u => {
            FeatureAtom.FeatureSVE2SHA3
        },
        157u => {
            FeatureAtom.FeatureSVE2SM4
        },
        158u => {
            FeatureAtom.FeatureSVE2p1
        },
        159u => {
            FeatureAtom.FeatureSlowMisaligned128Store
        },
        160u => {
            FeatureAtom.FeatureSlowPaired128
        },
        161u => {
            FeatureAtom.FeatureSlowSTRQro
        },
        162u => {
            FeatureAtom.FeatureSpecRestrict
        },
        163u => {
            FeatureAtom.FeatureStrictAlign
        },
        164u => {
            FeatureAtom.FeatureTHE
        },
        165u => {
            FeatureAtom.FeatureTLB_RMI
        },
        166u => {
            FeatureAtom.FeatureTME
        },
        167u => {
            FeatureAtom.FeatureTRACEV8_4
        },
        168u => {
            FeatureAtom.FeatureTRBE
        },
        169u => {
            FeatureAtom.FeatureTaggedGlobals
        },
        170u => {
            FeatureAtom.FeatureUseEL1ForTP
        },
        171u => {
            FeatureAtom.FeatureUseEL2ForTP
        },
        172u => {
            FeatureAtom.FeatureUseEL3ForTP
        },
        173u => {
            FeatureAtom.FeatureUseROEL0ForTP
        },
        174u => {
            FeatureAtom.FeatureUseRSqrt
        },
        175u => {
            FeatureAtom.FeatureUseScalarIncVL
        },
        176u => {
            FeatureAtom.FeatureVH
        },
        177u => {
            FeatureAtom.FeatureWFxT
        },
        178u => {
            FeatureAtom.FeatureXS
        },
        179u => {
            FeatureAtom.FeatureZCRegMove
        },
        180u => {
            FeatureAtom.FeatureZCZeroing
        },
        181u => {
            FeatureAtom.FeatureZCZeroingFPWorkaround
        },
        182u => {
            FeatureAtom.FeatureZCZeroingGP
        },
        183u => {
            FeatureAtom.HasV8_0aOps
        },
        184u => {
            FeatureAtom.HasV8_0rOps
        },
        185u => {
            FeatureAtom.HasV8_1aOps
        },
        186u => {
            FeatureAtom.HasV8_2aOps
        },
        187u => {
            FeatureAtom.HasV8_3aOps
        },
        188u => {
            FeatureAtom.HasV8_4aOps
        },
        189u => {
            FeatureAtom.HasV8_5aOps
        },
        190u => {
            FeatureAtom.HasV8_6aOps
        },
        191u => {
            FeatureAtom.HasV8_7aOps
        },
        192u => {
            FeatureAtom.HasV8_8aOps
        },
        193u => {
            FeatureAtom.HasV8_9aOps
        },
        194u => {
            FeatureAtom.HasV9_0aOps
        },
        195u => {
            FeatureAtom.HasV9_1aOps
        },
        196u => {
            FeatureAtom.HasV9_2aOps
        },
        197u => {
            FeatureAtom.HasV9_3aOps
        },
        198u => {
            FeatureAtom.HasV9_4aOps
        },
        199u => {
            FeatureAtom.TuneA35
        },
        200u => {
            FeatureAtom.TuneA510
        },
        201u => {
            FeatureAtom.TuneA53
        },
        202u => {
            FeatureAtom.TuneA55
        },
        203u => {
            FeatureAtom.TuneA57
        },
        204u => {
            FeatureAtom.TuneA64FX
        },
        205u => {
            FeatureAtom.TuneA65
        },
        206u => {
            FeatureAtom.TuneA710
        },
        207u => {
            FeatureAtom.TuneA715
        },
        208u => {
            FeatureAtom.TuneA72
        },
        209u => {
            FeatureAtom.TuneA73
        },
        210u => {
            FeatureAtom.TuneA75
        },
        211u => {
            FeatureAtom.TuneA76
        },
        212u => {
            FeatureAtom.TuneA77
        },
        213u => {
            FeatureAtom.TuneA78
        },
        214u => {
            FeatureAtom.TuneA78C
        },
        215u => {
            FeatureAtom.TuneAmpere1
        },
        216u => {
            FeatureAtom.TuneAmpere1A
        },
        217u => {
            FeatureAtom.TuneAppleA10
        },
        218u => {
            FeatureAtom.TuneAppleA11
        },
        219u => {
            FeatureAtom.TuneAppleA12
        },
        220u => {
            FeatureAtom.TuneAppleA13
        },
        221u => {
            FeatureAtom.TuneAppleA14
        },
        222u => {
            FeatureAtom.TuneAppleA15
        },
        223u => {
            FeatureAtom.TuneAppleA16
        },
        224u => {
            FeatureAtom.TuneAppleA7
        },
        225u => {
            FeatureAtom.TuneCarmel
        },
        226u => {
            FeatureAtom.TuneExynosM3
        },
        227u => {
            FeatureAtom.TuneExynosM4
        },
        228u => {
            FeatureAtom.TuneFalkor
        },
        229u => {
            FeatureAtom.TuneKryo
        },
        230u => {
            FeatureAtom.TuneNeoverse512TVB
        },
        231u => {
            FeatureAtom.TuneNeoverseE1
        },
        232u => {
            FeatureAtom.TuneNeoverseN1
        },
        233u => {
            FeatureAtom.TuneNeoverseN2
        },
        234u => {
            FeatureAtom.TuneNeoverseV1
        },
        235u => {
            FeatureAtom.TuneNeoverseV2
        },
        236u => {
            FeatureAtom.TuneR82
        },
        237u => {
            FeatureAtom.TuneSaphira
        },
        238u => {
            FeatureAtom.TuneTSV110
        },
        239u => {
            FeatureAtom.TuneThunderX
        },
        240u => {
            FeatureAtom.TuneThunderX2T99
        },
        241u => {
            FeatureAtom.TuneThunderX3T110
        },
        242u => {
            FeatureAtom.TuneThunderXT81
        },
        243u => {
            FeatureAtom.TuneThunderXT83
        },
        244u => {
            FeatureAtom.TuneThunderXT88
        },
        245u => {
            FeatureAtom.TuneX1
        },
        246u => {
            FeatureAtom.TuneX2
        },
        247u => {
            FeatureAtom.TuneX3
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
    SVE = 0,
    SVE2 = 1,
    SVE2p1 = 2,
    SME = 3,
    SME2 = 4,
    SVE2AES = 5,
    SVE2BitPerm = 6,
    SVE2SHA3 = 7,
    SVE2SM4 = 8,
    SME2p1 = 9,
    SMEF16F16 = 10,
    SMEF64F64 = 11,
    SMEI16I64 = 12,
    AES = 13,
    B16B16 = 14,
    BF16 = 15,
    BRBE = 16,
    CRC = 17,
    CRYPTO = 18,
    CSSC = 19,
    D128 = 20,
    DOTPROD = 21,
    F32MM = 22,
    F64MM = 23,
    FLAGM = 24,
    FULLFP16 = 25,
    FP16FML = 26,
    HBC = 27,
    I8MM = 28,
    ITE = 29,
    LS64 = 30,
    LSE = 31,
    LSE128 = 32,
    MTE = 33,
    MOPS = 34,
    PAUTH = 35,
    PREDRES = 36,
    SPECRES2 = 37,
    SPE = 38,
    RAS = 39,
    RASV2 = 40,
    RCPC = 41,
    RCPC3 = 42,
    RDM = 43,
    RAND = 44,
    SB = 45,
    SHA2 = 46,
    SHA3 = 47,
    SM4 = 48,
    SSBS = 49,
    THE = 50,
    TME = 51,
    GCS = 52,
    Unknown = 2147483647,
};
impl Feature {
    func name(self):Str {
        match self do {
            Feature.SVE => {
                Str("sve")
            },
            Feature.SVE2 => {
                Str("sve2")
            },
            Feature.SVE2p1 => {
                Str("sve2p1")
            },
            Feature.SME => {
                Str("sme")
            },
            Feature.SME2 => {
                Str("sme2")
            },
            Feature.SVE2AES => {
                Str("sve2-aes")
            },
            Feature.SVE2BitPerm => {
                Str("sve2-bitperm")
            },
            Feature.SVE2SHA3 => {
                Str("sve2-sha3")
            },
            Feature.SVE2SM4 => {
                Str("sve2-sm4")
            },
            Feature.SME2p1 => {
                Str("sme2p1")
            },
            Feature.SMEF16F16 => {
                Str("sme-f16f16")
            },
            Feature.SMEF64F64 => {
                Str("sme-f64f64")
            },
            Feature.SMEI16I64 => {
                Str("sme-i16i64")
            },
            Feature.AES => {
                Str("aes")
            },
            Feature.B16B16 => {
                Str("b16b16")
            },
            Feature.BF16 => {
                Str("bf16")
            },
            Feature.BRBE => {
                Str("brbe")
            },
            Feature.CRC => {
                Str("crc")
            },
            Feature.CRYPTO => {
                Str("crypto")
            },
            Feature.CSSC => {
                Str("cssc")
            },
            Feature.D128 => {
                Str("d128")
            },
            Feature.DOTPROD => {
                Str("dotprod")
            },
            Feature.F32MM => {
                Str("f32mm")
            },
            Feature.F64MM => {
                Str("f64mm")
            },
            Feature.FLAGM => {
                Str("flagm")
            },
            Feature.FULLFP16 => {
                Str("fullfp16")
            },
            Feature.FP16FML => {
                Str("fp16fml")
            },
            Feature.HBC => {
                Str("hbc")
            },
            Feature.I8MM => {
                Str("i8mm")
            },
            Feature.ITE => {
                Str("ite")
            },
            Feature.LS64 => {
                Str("ls64")
            },
            Feature.LSE => {
                Str("lse")
            },
            Feature.LSE128 => {
                Str("lse128")
            },
            Feature.MTE => {
                Str("mte")
            },
            Feature.MOPS => {
                Str("mops")
            },
            Feature.PAUTH => {
                Str("pauth")
            },
            Feature.PREDRES => {
                Str("predres")
            },
            Feature.SPECRES2 => {
                Str("specres2")
            },
            Feature.SPE => {
                Str("spe")
            },
            Feature.RAS => {
                Str("ras")
            },
            Feature.RASV2 => {
                Str("rasv2")
            },
            Feature.RCPC => {
                Str("rcpc")
            },
            Feature.RCPC3 => {
                Str("rcpc3")
            },
            Feature.RDM => {
                Str("rdm")
            },
            Feature.RAND => {
                Str("rand")
            },
            Feature.SB => {
                Str("sb")
            },
            Feature.SHA2 => {
                Str("sha2")
            },
            Feature.SHA3 => {
                Str("sha3")
            },
            Feature.SM4 => {
                Str("sm4")
            },
            Feature.SSBS => {
                Str("ssbs")
            },
            Feature.THE => {
                Str("the")
            },
            Feature.TME => {
                Str("tme")
            },
            Feature.GCS => {
                Str("gcs")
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
            Feature.SVE
        },
        1u => {
            Feature.SVE2
        },
        2u => {
            Feature.SVE2p1
        },
        3u => {
            Feature.SME
        },
        4u => {
            Feature.SME2
        },
        5u => {
            Feature.SVE2AES
        },
        6u => {
            Feature.SVE2BitPerm
        },
        7u => {
            Feature.SVE2SHA3
        },
        8u => {
            Feature.SVE2SM4
        },
        9u => {
            Feature.SME2p1
        },
        10u => {
            Feature.SMEF16F16
        },
        11u => {
            Feature.SMEF64F64
        },
        12u => {
            Feature.SMEI16I64
        },
        13u => {
            Feature.AES
        },
        14u => {
            Feature.B16B16
        },
        15u => {
            Feature.BF16
        },
        16u => {
            Feature.BRBE
        },
        17u => {
            Feature.CRC
        },
        18u => {
            Feature.CRYPTO
        },
        19u => {
            Feature.CSSC
        },
        20u => {
            Feature.D128
        },
        21u => {
            Feature.DOTPROD
        },
        22u => {
            Feature.F32MM
        },
        23u => {
            Feature.F64MM
        },
        24u => {
            Feature.FLAGM
        },
        25u => {
            Feature.FULLFP16
        },
        26u => {
            Feature.FP16FML
        },
        27u => {
            Feature.HBC
        },
        28u => {
            Feature.I8MM
        },
        29u => {
            Feature.ITE
        },
        30u => {
            Feature.LS64
        },
        31u => {
            Feature.LSE
        },
        32u => {
            Feature.LSE128
        },
        33u => {
            Feature.MTE
        },
        34u => {
            Feature.MOPS
        },
        35u => {
            Feature.PAUTH
        },
        36u => {
            Feature.PREDRES
        },
        37u => {
            Feature.SPECRES2
        },
        38u => {
            Feature.SPE
        },
        39u => {
            Feature.RAS
        },
        40u => {
            Feature.RASV2
        },
        41u => {
            Feature.RCPC
        },
        42u => {
            Feature.RCPC3
        },
        43u => {
            Feature.RDM
        },
        44u => {
            Feature.RAND
        },
        45u => {
            Feature.SB
        },
        46u => {
            Feature.SHA2
        },
        47u => {
            Feature.SHA3
        },
        48u => {
            Feature.SM4
        },
        49u => {
            Feature.SSBS
        },
        50u => {
            Feature.THE
        },
        51u => {
            Feature.TME
        },
        52u => {
            Feature.GCS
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
    if text == "sve"[..] then {
        return Feature.SVE;
    };
    if text == "sve2"[..] then {
        return Feature.SVE2;
    };
    if text == "sve2p1"[..] then {
        return Feature.SVE2p1;
    };
    if text == "sme"[..] then {
        return Feature.SME;
    };
    if text == "sme2"[..] then {
        return Feature.SME2;
    };
    if text == "sve2-aes"[..] then {
        return Feature.SVE2AES;
    };
    if text == "sve2-bitperm"[..] then {
        return Feature.SVE2BitPerm;
    };
    if text == "sve2-sha3"[..] then {
        return Feature.SVE2SHA3;
    };
    if text == "sve2-sm4"[..] then {
        return Feature.SVE2SM4;
    };
    if text == "sme2p1"[..] then {
        return Feature.SME2p1;
    };
    if text == "sme-f16f16"[..] then {
        return Feature.SMEF16F16;
    };
    if text == "sme-f64f64"[..] then {
        return Feature.SMEF64F64;
    };
    if text == "sme-i16i64"[..] then {
        return Feature.SMEI16I64;
    };
    if text == "aes"[..] then {
        return Feature.AES;
    };
    if text == "b16b16"[..] then {
        return Feature.B16B16;
    };
    if text == "bf16"[..] then {
        return Feature.BF16;
    };
    if text == "brbe"[..] then {
        return Feature.BRBE;
    };
    if text == "crc"[..] then {
        return Feature.CRC;
    };
    if text == "crypto"[..] then {
        return Feature.CRYPTO;
    };
    if text == "cssc"[..] then {
        return Feature.CSSC;
    };
    if text == "d128"[..] then {
        return Feature.D128;
    };
    if text == "dotprod"[..] then {
        return Feature.DOTPROD;
    };
    if text == "f32mm"[..] then {
        return Feature.F32MM;
    };
    if text == "f64mm"[..] then {
        return Feature.F64MM;
    };
    if text == "flagm"[..] then {
        return Feature.FLAGM;
    };
    if text == "fullfp16"[..] then {
        return Feature.FULLFP16;
    };
    if text == "fp16fml"[..] then {
        return Feature.FP16FML;
    };
    if text == "hbc"[..] then {
        return Feature.HBC;
    };
    if text == "i8mm"[..] then {
        return Feature.I8MM;
    };
    if text == "ite"[..] then {
        return Feature.ITE;
    };
    if text == "ls64"[..] then {
        return Feature.LS64;
    };
    if text == "lse"[..] then {
        return Feature.LSE;
    };
    if text == "lse128"[..] then {
        return Feature.LSE128;
    };
    if text == "mte"[..] then {
        return Feature.MTE;
    };
    if text == "mops"[..] then {
        return Feature.MOPS;
    };
    if text == "pauth"[..] then {
        return Feature.PAUTH;
    };
    if text == "predres"[..] then {
        return Feature.PREDRES;
    };
    if text == "specres2"[..] then {
        return Feature.SPECRES2;
    };
    if text == "spe"[..] then {
        return Feature.SPE;
    };
    if text == "ras"[..] then {
        return Feature.RAS;
    };
    if text == "rasv2"[..] then {
        return Feature.RASV2;
    };
    if text == "rcpc"[..] then {
        return Feature.RCPC;
    };
    if text == "rcpc3"[..] then {
        return Feature.RCPC3;
    };
    if text == "rdm"[..] then {
        return Feature.RDM;
    };
    if text == "rand"[..] then {
        return Feature.RAND;
    };
    if text == "sb"[..] then {
        return Feature.SB;
    };
    if text == "sha2"[..] then {
        return Feature.SHA2;
    };
    if text == "sha3"[..] then {
        return Feature.SHA3;
    };
    if text == "sm4"[..] then {
        return Feature.SM4;
    };
    if text == "ssbs"[..] then {
        return Feature.SSBS;
    };
    if text == "the"[..] then {
        return Feature.THE;
    };
    if text == "tme"[..] then {
        return Feature.TME;
    };
    if text == "gcs"[..] then {
        return Feature.GCS;
    };
    if text == "fp16"[..] then {
        return Feature.FULLFP16;
    };
    if text == "memtag"[..] then {
        return Feature.MTE;
    };
    if text == "predres2"[..] then {
        return Feature.SPECRES2;
    };
    if text == "profile"[..] then {
        return Feature.SPE;
    };
    if text == "rng"[..] then {
        return Feature.RAND;
    };
    Feature.Unknown
};
@repr(USize) enum Profile {
    Baseline = 0,
    V8_x2E_1A = 1,
    V8_x2E_2A = 2,
    V8_x2E_3A = 3,
    V8_x2E_4A = 4,
    V8_x2E_5A = 5,
    V8_x2E_6A = 6,
    V8_x2E_7A = 7,
    V8_x2E_8A = 8,
    V8_x2E_9A = 9,
    V9A = 10,
    V9_x2E_1A = 11,
    V9_x2E_2A = 12,
    V9_x2E_3A = 13,
    V9_x2E_4A = 14,
    V8R = 15,
    Unknown = 2147483647,
};
impl Profile {
    func name(self):Str {
        match self do {
            Profile.Baseline => {
                Str("aarch64")
            },
            Profile.V8_x2E_1A => {
                Str("armv8.1-a")
            },
            Profile.V8_x2E_2A => {
                Str("armv8.2-a")
            },
            Profile.V8_x2E_3A => {
                Str("armv8.3-a")
            },
            Profile.V8_x2E_4A => {
                Str("armv8.4-a")
            },
            Profile.V8_x2E_5A => {
                Str("armv8.5-a")
            },
            Profile.V8_x2E_6A => {
                Str("armv8.6-a")
            },
            Profile.V8_x2E_7A => {
                Str("armv8.7-a")
            },
            Profile.V8_x2E_8A => {
                Str("armv8.8-a")
            },
            Profile.V8_x2E_9A => {
                Str("armv8.9-a")
            },
            Profile.V9A => {
                Str("armv9-a")
            },
            Profile.V9_x2E_1A => {
                Str("armv9.1-a")
            },
            Profile.V9_x2E_2A => {
                Str("armv9.2-a")
            },
            Profile.V9_x2E_3A => {
                Str("armv9.3-a")
            },
            Profile.V9_x2E_4A => {
                Str("armv9.4-a")
            },
            Profile.V8R => {
                Str("armv8-r")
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
            Profile.Baseline
        },
        1u => {
            Profile.V8_x2E_1A
        },
        2u => {
            Profile.V8_x2E_2A
        },
        3u => {
            Profile.V8_x2E_3A
        },
        4u => {
            Profile.V8_x2E_4A
        },
        5u => {
            Profile.V8_x2E_5A
        },
        6u => {
            Profile.V8_x2E_6A
        },
        7u => {
            Profile.V8_x2E_7A
        },
        8u => {
            Profile.V8_x2E_8A
        },
        9u => {
            Profile.V8_x2E_9A
        },
        10u => {
            Profile.V9A
        },
        11u => {
            Profile.V9_x2E_1A
        },
        12u => {
            Profile.V9_x2E_2A
        },
        13u => {
            Profile.V9_x2E_3A
        },
        14u => {
            Profile.V9_x2E_4A
        },
        15u => {
            Profile.V8R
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
    if text == "aarch64"[..] then {
        return Profile.Baseline;
    };
    if text == "armv8.1-a"[..] then {
        return Profile.V8_x2E_1A;
    };
    if text == "armv8.2-a"[..] then {
        return Profile.V8_x2E_2A;
    };
    if text == "armv8.3-a"[..] then {
        return Profile.V8_x2E_3A;
    };
    if text == "armv8.4-a"[..] then {
        return Profile.V8_x2E_4A;
    };
    if text == "armv8.5-a"[..] then {
        return Profile.V8_x2E_5A;
    };
    if text == "armv8.6-a"[..] then {
        return Profile.V8_x2E_6A;
    };
    if text == "armv8.7-a"[..] then {
        return Profile.V8_x2E_7A;
    };
    if text == "armv8.8-a"[..] then {
        return Profile.V8_x2E_8A;
    };
    if text == "armv8.9-a"[..] then {
        return Profile.V8_x2E_9A;
    };
    if text == "armv9-a"[..] then {
        return Profile.V9A;
    };
    if text == "armv9.1-a"[..] then {
        return Profile.V9_x2E_1A;
    };
    if text == "armv9.2-a"[..] then {
        return Profile.V9_x2E_2A;
    };
    if text == "armv9.3-a"[..] then {
        return Profile.V9_x2E_3A;
    };
    if text == "armv9.4-a"[..] then {
        return Profile.V9_x2E_4A;
    };
    if text == "armv8-r"[..] then {
        return Profile.V8R;
    };
    Profile.Unknown
};
class Active {
    flags:Dsa[UByte],
};
impl Active {
    func has(self, feature:Feature):Bool {
        match feature do {
            Feature.SVE => {
                self.flags[152u] != 0ub
            },
            Feature.SVE2 => {
                self.flags[153u] != 0ub
            },
            Feature.SVE2p1 => {
                self.flags[158u] != 0ub
            },
            Feature.SME => {
                self.flags[142u] != 0ub
            },
            Feature.SME2 => {
                self.flags[143u] != 0ub
            },
            Feature.SVE2AES => {
                self.flags[154u] != 0ub
            },
            Feature.SVE2BitPerm => {
                self.flags[155u] != 0ub
            },
            Feature.SVE2SHA3 => {
                self.flags[156u] != 0ub
            },
            Feature.SVE2SM4 => {
                self.flags[157u] != 0ub
            },
            Feature.SME2p1 => {
                self.flags[144u] != 0ub
            },
            Feature.SMEF16F16 => {
                self.flags[145u] != 0ub
            },
            Feature.SMEF64F64 => {
                self.flags[146u] != 0ub
            },
            Feature.SMEI16I64 => {
                self.flags[147u] != 0ub
            },
            Feature.AES => {
                self.flags[1u] != 0ub
            },
            Feature.B16B16 => {
                self.flags[12u] != 0ub
            },
            Feature.BF16 => {
                self.flags[13u] != 0ub
            },
            Feature.BRBE => {
                self.flags[14u] != 0ub
            },
            Feature.CRC => {
                self.flags[22u] != 0ub
            },
            Feature.CRYPTO => {
                self.flags[36u] != 0ub
            },
            Feature.CSSC => {
                self.flags[23u] != 0ub
            },
            Feature.D128 => {
                self.flags[38u] != 0ub
            },
            Feature.DOTPROD => {
                self.flags[41u] != 0ub
            },
            Feature.F32MM => {
                self.flags[84u] != 0ub
            },
            Feature.F64MM => {
                self.flags[85u] != 0ub
            },
            Feature.FLAGM => {
                self.flags[55u] != 0ub
            },
            Feature.FULLFP16 => {
                self.flags[57u] != 0ub
            },
            Feature.FP16FML => {
                self.flags[50u] != 0ub
            },
            Feature.HBC => {
                self.flags[67u] != 0ub
            },
            Feature.I8MM => {
                self.flags[86u] != 0ub
            },
            Feature.ITE => {
                self.flags[72u] != 0ub
            },
            Feature.LS64 => {
                self.flags[75u] != 0ub
            },
            Feature.LSE => {
                self.flags[76u] != 0ub
            },
            Feature.LSE128 => {
                self.flags[77u] != 0ub
            },
            Feature.MTE => {
                self.flags[83u] != 0ub
            },
            Feature.MOPS => {
                self.flags[81u] != 0ub
            },
            Feature.PAUTH => {
                self.flags[97u] != 0ub
            },
            Feature.PREDRES => {
                self.flags[101u] != 0ub
            },
            Feature.SPECRES2 => {
                self.flags[149u] != 0ub
            },
            Feature.SPE => {
                self.flags[148u] != 0ub
            },
            Feature.RAS => {
                self.flags[104u] != 0ub
            },
            Feature.RASV2 => {
                self.flags[105u] != 0ub
            },
            Feature.RCPC => {
                self.flags[106u] != 0ub
            },
            Feature.RCPC3 => {
                self.flags[107u] != 0ub
            },
            Feature.RDM => {
                self.flags[109u] != 0ub
            },
            Feature.RAND => {
                self.flags[111u] != 0ub
            },
            Feature.SB => {
                self.flags[137u] != 0ub
            },
            Feature.SHA2 => {
                self.flags[139u] != 0ub
            },
            Feature.SHA3 => {
                self.flags[140u] != 0ub
            },
            Feature.SM4 => {
                self.flags[141u] != 0ub
            },
            Feature.SSBS => {
                self.flags[151u] != 0ub
            },
            Feature.THE => {
                self.flags[164u] != 0ub
            },
            Feature.TME => {
                self.flags[166u] != 0ub
            },
            Feature.GCS => {
                self.flags[66u] != 0ub
            },
            Feature.Unknown => {
                false
            },
        }
    };
    func legacy_bits(self):Dsa[UByte] {
        let bits = Dsa[UByte; 248u];
        bits[0u] = self.flags[1u];
        bits[1u] = self.flags[2u];
        bits[2u] = self.flags[3u];
        bits[3u] = self.flags[4u];
        bits[4u] = self.flags[5u];
        bits[5u] = self.flags[6u];
        bits[6u] = self.flags[7u];
        bits[7u] = self.flags[8u];
        bits[8u] = self.flags[9u];
        bits[9u] = self.flags[10u];
        bits[10u] = self.flags[11u];
        bits[11u] = self.flags[12u];
        bits[12u] = self.flags[13u];
        bits[13u] = self.flags[14u];
        bits[14u] = self.flags[15u];
        bits[15u] = self.flags[16u];
        bits[16u] = self.flags[17u];
        bits[17u] = self.flags[18u];
        bits[18u] = self.flags[19u];
        bits[19u] = self.flags[20u];
        bits[20u] = self.flags[21u];
        bits[21u] = self.flags[22u];
        bits[22u] = self.flags[23u];
        bits[23u] = self.flags[24u];
        bits[24u] = self.flags[32u];
        bits[25u] = self.flags[33u];
        bits[26u] = self.flags[25u];
        bits[27u] = self.flags[26u];
        bits[28u] = self.flags[27u];
        bits[29u] = self.flags[28u];
        bits[30u] = self.flags[29u];
        bits[31u] = self.flags[30u];
        bits[32u] = self.flags[31u];
        bits[33u] = self.flags[34u];
        bits[34u] = self.flags[35u];
        bits[35u] = self.flags[36u];
        bits[36u] = self.flags[37u];
        bits[37u] = self.flags[38u];
        bits[38u] = self.flags[39u];
        bits[39u] = self.flags[40u];
        bits[40u] = self.flags[41u];
        bits[41u] = self.flags[42u];
        bits[42u] = self.flags[43u];
        bits[43u] = self.flags[44u];
        bits[44u] = self.flags[45u];
        bits[45u] = self.flags[46u];
        bits[46u] = self.flags[47u];
        bits[47u] = self.flags[48u];
        bits[48u] = self.flags[49u];
        bits[49u] = self.flags[50u];
        bits[50u] = self.flags[51u];
        bits[51u] = self.flags[52u];
        bits[52u] = self.flags[53u];
        bits[53u] = self.flags[54u];
        bits[54u] = self.flags[55u];
        bits[55u] = self.flags[56u];
        bits[56u] = self.flags[57u];
        bits[57u] = self.flags[58u];
        bits[58u] = self.flags[59u];
        bits[59u] = self.flags[60u];
        bits[60u] = self.flags[61u];
        bits[61u] = self.flags[62u];
        bits[62u] = self.flags[63u];
        bits[63u] = self.flags[64u];
        bits[64u] = self.flags[65u];
        bits[65u] = self.flags[66u];
        bits[66u] = self.flags[67u];
        bits[67u] = self.flags[68u];
        bits[68u] = self.flags[69u];
        bits[69u] = self.flags[70u];
        bits[70u] = self.flags[71u];
        bits[71u] = self.flags[72u];
        bits[72u] = self.flags[73u];
        bits[73u] = self.flags[74u];
        bits[74u] = self.flags[75u];
        bits[75u] = self.flags[76u];
        bits[76u] = self.flags[78u];
        bits[77u] = self.flags[77u];
        bits[78u] = self.flags[79u];
        bits[79u] = self.flags[80u];
        bits[80u] = self.flags[81u];
        bits[81u] = self.flags[82u];
        bits[82u] = self.flags[83u];
        bits[83u] = self.flags[84u];
        bits[84u] = self.flags[85u];
        bits[85u] = self.flags[86u];
        bits[86u] = self.flags[87u];
        bits[87u] = self.flags[88u];
        bits[88u] = self.flags[89u];
        bits[89u] = self.flags[90u];
        bits[90u] = self.flags[91u];
        bits[91u] = self.flags[92u];
        bits[92u] = self.flags[93u];
        bits[93u] = self.flags[94u];
        bits[94u] = self.flags[95u];
        bits[95u] = self.flags[96u];
        bits[96u] = self.flags[97u];
        bits[97u] = self.flags[98u];
        bits[98u] = self.flags[99u];
        bits[99u] = self.flags[100u];
        bits[100u] = self.flags[101u];
        bits[101u] = self.flags[102u];
        bits[102u] = self.flags[103u];
        bits[103u] = self.flags[104u];
        bits[104u] = self.flags[105u];
        bits[105u] = self.flags[106u];
        bits[106u] = self.flags[107u];
        bits[107u] = self.flags[108u];
        bits[108u] = self.flags[109u];
        bits[109u] = self.flags[110u];
        bits[110u] = self.flags[111u];
        bits[111u] = self.flags[112u];
        bits[112u] = self.flags[120u];
        bits[113u] = self.flags[130u];
        bits[114u] = self.flags[132u];
        bits[115u] = self.flags[133u];
        bits[116u] = self.flags[134u];
        bits[117u] = self.flags[135u];
        bits[118u] = self.flags[136u];
        bits[119u] = self.flags[113u];
        bits[120u] = self.flags[114u];
        bits[121u] = self.flags[115u];
        bits[122u] = self.flags[116u];
        bits[123u] = self.flags[117u];
        bits[124u] = self.flags[118u];
        bits[125u] = self.flags[119u];
        bits[126u] = self.flags[121u];
        bits[127u] = self.flags[122u];
        bits[128u] = self.flags[123u];
        bits[129u] = self.flags[124u];
        bits[130u] = self.flags[125u];
        bits[131u] = self.flags[126u];
        bits[132u] = self.flags[127u];
        bits[133u] = self.flags[128u];
        bits[134u] = self.flags[129u];
        bits[135u] = self.flags[131u];
        bits[136u] = self.flags[137u];
        bits[137u] = self.flags[138u];
        bits[138u] = self.flags[139u];
        bits[139u] = self.flags[140u];
        bits[140u] = self.flags[141u];
        bits[141u] = self.flags[142u];
        bits[142u] = self.flags[143u];
        bits[143u] = self.flags[144u];
        bits[144u] = self.flags[145u];
        bits[145u] = self.flags[146u];
        bits[146u] = self.flags[147u];
        bits[147u] = self.flags[148u];
        bits[148u] = self.flags[149u];
        bits[149u] = self.flags[150u];
        bits[150u] = self.flags[151u];
        bits[151u] = self.flags[152u];
        bits[152u] = self.flags[153u];
        bits[153u] = self.flags[154u];
        bits[154u] = self.flags[155u];
        bits[155u] = self.flags[156u];
        bits[156u] = self.flags[157u];
        bits[157u] = self.flags[158u];
        bits[158u] = self.flags[159u];
        bits[159u] = self.flags[160u];
        bits[160u] = self.flags[161u];
        bits[161u] = self.flags[162u];
        bits[162u] = self.flags[163u];
        bits[163u] = self.flags[164u];
        bits[164u] = self.flags[165u];
        bits[165u] = self.flags[166u];
        bits[166u] = self.flags[167u];
        bits[167u] = self.flags[168u];
        bits[168u] = self.flags[169u];
        bits[169u] = self.flags[170u];
        bits[170u] = self.flags[171u];
        bits[171u] = self.flags[172u];
        bits[172u] = self.flags[173u];
        bits[173u] = self.flags[174u];
        bits[174u] = self.flags[175u];
        bits[175u] = self.flags[176u];
        bits[176u] = self.flags[177u];
        bits[177u] = self.flags[178u];
        bits[178u] = self.flags[179u];
        bits[179u] = self.flags[180u];
        bits[180u] = self.flags[181u];
        bits[181u] = self.flags[182u];
        bits[182u] = self.flags[183u];
        bits[183u] = self.flags[184u];
        bits[184u] = self.flags[185u];
        bits[185u] = self.flags[186u];
        bits[186u] = self.flags[187u];
        bits[187u] = self.flags[188u];
        bits[188u] = self.flags[189u];
        bits[189u] = self.flags[190u];
        bits[190u] = self.flags[191u];
        bits[191u] = self.flags[192u];
        bits[192u] = self.flags[193u];
        bits[193u] = self.flags[194u];
        bits[194u] = self.flags[195u];
        bits[195u] = self.flags[196u];
        bits[196u] = self.flags[197u];
        bits[197u] = self.flags[198u];
        bits[198u] = self.flags[199u];
        bits[199u] = self.flags[201u];
        bits[200u] = self.flags[202u];
        bits[201u] = self.flags[203u];
        bits[202u] = self.flags[204u];
        bits[203u] = self.flags[205u];
        bits[204u] = self.flags[208u];
        bits[205u] = self.flags[209u];
        bits[206u] = self.flags[210u];
        bits[207u] = self.flags[211u];
        bits[208u] = self.flags[212u];
        bits[209u] = self.flags[213u];
        bits[210u] = self.flags[214u];
        bits[211u] = self.flags[200u];
        bits[212u] = self.flags[206u];
        bits[213u] = self.flags[207u];
        bits[214u] = self.flags[215u];
        bits[215u] = self.flags[216u];
        bits[216u] = self.flags[224u];
        bits[217u] = self.flags[217u];
        bits[218u] = self.flags[218u];
        bits[219u] = self.flags[219u];
        bits[220u] = self.flags[220u];
        bits[221u] = self.flags[221u];
        bits[222u] = self.flags[222u];
        bits[223u] = self.flags[223u];
        bits[224u] = self.flags[225u];
        bits[225u] = self.flags[226u];
        bits[226u] = self.flags[227u];
        bits[227u] = self.flags[228u];
        bits[228u] = self.flags[229u];
        bits[229u] = self.flags[230u];
        bits[230u] = self.flags[231u];
        bits[231u] = self.flags[232u];
        bits[232u] = self.flags[233u];
        bits[233u] = self.flags[234u];
        bits[234u] = self.flags[235u];
        bits[235u] = self.flags[236u];
        bits[236u] = self.flags[237u];
        bits[237u] = self.flags[238u];
        bits[238u] = self.flags[239u];
        bits[239u] = self.flags[240u];
        bits[240u] = self.flags[241u];
        bits[241u] = self.flags[242u];
        bits[242u] = self.flags[243u];
        bits[243u] = self.flags[244u];
        bits[244u] = self.flags[245u];
        bits[245u] = self.flags[246u];
        bits[246u] = self.flags[247u];
        bits
    };
};
func enable(flags:Dsa[UByte], feature:Feature) {
    match feature do {
        Feature.SVE => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.SVE2 => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SVE2p1 => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[158u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SME => {
            flags[13u] = 1ub;
            flags[142u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SME2 => {
            flags[13u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SVE2AES => {
            flags[1u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[87u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[154u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SVE2BitPerm => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[155u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SVE2SHA3 => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[87u] = 1ub;
            flags[139u] = 1ub;
            flags[140u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[156u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SVE2SM4 => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[87u] = 1ub;
            flags[141u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[157u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SME2p1 => {
            flags[13u] = 1ub;
            flags[142u] = 1ub;
            flags[143u] = 1ub;
            flags[144u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SMEF16F16 => {
            flags[145u] = 1ub;
        },
        Feature.SMEF64F64 => {
            flags[13u] = 1ub;
            flags[142u] = 1ub;
            flags[146u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.SMEI16I64 => {
            flags[13u] = 1ub;
            flags[142u] = 1ub;
            flags[147u] = 1ub;
            flags[175u] = 1ub;
        },
        Feature.AES => {
            flags[1u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
        },
        Feature.B16B16 => {
            flags[12u] = 1ub;
        },
        Feature.BF16 => {
            flags[13u] = 1ub;
        },
        Feature.BRBE => {
            flags[14u] = 1ub;
        },
        Feature.CRC => {
            flags[22u] = 1ub;
        },
        Feature.CRYPTO => {
            flags[1u] = 1ub;
            flags[36u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[139u] = 1ub;
        },
        Feature.CSSC => {
            flags[23u] = 1ub;
        },
        Feature.D128 => {
            flags[38u] = 1ub;
            flags[76u] = 1ub;
            flags[77u] = 1ub;
        },
        Feature.DOTPROD => {
            flags[41u] = 1ub;
        },
        Feature.F32MM => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[84u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.F64MM => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[85u] = 1ub;
            flags[152u] = 1ub;
        },
        Feature.FLAGM => {
            flags[55u] = 1ub;
        },
        Feature.FULLFP16 => {
            flags[51u] = 1ub;
            flags[57u] = 1ub;
        },
        Feature.FP16FML => {
            flags[50u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
        },
        Feature.HBC => {
            flags[67u] = 1ub;
        },
        Feature.I8MM => {
            flags[86u] = 1ub;
        },
        Feature.ITE => {
            flags[44u] = 1ub;
            flags[72u] = 1ub;
            flags[168u] = 1ub;
        },
        Feature.LS64 => {
            flags[75u] = 1ub;
        },
        Feature.LSE => {
            flags[76u] = 1ub;
        },
        Feature.LSE128 => {
            flags[76u] = 1ub;
            flags[77u] = 1ub;
        },
        Feature.MTE => {
            flags[83u] = 1ub;
        },
        Feature.MOPS => {
            flags[81u] = 1ub;
        },
        Feature.PAUTH => {
            flags[97u] = 1ub;
        },
        Feature.PREDRES => {
            flags[101u] = 1ub;
        },
        Feature.SPECRES2 => {
            flags[101u] = 1ub;
            flags[149u] = 1ub;
        },
        Feature.SPE => {
            flags[148u] = 1ub;
        },
        Feature.RAS => {
            flags[104u] = 1ub;
        },
        Feature.RASV2 => {
            flags[104u] = 1ub;
            flags[105u] = 1ub;
        },
        Feature.RCPC => {
            flags[106u] = 1ub;
        },
        Feature.RCPC3 => {
            flags[106u] = 1ub;
            flags[107u] = 1ub;
            flags[108u] = 1ub;
        },
        Feature.RDM => {
            flags[109u] = 1ub;
        },
        Feature.RAND => {
            flags[111u] = 1ub;
        },
        Feature.SB => {
            flags[137u] = 1ub;
        },
        Feature.SHA2 => {
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[139u] = 1ub;
        },
        Feature.SHA3 => {
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[139u] = 1ub;
            flags[140u] = 1ub;
        },
        Feature.SM4 => {
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[141u] = 1ub;
        },
        Feature.SSBS => {
            flags[151u] = 1ub;
        },
        Feature.THE => {
            flags[164u] = 1ub;
        },
        Feature.TME => {
            flags[166u] = 1ub;
        },
        Feature.GCS => {
            flags[19u] = 1ub;
            flags[66u] = 1ub;
        },
        Feature.Unknown => {
        },
    }
};
func initialize(selected:Dsa[Feature], profile:Profile, all_features:Bool):Active {
    let flags = Dsa[UByte; 248u];
    match profile do {
        Profile.Baseline => {
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[183u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
        },
        Profile.V8_x2E_1A => {
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[95u] = 1ub;
            flags[109u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[22u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_2A => {
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[109u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[22u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_3A => {
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[35u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[87u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[22u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_4A => {
            flags[2u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[55u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[82u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[138u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_5A => {
            flags[2u] = 1ub;
            flags[6u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[55u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[82u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_6A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_7A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[76u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_8A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[67u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[81u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[192u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[67u] = 1ub;
            flags[76u] = 1ub;
            flags[81u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
        },
        Profile.V8_x2E_9A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[19u] = 1ub;
            flags[20u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[23u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[67u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[81u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[98u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[105u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[149u] = 1ub;
            flags[151u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[192u] = 1ub;
            flags[193u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[23u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[67u] = 1ub;
            flags[76u] = 1ub;
            flags[81u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[104u] = 1ub;
            flags[105u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[101u] = 1ub;
            flags[149u] = 1ub;
        },
        Profile.V9A => {
            flags[2u] = 1ub;
            flags[6u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[55u] = 1ub;
            flags[57u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[82u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[110u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[194u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[76u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V9_x2E_1A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[57u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[110u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[194u] = 1ub;
            flags[195u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[76u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V9_x2E_2A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[57u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[110u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[194u] = 1ub;
            flags[195u] = 1ub;
            flags[196u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[76u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V9_x2E_3A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[57u] = 1ub;
            flags[67u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[81u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[110u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[192u] = 1ub;
            flags[194u] = 1ub;
            flags[195u] = 1ub;
            flags[196u] = 1ub;
            flags[197u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[67u] = 1ub;
            flags[76u] = 1ub;
            flags[81u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V9_x2E_4A => {
            flags[2u] = 1ub;
            flags[3u] = 1ub;
            flags[6u] = 1ub;
            flags[13u] = 1ub;
            flags[16u] = 1ub;
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[19u] = 1ub;
            flags[20u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[23u] = 1ub;
            flags[24u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[42u] = 1ub;
            flags[43u] = 1ub;
            flags[46u] = 1ub;
            flags[51u] = 1ub;
            flags[52u] = 1ub;
            flags[53u] = 1ub;
            flags[55u] = 1ub;
            flags[57u] = 1ub;
            flags[67u] = 1ub;
            flags[68u] = 1ub;
            flags[73u] = 1ub;
            flags[74u] = 1ub;
            flags[76u] = 1ub;
            flags[78u] = 1ub;
            flags[80u] = 1ub;
            flags[81u] = 1ub;
            flags[82u] = 1ub;
            flags[86u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[98u] = 1ub;
            flags[101u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[105u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[110u] = 1ub;
            flags[137u] = 1ub;
            flags[138u] = 1ub;
            flags[149u] = 1ub;
            flags[151u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[175u] = 1ub;
            flags[176u] = 1ub;
            flags[177u] = 1ub;
            flags[178u] = 1ub;
            flags[183u] = 1ub;
            flags[185u] = 1ub;
            flags[186u] = 1ub;
            flags[187u] = 1ub;
            flags[188u] = 1ub;
            flags[189u] = 1ub;
            flags[190u] = 1ub;
            flags[191u] = 1ub;
            flags[192u] = 1ub;
            flags[193u] = 1ub;
            flags[194u] = 1ub;
            flags[195u] = 1ub;
            flags[196u] = 1ub;
            flags[197u] = 1ub;
            flags[198u] = 1ub;
            flags[13u] = 1ub;
            flags[22u] = 1ub;
            flags[23u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[67u] = 1ub;
            flags[76u] = 1ub;
            flags[81u] = 1ub;
            flags[86u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[104u] = 1ub;
            flags[105u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[101u] = 1ub;
            flags[149u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[152u] = 1ub;
            flags[153u] = 1ub;
            flags[175u] = 1ub;
        },
        Profile.V8R => {
            flags[17u] = 1ub;
            flags[18u] = 1ub;
            flags[21u] = 1ub;
            flags[22u] = 1ub;
            flags[35u] = 1ub;
            flags[39u] = 1ub;
            flags[41u] = 1ub;
            flags[51u] = 1ub;
            flags[55u] = 1ub;
            flags[73u] = 1ub;
            flags[76u] = 1ub;
            flags[87u] = 1ub;
            flags[95u] = 1ub;
            flags[96u] = 1ub;
            flags[97u] = 1ub;
            flags[103u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[108u] = 1ub;
            flags[109u] = 1ub;
            flags[138u] = 1ub;
            flags[162u] = 1ub;
            flags[165u] = 1ub;
            flags[167u] = 1ub;
            flags[184u] = 1ub;
            flags[22u] = 1ub;
            flags[41u] = 1ub;
            flags[44u] = 1ub;
            flags[168u] = 1ub;
            flags[50u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[51u] = 1ub;
            flags[51u] = 1ub;
            flags[57u] = 1ub;
            flags[51u] = 1ub;
            flags[87u] = 1ub;
            flags[104u] = 1ub;
            flags[106u] = 1ub;
            flags[109u] = 1ub;
            flags[137u] = 1ub;
            flags[151u] = 1ub;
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
        enable(flags, Feature.SVE);
        enable(flags, Feature.SVE2);
        enable(flags, Feature.SVE2p1);
        enable(flags, Feature.SME);
        enable(flags, Feature.SME2);
        enable(flags, Feature.SVE2AES);
        enable(flags, Feature.SVE2BitPerm);
        enable(flags, Feature.SVE2SHA3);
        enable(flags, Feature.SVE2SM4);
        enable(flags, Feature.SME2p1);
        enable(flags, Feature.SMEF16F16);
        enable(flags, Feature.SMEF64F64);
        enable(flags, Feature.SMEI16I64);
        enable(flags, Feature.AES);
        enable(flags, Feature.B16B16);
        enable(flags, Feature.BF16);
        enable(flags, Feature.BRBE);
        enable(flags, Feature.CRC);
        enable(flags, Feature.CRYPTO);
        enable(flags, Feature.CSSC);
        enable(flags, Feature.D128);
        enable(flags, Feature.DOTPROD);
        enable(flags, Feature.F32MM);
        enable(flags, Feature.F64MM);
        enable(flags, Feature.FLAGM);
        enable(flags, Feature.FULLFP16);
        enable(flags, Feature.FP16FML);
        enable(flags, Feature.HBC);
        enable(flags, Feature.I8MM);
        enable(flags, Feature.ITE);
        enable(flags, Feature.LS64);
        enable(flags, Feature.LSE);
        enable(flags, Feature.LSE128);
        enable(flags, Feature.MTE);
        enable(flags, Feature.MOPS);
        enable(flags, Feature.PAUTH);
        enable(flags, Feature.PREDRES);
        enable(flags, Feature.SPECRES2);
        enable(flags, Feature.SPE);
        enable(flags, Feature.RAS);
        enable(flags, Feature.RASV2);
        enable(flags, Feature.RCPC);
        enable(flags, Feature.RCPC3);
        enable(flags, Feature.RDM);
        enable(flags, Feature.RAND);
        enable(flags, Feature.SB);
        enable(flags, Feature.SHA2);
        enable(flags, Feature.SHA3);
        enable(flags, Feature.SM4);
        enable(flags, Feature.SSBS);
        enable(flags, Feature.THE);
        enable(flags, Feature.TME);
        enable(flags, Feature.GCS);
        flags[1u] = 1u as UByte;
        flags[2u] = 1u as UByte;
        flags[3u] = 1u as UByte;
        flags[5u] = 1u as UByte;
        flags[6u] = 1u as UByte;
        flags[12u] = 1u as UByte;
        flags[13u] = 1u as UByte;
        flags[14u] = 1u as UByte;
        flags[16u] = 1u as UByte;
        flags[17u] = 1u as UByte;
        flags[18u] = 1u as UByte;
        flags[19u] = 1u as UByte;
        flags[20u] = 1u as UByte;
        flags[21u] = 1u as UByte;
        flags[22u] = 1u as UByte;
        flags[23u] = 1u as UByte;
        flags[24u] = 1u as UByte;
        flags[35u] = 1u as UByte;
        flags[36u] = 1u as UByte;
        flags[38u] = 1u as UByte;
        flags[39u] = 1u as UByte;
        flags[41u] = 1u as UByte;
        flags[42u] = 1u as UByte;
        flags[43u] = 1u as UByte;
        flags[44u] = 1u as UByte;
        flags[46u] = 1u as UByte;
        flags[50u] = 1u as UByte;
        flags[51u] = 1u as UByte;
        flags[52u] = 1u as UByte;
        flags[53u] = 1u as UByte;
        flags[55u] = 1u as UByte;
        flags[57u] = 1u as UByte;
        flags[66u] = 1u as UByte;
        flags[67u] = 1u as UByte;
        flags[68u] = 1u as UByte;
        flags[72u] = 1u as UByte;
        flags[73u] = 1u as UByte;
        flags[74u] = 1u as UByte;
        flags[75u] = 1u as UByte;
        flags[76u] = 1u as UByte;
        flags[77u] = 1u as UByte;
        flags[78u] = 1u as UByte;
        flags[80u] = 1u as UByte;
        flags[81u] = 1u as UByte;
        flags[82u] = 1u as UByte;
        flags[83u] = 1u as UByte;
        flags[84u] = 1u as UByte;
        flags[85u] = 1u as UByte;
        flags[86u] = 1u as UByte;
        flags[87u] = 1u as UByte;
        flags[88u] = 1u as UByte;
        flags[89u] = 1u as UByte;
        flags[95u] = 1u as UByte;
        flags[96u] = 1u as UByte;
        flags[97u] = 1u as UByte;
        flags[98u] = 1u as UByte;
        flags[99u] = 1u as UByte;
        flags[101u] = 1u as UByte;
        flags[103u] = 1u as UByte;
        flags[104u] = 1u as UByte;
        flags[105u] = 1u as UByte;
        flags[106u] = 1u as UByte;
        flags[107u] = 1u as UByte;
        flags[108u] = 1u as UByte;
        flags[109u] = 1u as UByte;
        flags[110u] = 1u as UByte;
        flags[111u] = 1u as UByte;
        flags[137u] = 1u as UByte;
        flags[138u] = 1u as UByte;
        flags[139u] = 1u as UByte;
        flags[140u] = 1u as UByte;
        flags[141u] = 1u as UByte;
        flags[142u] = 1u as UByte;
        flags[143u] = 1u as UByte;
        flags[144u] = 1u as UByte;
        flags[145u] = 1u as UByte;
        flags[146u] = 1u as UByte;
        flags[147u] = 1u as UByte;
        flags[148u] = 1u as UByte;
        flags[149u] = 1u as UByte;
        flags[151u] = 1u as UByte;
        flags[152u] = 1u as UByte;
        flags[153u] = 1u as UByte;
        flags[154u] = 1u as UByte;
        flags[155u] = 1u as UByte;
        flags[156u] = 1u as UByte;
        flags[157u] = 1u as UByte;
        flags[158u] = 1u as UByte;
        flags[162u] = 1u as UByte;
        flags[164u] = 1u as UByte;
        flags[165u] = 1u as UByte;
        flags[166u] = 1u as UByte;
        flags[167u] = 1u as UByte;
        flags[168u] = 1u as UByte;
        flags[175u] = 1u as UByte;
        flags[176u] = 1u as UByte;
        flags[177u] = 1u as UByte;
        flags[178u] = 1u as UByte;
        flags[183u] = 1u as UByte;
        flags[185u] = 1u as UByte;
        flags[186u] = 1u as UByte;
        flags[187u] = 1u as UByte;
        flags[188u] = 1u as UByte;
        flags[189u] = 1u as UByte;
        flags[190u] = 1u as UByte;
        flags[191u] = 1u as UByte;
        flags[192u] = 1u as UByte;
        flags[193u] = 1u as UByte;
        flags[194u] = 1u as UByte;
        flags[195u] = 1u as UByte;
        flags[196u] = 1u as UByte;
        flags[197u] = 1u as UByte;
        flags[198u] = 1u as UByte;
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
