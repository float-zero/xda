# GENERATED from LLVM 17.0.6; display methods belong to enums.
@repr(USize) enum Feature {
    FeatureAES = 0,
    FeatureAM = 1,
    FeatureAMVS = 2,
    FeatureAggressiveFMA = 3,
    FeatureAll = 4,
    FeatureAltFPCmp = 5,
    FeatureAlternateSExtLoadCVTF32Pattern = 6,
    FeatureAppleA7SysReg = 7,
    FeatureArithmeticBccFusion = 8,
    FeatureArithmeticCbzFusion = 9,
    FeatureAscendStoreAddress = 10,
    FeatureB16B16 = 11,
    FeatureBF16 = 12,
    FeatureBRBE = 13,
    FeatureBalanceFPOps = 14,
    FeatureBranchTargetId = 15,
    FeatureCCIDX = 16,
    FeatureCCPP = 17,
    FeatureCHK = 18,
    FeatureCLRBHB = 19,
    FeatureCONTEXTIDREL2 = 20,
    FeatureCRC = 21,
    FeatureCSSC = 22,
    FeatureCacheDeepPersist = 23,
    FeatureCallSavedX8 = 24,
    FeatureCallSavedX9 = 25,
    FeatureCallSavedX10 = 26,
    FeatureCallSavedX11 = 27,
    FeatureCallSavedX12 = 28,
    FeatureCallSavedX13 = 29,
    FeatureCallSavedX14 = 30,
    FeatureCallSavedX15 = 31,
    FeatureCallSavedX18 = 32,
    FeatureCmpBccFusion = 33,
    FeatureComplxNum = 34,
    FeatureCrypto = 35,
    FeatureCustomCheapAsMoveHandling = 36,
    FeatureD128 = 37,
    FeatureDIT = 38,
    FeatureDisableLatencySchedHeuristic = 39,
    FeatureDotProd = 40,
    FeatureEL2VMSA = 41,
    FeatureEL3 = 42,
    FeatureETE = 43,
    FeatureEnableSelectOptimize = 44,
    FeatureEnhancedCounterVirtualization = 45,
    FeatureExperimentalZeroingPseudos = 46,
    FeatureExynosCheapAsMoveHandling = 47,
    FeatureFMV = 48,
    FeatureFP16FML = 49,
    FeatureFPARMv8 = 50,
    FeatureFRInt3264 = 51,
    FeatureFineGrainedTraps = 52,
    FeatureFixCortexA53_835769 = 53,
    FeatureFlagM = 54,
    FeatureForce32BitJumpTables = 55,
    FeatureFullFP16 = 56,
    FeatureFuseAES = 57,
    FeatureFuseAddSub2RegAndConstOne = 58,
    FeatureFuseAddress = 59,
    FeatureFuseAdrpAdd = 60,
    FeatureFuseArithmeticLogic = 61,
    FeatureFuseCCSelect = 62,
    FeatureFuseCryptoEOR = 63,
    FeatureFuseLiterals = 64,
    FeatureGCS = 65,
    FeatureHBC = 66,
    FeatureHCX = 67,
    FeatureHardenSlsBlr = 68,
    FeatureHardenSlsNoComdat = 69,
    FeatureHardenSlsRetBr = 70,
    FeatureITE = 71,
    FeatureJS = 72,
    FeatureLOR = 73,
    FeatureLS64 = 74,
    FeatureLSE = 75,
    FeatureLSE2 = 76,
    FeatureLSE128 = 77,
    FeatureLSLFast = 78,
    FeatureMEC = 79,
    FeatureMOPS = 80,
    FeatureMPAM = 81,
    FeatureMTE = 82,
    FeatureMatMulFP32 = 83,
    FeatureMatMulFP64 = 84,
    FeatureMatMulInt8 = 85,
    FeatureNEON = 86,
    FeatureNMI = 87,
    FeatureNV = 88,
    FeatureNoBTIAtReturnTwice = 89,
    FeatureNoNegativeImmediates = 90,
    FeatureNoSVEFPLD1R = 91,
    FeatureNoZCZeroingFP = 92,
    FeatureOutlineAtomics = 93,
    FeaturePAN = 94,
    FeaturePAN_RWV = 95,
    FeaturePAuth = 96,
    FeaturePRFM_SLC = 97,
    FeaturePerfMon = 98,
    FeaturePostRAScheduler = 99,
    FeaturePredRes = 100,
    FeaturePredictableSelectIsExpensive = 101,
    FeaturePsUAO = 102,
    FeatureRAS = 103,
    FeatureRASv2 = 104,
    FeatureRCPC = 105,
    FeatureRCPC3 = 106,
    FeatureRCPC_IMMO = 107,
    FeatureRDM = 108,
    FeatureRME = 109,
    FeatureRandGen = 110,
    FeatureReserveX1 = 111,
    FeatureReserveX2 = 112,
    FeatureReserveX3 = 113,
    FeatureReserveX4 = 114,
    FeatureReserveX5 = 115,
    FeatureReserveX6 = 116,
    FeatureReserveX7 = 117,
    FeatureReserveX9 = 118,
    FeatureReserveX10 = 119,
    FeatureReserveX11 = 120,
    FeatureReserveX12 = 121,
    FeatureReserveX13 = 122,
    FeatureReserveX14 = 123,
    FeatureReserveX15 = 124,
    FeatureReserveX18 = 125,
    FeatureReserveX20 = 126,
    FeatureReserveX21 = 127,
    FeatureReserveX22 = 128,
    FeatureReserveX23 = 129,
    FeatureReserveX24 = 130,
    FeatureReserveX25 = 131,
    FeatureReserveX26 = 132,
    FeatureReserveX27 = 133,
    FeatureReserveX28 = 134,
    FeatureReserveX30 = 135,
    FeatureSB = 136,
    FeatureSEL2 = 137,
    FeatureSHA2 = 138,
    FeatureSHA3 = 139,
    FeatureSM4 = 140,
    FeatureSME = 141,
    FeatureSME2 = 142,
    FeatureSME2p1 = 143,
    FeatureSMEF16F16 = 144,
    FeatureSMEF64F64 = 145,
    FeatureSMEI16I64 = 146,
    FeatureSPE = 147,
    FeatureSPECRES2 = 148,
    FeatureSPE_EEF = 149,
    FeatureSSBS = 150,
    FeatureSVE = 151,
    FeatureSVE2 = 152,
    FeatureSVE2AES = 153,
    FeatureSVE2BitPerm = 154,
    FeatureSVE2SHA3 = 155,
    FeatureSVE2SM4 = 156,
    FeatureSVE2p1 = 157,
    FeatureSlowMisaligned128Store = 158,
    FeatureSlowPaired128 = 159,
    FeatureSlowSTRQro = 160,
    FeatureSpecRestrict = 161,
    FeatureStrictAlign = 162,
    FeatureTHE = 163,
    FeatureTLB_RMI = 164,
    FeatureTME = 165,
    FeatureTRACEV8_4 = 166,
    FeatureTRBE = 167,
    FeatureTaggedGlobals = 168,
    FeatureUseEL1ForTP = 169,
    FeatureUseEL2ForTP = 170,
    FeatureUseEL3ForTP = 171,
    FeatureUseROEL0ForTP = 172,
    FeatureUseRSqrt = 173,
    FeatureUseScalarIncVL = 174,
    FeatureVH = 175,
    FeatureWFxT = 176,
    FeatureXS = 177,
    FeatureZCRegMove = 178,
    FeatureZCZeroing = 179,
    FeatureZCZeroingFPWorkaround = 180,
    FeatureZCZeroingGP = 181,
    HasV8_0aOps = 182,
    HasV8_0rOps = 183,
    HasV8_1aOps = 184,
    HasV8_2aOps = 185,
    HasV8_3aOps = 186,
    HasV8_4aOps = 187,
    HasV8_5aOps = 188,
    HasV8_6aOps = 189,
    HasV8_7aOps = 190,
    HasV8_8aOps = 191,
    HasV8_9aOps = 192,
    HasV9_0aOps = 193,
    HasV9_1aOps = 194,
    HasV9_2aOps = 195,
    HasV9_3aOps = 196,
    HasV9_4aOps = 197,
    TuneA35 = 198,
    TuneA53 = 199,
    TuneA55 = 200,
    TuneA57 = 201,
    TuneA64FX = 202,
    TuneA65 = 203,
    TuneA72 = 204,
    TuneA73 = 205,
    TuneA75 = 206,
    TuneA76 = 207,
    TuneA77 = 208,
    TuneA78 = 209,
    TuneA78C = 210,
    TuneA510 = 211,
    TuneA710 = 212,
    TuneA715 = 213,
    TuneAmpere1 = 214,
    TuneAmpere1A = 215,
    TuneAppleA7 = 216,
    TuneAppleA10 = 217,
    TuneAppleA11 = 218,
    TuneAppleA12 = 219,
    TuneAppleA13 = 220,
    TuneAppleA14 = 221,
    TuneAppleA15 = 222,
    TuneAppleA16 = 223,
    TuneCarmel = 224,
    TuneExynosM3 = 225,
    TuneExynosM4 = 226,
    TuneFalkor = 227,
    TuneKryo = 228,
    TuneNeoverse512TVB = 229,
    TuneNeoverseE1 = 230,
    TuneNeoverseN1 = 231,
    TuneNeoverseN2 = 232,
    TuneNeoverseV1 = 233,
    TuneNeoverseV2 = 234,
    TuneR82 = 235,
    TuneSaphira = 236,
    TuneTSV110 = 237,
    TuneThunderX = 238,
    TuneThunderX2T99 = 239,
    TuneThunderX3T110 = 240,
    TuneThunderXT81 = 241,
    TuneThunderXT83 = 242,
    TuneThunderXT88 = 243,
    TuneX1 = 244,
    TuneX2 = 245,
    TuneX3 = 246,
    NumSubtargetFeatures = 247,
    Unknown = 2147483647,
};
impl Feature {
    func name(self):Str {
        match self do {
            Feature.FeatureAES => {
                Str("FeatureAES")
            },
            Feature.FeatureAM => {
                Str("FeatureAM")
            },
            Feature.FeatureAMVS => {
                Str("FeatureAMVS")
            },
            Feature.FeatureAggressiveFMA => {
                Str("FeatureAggressiveFMA")
            },
            Feature.FeatureAll => {
                Str("FeatureAll")
            },
            Feature.FeatureAltFPCmp => {
                Str("FeatureAltFPCmp")
            },
            Feature.FeatureAlternateSExtLoadCVTF32Pattern => {
                Str("FeatureAlternateSExtLoadCVTF32Pattern")
            },
            Feature.FeatureAppleA7SysReg => {
                Str("FeatureAppleA7SysReg")
            },
            Feature.FeatureArithmeticBccFusion => {
                Str("FeatureArithmeticBccFusion")
            },
            Feature.FeatureArithmeticCbzFusion => {
                Str("FeatureArithmeticCbzFusion")
            },
            Feature.FeatureAscendStoreAddress => {
                Str("FeatureAscendStoreAddress")
            },
            Feature.FeatureB16B16 => {
                Str("FeatureB16B16")
            },
            Feature.FeatureBF16 => {
                Str("FeatureBF16")
            },
            Feature.FeatureBRBE => {
                Str("FeatureBRBE")
            },
            Feature.FeatureBalanceFPOps => {
                Str("FeatureBalanceFPOps")
            },
            Feature.FeatureBranchTargetId => {
                Str("FeatureBranchTargetId")
            },
            Feature.FeatureCCIDX => {
                Str("FeatureCCIDX")
            },
            Feature.FeatureCCPP => {
                Str("FeatureCCPP")
            },
            Feature.FeatureCHK => {
                Str("FeatureCHK")
            },
            Feature.FeatureCLRBHB => {
                Str("FeatureCLRBHB")
            },
            Feature.FeatureCONTEXTIDREL2 => {
                Str("FeatureCONTEXTIDREL2")
            },
            Feature.FeatureCRC => {
                Str("FeatureCRC")
            },
            Feature.FeatureCSSC => {
                Str("FeatureCSSC")
            },
            Feature.FeatureCacheDeepPersist => {
                Str("FeatureCacheDeepPersist")
            },
            Feature.FeatureCallSavedX8 => {
                Str("FeatureCallSavedX8")
            },
            Feature.FeatureCallSavedX9 => {
                Str("FeatureCallSavedX9")
            },
            Feature.FeatureCallSavedX10 => {
                Str("FeatureCallSavedX10")
            },
            Feature.FeatureCallSavedX11 => {
                Str("FeatureCallSavedX11")
            },
            Feature.FeatureCallSavedX12 => {
                Str("FeatureCallSavedX12")
            },
            Feature.FeatureCallSavedX13 => {
                Str("FeatureCallSavedX13")
            },
            Feature.FeatureCallSavedX14 => {
                Str("FeatureCallSavedX14")
            },
            Feature.FeatureCallSavedX15 => {
                Str("FeatureCallSavedX15")
            },
            Feature.FeatureCallSavedX18 => {
                Str("FeatureCallSavedX18")
            },
            Feature.FeatureCmpBccFusion => {
                Str("FeatureCmpBccFusion")
            },
            Feature.FeatureComplxNum => {
                Str("FeatureComplxNum")
            },
            Feature.FeatureCrypto => {
                Str("FeatureCrypto")
            },
            Feature.FeatureCustomCheapAsMoveHandling => {
                Str("FeatureCustomCheapAsMoveHandling")
            },
            Feature.FeatureD128 => {
                Str("FeatureD128")
            },
            Feature.FeatureDIT => {
                Str("FeatureDIT")
            },
            Feature.FeatureDisableLatencySchedHeuristic => {
                Str("FeatureDisableLatencySchedHeuristic")
            },
            Feature.FeatureDotProd => {
                Str("FeatureDotProd")
            },
            Feature.FeatureEL2VMSA => {
                Str("FeatureEL2VMSA")
            },
            Feature.FeatureEL3 => {
                Str("FeatureEL3")
            },
            Feature.FeatureETE => {
                Str("FeatureETE")
            },
            Feature.FeatureEnableSelectOptimize => {
                Str("FeatureEnableSelectOptimize")
            },
            Feature.FeatureEnhancedCounterVirtualization => {
                Str("FeatureEnhancedCounterVirtualization")
            },
            Feature.FeatureExperimentalZeroingPseudos => {
                Str("FeatureExperimentalZeroingPseudos")
            },
            Feature.FeatureExynosCheapAsMoveHandling => {
                Str("FeatureExynosCheapAsMoveHandling")
            },
            Feature.FeatureFMV => {
                Str("FeatureFMV")
            },
            Feature.FeatureFP16FML => {
                Str("FeatureFP16FML")
            },
            Feature.FeatureFPARMv8 => {
                Str("FeatureFPARMv8")
            },
            Feature.FeatureFRInt3264 => {
                Str("FeatureFRInt3264")
            },
            Feature.FeatureFineGrainedTraps => {
                Str("FeatureFineGrainedTraps")
            },
            Feature.FeatureFixCortexA53_835769 => {
                Str("FeatureFixCortexA53_835769")
            },
            Feature.FeatureFlagM => {
                Str("FeatureFlagM")
            },
            Feature.FeatureForce32BitJumpTables => {
                Str("FeatureForce32BitJumpTables")
            },
            Feature.FeatureFullFP16 => {
                Str("FeatureFullFP16")
            },
            Feature.FeatureFuseAES => {
                Str("FeatureFuseAES")
            },
            Feature.FeatureFuseAddSub2RegAndConstOne => {
                Str("FeatureFuseAddSub2RegAndConstOne")
            },
            Feature.FeatureFuseAddress => {
                Str("FeatureFuseAddress")
            },
            Feature.FeatureFuseAdrpAdd => {
                Str("FeatureFuseAdrpAdd")
            },
            Feature.FeatureFuseArithmeticLogic => {
                Str("FeatureFuseArithmeticLogic")
            },
            Feature.FeatureFuseCCSelect => {
                Str("FeatureFuseCCSelect")
            },
            Feature.FeatureFuseCryptoEOR => {
                Str("FeatureFuseCryptoEOR")
            },
            Feature.FeatureFuseLiterals => {
                Str("FeatureFuseLiterals")
            },
            Feature.FeatureGCS => {
                Str("FeatureGCS")
            },
            Feature.FeatureHBC => {
                Str("FeatureHBC")
            },
            Feature.FeatureHCX => {
                Str("FeatureHCX")
            },
            Feature.FeatureHardenSlsBlr => {
                Str("FeatureHardenSlsBlr")
            },
            Feature.FeatureHardenSlsNoComdat => {
                Str("FeatureHardenSlsNoComdat")
            },
            Feature.FeatureHardenSlsRetBr => {
                Str("FeatureHardenSlsRetBr")
            },
            Feature.FeatureITE => {
                Str("FeatureITE")
            },
            Feature.FeatureJS => {
                Str("FeatureJS")
            },
            Feature.FeatureLOR => {
                Str("FeatureLOR")
            },
            Feature.FeatureLS64 => {
                Str("FeatureLS64")
            },
            Feature.FeatureLSE => {
                Str("FeatureLSE")
            },
            Feature.FeatureLSE2 => {
                Str("FeatureLSE2")
            },
            Feature.FeatureLSE128 => {
                Str("FeatureLSE128")
            },
            Feature.FeatureLSLFast => {
                Str("FeatureLSLFast")
            },
            Feature.FeatureMEC => {
                Str("FeatureMEC")
            },
            Feature.FeatureMOPS => {
                Str("FeatureMOPS")
            },
            Feature.FeatureMPAM => {
                Str("FeatureMPAM")
            },
            Feature.FeatureMTE => {
                Str("FeatureMTE")
            },
            Feature.FeatureMatMulFP32 => {
                Str("FeatureMatMulFP32")
            },
            Feature.FeatureMatMulFP64 => {
                Str("FeatureMatMulFP64")
            },
            Feature.FeatureMatMulInt8 => {
                Str("FeatureMatMulInt8")
            },
            Feature.FeatureNEON => {
                Str("FeatureNEON")
            },
            Feature.FeatureNMI => {
                Str("FeatureNMI")
            },
            Feature.FeatureNV => {
                Str("FeatureNV")
            },
            Feature.FeatureNoBTIAtReturnTwice => {
                Str("FeatureNoBTIAtReturnTwice")
            },
            Feature.FeatureNoNegativeImmediates => {
                Str("FeatureNoNegativeImmediates")
            },
            Feature.FeatureNoSVEFPLD1R => {
                Str("FeatureNoSVEFPLD1R")
            },
            Feature.FeatureNoZCZeroingFP => {
                Str("FeatureNoZCZeroingFP")
            },
            Feature.FeatureOutlineAtomics => {
                Str("FeatureOutlineAtomics")
            },
            Feature.FeaturePAN => {
                Str("FeaturePAN")
            },
            Feature.FeaturePAN_RWV => {
                Str("FeaturePAN_RWV")
            },
            Feature.FeaturePAuth => {
                Str("FeaturePAuth")
            },
            Feature.FeaturePRFM_SLC => {
                Str("FeaturePRFM_SLC")
            },
            Feature.FeaturePerfMon => {
                Str("FeaturePerfMon")
            },
            Feature.FeaturePostRAScheduler => {
                Str("FeaturePostRAScheduler")
            },
            Feature.FeaturePredRes => {
                Str("FeaturePredRes")
            },
            Feature.FeaturePredictableSelectIsExpensive => {
                Str("FeaturePredictableSelectIsExpensive")
            },
            Feature.FeaturePsUAO => {
                Str("FeaturePsUAO")
            },
            Feature.FeatureRAS => {
                Str("FeatureRAS")
            },
            Feature.FeatureRASv2 => {
                Str("FeatureRASv2")
            },
            Feature.FeatureRCPC => {
                Str("FeatureRCPC")
            },
            Feature.FeatureRCPC3 => {
                Str("FeatureRCPC3")
            },
            Feature.FeatureRCPC_IMMO => {
                Str("FeatureRCPC_IMMO")
            },
            Feature.FeatureRDM => {
                Str("FeatureRDM")
            },
            Feature.FeatureRME => {
                Str("FeatureRME")
            },
            Feature.FeatureRandGen => {
                Str("FeatureRandGen")
            },
            Feature.FeatureReserveX1 => {
                Str("FeatureReserveX1")
            },
            Feature.FeatureReserveX2 => {
                Str("FeatureReserveX2")
            },
            Feature.FeatureReserveX3 => {
                Str("FeatureReserveX3")
            },
            Feature.FeatureReserveX4 => {
                Str("FeatureReserveX4")
            },
            Feature.FeatureReserveX5 => {
                Str("FeatureReserveX5")
            },
            Feature.FeatureReserveX6 => {
                Str("FeatureReserveX6")
            },
            Feature.FeatureReserveX7 => {
                Str("FeatureReserveX7")
            },
            Feature.FeatureReserveX9 => {
                Str("FeatureReserveX9")
            },
            Feature.FeatureReserveX10 => {
                Str("FeatureReserveX10")
            },
            Feature.FeatureReserveX11 => {
                Str("FeatureReserveX11")
            },
            Feature.FeatureReserveX12 => {
                Str("FeatureReserveX12")
            },
            Feature.FeatureReserveX13 => {
                Str("FeatureReserveX13")
            },
            Feature.FeatureReserveX14 => {
                Str("FeatureReserveX14")
            },
            Feature.FeatureReserveX15 => {
                Str("FeatureReserveX15")
            },
            Feature.FeatureReserveX18 => {
                Str("FeatureReserveX18")
            },
            Feature.FeatureReserveX20 => {
                Str("FeatureReserveX20")
            },
            Feature.FeatureReserveX21 => {
                Str("FeatureReserveX21")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            Feature.FeatureReserveX22 => {
                Str("FeatureReserveX22")
            },
            Feature.FeatureReserveX23 => {
                Str("FeatureReserveX23")
            },
            Feature.FeatureReserveX24 => {
                Str("FeatureReserveX24")
            },
            Feature.FeatureReserveX25 => {
                Str("FeatureReserveX25")
            },
            Feature.FeatureReserveX26 => {
                Str("FeatureReserveX26")
            },
            Feature.FeatureReserveX27 => {
                Str("FeatureReserveX27")
            },
            Feature.FeatureReserveX28 => {
                Str("FeatureReserveX28")
            },
            Feature.FeatureReserveX30 => {
                Str("FeatureReserveX30")
            },
            Feature.FeatureSB => {
                Str("FeatureSB")
            },
            Feature.FeatureSEL2 => {
                Str("FeatureSEL2")
            },
            Feature.FeatureSHA2 => {
                Str("FeatureSHA2")
            },
            Feature.FeatureSHA3 => {
                Str("FeatureSHA3")
            },
            Feature.FeatureSM4 => {
                Str("FeatureSM4")
            },
            Feature.FeatureSME => {
                Str("FeatureSME")
            },
            Feature.FeatureSME2 => {
                Str("FeatureSME2")
            },
            Feature.FeatureSME2p1 => {
                Str("FeatureSME2p1")
            },
            Feature.FeatureSMEF16F16 => {
                Str("FeatureSMEF16F16")
            },
            Feature.FeatureSMEF64F64 => {
                Str("FeatureSMEF64F64")
            },
            Feature.FeatureSMEI16I64 => {
                Str("FeatureSMEI16I64")
            },
            Feature.FeatureSPE => {
                Str("FeatureSPE")
            },
            Feature.FeatureSPECRES2 => {
                Str("FeatureSPECRES2")
            },
            Feature.FeatureSPE_EEF => {
                Str("FeatureSPE_EEF")
            },
            Feature.FeatureSSBS => {
                Str("FeatureSSBS")
            },
            Feature.FeatureSVE => {
                Str("FeatureSVE")
            },
            Feature.FeatureSVE2 => {
                Str("FeatureSVE2")
            },
            Feature.FeatureSVE2AES => {
                Str("FeatureSVE2AES")
            },
            Feature.FeatureSVE2BitPerm => {
                Str("FeatureSVE2BitPerm")
            },
            Feature.FeatureSVE2SHA3 => {
                Str("FeatureSVE2SHA3")
            },
            Feature.FeatureSVE2SM4 => {
                Str("FeatureSVE2SM4")
            },
            Feature.FeatureSVE2p1 => {
                Str("FeatureSVE2p1")
            },
            Feature.FeatureSlowMisaligned128Store => {
                Str("FeatureSlowMisaligned128Store")
            },
            Feature.FeatureSlowPaired128 => {
                Str("FeatureSlowPaired128")
            },
            Feature.FeatureSlowSTRQro => {
                Str("FeatureSlowSTRQro")
            },
            Feature.FeatureSpecRestrict => {
                Str("FeatureSpecRestrict")
            },
            Feature.FeatureStrictAlign => {
                Str("FeatureStrictAlign")
            },
            Feature.FeatureTHE => {
                Str("FeatureTHE")
            },
            Feature.FeatureTLB_RMI => {
                Str("FeatureTLB_RMI")
            },
            Feature.FeatureTME => {
                Str("FeatureTME")
            },
            Feature.FeatureTRACEV8_4 => {
                Str("FeatureTRACEV8_4")
            },
            Feature.FeatureTRBE => {
                Str("FeatureTRBE")
            },
            Feature.FeatureTaggedGlobals => {
                Str("FeatureTaggedGlobals")
            },
            Feature.FeatureUseEL1ForTP => {
                Str("FeatureUseEL1ForTP")
            },
            Feature.FeatureUseEL2ForTP => {
                Str("FeatureUseEL2ForTP")
            },
            Feature.FeatureUseEL3ForTP => {
                Str("FeatureUseEL3ForTP")
            },
            Feature.FeatureUseROEL0ForTP => {
                Str("FeatureUseROEL0ForTP")
            },
            Feature.FeatureUseRSqrt => {
                Str("FeatureUseRSqrt")
            },
            Feature.FeatureUseScalarIncVL => {
                Str("FeatureUseScalarIncVL")
            },
            Feature.FeatureVH => {
                Str("FeatureVH")
            },
            Feature.FeatureWFxT => {
                Str("FeatureWFxT")
            },
            Feature.FeatureXS => {
                Str("FeatureXS")
            },
            Feature.FeatureZCRegMove => {
                Str("FeatureZCRegMove")
            },
            Feature.FeatureZCZeroing => {
                Str("FeatureZCZeroing")
            },
            Feature.FeatureZCZeroingFPWorkaround => {
                Str("FeatureZCZeroingFPWorkaround")
            },
            Feature.FeatureZCZeroingGP => {
                Str("FeatureZCZeroingGP")
            },
            Feature.HasV8_0aOps => {
                Str("HasV8_0aOps")
            },
            Feature.HasV8_0rOps => {
                Str("HasV8_0rOps")
            },
            Feature.HasV8_1aOps => {
                Str("HasV8_1aOps")
            },
            Feature.HasV8_2aOps => {
                Str("HasV8_2aOps")
            },
            Feature.HasV8_3aOps => {
                Str("HasV8_3aOps")
            },
            Feature.HasV8_4aOps => {
                Str("HasV8_4aOps")
            },
            Feature.HasV8_5aOps => {
                Str("HasV8_5aOps")
            },
            Feature.HasV8_6aOps => {
                Str("HasV8_6aOps")
            },
            Feature.HasV8_7aOps => {
                Str("HasV8_7aOps")
            },
            Feature.HasV8_8aOps => {
                Str("HasV8_8aOps")
            },
            Feature.HasV8_9aOps => {
                Str("HasV8_9aOps")
            },
            Feature.HasV9_0aOps => {
                Str("HasV9_0aOps")
            },
            Feature.HasV9_1aOps => {
                Str("HasV9_1aOps")
            },
            Feature.HasV9_2aOps => {
                Str("HasV9_2aOps")
            },
            Feature.HasV9_3aOps => {
                Str("HasV9_3aOps")
            },
            Feature.HasV9_4aOps => {
                Str("HasV9_4aOps")
            },
            Feature.TuneA35 => {
                Str("TuneA35")
            },
            Feature.TuneA53 => {
                Str("TuneA53")
            },
            Feature.TuneA55 => {
                Str("TuneA55")
            },
            Feature.TuneA57 => {
                Str("TuneA57")
            },
            Feature.TuneA64FX => {
                Str("TuneA64FX")
            },
            Feature.TuneA65 => {
                Str("TuneA65")
            },
            Feature.TuneA72 => {
                Str("TuneA72")
            },
            Feature.TuneA73 => {
                Str("TuneA73")
            },
            Feature.TuneA75 => {
                Str("TuneA75")
            },
            Feature.TuneA76 => {
                Str("TuneA76")
            },
            Feature.TuneA77 => {
                Str("TuneA77")
            },
            Feature.TuneA78 => {
                Str("TuneA78")
            },
            Feature.TuneA78C => {
                Str("TuneA78C")
            },
            Feature.TuneA510 => {
                Str("TuneA510")
            },
            Feature.TuneA710 => {
                Str("TuneA710")
            },
            Feature.TuneA715 => {
                Str("TuneA715")
            },
            Feature.TuneAmpere1 => {
                Str("TuneAmpere1")
            },
            Feature.TuneAmpere1A => {
                Str("TuneAmpere1A")
            },
            Feature.TuneAppleA7 => {
                Str("TuneAppleA7")
            },
            Feature.TuneAppleA10 => {
                Str("TuneAppleA10")
            },
            Feature.TuneAppleA11 => {
                Str("TuneAppleA11")
            },
            Feature.TuneAppleA12 => {
                Str("TuneAppleA12")
            },
            Feature.TuneAppleA13 => {
                Str("TuneAppleA13")
            },
            Feature.TuneAppleA14 => {
                Str("TuneAppleA14")
            },
            Feature.TuneAppleA15 => {
                Str("TuneAppleA15")
            },
            Feature.TuneAppleA16 => {
                Str("TuneAppleA16")
            },
            Feature.TuneCarmel => {
                Str("TuneCarmel")
            },
            Feature.TuneExynosM3 => {
                Str("TuneExynosM3")
            },
            Feature.TuneExynosM4 => {
                Str("TuneExynosM4")
            },
            Feature.TuneFalkor => {
                Str("TuneFalkor")
            },
            Feature.TuneKryo => {
                Str("TuneKryo")
            },
            Feature.TuneNeoverse512TVB => {
                Str("TuneNeoverse512TVB")
            },
            Feature.TuneNeoverseE1 => {
                Str("TuneNeoverseE1")
            },
            Feature.TuneNeoverseN1 => {
                Str("TuneNeoverseN1")
            },
            Feature.TuneNeoverseN2 => {
                Str("TuneNeoverseN2")
            },
            Feature.TuneNeoverseV1 => {
                Str("TuneNeoverseV1")
            },
            Feature.TuneNeoverseV2 => {
                Str("TuneNeoverseV2")
            },
            Feature.TuneR82 => {
                Str("TuneR82")
            },
            Feature.TuneSaphira => {
                Str("TuneSaphira")
            },
            Feature.TuneTSV110 => {
                Str("TuneTSV110")
            },
            Feature.TuneThunderX => {
                Str("TuneThunderX")
            },
            Feature.TuneThunderX2T99 => {
                Str("TuneThunderX2T99")
            },
            Feature.TuneThunderX3T110 => {
                Str("TuneThunderX3T110")
            },
            Feature.TuneThunderXT81 => {
                Str("TuneThunderXT81")
            },
            Feature.TuneThunderXT83 => {
                Str("TuneThunderXT83")
            },
            Feature.TuneThunderXT88 => {
                Str("TuneThunderXT88")
            },
            Feature.TuneX1 => {
                Str("TuneX1")
            },
            Feature.TuneX2 => {
                Str("TuneX2")
            },
            Feature.TuneX3 => {
                Str("TuneX3")
            },
            Feature.NumSubtargetFeatures => {
                Str("NumSubtargetFeatures")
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
            Feature.FeatureAES
        },
        1u => {
            Feature.FeatureAM
        },
        2u => {
            Feature.FeatureAMVS
        },
        3u => {
            Feature.FeatureAggressiveFMA
        },
        4u => {
            Feature.FeatureAll
        },
        5u => {
            Feature.FeatureAltFPCmp
        },
        6u => {
            Feature.FeatureAlternateSExtLoadCVTF32Pattern
        },
        7u => {
            Feature.FeatureAppleA7SysReg
        },
        8u => {
            Feature.FeatureArithmeticBccFusion
        },
        9u => {
            Feature.FeatureArithmeticCbzFusion
        },
        10u => {
            Feature.FeatureAscendStoreAddress
        },
        11u => {
            Feature.FeatureB16B16
        },
        12u => {
            Feature.FeatureBF16
        },
        13u => {
            Feature.FeatureBRBE
        },
        14u => {
            Feature.FeatureBalanceFPOps
        },
        15u => {
            Feature.FeatureBranchTargetId
        },
        16u => {
            Feature.FeatureCCIDX
        },
        17u => {
            Feature.FeatureCCPP
        },
        18u => {
            Feature.FeatureCHK
        },
        19u => {
            Feature.FeatureCLRBHB
        },
        20u => {
            Feature.FeatureCONTEXTIDREL2
        },
        21u => {
            Feature.FeatureCRC
        },
        22u => {
            Feature.FeatureCSSC
        },
        23u => {
            Feature.FeatureCacheDeepPersist
        },
        24u => {
            Feature.FeatureCallSavedX8
        },
        25u => {
            Feature.FeatureCallSavedX9
        },
        26u => {
            Feature.FeatureCallSavedX10
        },
        27u => {
            Feature.FeatureCallSavedX11
        },
        28u => {
            Feature.FeatureCallSavedX12
        },
        29u => {
            Feature.FeatureCallSavedX13
        },
        30u => {
            Feature.FeatureCallSavedX14
        },
        31u => {
            Feature.FeatureCallSavedX15
        },
        32u => {
            Feature.FeatureCallSavedX18
        },
        33u => {
            Feature.FeatureCmpBccFusion
        },
        34u => {
            Feature.FeatureComplxNum
        },
        35u => {
            Feature.FeatureCrypto
        },
        36u => {
            Feature.FeatureCustomCheapAsMoveHandling
        },
        37u => {
            Feature.FeatureD128
        },
        38u => {
            Feature.FeatureDIT
        },
        39u => {
            Feature.FeatureDisableLatencySchedHeuristic
        },
        40u => {
            Feature.FeatureDotProd
        },
        41u => {
            Feature.FeatureEL2VMSA
        },
        42u => {
            Feature.FeatureEL3
        },
        43u => {
            Feature.FeatureETE
        },
        44u => {
            Feature.FeatureEnableSelectOptimize
        },
        45u => {
            Feature.FeatureEnhancedCounterVirtualization
        },
        46u => {
            Feature.FeatureExperimentalZeroingPseudos
        },
        47u => {
            Feature.FeatureExynosCheapAsMoveHandling
        },
        48u => {
            Feature.FeatureFMV
        },
        49u => {
            Feature.FeatureFP16FML
        },
        50u => {
            Feature.FeatureFPARMv8
        },
        51u => {
            Feature.FeatureFRInt3264
        },
        52u => {
            Feature.FeatureFineGrainedTraps
        },
        53u => {
            Feature.FeatureFixCortexA53_835769
        },
        54u => {
            Feature.FeatureFlagM
        },
        55u => {
            Feature.FeatureForce32BitJumpTables
        },
        56u => {
            Feature.FeatureFullFP16
        },
        57u => {
            Feature.FeatureFuseAES
        },
        58u => {
            Feature.FeatureFuseAddSub2RegAndConstOne
        },
        59u => {
            Feature.FeatureFuseAddress
        },
        60u => {
            Feature.FeatureFuseAdrpAdd
        },
        61u => {
            Feature.FeatureFuseArithmeticLogic
        },
        62u => {
            Feature.FeatureFuseCCSelect
        },
        63u => {
            Feature.FeatureFuseCryptoEOR
        },
        64u => {
            Feature.FeatureFuseLiterals
        },
        65u => {
            Feature.FeatureGCS
        },
        66u => {
            Feature.FeatureHBC
        },
        67u => {
            Feature.FeatureHCX
        },
        68u => {
            Feature.FeatureHardenSlsBlr
        },
        69u => {
            Feature.FeatureHardenSlsNoComdat
        },
        70u => {
            Feature.FeatureHardenSlsRetBr
        },
        71u => {
            Feature.FeatureITE
        },
        72u => {
            Feature.FeatureJS
        },
        73u => {
            Feature.FeatureLOR
        },
        74u => {
            Feature.FeatureLS64
        },
        75u => {
            Feature.FeatureLSE
        },
        76u => {
            Feature.FeatureLSE2
        },
        77u => {
            Feature.FeatureLSE128
        },
        78u => {
            Feature.FeatureLSLFast
        },
        79u => {
            Feature.FeatureMEC
        },
        80u => {
            Feature.FeatureMOPS
        },
        81u => {
            Feature.FeatureMPAM
        },
        82u => {
            Feature.FeatureMTE
        },
        83u => {
            Feature.FeatureMatMulFP32
        },
        84u => {
            Feature.FeatureMatMulFP64
        },
        85u => {
            Feature.FeatureMatMulInt8
        },
        86u => {
            Feature.FeatureNEON
        },
        87u => {
            Feature.FeatureNMI
        },
        88u => {
            Feature.FeatureNV
        },
        89u => {
            Feature.FeatureNoBTIAtReturnTwice
        },
        90u => {
            Feature.FeatureNoNegativeImmediates
        },
        91u => {
            Feature.FeatureNoSVEFPLD1R
        },
        92u => {
            Feature.FeatureNoZCZeroingFP
        },
        93u => {
            Feature.FeatureOutlineAtomics
        },
        94u => {
            Feature.FeaturePAN
        },
        95u => {
            Feature.FeaturePAN_RWV
        },
        96u => {
            Feature.FeaturePAuth
        },
        97u => {
            Feature.FeaturePRFM_SLC
        },
        98u => {
            Feature.FeaturePerfMon
        },
        99u => {
            Feature.FeaturePostRAScheduler
        },
        100u => {
            Feature.FeaturePredRes
        },
        101u => {
            Feature.FeaturePredictableSelectIsExpensive
        },
        102u => {
            Feature.FeaturePsUAO
        },
        103u => {
            Feature.FeatureRAS
        },
        104u => {
            Feature.FeatureRASv2
        },
        105u => {
            Feature.FeatureRCPC
        },
        106u => {
            Feature.FeatureRCPC3
        },
        107u => {
            Feature.FeatureRCPC_IMMO
        },
        108u => {
            Feature.FeatureRDM
        },
        109u => {
            Feature.FeatureRME
        },
        110u => {
            Feature.FeatureRandGen
        },
        111u => {
            Feature.FeatureReserveX1
        },
        112u => {
            Feature.FeatureReserveX2
        },
        113u => {
            Feature.FeatureReserveX3
        },
        114u => {
            Feature.FeatureReserveX4
        },
        115u => {
            Feature.FeatureReserveX5
        },
        116u => {
            Feature.FeatureReserveX6
        },
        117u => {
            Feature.FeatureReserveX7
        },
        118u => {
            Feature.FeatureReserveX9
        },
        119u => {
            Feature.FeatureReserveX10
        },
        120u => {
            Feature.FeatureReserveX11
        },
        121u => {
            Feature.FeatureReserveX12
        },
        122u => {
            Feature.FeatureReserveX13
        },
        123u => {
            Feature.FeatureReserveX14
        },
        124u => {
            Feature.FeatureReserveX15
        },
        125u => {
            Feature.FeatureReserveX18
        },
        126u => {
            Feature.FeatureReserveX20
        },
        127u => {
            Feature.FeatureReserveX21
        },
        _ => {
            Feature.Unknown
        },
    }
};
func feature_from_id_page1(value:USize):Feature {
    match value do {
        128u => {
            Feature.FeatureReserveX22
        },
        129u => {
            Feature.FeatureReserveX23
        },
        130u => {
            Feature.FeatureReserveX24
        },
        131u => {
            Feature.FeatureReserveX25
        },
        132u => {
            Feature.FeatureReserveX26
        },
        133u => {
            Feature.FeatureReserveX27
        },
        134u => {
            Feature.FeatureReserveX28
        },
        135u => {
            Feature.FeatureReserveX30
        },
        136u => {
            Feature.FeatureSB
        },
        137u => {
            Feature.FeatureSEL2
        },
        138u => {
            Feature.FeatureSHA2
        },
        139u => {
            Feature.FeatureSHA3
        },
        140u => {
            Feature.FeatureSM4
        },
        141u => {
            Feature.FeatureSME
        },
        142u => {
            Feature.FeatureSME2
        },
        143u => {
            Feature.FeatureSME2p1
        },
        144u => {
            Feature.FeatureSMEF16F16
        },
        145u => {
            Feature.FeatureSMEF64F64
        },
        146u => {
            Feature.FeatureSMEI16I64
        },
        147u => {
            Feature.FeatureSPE
        },
        148u => {
            Feature.FeatureSPECRES2
        },
        149u => {
            Feature.FeatureSPE_EEF
        },
        150u => {
            Feature.FeatureSSBS
        },
        151u => {
            Feature.FeatureSVE
        },
        152u => {
            Feature.FeatureSVE2
        },
        153u => {
            Feature.FeatureSVE2AES
        },
        154u => {
            Feature.FeatureSVE2BitPerm
        },
        155u => {
            Feature.FeatureSVE2SHA3
        },
        156u => {
            Feature.FeatureSVE2SM4
        },
        157u => {
            Feature.FeatureSVE2p1
        },
        158u => {
            Feature.FeatureSlowMisaligned128Store
        },
        159u => {
            Feature.FeatureSlowPaired128
        },
        160u => {
            Feature.FeatureSlowSTRQro
        },
        161u => {
            Feature.FeatureSpecRestrict
        },
        162u => {
            Feature.FeatureStrictAlign
        },
        163u => {
            Feature.FeatureTHE
        },
        164u => {
            Feature.FeatureTLB_RMI
        },
        165u => {
            Feature.FeatureTME
        },
        166u => {
            Feature.FeatureTRACEV8_4
        },
        167u => {
            Feature.FeatureTRBE
        },
        168u => {
            Feature.FeatureTaggedGlobals
        },
        169u => {
            Feature.FeatureUseEL1ForTP
        },
        170u => {
            Feature.FeatureUseEL2ForTP
        },
        171u => {
            Feature.FeatureUseEL3ForTP
        },
        172u => {
            Feature.FeatureUseROEL0ForTP
        },
        173u => {
            Feature.FeatureUseRSqrt
        },
        174u => {
            Feature.FeatureUseScalarIncVL
        },
        175u => {
            Feature.FeatureVH
        },
        176u => {
            Feature.FeatureWFxT
        },
        177u => {
            Feature.FeatureXS
        },
        178u => {
            Feature.FeatureZCRegMove
        },
        179u => {
            Feature.FeatureZCZeroing
        },
        180u => {
            Feature.FeatureZCZeroingFPWorkaround
        },
        181u => {
            Feature.FeatureZCZeroingGP
        },
        182u => {
            Feature.HasV8_0aOps
        },
        183u => {
            Feature.HasV8_0rOps
        },
        184u => {
            Feature.HasV8_1aOps
        },
        185u => {
            Feature.HasV8_2aOps
        },
        186u => {
            Feature.HasV8_3aOps
        },
        187u => {
            Feature.HasV8_4aOps
        },
        188u => {
            Feature.HasV8_5aOps
        },
        189u => {
            Feature.HasV8_6aOps
        },
        190u => {
            Feature.HasV8_7aOps
        },
        191u => {
            Feature.HasV8_8aOps
        },
        192u => {
            Feature.HasV8_9aOps
        },
        193u => {
            Feature.HasV9_0aOps
        },
        194u => {
            Feature.HasV9_1aOps
        },
        195u => {
            Feature.HasV9_2aOps
        },
        196u => {
            Feature.HasV9_3aOps
        },
        197u => {
            Feature.HasV9_4aOps
        },
        198u => {
            Feature.TuneA35
        },
        199u => {
            Feature.TuneA53
        },
        200u => {
            Feature.TuneA55
        },
        201u => {
            Feature.TuneA57
        },
        202u => {
            Feature.TuneA64FX
        },
        203u => {
            Feature.TuneA65
        },
        204u => {
            Feature.TuneA72
        },
        205u => {
            Feature.TuneA73
        },
        206u => {
            Feature.TuneA75
        },
        207u => {
            Feature.TuneA76
        },
        208u => {
            Feature.TuneA77
        },
        209u => {
            Feature.TuneA78
        },
        210u => {
            Feature.TuneA78C
        },
        211u => {
            Feature.TuneA510
        },
        212u => {
            Feature.TuneA710
        },
        213u => {
            Feature.TuneA715
        },
        214u => {
            Feature.TuneAmpere1
        },
        215u => {
            Feature.TuneAmpere1A
        },
        216u => {
            Feature.TuneAppleA7
        },
        217u => {
            Feature.TuneAppleA10
        },
        218u => {
            Feature.TuneAppleA11
        },
        219u => {
            Feature.TuneAppleA12
        },
        220u => {
            Feature.TuneAppleA13
        },
        221u => {
            Feature.TuneAppleA14
        },
        222u => {
            Feature.TuneAppleA15
        },
        223u => {
            Feature.TuneAppleA16
        },
        224u => {
            Feature.TuneCarmel
        },
        225u => {
            Feature.TuneExynosM3
        },
        226u => {
            Feature.TuneExynosM4
        },
        227u => {
            Feature.TuneFalkor
        },
        228u => {
            Feature.TuneKryo
        },
        229u => {
            Feature.TuneNeoverse512TVB
        },
        230u => {
            Feature.TuneNeoverseE1
        },
        231u => {
            Feature.TuneNeoverseN1
        },
        232u => {
            Feature.TuneNeoverseN2
        },
        233u => {
            Feature.TuneNeoverseV1
        },
        234u => {
            Feature.TuneNeoverseV2
        },
        235u => {
            Feature.TuneR82
        },
        236u => {
            Feature.TuneSaphira
        },
        237u => {
            Feature.TuneTSV110
        },
        238u => {
            Feature.TuneThunderX
        },
        239u => {
            Feature.TuneThunderX2T99
        },
        240u => {
            Feature.TuneThunderX3T110
        },
        241u => {
            Feature.TuneThunderXT81
        },
        242u => {
            Feature.TuneThunderXT83
        },
        243u => {
            Feature.TuneThunderXT88
        },
        244u => {
            Feature.TuneX1
        },
        245u => {
            Feature.TuneX2
        },
        246u => {
            Feature.TuneX3
        },
        247u => {
            Feature.NumSubtargetFeatures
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
        1u => {
            feature_from_id_page1(value)
        },
        _ => {
            Feature.Unknown
        },
    }
};
func feature_count():USize {
    248u
};
