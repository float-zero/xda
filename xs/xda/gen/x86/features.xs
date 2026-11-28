# GENERATED target-local feature identities and LLVM implication closure.
const FEATURE_COUNT:USize = 179u;
const MODEL_SHA256:Array[USize] = [2972594882u, 3597445206u, 502897895u, 2478499313u, 1042292909u, 1400069002u, 3659633492u, 2135759534u];
@repr(USize) enum FeatureAtom {
    Reserved = 0,
    Feature3DNow = 1,
    Feature3DNowA = 2,
    FeatureADX = 3,
    FeatureAES = 4,
    FeatureAMXBF16 = 5,
    FeatureAMXCOMPLEX = 6,
    FeatureAMXFP16 = 7,
    FeatureAMXINT8 = 8,
    FeatureAMXTILE = 9,
    FeatureAVX = 10,
    FeatureAVX2 = 11,
    FeatureAVX512 = 12,
    FeatureAVXIFMA = 13,
    FeatureAVXNECONVERT = 14,
    FeatureAVXVNNI = 15,
    FeatureAVXVNNIINT16 = 16,
    FeatureAVXVNNIINT8 = 17,
    FeatureBF16 = 18,
    FeatureBITALG = 19,
    FeatureBMI = 20,
    FeatureBMI2 = 21,
    FeatureBWI = 22,
    FeatureCDI = 23,
    FeatureCLDEMOTE = 24,
    FeatureCLFLUSHOPT = 25,
    FeatureCLWB = 26,
    FeatureCLZERO = 27,
    FeatureCMOV = 28,
    FeatureCMPCCXADD = 29,
    FeatureCRC32 = 30,
    FeatureCX16 = 31,
    FeatureCX8 = 32,
    FeatureDQI = 33,
    FeatureENQCMD = 34,
    FeatureERI = 35,
    FeatureERMSB = 36,
    FeatureF16C = 37,
    FeatureFMA = 38,
    FeatureFMA4 = 39,
    FeatureFP16 = 40,
    FeatureFSGSBase = 41,
    FeatureFSRM = 42,
    FeatureFXSR = 43,
    FeatureGFNI = 44,
    FeatureHRESET = 45,
    FeatureHardenSlsIJmp = 46,
    FeatureHardenSlsRet = 47,
    FeatureIFMA = 48,
    FeatureINVPCID = 49,
    FeatureKL = 50,
    FeatureLAHFSAHF64 = 51,
    FeatureLVIControlFlowIntegrity = 52,
    FeatureLVILoadHardening = 53,
    FeatureLWP = 54,
    FeatureLZCNT = 55,
    FeatureMMX = 56,
    FeatureMOVBE = 57,
    FeatureMOVDIR64B = 58,
    FeatureMOVDIRI = 59,
    FeatureMWAITX = 60,
    FeatureNOPL = 61,
    FeaturePCLMUL = 62,
    FeaturePCONFIG = 63,
    FeaturePFI = 64,
    FeaturePKU = 65,
    FeaturePOPCNT = 66,
    FeaturePREFETCHI = 67,
    FeaturePREFETCHWT1 = 68,
    FeaturePRFCHW = 69,
    FeaturePTWRITE = 70,
    FeatureRAOINT = 71,
    FeatureRDPID = 72,
    FeatureRDPRU = 73,
    FeatureRDRAND = 74,
    FeatureRDSEED = 75,
    FeatureRTM = 76,
    FeatureRetpoline = 77,
    FeatureRetpolineExternalThunk = 78,
    FeatureRetpolineIndirectBranches = 79,
    FeatureRetpolineIndirectCalls = 80,
    FeatureSERIALIZE = 81,
    FeatureSGX = 82,
    FeatureSHA = 83,
    FeatureSHA512 = 84,
    FeatureSHSTK = 85,
    FeatureSM3 = 86,
    FeatureSM4 = 87,
    FeatureSSE1 = 88,
    FeatureSSE2 = 89,
    FeatureSSE3 = 90,
    FeatureSSE41 = 91,
    FeatureSSE42 = 92,
    FeatureSSE4A = 93,
    FeatureSSEUnalignedMem = 94,
    FeatureSSSE3 = 95,
    FeatureSoftFloat = 96,
    FeatureSpeculativeExecutionSideEffectSuppression = 97,
    FeatureTBM = 98,
    FeatureTSXLDTRK = 99,
    FeatureTaggedGlobals = 100,
    FeatureUINTR = 101,
    FeatureVAES = 102,
    FeatureVBMI = 103,
    FeatureVBMI2 = 104,
    FeatureVLX = 105,
    FeatureVNNI = 106,
    FeatureVP2INTERSECT = 107,
    FeatureVPCLMULQDQ = 108,
    FeatureVPOPCNTDQ = 109,
    FeatureWAITPKG = 110,
    FeatureWBNOINVD = 111,
    FeatureWIDEKL = 112,
    FeatureX86_64 = 113,
    FeatureX87 = 114,
    FeatureXOP = 115,
    FeatureXSAVE = 116,
    FeatureXSAVEC = 117,
    FeatureXSAVEOPT = 118,
    FeatureXSAVES = 119,
    Is16Bit = 120,
    Is32Bit = 121,
    Is64Bit = 122,
    ProcIntelAtom = 123,
    TuningAllowLight256Bit = 124,
    TuningBranchFusion = 125,
    TuningFast11ByteNOP = 126,
    TuningFast15ByteNOP = 127,
    TuningFast7ByteNOP = 128,
    TuningFastBEXTR = 129,
    TuningFastGather = 130,
    TuningFastHorizontalOps = 131,
    TuningFastImmVectorShift = 132,
    TuningFastLZCNT = 133,
    TuningFastMOVBE = 134,
    TuningFastSHLDRotate = 135,
    TuningFastScalarFSQRT = 136,
    TuningFastScalarShiftMasks = 137,
    TuningFastVariableCrossLaneShuffle = 138,
    TuningFastVariablePerLaneShuffle = 139,
    TuningFastVectorFSQRT = 140,
    TuningFastVectorShiftMasks = 141,
    TuningGETMANTFalseDeps = 142,
    TuningInsertVZEROUPPER = 143,
    TuningLEAForSP = 144,
    TuningLEAUsesAG = 145,
    TuningLZCNTFalseDeps = 146,
    TuningMULCFalseDeps = 147,
    TuningMULLQFalseDeps = 148,
    TuningMacroFusion = 149,
    TuningNoDomainDelay = 150,
    TuningNoDomainDelayBlend = 151,
    TuningNoDomainDelayMov = 152,
    TuningNoDomainDelayShuffle = 153,
    TuningPERMFalseDeps = 154,
    TuningPOPCNTFalseDeps = 155,
    TuningPadShortFunctions = 156,
    TuningPrefer128Bit = 157,
    TuningPrefer256Bit = 158,
    TuningPreferMaskRegisters = 159,
    TuningPreferMovmskOverVTest = 160,
    TuningPreferNoGather = 161,
    TuningPreferNoScatter = 162,
    TuningPreferShiftShuffle = 163,
    TuningRANGEFalseDeps = 164,
    TuningSBBDepBreaking = 165,
    TuningSlow3OpsLEA = 166,
    TuningSlowDivide32 = 167,
    TuningSlowDivide64 = 168,
    TuningSlowIncDec = 169,
    TuningSlowLEA = 170,
    TuningSlowPMADDWD = 171,
    TuningSlowPMULLD = 172,
    TuningSlowSHLD = 173,
    TuningSlowTwoMemOps = 174,
    TuningSlowUAMem16 = 175,
    TuningSlowUAMem32 = 176,
    TuningUseGLMDivSqrtCosts = 177,
    TuningUseSLMArithCosts = 178,
    XdaIntelBndPrefix = 179,
    Unknown = 2147483647,
};
impl FeatureAtom {
    func name(self):Str {
        match self do {
            FeatureAtom.Reserved => {
                Str("")
            },
            FeatureAtom.Feature3DNow => {
                Str("Feature3DNow")
            },
            FeatureAtom.Feature3DNowA => {
                Str("Feature3DNowA")
            },
            FeatureAtom.FeatureADX => {
                Str("FeatureADX")
            },
            FeatureAtom.FeatureAES => {
                Str("FeatureAES")
            },
            FeatureAtom.FeatureAMXBF16 => {
                Str("FeatureAMXBF16")
            },
            FeatureAtom.FeatureAMXCOMPLEX => {
                Str("FeatureAMXCOMPLEX")
            },
            FeatureAtom.FeatureAMXFP16 => {
                Str("FeatureAMXFP16")
            },
            FeatureAtom.FeatureAMXINT8 => {
                Str("FeatureAMXINT8")
            },
            FeatureAtom.FeatureAMXTILE => {
                Str("FeatureAMXTILE")
            },
            FeatureAtom.FeatureAVX => {
                Str("FeatureAVX")
            },
            FeatureAtom.FeatureAVX2 => {
                Str("FeatureAVX2")
            },
            FeatureAtom.FeatureAVX512 => {
                Str("FeatureAVX512")
            },
            FeatureAtom.FeatureAVXIFMA => {
                Str("FeatureAVXIFMA")
            },
            FeatureAtom.FeatureAVXNECONVERT => {
                Str("FeatureAVXNECONVERT")
            },
            FeatureAtom.FeatureAVXVNNI => {
                Str("FeatureAVXVNNI")
            },
            FeatureAtom.FeatureAVXVNNIINT16 => {
                Str("FeatureAVXVNNIINT16")
            },
            FeatureAtom.FeatureAVXVNNIINT8 => {
                Str("FeatureAVXVNNIINT8")
            },
            FeatureAtom.FeatureBF16 => {
                Str("FeatureBF16")
            },
            FeatureAtom.FeatureBITALG => {
                Str("FeatureBITALG")
            },
            FeatureAtom.FeatureBMI => {
                Str("FeatureBMI")
            },
            FeatureAtom.FeatureBMI2 => {
                Str("FeatureBMI2")
            },
            FeatureAtom.FeatureBWI => {
                Str("FeatureBWI")
            },
            FeatureAtom.FeatureCDI => {
                Str("FeatureCDI")
            },
            FeatureAtom.FeatureCLDEMOTE => {
                Str("FeatureCLDEMOTE")
            },
            FeatureAtom.FeatureCLFLUSHOPT => {
                Str("FeatureCLFLUSHOPT")
            },
            FeatureAtom.FeatureCLWB => {
                Str("FeatureCLWB")
            },
            FeatureAtom.FeatureCLZERO => {
                Str("FeatureCLZERO")
            },
            FeatureAtom.FeatureCMOV => {
                Str("FeatureCMOV")
            },
            FeatureAtom.FeatureCMPCCXADD => {
                Str("FeatureCMPCCXADD")
            },
            FeatureAtom.FeatureCRC32 => {
                Str("FeatureCRC32")
            },
            FeatureAtom.FeatureCX16 => {
                Str("FeatureCX16")
            },
            FeatureAtom.FeatureCX8 => {
                Str("FeatureCX8")
            },
            FeatureAtom.FeatureDQI => {
                Str("FeatureDQI")
            },
            FeatureAtom.FeatureENQCMD => {
                Str("FeatureENQCMD")
            },
            FeatureAtom.FeatureERI => {
                Str("FeatureERI")
            },
            FeatureAtom.FeatureERMSB => {
                Str("FeatureERMSB")
            },
            FeatureAtom.FeatureF16C => {
                Str("FeatureF16C")
            },
            FeatureAtom.FeatureFMA => {
                Str("FeatureFMA")
            },
            FeatureAtom.FeatureFMA4 => {
                Str("FeatureFMA4")
            },
            FeatureAtom.FeatureFP16 => {
                Str("FeatureFP16")
            },
            FeatureAtom.FeatureFSGSBase => {
                Str("FeatureFSGSBase")
            },
            FeatureAtom.FeatureFSRM => {
                Str("FeatureFSRM")
            },
            FeatureAtom.FeatureFXSR => {
                Str("FeatureFXSR")
            },
            FeatureAtom.FeatureGFNI => {
                Str("FeatureGFNI")
            },
            FeatureAtom.FeatureHRESET => {
                Str("FeatureHRESET")
            },
            FeatureAtom.FeatureHardenSlsIJmp => {
                Str("FeatureHardenSlsIJmp")
            },
            FeatureAtom.FeatureHardenSlsRet => {
                Str("FeatureHardenSlsRet")
            },
            FeatureAtom.FeatureIFMA => {
                Str("FeatureIFMA")
            },
            FeatureAtom.FeatureINVPCID => {
                Str("FeatureINVPCID")
            },
            FeatureAtom.FeatureKL => {
                Str("FeatureKL")
            },
            FeatureAtom.FeatureLAHFSAHF64 => {
                Str("FeatureLAHFSAHF64")
            },
            FeatureAtom.FeatureLVIControlFlowIntegrity => {
                Str("FeatureLVIControlFlowIntegrity")
            },
            FeatureAtom.FeatureLVILoadHardening => {
                Str("FeatureLVILoadHardening")
            },
            FeatureAtom.FeatureLWP => {
                Str("FeatureLWP")
            },
            FeatureAtom.FeatureLZCNT => {
                Str("FeatureLZCNT")
            },
            FeatureAtom.FeatureMMX => {
                Str("FeatureMMX")
            },
            FeatureAtom.FeatureMOVBE => {
                Str("FeatureMOVBE")
            },
            FeatureAtom.FeatureMOVDIR64B => {
                Str("FeatureMOVDIR64B")
            },
            FeatureAtom.FeatureMOVDIRI => {
                Str("FeatureMOVDIRI")
            },
            FeatureAtom.FeatureMWAITX => {
                Str("FeatureMWAITX")
            },
            FeatureAtom.FeatureNOPL => {
                Str("FeatureNOPL")
            },
            FeatureAtom.FeaturePCLMUL => {
                Str("FeaturePCLMUL")
            },
            FeatureAtom.FeaturePCONFIG => {
                Str("FeaturePCONFIG")
            },
            FeatureAtom.FeaturePFI => {
                Str("FeaturePFI")
            },
            FeatureAtom.FeaturePKU => {
                Str("FeaturePKU")
            },
            FeatureAtom.FeaturePOPCNT => {
                Str("FeaturePOPCNT")
            },
            FeatureAtom.FeaturePREFETCHI => {
                Str("FeaturePREFETCHI")
            },
            FeatureAtom.FeaturePREFETCHWT1 => {
                Str("FeaturePREFETCHWT1")
            },
            FeatureAtom.FeaturePRFCHW => {
                Str("FeaturePRFCHW")
            },
            FeatureAtom.FeaturePTWRITE => {
                Str("FeaturePTWRITE")
            },
            FeatureAtom.FeatureRAOINT => {
                Str("FeatureRAOINT")
            },
            FeatureAtom.FeatureRDPID => {
                Str("FeatureRDPID")
            },
            FeatureAtom.FeatureRDPRU => {
                Str("FeatureRDPRU")
            },
            FeatureAtom.FeatureRDRAND => {
                Str("FeatureRDRAND")
            },
            FeatureAtom.FeatureRDSEED => {
                Str("FeatureRDSEED")
            },
            FeatureAtom.FeatureRTM => {
                Str("FeatureRTM")
            },
            FeatureAtom.FeatureRetpoline => {
                Str("FeatureRetpoline")
            },
            FeatureAtom.FeatureRetpolineExternalThunk => {
                Str("FeatureRetpolineExternalThunk")
            },
            FeatureAtom.FeatureRetpolineIndirectBranches => {
                Str("FeatureRetpolineIndirectBranches")
            },
            FeatureAtom.FeatureRetpolineIndirectCalls => {
                Str("FeatureRetpolineIndirectCalls")
            },
            FeatureAtom.FeatureSERIALIZE => {
                Str("FeatureSERIALIZE")
            },
            FeatureAtom.FeatureSGX => {
                Str("FeatureSGX")
            },
            FeatureAtom.FeatureSHA => {
                Str("FeatureSHA")
            },
            FeatureAtom.FeatureSHA512 => {
                Str("FeatureSHA512")
            },
            FeatureAtom.FeatureSHSTK => {
                Str("FeatureSHSTK")
            },
            FeatureAtom.FeatureSM3 => {
                Str("FeatureSM3")
            },
            FeatureAtom.FeatureSM4 => {
                Str("FeatureSM4")
            },
            FeatureAtom.FeatureSSE1 => {
                Str("FeatureSSE1")
            },
            FeatureAtom.FeatureSSE2 => {
                Str("FeatureSSE2")
            },
            FeatureAtom.FeatureSSE3 => {
                Str("FeatureSSE3")
            },
            FeatureAtom.FeatureSSE41 => {
                Str("FeatureSSE41")
            },
            FeatureAtom.FeatureSSE42 => {
                Str("FeatureSSE42")
            },
            FeatureAtom.FeatureSSE4A => {
                Str("FeatureSSE4A")
            },
            FeatureAtom.FeatureSSEUnalignedMem => {
                Str("FeatureSSEUnalignedMem")
            },
            FeatureAtom.FeatureSSSE3 => {
                Str("FeatureSSSE3")
            },
            FeatureAtom.FeatureSoftFloat => {
                Str("FeatureSoftFloat")
            },
            FeatureAtom.FeatureSpeculativeExecutionSideEffectSuppression => {
                Str("FeatureSpeculativeExecutionSideEffectSuppression")
            },
            FeatureAtom.FeatureTBM => {
                Str("FeatureTBM")
            },
            FeatureAtom.FeatureTSXLDTRK => {
                Str("FeatureTSXLDTRK")
            },
            FeatureAtom.FeatureTaggedGlobals => {
                Str("FeatureTaggedGlobals")
            },
            FeatureAtom.FeatureUINTR => {
                Str("FeatureUINTR")
            },
            FeatureAtom.FeatureVAES => {
                Str("FeatureVAES")
            },
            FeatureAtom.FeatureVBMI => {
                Str("FeatureVBMI")
            },
            FeatureAtom.FeatureVBMI2 => {
                Str("FeatureVBMI2")
            },
            FeatureAtom.FeatureVLX => {
                Str("FeatureVLX")
            },
            FeatureAtom.FeatureVNNI => {
                Str("FeatureVNNI")
            },
            FeatureAtom.FeatureVP2INTERSECT => {
                Str("FeatureVP2INTERSECT")
            },
            FeatureAtom.FeatureVPCLMULQDQ => {
                Str("FeatureVPCLMULQDQ")
            },
            FeatureAtom.FeatureVPOPCNTDQ => {
                Str("FeatureVPOPCNTDQ")
            },
            FeatureAtom.FeatureWAITPKG => {
                Str("FeatureWAITPKG")
            },
            FeatureAtom.FeatureWBNOINVD => {
                Str("FeatureWBNOINVD")
            },
            FeatureAtom.FeatureWIDEKL => {
                Str("FeatureWIDEKL")
            },
            FeatureAtom.FeatureX86_64 => {
                Str("FeatureX86_64")
            },
            FeatureAtom.FeatureX87 => {
                Str("FeatureX87")
            },
            FeatureAtom.FeatureXOP => {
                Str("FeatureXOP")
            },
            FeatureAtom.FeatureXSAVE => {
                Str("FeatureXSAVE")
            },
            FeatureAtom.FeatureXSAVEC => {
                Str("FeatureXSAVEC")
            },
            FeatureAtom.FeatureXSAVEOPT => {
                Str("FeatureXSAVEOPT")
            },
            FeatureAtom.FeatureXSAVES => {
                Str("FeatureXSAVES")
            },
            FeatureAtom.Is16Bit => {
                Str("Is16Bit")
            },
            FeatureAtom.Is32Bit => {
                Str("Is32Bit")
            },
            FeatureAtom.Is64Bit => {
                Str("Is64Bit")
            },
            FeatureAtom.ProcIntelAtom => {
                Str("ProcIntelAtom")
            },
            FeatureAtom.TuningAllowLight256Bit => {
                Str("TuningAllowLight256Bit")
            },
            FeatureAtom.TuningBranchFusion => {
                Str("TuningBranchFusion")
            },
            FeatureAtom.TuningFast11ByteNOP => {
                Str("TuningFast11ByteNOP")
            },
            FeatureAtom.TuningFast15ByteNOP => {
                Str("TuningFast15ByteNOP")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            FeatureAtom.TuningFast7ByteNOP => {
                Str("TuningFast7ByteNOP")
            },
            FeatureAtom.TuningFastBEXTR => {
                Str("TuningFastBEXTR")
            },
            FeatureAtom.TuningFastGather => {
                Str("TuningFastGather")
            },
            FeatureAtom.TuningFastHorizontalOps => {
                Str("TuningFastHorizontalOps")
            },
            FeatureAtom.TuningFastImmVectorShift => {
                Str("TuningFastImmVectorShift")
            },
            FeatureAtom.TuningFastLZCNT => {
                Str("TuningFastLZCNT")
            },
            FeatureAtom.TuningFastMOVBE => {
                Str("TuningFastMOVBE")
            },
            FeatureAtom.TuningFastSHLDRotate => {
                Str("TuningFastSHLDRotate")
            },
            FeatureAtom.TuningFastScalarFSQRT => {
                Str("TuningFastScalarFSQRT")
            },
            FeatureAtom.TuningFastScalarShiftMasks => {
                Str("TuningFastScalarShiftMasks")
            },
            FeatureAtom.TuningFastVariableCrossLaneShuffle => {
                Str("TuningFastVariableCrossLaneShuffle")
            },
            FeatureAtom.TuningFastVariablePerLaneShuffle => {
                Str("TuningFastVariablePerLaneShuffle")
            },
            FeatureAtom.TuningFastVectorFSQRT => {
                Str("TuningFastVectorFSQRT")
            },
            FeatureAtom.TuningFastVectorShiftMasks => {
                Str("TuningFastVectorShiftMasks")
            },
            FeatureAtom.TuningGETMANTFalseDeps => {
                Str("TuningGETMANTFalseDeps")
            },
            FeatureAtom.TuningInsertVZEROUPPER => {
                Str("TuningInsertVZEROUPPER")
            },
            FeatureAtom.TuningLEAForSP => {
                Str("TuningLEAForSP")
            },
            FeatureAtom.TuningLEAUsesAG => {
                Str("TuningLEAUsesAG")
            },
            FeatureAtom.TuningLZCNTFalseDeps => {
                Str("TuningLZCNTFalseDeps")
            },
            FeatureAtom.TuningMULCFalseDeps => {
                Str("TuningMULCFalseDeps")
            },
            FeatureAtom.TuningMULLQFalseDeps => {
                Str("TuningMULLQFalseDeps")
            },
            FeatureAtom.TuningMacroFusion => {
                Str("TuningMacroFusion")
            },
            FeatureAtom.TuningNoDomainDelay => {
                Str("TuningNoDomainDelay")
            },
            FeatureAtom.TuningNoDomainDelayBlend => {
                Str("TuningNoDomainDelayBlend")
            },
            FeatureAtom.TuningNoDomainDelayMov => {
                Str("TuningNoDomainDelayMov")
            },
            FeatureAtom.TuningNoDomainDelayShuffle => {
                Str("TuningNoDomainDelayShuffle")
            },
            FeatureAtom.TuningPERMFalseDeps => {
                Str("TuningPERMFalseDeps")
            },
            FeatureAtom.TuningPOPCNTFalseDeps => {
                Str("TuningPOPCNTFalseDeps")
            },
            FeatureAtom.TuningPadShortFunctions => {
                Str("TuningPadShortFunctions")
            },
            FeatureAtom.TuningPrefer128Bit => {
                Str("TuningPrefer128Bit")
            },
            FeatureAtom.TuningPrefer256Bit => {
                Str("TuningPrefer256Bit")
            },
            FeatureAtom.TuningPreferMaskRegisters => {
                Str("TuningPreferMaskRegisters")
            },
            FeatureAtom.TuningPreferMovmskOverVTest => {
                Str("TuningPreferMovmskOverVTest")
            },
            FeatureAtom.TuningPreferNoGather => {
                Str("TuningPreferNoGather")
            },
            FeatureAtom.TuningPreferNoScatter => {
                Str("TuningPreferNoScatter")
            },
            FeatureAtom.TuningPreferShiftShuffle => {
                Str("TuningPreferShiftShuffle")
            },
            FeatureAtom.TuningRANGEFalseDeps => {
                Str("TuningRANGEFalseDeps")
            },
            FeatureAtom.TuningSBBDepBreaking => {
                Str("TuningSBBDepBreaking")
            },
            FeatureAtom.TuningSlow3OpsLEA => {
                Str("TuningSlow3OpsLEA")
            },
            FeatureAtom.TuningSlowDivide32 => {
                Str("TuningSlowDivide32")
            },
            FeatureAtom.TuningSlowDivide64 => {
                Str("TuningSlowDivide64")
            },
            FeatureAtom.TuningSlowIncDec => {
                Str("TuningSlowIncDec")
            },
            FeatureAtom.TuningSlowLEA => {
                Str("TuningSlowLEA")
            },
            FeatureAtom.TuningSlowPMADDWD => {
                Str("TuningSlowPMADDWD")
            },
            FeatureAtom.TuningSlowPMULLD => {
                Str("TuningSlowPMULLD")
            },
            FeatureAtom.TuningSlowSHLD => {
                Str("TuningSlowSHLD")
            },
            FeatureAtom.TuningSlowTwoMemOps => {
                Str("TuningSlowTwoMemOps")
            },
            FeatureAtom.TuningSlowUAMem16 => {
                Str("TuningSlowUAMem16")
            },
            FeatureAtom.TuningSlowUAMem32 => {
                Str("TuningSlowUAMem32")
            },
            FeatureAtom.TuningUseGLMDivSqrtCosts => {
                Str("TuningUseGLMDivSqrtCosts")
            },
            FeatureAtom.TuningUseSLMArithCosts => {
                Str("TuningUseSLMArithCosts")
            },
            FeatureAtom.XdaIntelBndPrefix => {
                Str("XdaIntelBndPrefix")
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
            FeatureAtom.Feature3DNow
        },
        2u => {
            FeatureAtom.Feature3DNowA
        },
        3u => {
            FeatureAtom.FeatureADX
        },
        4u => {
            FeatureAtom.FeatureAES
        },
        5u => {
            FeatureAtom.FeatureAMXBF16
        },
        6u => {
            FeatureAtom.FeatureAMXCOMPLEX
        },
        7u => {
            FeatureAtom.FeatureAMXFP16
        },
        8u => {
            FeatureAtom.FeatureAMXINT8
        },
        9u => {
            FeatureAtom.FeatureAMXTILE
        },
        10u => {
            FeatureAtom.FeatureAVX
        },
        11u => {
            FeatureAtom.FeatureAVX2
        },
        12u => {
            FeatureAtom.FeatureAVX512
        },
        13u => {
            FeatureAtom.FeatureAVXIFMA
        },
        14u => {
            FeatureAtom.FeatureAVXNECONVERT
        },
        15u => {
            FeatureAtom.FeatureAVXVNNI
        },
        16u => {
            FeatureAtom.FeatureAVXVNNIINT16
        },
        17u => {
            FeatureAtom.FeatureAVXVNNIINT8
        },
        18u => {
            FeatureAtom.FeatureBF16
        },
        19u => {
            FeatureAtom.FeatureBITALG
        },
        20u => {
            FeatureAtom.FeatureBMI
        },
        21u => {
            FeatureAtom.FeatureBMI2
        },
        22u => {
            FeatureAtom.FeatureBWI
        },
        23u => {
            FeatureAtom.FeatureCDI
        },
        24u => {
            FeatureAtom.FeatureCLDEMOTE
        },
        25u => {
            FeatureAtom.FeatureCLFLUSHOPT
        },
        26u => {
            FeatureAtom.FeatureCLWB
        },
        27u => {
            FeatureAtom.FeatureCLZERO
        },
        28u => {
            FeatureAtom.FeatureCMOV
        },
        29u => {
            FeatureAtom.FeatureCMPCCXADD
        },
        30u => {
            FeatureAtom.FeatureCRC32
        },
        31u => {
            FeatureAtom.FeatureCX16
        },
        32u => {
            FeatureAtom.FeatureCX8
        },
        33u => {
            FeatureAtom.FeatureDQI
        },
        34u => {
            FeatureAtom.FeatureENQCMD
        },
        35u => {
            FeatureAtom.FeatureERI
        },
        36u => {
            FeatureAtom.FeatureERMSB
        },
        37u => {
            FeatureAtom.FeatureF16C
        },
        38u => {
            FeatureAtom.FeatureFMA
        },
        39u => {
            FeatureAtom.FeatureFMA4
        },
        40u => {
            FeatureAtom.FeatureFP16
        },
        41u => {
            FeatureAtom.FeatureFSGSBase
        },
        42u => {
            FeatureAtom.FeatureFSRM
        },
        43u => {
            FeatureAtom.FeatureFXSR
        },
        44u => {
            FeatureAtom.FeatureGFNI
        },
        45u => {
            FeatureAtom.FeatureHRESET
        },
        46u => {
            FeatureAtom.FeatureHardenSlsIJmp
        },
        47u => {
            FeatureAtom.FeatureHardenSlsRet
        },
        48u => {
            FeatureAtom.FeatureIFMA
        },
        49u => {
            FeatureAtom.FeatureINVPCID
        },
        50u => {
            FeatureAtom.FeatureKL
        },
        51u => {
            FeatureAtom.FeatureLAHFSAHF64
        },
        52u => {
            FeatureAtom.FeatureLVIControlFlowIntegrity
        },
        53u => {
            FeatureAtom.FeatureLVILoadHardening
        },
        54u => {
            FeatureAtom.FeatureLWP
        },
        55u => {
            FeatureAtom.FeatureLZCNT
        },
        56u => {
            FeatureAtom.FeatureMMX
        },
        57u => {
            FeatureAtom.FeatureMOVBE
        },
        58u => {
            FeatureAtom.FeatureMOVDIR64B
        },
        59u => {
            FeatureAtom.FeatureMOVDIRI
        },
        60u => {
            FeatureAtom.FeatureMWAITX
        },
        61u => {
            FeatureAtom.FeatureNOPL
        },
        62u => {
            FeatureAtom.FeaturePCLMUL
        },
        63u => {
            FeatureAtom.FeaturePCONFIG
        },
        64u => {
            FeatureAtom.FeaturePFI
        },
        65u => {
            FeatureAtom.FeaturePKU
        },
        66u => {
            FeatureAtom.FeaturePOPCNT
        },
        67u => {
            FeatureAtom.FeaturePREFETCHI
        },
        68u => {
            FeatureAtom.FeaturePREFETCHWT1
        },
        69u => {
            FeatureAtom.FeaturePRFCHW
        },
        70u => {
            FeatureAtom.FeaturePTWRITE
        },
        71u => {
            FeatureAtom.FeatureRAOINT
        },
        72u => {
            FeatureAtom.FeatureRDPID
        },
        73u => {
            FeatureAtom.FeatureRDPRU
        },
        74u => {
            FeatureAtom.FeatureRDRAND
        },
        75u => {
            FeatureAtom.FeatureRDSEED
        },
        76u => {
            FeatureAtom.FeatureRTM
        },
        77u => {
            FeatureAtom.FeatureRetpoline
        },
        78u => {
            FeatureAtom.FeatureRetpolineExternalThunk
        },
        79u => {
            FeatureAtom.FeatureRetpolineIndirectBranches
        },
        80u => {
            FeatureAtom.FeatureRetpolineIndirectCalls
        },
        81u => {
            FeatureAtom.FeatureSERIALIZE
        },
        82u => {
            FeatureAtom.FeatureSGX
        },
        83u => {
            FeatureAtom.FeatureSHA
        },
        84u => {
            FeatureAtom.FeatureSHA512
        },
        85u => {
            FeatureAtom.FeatureSHSTK
        },
        86u => {
            FeatureAtom.FeatureSM3
        },
        87u => {
            FeatureAtom.FeatureSM4
        },
        88u => {
            FeatureAtom.FeatureSSE1
        },
        89u => {
            FeatureAtom.FeatureSSE2
        },
        90u => {
            FeatureAtom.FeatureSSE3
        },
        91u => {
            FeatureAtom.FeatureSSE41
        },
        92u => {
            FeatureAtom.FeatureSSE42
        },
        93u => {
            FeatureAtom.FeatureSSE4A
        },
        94u => {
            FeatureAtom.FeatureSSEUnalignedMem
        },
        95u => {
            FeatureAtom.FeatureSSSE3
        },
        96u => {
            FeatureAtom.FeatureSoftFloat
        },
        97u => {
            FeatureAtom.FeatureSpeculativeExecutionSideEffectSuppression
        },
        98u => {
            FeatureAtom.FeatureTBM
        },
        99u => {
            FeatureAtom.FeatureTSXLDTRK
        },
        100u => {
            FeatureAtom.FeatureTaggedGlobals
        },
        101u => {
            FeatureAtom.FeatureUINTR
        },
        102u => {
            FeatureAtom.FeatureVAES
        },
        103u => {
            FeatureAtom.FeatureVBMI
        },
        104u => {
            FeatureAtom.FeatureVBMI2
        },
        105u => {
            FeatureAtom.FeatureVLX
        },
        106u => {
            FeatureAtom.FeatureVNNI
        },
        107u => {
            FeatureAtom.FeatureVP2INTERSECT
        },
        108u => {
            FeatureAtom.FeatureVPCLMULQDQ
        },
        109u => {
            FeatureAtom.FeatureVPOPCNTDQ
        },
        110u => {
            FeatureAtom.FeatureWAITPKG
        },
        111u => {
            FeatureAtom.FeatureWBNOINVD
        },
        112u => {
            FeatureAtom.FeatureWIDEKL
        },
        113u => {
            FeatureAtom.FeatureX86_64
        },
        114u => {
            FeatureAtom.FeatureX87
        },
        115u => {
            FeatureAtom.FeatureXOP
        },
        116u => {
            FeatureAtom.FeatureXSAVE
        },
        117u => {
            FeatureAtom.FeatureXSAVEC
        },
        118u => {
            FeatureAtom.FeatureXSAVEOPT
        },
        119u => {
            FeatureAtom.FeatureXSAVES
        },
        120u => {
            FeatureAtom.Is16Bit
        },
        121u => {
            FeatureAtom.Is32Bit
        },
        122u => {
            FeatureAtom.Is64Bit
        },
        123u => {
            FeatureAtom.ProcIntelAtom
        },
        124u => {
            FeatureAtom.TuningAllowLight256Bit
        },
        125u => {
            FeatureAtom.TuningBranchFusion
        },
        126u => {
            FeatureAtom.TuningFast11ByteNOP
        },
        127u => {
            FeatureAtom.TuningFast15ByteNOP
        },
        _ => {
            FeatureAtom.Unknown
        },
    }
};
func featureatom_from_id_page1(value:USize):FeatureAtom {
    match value do {
        128u => {
            FeatureAtom.TuningFast7ByteNOP
        },
        129u => {
            FeatureAtom.TuningFastBEXTR
        },
        130u => {
            FeatureAtom.TuningFastGather
        },
        131u => {
            FeatureAtom.TuningFastHorizontalOps
        },
        132u => {
            FeatureAtom.TuningFastImmVectorShift
        },
        133u => {
            FeatureAtom.TuningFastLZCNT
        },
        134u => {
            FeatureAtom.TuningFastMOVBE
        },
        135u => {
            FeatureAtom.TuningFastSHLDRotate
        },
        136u => {
            FeatureAtom.TuningFastScalarFSQRT
        },
        137u => {
            FeatureAtom.TuningFastScalarShiftMasks
        },
        138u => {
            FeatureAtom.TuningFastVariableCrossLaneShuffle
        },
        139u => {
            FeatureAtom.TuningFastVariablePerLaneShuffle
        },
        140u => {
            FeatureAtom.TuningFastVectorFSQRT
        },
        141u => {
            FeatureAtom.TuningFastVectorShiftMasks
        },
        142u => {
            FeatureAtom.TuningGETMANTFalseDeps
        },
        143u => {
            FeatureAtom.TuningInsertVZEROUPPER
        },
        144u => {
            FeatureAtom.TuningLEAForSP
        },
        145u => {
            FeatureAtom.TuningLEAUsesAG
        },
        146u => {
            FeatureAtom.TuningLZCNTFalseDeps
        },
        147u => {
            FeatureAtom.TuningMULCFalseDeps
        },
        148u => {
            FeatureAtom.TuningMULLQFalseDeps
        },
        149u => {
            FeatureAtom.TuningMacroFusion
        },
        150u => {
            FeatureAtom.TuningNoDomainDelay
        },
        151u => {
            FeatureAtom.TuningNoDomainDelayBlend
        },
        152u => {
            FeatureAtom.TuningNoDomainDelayMov
        },
        153u => {
            FeatureAtom.TuningNoDomainDelayShuffle
        },
        154u => {
            FeatureAtom.TuningPERMFalseDeps
        },
        155u => {
            FeatureAtom.TuningPOPCNTFalseDeps
        },
        156u => {
            FeatureAtom.TuningPadShortFunctions
        },
        157u => {
            FeatureAtom.TuningPrefer128Bit
        },
        158u => {
            FeatureAtom.TuningPrefer256Bit
        },
        159u => {
            FeatureAtom.TuningPreferMaskRegisters
        },
        160u => {
            FeatureAtom.TuningPreferMovmskOverVTest
        },
        161u => {
            FeatureAtom.TuningPreferNoGather
        },
        162u => {
            FeatureAtom.TuningPreferNoScatter
        },
        163u => {
            FeatureAtom.TuningPreferShiftShuffle
        },
        164u => {
            FeatureAtom.TuningRANGEFalseDeps
        },
        165u => {
            FeatureAtom.TuningSBBDepBreaking
        },
        166u => {
            FeatureAtom.TuningSlow3OpsLEA
        },
        167u => {
            FeatureAtom.TuningSlowDivide32
        },
        168u => {
            FeatureAtom.TuningSlowDivide64
        },
        169u => {
            FeatureAtom.TuningSlowIncDec
        },
        170u => {
            FeatureAtom.TuningSlowLEA
        },
        171u => {
            FeatureAtom.TuningSlowPMADDWD
        },
        172u => {
            FeatureAtom.TuningSlowPMULLD
        },
        173u => {
            FeatureAtom.TuningSlowSHLD
        },
        174u => {
            FeatureAtom.TuningSlowTwoMemOps
        },
        175u => {
            FeatureAtom.TuningSlowUAMem16
        },
        176u => {
            FeatureAtom.TuningSlowUAMem32
        },
        177u => {
            FeatureAtom.TuningUseGLMDivSqrtCosts
        },
        178u => {
            FeatureAtom.TuningUseSLMArithCosts
        },
        179u => {
            FeatureAtom.XdaIntelBndPrefix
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
    CMOV = 0,
    SSE = 1,
    SSE2 = 2,
    SSE3 = 3,
    SSSE3 = 4,
    SSE41 = 5,
    SSE42 = 6,
    V_3DNOW = 7,
    ADX = 8,
    AES = 9,
    AMX_x2D_BF16 = 10,
    AMX_x2D_COMPLEX = 11,
    AMX_x2D_FP16 = 12,
    AMX_x2D_INT8 = 13,
    AMX_x2D_TILE = 14,
    AVX = 15,
    AVX2 = 16,
    AVX512F = 17,
    AVXIFMA = 18,
    AVXNECONVERT = 19,
    AVXVNNI = 20,
    AVXVNNIINT8 = 21,
    AVXVNNIINT16 = 22,
    AVX512BF16 = 23,
    AVX512BITALG = 24,
    BMI = 25,
    BMI2 = 26,
    AVX512BW = 27,
    AVX512CD = 28,
    CLDEMOTE = 29,
    CLFLUSHOPT = 30,
    CLWB = 31,
    CLZERO = 32,
    CMPCCXADD = 33,
    CRC32 = 34,
    CX8 = 35,
    CX16 = 36,
    AVX512DQ = 37,
    ENQCMD = 38,
    AVX512ER = 39,
    F16C = 40,
    FMA = 41,
    FMA4 = 42,
    AVX512FP16 = 43,
    FSGSBASE = 44,
    FXSR = 45,
    GFNI = 46,
    HRESET = 47,
    AVX512IFMA = 48,
    INVPCID = 49,
    KL = 50,
    SAHF = 51,
    LWP = 52,
    LZCNT = 53,
    MMX = 54,
    MOVBE = 55,
    MOVDIR64B = 56,
    MOVDIRI = 57,
    MWAITX = 58,
    PCLMUL = 59,
    PCONFIG = 60,
    AVX512PF = 61,
    POPCNT = 62,
    PREFETCHI = 63,
    PREFETCHWT1 = 64,
    PRFCHW = 65,
    PTWRITE = 66,
    RAOINT = 67,
    RDPID = 68,
    RDPRU = 69,
    RDRND = 70,
    RDSEED = 71,
    RTM = 72,
    SERIALIZE = 73,
    SGX = 74,
    SHA = 75,
    SHA512 = 76,
    SM3 = 77,
    SM4 = 78,
    SSE4A = 79,
    TBM = 80,
    TSXLDTRK = 81,
    UINTR = 82,
    VAES = 83,
    AVX512VBMI = 84,
    AVX512VBMI2 = 85,
    AVX512VL = 86,
    AVX512VNNI = 87,
    AVX512VP2INTERSECT = 88,
    VPCLMULQDQ = 89,
    AVX512VPOPCNTDQ = 90,
    WAITPKG = 91,
    WBNOINVD = 92,
    WIDEKL = 93,
    X87 = 94,
    XOP = 95,
    XSAVE = 96,
    XSAVEC = 97,
    XSAVEOPT = 98,
    XSAVES = 99,
    BND_PREFIX = 100,
    Unknown = 2147483647,
};
impl Feature {
    func name(self):Str {
        match self do {
            Feature.CMOV => {
                Str("cmov")
            },
            Feature.SSE => {
                Str("sse")
            },
            Feature.SSE2 => {
                Str("sse2")
            },
            Feature.SSE3 => {
                Str("sse3")
            },
            Feature.SSSE3 => {
                Str("ssse3")
            },
            Feature.SSE41 => {
                Str("sse4.1")
            },
            Feature.SSE42 => {
                Str("sse4.2")
            },
            Feature.V_3DNOW => {
                Str("3dnow")
            },
            Feature.ADX => {
                Str("adx")
            },
            Feature.AES => {
                Str("aes")
            },
            Feature.AMX_x2D_BF16 => {
                Str("amx-bf16")
            },
            Feature.AMX_x2D_COMPLEX => {
                Str("amx-complex")
            },
            Feature.AMX_x2D_FP16 => {
                Str("amx-fp16")
            },
            Feature.AMX_x2D_INT8 => {
                Str("amx-int8")
            },
            Feature.AMX_x2D_TILE => {
                Str("amx-tile")
            },
            Feature.AVX => {
                Str("avx")
            },
            Feature.AVX2 => {
                Str("avx2")
            },
            Feature.AVX512F => {
                Str("avx512f")
            },
            Feature.AVXIFMA => {
                Str("avxifma")
            },
            Feature.AVXNECONVERT => {
                Str("avxneconvert")
            },
            Feature.AVXVNNI => {
                Str("avxvnni")
            },
            Feature.AVXVNNIINT8 => {
                Str("avxvnniint8")
            },
            Feature.AVXVNNIINT16 => {
                Str("avxvnniint16")
            },
            Feature.AVX512BF16 => {
                Str("avx512bf16")
            },
            Feature.AVX512BITALG => {
                Str("avx512bitalg")
            },
            Feature.BMI => {
                Str("bmi")
            },
            Feature.BMI2 => {
                Str("bmi2")
            },
            Feature.AVX512BW => {
                Str("avx512bw")
            },
            Feature.AVX512CD => {
                Str("avx512cd")
            },
            Feature.CLDEMOTE => {
                Str("cldemote")
            },
            Feature.CLFLUSHOPT => {
                Str("clflushopt")
            },
            Feature.CLWB => {
                Str("clwb")
            },
            Feature.CLZERO => {
                Str("clzero")
            },
            Feature.CMPCCXADD => {
                Str("cmpccxadd")
            },
            Feature.CRC32 => {
                Str("crc32")
            },
            Feature.CX8 => {
                Str("cx8")
            },
            Feature.CX16 => {
                Str("cx16")
            },
            Feature.AVX512DQ => {
                Str("avx512dq")
            },
            Feature.ENQCMD => {
                Str("enqcmd")
            },
            Feature.AVX512ER => {
                Str("avx512er")
            },
            Feature.F16C => {
                Str("f16c")
            },
            Feature.FMA => {
                Str("fma")
            },
            Feature.FMA4 => {
                Str("fma4")
            },
            Feature.AVX512FP16 => {
                Str("avx512fp16")
            },
            Feature.FSGSBASE => {
                Str("fsgsbase")
            },
            Feature.FXSR => {
                Str("fxsr")
            },
            Feature.GFNI => {
                Str("gfni")
            },
            Feature.HRESET => {
                Str("hreset")
            },
            Feature.AVX512IFMA => {
                Str("avx512ifma")
            },
            Feature.INVPCID => {
                Str("invpcid")
            },
            Feature.KL => {
                Str("kl")
            },
            Feature.SAHF => {
                Str("sahf")
            },
            Feature.LWP => {
                Str("lwp")
            },
            Feature.LZCNT => {
                Str("lzcnt")
            },
            Feature.MMX => {
                Str("mmx")
            },
            Feature.MOVBE => {
                Str("movbe")
            },
            Feature.MOVDIR64B => {
                Str("movdir64b")
            },
            Feature.MOVDIRI => {
                Str("movdiri")
            },
            Feature.MWAITX => {
                Str("mwaitx")
            },
            Feature.PCLMUL => {
                Str("pclmul")
            },
            Feature.PCONFIG => {
                Str("pconfig")
            },
            Feature.AVX512PF => {
                Str("avx512pf")
            },
            Feature.POPCNT => {
                Str("popcnt")
            },
            Feature.PREFETCHI => {
                Str("prefetchi")
            },
            Feature.PREFETCHWT1 => {
                Str("prefetchwt1")
            },
            Feature.PRFCHW => {
                Str("prfchw")
            },
            Feature.PTWRITE => {
                Str("ptwrite")
            },
            Feature.RAOINT => {
                Str("raoint")
            },
            Feature.RDPID => {
                Str("rdpid")
            },
            Feature.RDPRU => {
                Str("rdpru")
            },
            Feature.RDRND => {
                Str("rdrnd")
            },
            Feature.RDSEED => {
                Str("rdseed")
            },
            Feature.RTM => {
                Str("rtm")
            },
            Feature.SERIALIZE => {
                Str("serialize")
            },
            Feature.SGX => {
                Str("sgx")
            },
            Feature.SHA => {
                Str("sha")
            },
            Feature.SHA512 => {
                Str("sha512")
            },
            Feature.SM3 => {
                Str("sm3")
            },
            Feature.SM4 => {
                Str("sm4")
            },
            Feature.SSE4A => {
                Str("sse4a")
            },
            Feature.TBM => {
                Str("tbm")
            },
            Feature.TSXLDTRK => {
                Str("tsxldtrk")
            },
            Feature.UINTR => {
                Str("uintr")
            },
            Feature.VAES => {
                Str("vaes")
            },
            Feature.AVX512VBMI => {
                Str("avx512vbmi")
            },
            Feature.AVX512VBMI2 => {
                Str("avx512vbmi2")
            },
            Feature.AVX512VL => {
                Str("avx512vl")
            },
            Feature.AVX512VNNI => {
                Str("avx512vnni")
            },
            Feature.AVX512VP2INTERSECT => {
                Str("avx512vp2intersect")
            },
            Feature.VPCLMULQDQ => {
                Str("vpclmulqdq")
            },
            Feature.AVX512VPOPCNTDQ => {
                Str("avx512vpopcntdq")
            },
            Feature.WAITPKG => {
                Str("waitpkg")
            },
            Feature.WBNOINVD => {
                Str("wbnoinvd")
            },
            Feature.WIDEKL => {
                Str("widekl")
            },
            Feature.X87 => {
                Str("x87")
            },
            Feature.XOP => {
                Str("xop")
            },
            Feature.XSAVE => {
                Str("xsave")
            },
            Feature.XSAVEC => {
                Str("xsavec")
            },
            Feature.XSAVEOPT => {
                Str("xsaveopt")
            },
            Feature.XSAVES => {
                Str("xsaves")
            },
            Feature.BND_PREFIX => {
                Str("bnd-prefix")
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
            Feature.CMOV
        },
        1u => {
            Feature.SSE
        },
        2u => {
            Feature.SSE2
        },
        3u => {
            Feature.SSE3
        },
        4u => {
            Feature.SSSE3
        },
        5u => {
            Feature.SSE41
        },
        6u => {
            Feature.SSE42
        },
        7u => {
            Feature.V_3DNOW
        },
        8u => {
            Feature.ADX
        },
        9u => {
            Feature.AES
        },
        10u => {
            Feature.AMX_x2D_BF16
        },
        11u => {
            Feature.AMX_x2D_COMPLEX
        },
        12u => {
            Feature.AMX_x2D_FP16
        },
        13u => {
            Feature.AMX_x2D_INT8
        },
        14u => {
            Feature.AMX_x2D_TILE
        },
        15u => {
            Feature.AVX
        },
        16u => {
            Feature.AVX2
        },
        17u => {
            Feature.AVX512F
        },
        18u => {
            Feature.AVXIFMA
        },
        19u => {
            Feature.AVXNECONVERT
        },
        20u => {
            Feature.AVXVNNI
        },
        21u => {
            Feature.AVXVNNIINT8
        },
        22u => {
            Feature.AVXVNNIINT16
        },
        23u => {
            Feature.AVX512BF16
        },
        24u => {
            Feature.AVX512BITALG
        },
        25u => {
            Feature.BMI
        },
        26u => {
            Feature.BMI2
        },
        27u => {
            Feature.AVX512BW
        },
        28u => {
            Feature.AVX512CD
        },
        29u => {
            Feature.CLDEMOTE
        },
        30u => {
            Feature.CLFLUSHOPT
        },
        31u => {
            Feature.CLWB
        },
        32u => {
            Feature.CLZERO
        },
        33u => {
            Feature.CMPCCXADD
        },
        34u => {
            Feature.CRC32
        },
        35u => {
            Feature.CX8
        },
        36u => {
            Feature.CX16
        },
        37u => {
            Feature.AVX512DQ
        },
        38u => {
            Feature.ENQCMD
        },
        39u => {
            Feature.AVX512ER
        },
        40u => {
            Feature.F16C
        },
        41u => {
            Feature.FMA
        },
        42u => {
            Feature.FMA4
        },
        43u => {
            Feature.AVX512FP16
        },
        44u => {
            Feature.FSGSBASE
        },
        45u => {
            Feature.FXSR
        },
        46u => {
            Feature.GFNI
        },
        47u => {
            Feature.HRESET
        },
        48u => {
            Feature.AVX512IFMA
        },
        49u => {
            Feature.INVPCID
        },
        50u => {
            Feature.KL
        },
        51u => {
            Feature.SAHF
        },
        52u => {
            Feature.LWP
        },
        53u => {
            Feature.LZCNT
        },
        54u => {
            Feature.MMX
        },
        55u => {
            Feature.MOVBE
        },
        56u => {
            Feature.MOVDIR64B
        },
        57u => {
            Feature.MOVDIRI
        },
        58u => {
            Feature.MWAITX
        },
        59u => {
            Feature.PCLMUL
        },
        60u => {
            Feature.PCONFIG
        },
        61u => {
            Feature.AVX512PF
        },
        62u => {
            Feature.POPCNT
        },
        63u => {
            Feature.PREFETCHI
        },
        64u => {
            Feature.PREFETCHWT1
        },
        65u => {
            Feature.PRFCHW
        },
        66u => {
            Feature.PTWRITE
        },
        67u => {
            Feature.RAOINT
        },
        68u => {
            Feature.RDPID
        },
        69u => {
            Feature.RDPRU
        },
        70u => {
            Feature.RDRND
        },
        71u => {
            Feature.RDSEED
        },
        72u => {
            Feature.RTM
        },
        73u => {
            Feature.SERIALIZE
        },
        74u => {
            Feature.SGX
        },
        75u => {
            Feature.SHA
        },
        76u => {
            Feature.SHA512
        },
        77u => {
            Feature.SM3
        },
        78u => {
            Feature.SM4
        },
        79u => {
            Feature.SSE4A
        },
        80u => {
            Feature.TBM
        },
        81u => {
            Feature.TSXLDTRK
        },
        82u => {
            Feature.UINTR
        },
        83u => {
            Feature.VAES
        },
        84u => {
            Feature.AVX512VBMI
        },
        85u => {
            Feature.AVX512VBMI2
        },
        86u => {
            Feature.AVX512VL
        },
        87u => {
            Feature.AVX512VNNI
        },
        88u => {
            Feature.AVX512VP2INTERSECT
        },
        89u => {
            Feature.VPCLMULQDQ
        },
        90u => {
            Feature.AVX512VPOPCNTDQ
        },
        91u => {
            Feature.WAITPKG
        },
        92u => {
            Feature.WBNOINVD
        },
        93u => {
            Feature.WIDEKL
        },
        94u => {
            Feature.X87
        },
        95u => {
            Feature.XOP
        },
        96u => {
            Feature.XSAVE
        },
        97u => {
            Feature.XSAVEC
        },
        98u => {
            Feature.XSAVEOPT
        },
        99u => {
            Feature.XSAVES
        },
        100u => {
            Feature.BND_PREFIX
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
    if text == "cmov"[..] then {
        return Feature.CMOV;
    };
    if text == "sse"[..] then {
        return Feature.SSE;
    };
    if text == "sse2"[..] then {
        return Feature.SSE2;
    };
    if text == "sse3"[..] then {
        return Feature.SSE3;
    };
    if text == "ssse3"[..] then {
        return Feature.SSSE3;
    };
    if text == "sse4.1"[..] then {
        return Feature.SSE41;
    };
    if text == "sse4.2"[..] then {
        return Feature.SSE42;
    };
    if text == "3dnow"[..] then {
        return Feature.V_3DNOW;
    };
    if text == "adx"[..] then {
        return Feature.ADX;
    };
    if text == "aes"[..] then {
        return Feature.AES;
    };
    if text == "amx-bf16"[..] then {
        return Feature.AMX_x2D_BF16;
    };
    if text == "amx-complex"[..] then {
        return Feature.AMX_x2D_COMPLEX;
    };
    if text == "amx-fp16"[..] then {
        return Feature.AMX_x2D_FP16;
    };
    if text == "amx-int8"[..] then {
        return Feature.AMX_x2D_INT8;
    };
    if text == "amx-tile"[..] then {
        return Feature.AMX_x2D_TILE;
    };
    if text == "avx"[..] then {
        return Feature.AVX;
    };
    if text == "avx2"[..] then {
        return Feature.AVX2;
    };
    if text == "avx512f"[..] then {
        return Feature.AVX512F;
    };
    if text == "avxifma"[..] then {
        return Feature.AVXIFMA;
    };
    if text == "avxneconvert"[..] then {
        return Feature.AVXNECONVERT;
    };
    if text == "avxvnni"[..] then {
        return Feature.AVXVNNI;
    };
    if text == "avxvnniint8"[..] then {
        return Feature.AVXVNNIINT8;
    };
    if text == "avxvnniint16"[..] then {
        return Feature.AVXVNNIINT16;
    };
    if text == "avx512bf16"[..] then {
        return Feature.AVX512BF16;
    };
    if text == "avx512bitalg"[..] then {
        return Feature.AVX512BITALG;
    };
    if text == "bmi"[..] then {
        return Feature.BMI;
    };
    if text == "bmi2"[..] then {
        return Feature.BMI2;
    };
    if text == "avx512bw"[..] then {
        return Feature.AVX512BW;
    };
    if text == "avx512cd"[..] then {
        return Feature.AVX512CD;
    };
    if text == "cldemote"[..] then {
        return Feature.CLDEMOTE;
    };
    if text == "clflushopt"[..] then {
        return Feature.CLFLUSHOPT;
    };
    if text == "clwb"[..] then {
        return Feature.CLWB;
    };
    if text == "clzero"[..] then {
        return Feature.CLZERO;
    };
    if text == "cmpccxadd"[..] then {
        return Feature.CMPCCXADD;
    };
    if text == "crc32"[..] then {
        return Feature.CRC32;
    };
    if text == "cx8"[..] then {
        return Feature.CX8;
    };
    if text == "cx16"[..] then {
        return Feature.CX16;
    };
    if text == "avx512dq"[..] then {
        return Feature.AVX512DQ;
    };
    if text == "enqcmd"[..] then {
        return Feature.ENQCMD;
    };
    if text == "avx512er"[..] then {
        return Feature.AVX512ER;
    };
    if text == "f16c"[..] then {
        return Feature.F16C;
    };
    if text == "fma"[..] then {
        return Feature.FMA;
    };
    if text == "fma4"[..] then {
        return Feature.FMA4;
    };
    if text == "avx512fp16"[..] then {
        return Feature.AVX512FP16;
    };
    if text == "fsgsbase"[..] then {
        return Feature.FSGSBASE;
    };
    if text == "fxsr"[..] then {
        return Feature.FXSR;
    };
    if text == "gfni"[..] then {
        return Feature.GFNI;
    };
    if text == "hreset"[..] then {
        return Feature.HRESET;
    };
    if text == "avx512ifma"[..] then {
        return Feature.AVX512IFMA;
    };
    if text == "invpcid"[..] then {
        return Feature.INVPCID;
    };
    if text == "kl"[..] then {
        return Feature.KL;
    };
    if text == "sahf"[..] then {
        return Feature.SAHF;
    };
    if text == "lwp"[..] then {
        return Feature.LWP;
    };
    if text == "lzcnt"[..] then {
        return Feature.LZCNT;
    };
    if text == "mmx"[..] then {
        return Feature.MMX;
    };
    if text == "movbe"[..] then {
        return Feature.MOVBE;
    };
    if text == "movdir64b"[..] then {
        return Feature.MOVDIR64B;
    };
    if text == "movdiri"[..] then {
        return Feature.MOVDIRI;
    };
    if text == "mwaitx"[..] then {
        return Feature.MWAITX;
    };
    if text == "pclmul"[..] then {
        return Feature.PCLMUL;
    };
    if text == "pconfig"[..] then {
        return Feature.PCONFIG;
    };
    if text == "avx512pf"[..] then {
        return Feature.AVX512PF;
    };
    if text == "popcnt"[..] then {
        return Feature.POPCNT;
    };
    if text == "prefetchi"[..] then {
        return Feature.PREFETCHI;
    };
    if text == "prefetchwt1"[..] then {
        return Feature.PREFETCHWT1;
    };
    if text == "prfchw"[..] then {
        return Feature.PRFCHW;
    };
    if text == "ptwrite"[..] then {
        return Feature.PTWRITE;
    };
    if text == "raoint"[..] then {
        return Feature.RAOINT;
    };
    if text == "rdpid"[..] then {
        return Feature.RDPID;
    };
    if text == "rdpru"[..] then {
        return Feature.RDPRU;
    };
    if text == "rdrnd"[..] then {
        return Feature.RDRND;
    };
    if text == "rdseed"[..] then {
        return Feature.RDSEED;
    };
    if text == "rtm"[..] then {
        return Feature.RTM;
    };
    if text == "serialize"[..] then {
        return Feature.SERIALIZE;
    };
    if text == "sgx"[..] then {
        return Feature.SGX;
    };
    if text == "sha"[..] then {
        return Feature.SHA;
    };
    if text == "sha512"[..] then {
        return Feature.SHA512;
    };
    if text == "sm3"[..] then {
        return Feature.SM3;
    };
    if text == "sm4"[..] then {
        return Feature.SM4;
    };
    if text == "sse4a"[..] then {
        return Feature.SSE4A;
    };
    if text == "tbm"[..] then {
        return Feature.TBM;
    };
    if text == "tsxldtrk"[..] then {
        return Feature.TSXLDTRK;
    };
    if text == "uintr"[..] then {
        return Feature.UINTR;
    };
    if text == "vaes"[..] then {
        return Feature.VAES;
    };
    if text == "avx512vbmi"[..] then {
        return Feature.AVX512VBMI;
    };
    if text == "avx512vbmi2"[..] then {
        return Feature.AVX512VBMI2;
    };
    if text == "avx512vl"[..] then {
        return Feature.AVX512VL;
    };
    if text == "avx512vnni"[..] then {
        return Feature.AVX512VNNI;
    };
    if text == "avx512vp2intersect"[..] then {
        return Feature.AVX512VP2INTERSECT;
    };
    if text == "vpclmulqdq"[..] then {
        return Feature.VPCLMULQDQ;
    };
    if text == "avx512vpopcntdq"[..] then {
        return Feature.AVX512VPOPCNTDQ;
    };
    if text == "waitpkg"[..] then {
        return Feature.WAITPKG;
    };
    if text == "wbnoinvd"[..] then {
        return Feature.WBNOINVD;
    };
    if text == "widekl"[..] then {
        return Feature.WIDEKL;
    };
    if text == "x87"[..] then {
        return Feature.X87;
    };
    if text == "xop"[..] then {
        return Feature.XOP;
    };
    if text == "xsave"[..] then {
        return Feature.XSAVE;
    };
    if text == "xsavec"[..] then {
        return Feature.XSAVEC;
    };
    if text == "xsaveopt"[..] then {
        return Feature.XSAVEOPT;
    };
    if text == "xsaves"[..] then {
        return Feature.XSAVES;
    };
    if text == "bnd-prefix"[..] then {
        return Feature.BND_PREFIX;
    };
    Feature.Unknown
};
@repr(USize) enum Profile {
    Baseline16 = 0,
    Baseline32 = 1,
    Baseline64 = 2,
    X86_64V2 = 3,
    X86_64V3 = 4,
    X86_64V4 = 5,
    Unknown = 2147483647,
};
impl Profile {
    func name(self):Str {
        match self do {
            Profile.Baseline16 => {
                Str("baseline16")
            },
            Profile.Baseline32 => {
                Str("baseline32")
            },
            Profile.Baseline64 => {
                Str("baseline64")
            },
            Profile.X86_64V2 => {
                Str("x86-64-v2")
            },
            Profile.X86_64V3 => {
                Str("x86-64-v3")
            },
            Profile.X86_64V4 => {
                Str("x86-64-v4")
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
            Profile.Baseline16
        },
        1u => {
            Profile.Baseline32
        },
        2u => {
            Profile.Baseline64
        },
        3u => {
            Profile.X86_64V2
        },
        4u => {
            Profile.X86_64V3
        },
        5u => {
            Profile.X86_64V4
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
    if text == "baseline16"[..] then {
        return Profile.Baseline16;
    };
    if text == "baseline32"[..] then {
        return Profile.Baseline32;
    };
    if text == "baseline64"[..] then {
        return Profile.Baseline64;
    };
    if text == "x86-64-v2"[..] then {
        return Profile.X86_64V2;
    };
    if text == "x86-64-v3"[..] then {
        return Profile.X86_64V3;
    };
    if text == "x86-64-v4"[..] then {
        return Profile.X86_64V4;
    };
    Profile.Unknown
};
func profile_supports_mode(profile:Profile, bits:USize):Bool {
    match profile do {
        Profile.Baseline16 => {
            bits == 16u
        },
        Profile.Baseline32 => {
            bits == 32u
        },
        Profile.Baseline64 => {
            bits == 64u
        },
        Profile.X86_64V2 => {
            bits == 64u
        },
        Profile.X86_64V3 => {
            bits == 64u
        },
        Profile.X86_64V4 => {
            bits == 64u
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
            Feature.CMOV => {
                self.flags[28u] != 0ub
            },
            Feature.SSE => {
                self.flags[88u] != 0ub
            },
            Feature.SSE2 => {
                self.flags[89u] != 0ub
            },
            Feature.SSE3 => {
                self.flags[90u] != 0ub
            },
            Feature.SSSE3 => {
                self.flags[95u] != 0ub
            },
            Feature.SSE41 => {
                self.flags[91u] != 0ub
            },
            Feature.SSE42 => {
                self.flags[92u] != 0ub
            },
            Feature.V_3DNOW => {
                self.flags[1u] != 0ub
            },
            Feature.ADX => {
                self.flags[3u] != 0ub
            },
            Feature.AES => {
                self.flags[4u] != 0ub
            },
            Feature.AMX_x2D_BF16 => {
                self.flags[5u] != 0ub
            },
            Feature.AMX_x2D_COMPLEX => {
                self.flags[6u] != 0ub
            },
            Feature.AMX_x2D_FP16 => {
                self.flags[7u] != 0ub
            },
            Feature.AMX_x2D_INT8 => {
                self.flags[8u] != 0ub
            },
            Feature.AMX_x2D_TILE => {
                self.flags[9u] != 0ub
            },
            Feature.AVX => {
                self.flags[10u] != 0ub
            },
            Feature.AVX2 => {
                self.flags[11u] != 0ub
            },
            Feature.AVX512F => {
                self.flags[12u] != 0ub
            },
            Feature.AVXIFMA => {
                self.flags[13u] != 0ub
            },
            Feature.AVXNECONVERT => {
                self.flags[14u] != 0ub
            },
            Feature.AVXVNNI => {
                self.flags[15u] != 0ub
            },
            Feature.AVXVNNIINT8 => {
                self.flags[17u] != 0ub
            },
            Feature.AVXVNNIINT16 => {
                self.flags[16u] != 0ub
            },
            Feature.AVX512BF16 => {
                self.flags[18u] != 0ub
            },
            Feature.AVX512BITALG => {
                self.flags[19u] != 0ub
            },
            Feature.BMI => {
                self.flags[20u] != 0ub
            },
            Feature.BMI2 => {
                self.flags[21u] != 0ub
            },
            Feature.AVX512BW => {
                self.flags[22u] != 0ub
            },
            Feature.AVX512CD => {
                self.flags[23u] != 0ub
            },
            Feature.CLDEMOTE => {
                self.flags[24u] != 0ub
            },
            Feature.CLFLUSHOPT => {
                self.flags[25u] != 0ub
            },
            Feature.CLWB => {
                self.flags[26u] != 0ub
            },
            Feature.CLZERO => {
                self.flags[27u] != 0ub
            },
            Feature.CMPCCXADD => {
                self.flags[29u] != 0ub
            },
            Feature.CRC32 => {
                self.flags[30u] != 0ub
            },
            Feature.CX8 => {
                self.flags[32u] != 0ub
            },
            Feature.CX16 => {
                self.flags[31u] != 0ub
            },
            Feature.AVX512DQ => {
                self.flags[33u] != 0ub
            },
            Feature.ENQCMD => {
                self.flags[34u] != 0ub
            },
            Feature.AVX512ER => {
                self.flags[35u] != 0ub
            },
            Feature.F16C => {
                self.flags[37u] != 0ub
            },
            Feature.FMA => {
                self.flags[38u] != 0ub
            },
            Feature.FMA4 => {
                self.flags[39u] != 0ub
            },
            Feature.AVX512FP16 => {
                self.flags[40u] != 0ub
            },
            Feature.FSGSBASE => {
                self.flags[41u] != 0ub
            },
            Feature.FXSR => {
                self.flags[43u] != 0ub
            },
            Feature.GFNI => {
                self.flags[44u] != 0ub
            },
            Feature.HRESET => {
                self.flags[45u] != 0ub
            },
            Feature.AVX512IFMA => {
                self.flags[48u] != 0ub
            },
            Feature.INVPCID => {
                self.flags[49u] != 0ub
            },
            Feature.KL => {
                self.flags[50u] != 0ub
            },
            Feature.SAHF => {
                self.flags[51u] != 0ub
            },
            Feature.LWP => {
                self.flags[54u] != 0ub
            },
            Feature.LZCNT => {
                self.flags[55u] != 0ub
            },
            Feature.MMX => {
                self.flags[56u] != 0ub
            },
            Feature.MOVBE => {
                self.flags[57u] != 0ub
            },
            Feature.MOVDIR64B => {
                self.flags[58u] != 0ub
            },
            Feature.MOVDIRI => {
                self.flags[59u] != 0ub
            },
            Feature.MWAITX => {
                self.flags[60u] != 0ub
            },
            Feature.PCLMUL => {
                self.flags[62u] != 0ub
            },
            Feature.PCONFIG => {
                self.flags[63u] != 0ub
            },
            Feature.AVX512PF => {
                self.flags[64u] != 0ub
            },
            Feature.POPCNT => {
                self.flags[66u] != 0ub
            },
            Feature.PREFETCHI => {
                self.flags[67u] != 0ub
            },
            Feature.PREFETCHWT1 => {
                self.flags[68u] != 0ub
            },
            Feature.PRFCHW => {
                self.flags[69u] != 0ub
            },
            Feature.PTWRITE => {
                self.flags[70u] != 0ub
            },
            Feature.RAOINT => {
                self.flags[71u] != 0ub
            },
            Feature.RDPID => {
                self.flags[72u] != 0ub
            },
            Feature.RDPRU => {
                self.flags[73u] != 0ub
            },
            Feature.RDRND => {
                self.flags[74u] != 0ub
            },
            Feature.RDSEED => {
                self.flags[75u] != 0ub
            },
            Feature.RTM => {
                self.flags[76u] != 0ub
            },
            Feature.SERIALIZE => {
                self.flags[81u] != 0ub
            },
            Feature.SGX => {
                self.flags[82u] != 0ub
            },
            Feature.SHA => {
                self.flags[83u] != 0ub
            },
            Feature.SHA512 => {
                self.flags[84u] != 0ub
            },
            Feature.SM3 => {
                self.flags[86u] != 0ub
            },
            Feature.SM4 => {
                self.flags[87u] != 0ub
            },
            Feature.SSE4A => {
                self.flags[93u] != 0ub
            },
            Feature.TBM => {
                self.flags[98u] != 0ub
            },
            Feature.TSXLDTRK => {
                self.flags[99u] != 0ub
            },
            Feature.UINTR => {
                self.flags[101u] != 0ub
            },
            Feature.VAES => {
                self.flags[102u] != 0ub
            },
            Feature.AVX512VBMI => {
                self.flags[103u] != 0ub
            },
            Feature.AVX512VBMI2 => {
                self.flags[104u] != 0ub
            },
            Feature.AVX512VL => {
                self.flags[105u] != 0ub
            },
            Feature.AVX512VNNI => {
                self.flags[106u] != 0ub
            },
            Feature.AVX512VP2INTERSECT => {
                self.flags[107u] != 0ub
            },
            Feature.VPCLMULQDQ => {
                self.flags[108u] != 0ub
            },
            Feature.AVX512VPOPCNTDQ => {
                self.flags[109u] != 0ub
            },
            Feature.WAITPKG => {
                self.flags[110u] != 0ub
            },
            Feature.WBNOINVD => {
                self.flags[111u] != 0ub
            },
            Feature.WIDEKL => {
                self.flags[112u] != 0ub
            },
            Feature.X87 => {
                self.flags[114u] != 0ub
            },
            Feature.XOP => {
                self.flags[115u] != 0ub
            },
            Feature.XSAVE => {
                self.flags[116u] != 0ub
            },
            Feature.XSAVEC => {
                self.flags[117u] != 0ub
            },
            Feature.XSAVEOPT => {
                self.flags[118u] != 0ub
            },
            Feature.XSAVES => {
                self.flags[119u] != 0ub
            },
            Feature.BND_PREFIX => {
                self.flags[179u] != 0ub
            },
            Feature.Unknown => {
                false
            },
        }
    };
};
func enable(flags:Dsa[UByte], feature:Feature) {
    match feature do {
        Feature.CMOV => {
            flags[28u] = 1ub;
        },
        Feature.SSE => {
            flags[88u] = 1ub;
        },
        Feature.SSE2 => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.SSE3 => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
        },
        Feature.SSSE3 => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.SSE41 => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.SSE42 => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.V_3DNOW => {
            flags[1u] = 1ub;
            flags[56u] = 1ub;
        },
        Feature.ADX => {
            flags[3u] = 1ub;
        },
        Feature.AES => {
            flags[4u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.AMX_x2D_BF16 => {
            flags[5u] = 1ub;
            flags[9u] = 1ub;
        },
        Feature.AMX_x2D_COMPLEX => {
            flags[6u] = 1ub;
            flags[9u] = 1ub;
        },
        Feature.AMX_x2D_FP16 => {
            flags[7u] = 1ub;
            flags[9u] = 1ub;
        },
        Feature.AMX_x2D_INT8 => {
            flags[8u] = 1ub;
            flags[9u] = 1ub;
        },
        Feature.AMX_x2D_TILE => {
            flags[9u] = 1ub;
        },
        Feature.AVX => {
            flags[10u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX2 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX512F => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVXIFMA => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[13u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVXNECONVERT => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[14u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVXVNNI => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[15u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVXVNNIINT8 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[17u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVXVNNIINT16 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[16u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX512BF16 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[18u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX512BITALG => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[19u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.BMI => {
            flags[20u] = 1ub;
        },
        Feature.BMI2 => {
            flags[21u] = 1ub;
        },
        Feature.AVX512BW => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX512CD => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[23u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.CLDEMOTE => {
            flags[24u] = 1ub;
        },
        Feature.CLFLUSHOPT => {
            flags[25u] = 1ub;
        },
        Feature.CLWB => {
            flags[26u] = 1ub;
        },
        Feature.CLZERO => {
            flags[27u] = 1ub;
        },
        Feature.CMPCCXADD => {
            flags[29u] = 1ub;
        },
        Feature.CRC32 => {
            flags[30u] = 1ub;
        },
        Feature.CX8 => {
            flags[32u] = 1ub;
        },
        Feature.CX16 => {
            flags[31u] = 1ub;
            flags[32u] = 1ub;
        },
        Feature.AVX512DQ => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[33u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.ENQCMD => {
            flags[34u] = 1ub;
        },
        Feature.AVX512ER => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[35u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.F16C => {
            flags[10u] = 1ub;
            flags[37u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.FMA => {
            flags[10u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.FMA4 => {
            flags[10u] = 1ub;
            flags[39u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[93u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.AVX512FP16 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[22u] = 1ub;
            flags[33u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[40u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[105u] = 1ub;
        },
        Feature.FSGSBASE => {
            flags[41u] = 1ub;
        },
        Feature.FXSR => {
            flags[43u] = 1ub;
        },
        Feature.GFNI => {
            flags[44u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.HRESET => {
            flags[45u] = 1ub;
        },
        Feature.AVX512IFMA => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[48u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.INVPCID => {
            flags[49u] = 1ub;
        },
        Feature.KL => {
            flags[50u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.SAHF => {
            flags[51u] = 1ub;
        },
        Feature.LWP => {
            flags[54u] = 1ub;
        },
        Feature.LZCNT => {
            flags[55u] = 1ub;
        },
        Feature.MMX => {
            flags[56u] = 1ub;
        },
        Feature.MOVBE => {
            flags[57u] = 1ub;
        },
        Feature.MOVDIR64B => {
            flags[58u] = 1ub;
        },
        Feature.MOVDIRI => {
            flags[59u] = 1ub;
        },
        Feature.MWAITX => {
            flags[60u] = 1ub;
        },
        Feature.PCLMUL => {
            flags[62u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.PCONFIG => {
            flags[63u] = 1ub;
        },
        Feature.AVX512PF => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[64u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.POPCNT => {
            flags[66u] = 1ub;
        },
        Feature.PREFETCHI => {
            flags[67u] = 1ub;
        },
        Feature.PREFETCHWT1 => {
            flags[68u] = 1ub;
        },
        Feature.PRFCHW => {
            flags[69u] = 1ub;
        },
        Feature.PTWRITE => {
            flags[70u] = 1ub;
        },
        Feature.RAOINT => {
            flags[71u] = 1ub;
        },
        Feature.RDPID => {
            flags[72u] = 1ub;
        },
        Feature.RDPRU => {
            flags[73u] = 1ub;
        },
        Feature.RDRND => {
            flags[74u] = 1ub;
        },
        Feature.RDSEED => {
            flags[75u] = 1ub;
        },
        Feature.RTM => {
            flags[76u] = 1ub;
        },
        Feature.SERIALIZE => {
            flags[81u] = 1ub;
        },
        Feature.SGX => {
            flags[82u] = 1ub;
        },
        Feature.SHA => {
            flags[83u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
        },
        Feature.SHA512 => {
            flags[10u] = 1ub;
            flags[84u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.SM3 => {
            flags[10u] = 1ub;
            flags[86u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.SM4 => {
            flags[10u] = 1ub;
            flags[87u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
        },
        Feature.SSE4A => {
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[93u] = 1ub;
        },
        Feature.TBM => {
            flags[98u] = 1ub;
        },
        Feature.TSXLDTRK => {
            flags[99u] = 1ub;
        },
        Feature.UINTR => {
            flags[101u] = 1ub;
        },
        Feature.VAES => {
            flags[4u] = 1ub;
            flags[10u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[102u] = 1ub;
        },
        Feature.AVX512VBMI => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[103u] = 1ub;
        },
        Feature.AVX512VBMI2 => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[104u] = 1ub;
        },
        Feature.AVX512VL => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[105u] = 1ub;
        },
        Feature.AVX512VNNI => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[106u] = 1ub;
        },
        Feature.AVX512VP2INTERSECT => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[107u] = 1ub;
        },
        Feature.VPCLMULQDQ => {
            flags[10u] = 1ub;
            flags[62u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[108u] = 1ub;
        },
        Feature.AVX512VPOPCNTDQ => {
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[109u] = 1ub;
        },
        Feature.WAITPKG => {
            flags[110u] = 1ub;
        },
        Feature.WBNOINVD => {
            flags[111u] = 1ub;
        },
        Feature.WIDEKL => {
            flags[50u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[112u] = 1ub;
        },
        Feature.X87 => {
            flags[114u] = 1ub;
        },
        Feature.XOP => {
            flags[10u] = 1ub;
            flags[39u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[93u] = 1ub;
            flags[95u] = 1ub;
            flags[115u] = 1ub;
        },
        Feature.XSAVE => {
            flags[116u] = 1ub;
        },
        Feature.XSAVEC => {
            flags[116u] = 1ub;
            flags[117u] = 1ub;
        },
        Feature.XSAVEOPT => {
            flags[116u] = 1ub;
            flags[118u] = 1ub;
        },
        Feature.XSAVES => {
            flags[116u] = 1ub;
            flags[119u] = 1ub;
        },
        Feature.BND_PREFIX => {
            flags[179u] = 1ub;
        },
        Feature.Unknown => {
        },
    }
};
func initialize(selected:Dsa[Feature], profile:Profile, all_features:Bool):Active {
    let flags = Dsa[UByte; 180u];
    match profile do {
        Profile.Baseline16 => {
            flags[120u] = 1ub;
        },
        Profile.Baseline32 => {
            flags[121u] = 1ub;
        },
        Profile.Baseline64 => {
            flags[122u] = 1ub;
        },
        Profile.X86_64V2 => {
            flags[122u] = 1ub;
            flags[28u] = 1ub;
            flags[30u] = 1ub;
            flags[32u] = 1ub;
            flags[31u] = 1ub;
            flags[32u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[56u] = 1ub;
            flags[61u] = 1ub;
            flags[66u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[113u] = 1ub;
            flags[114u] = 1ub;
        },
        Profile.X86_64V3 => {
            flags[122u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[20u] = 1ub;
            flags[21u] = 1ub;
            flags[28u] = 1ub;
            flags[30u] = 1ub;
            flags[32u] = 1ub;
            flags[31u] = 1ub;
            flags[32u] = 1ub;
            flags[10u] = 1ub;
            flags[37u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[10u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[55u] = 1ub;
            flags[56u] = 1ub;
            flags[57u] = 1ub;
            flags[61u] = 1ub;
            flags[66u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[113u] = 1ub;
            flags[114u] = 1ub;
            flags[116u] = 1ub;
        },
        Profile.X86_64V4 => {
            flags[122u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[20u] = 1ub;
            flags[21u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[22u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[23u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[28u] = 1ub;
            flags[30u] = 1ub;
            flags[32u] = 1ub;
            flags[31u] = 1ub;
            flags[32u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[33u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[10u] = 1ub;
            flags[37u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[10u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[43u] = 1ub;
            flags[51u] = 1ub;
            flags[55u] = 1ub;
            flags[56u] = 1ub;
            flags[57u] = 1ub;
            flags[61u] = 1ub;
            flags[66u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[10u] = 1ub;
            flags[11u] = 1ub;
            flags[12u] = 1ub;
            flags[37u] = 1ub;
            flags[38u] = 1ub;
            flags[88u] = 1ub;
            flags[89u] = 1ub;
            flags[90u] = 1ub;
            flags[91u] = 1ub;
            flags[92u] = 1ub;
            flags[95u] = 1ub;
            flags[105u] = 1ub;
            flags[113u] = 1ub;
            flags[114u] = 1ub;
            flags[116u] = 1ub;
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
        enable(flags, Feature.CMOV);
        enable(flags, Feature.SSE);
        enable(flags, Feature.SSE2);
        enable(flags, Feature.SSE3);
        enable(flags, Feature.SSSE3);
        enable(flags, Feature.SSE41);
        enable(flags, Feature.SSE42);
        enable(flags, Feature.V_3DNOW);
        enable(flags, Feature.ADX);
        enable(flags, Feature.AES);
        enable(flags, Feature.AMX_x2D_BF16);
        enable(flags, Feature.AMX_x2D_COMPLEX);
        enable(flags, Feature.AMX_x2D_FP16);
        enable(flags, Feature.AMX_x2D_INT8);
        enable(flags, Feature.AMX_x2D_TILE);
        enable(flags, Feature.AVX);
        enable(flags, Feature.AVX2);
        enable(flags, Feature.AVX512F);
        enable(flags, Feature.AVXIFMA);
        enable(flags, Feature.AVXNECONVERT);
        enable(flags, Feature.AVXVNNI);
        enable(flags, Feature.AVXVNNIINT8);
        enable(flags, Feature.AVXVNNIINT16);
        enable(flags, Feature.AVX512BF16);
        enable(flags, Feature.AVX512BITALG);
        enable(flags, Feature.BMI);
        enable(flags, Feature.BMI2);
        enable(flags, Feature.AVX512BW);
        enable(flags, Feature.AVX512CD);
        enable(flags, Feature.CLDEMOTE);
        enable(flags, Feature.CLFLUSHOPT);
        enable(flags, Feature.CLWB);
        enable(flags, Feature.CLZERO);
        enable(flags, Feature.CMPCCXADD);
        enable(flags, Feature.CRC32);
        enable(flags, Feature.CX8);
        enable(flags, Feature.CX16);
        enable(flags, Feature.AVX512DQ);
        enable(flags, Feature.ENQCMD);
        enable(flags, Feature.AVX512ER);
        enable(flags, Feature.F16C);
        enable(flags, Feature.FMA);
        enable(flags, Feature.FMA4);
        enable(flags, Feature.AVX512FP16);
        enable(flags, Feature.FSGSBASE);
        enable(flags, Feature.FXSR);
        enable(flags, Feature.GFNI);
        enable(flags, Feature.HRESET);
        enable(flags, Feature.AVX512IFMA);
        enable(flags, Feature.INVPCID);
        enable(flags, Feature.KL);
        enable(flags, Feature.SAHF);
        enable(flags, Feature.LWP);
        enable(flags, Feature.LZCNT);
        enable(flags, Feature.MMX);
        enable(flags, Feature.MOVBE);
        enable(flags, Feature.MOVDIR64B);
        enable(flags, Feature.MOVDIRI);
        enable(flags, Feature.MWAITX);
        enable(flags, Feature.PCLMUL);
        enable(flags, Feature.PCONFIG);
        enable(flags, Feature.AVX512PF);
        enable(flags, Feature.POPCNT);
        enable(flags, Feature.PREFETCHI);
        enable(flags, Feature.PREFETCHWT1);
        enable(flags, Feature.PRFCHW);
        enable(flags, Feature.PTWRITE);
        enable(flags, Feature.RAOINT);
        enable(flags, Feature.RDPID);
        enable(flags, Feature.RDPRU);
        enable(flags, Feature.RDRND);
        enable(flags, Feature.RDSEED);
        enable(flags, Feature.RTM);
        enable(flags, Feature.SERIALIZE);
        enable(flags, Feature.SGX);
        enable(flags, Feature.SHA);
        enable(flags, Feature.SHA512);
        enable(flags, Feature.SM3);
        enable(flags, Feature.SM4);
        enable(flags, Feature.SSE4A);
        enable(flags, Feature.TBM);
        enable(flags, Feature.TSXLDTRK);
        enable(flags, Feature.UINTR);
        enable(flags, Feature.VAES);
        enable(flags, Feature.AVX512VBMI);
        enable(flags, Feature.AVX512VBMI2);
        enable(flags, Feature.AVX512VL);
        enable(flags, Feature.AVX512VNNI);
        enable(flags, Feature.AVX512VP2INTERSECT);
        enable(flags, Feature.VPCLMULQDQ);
        enable(flags, Feature.AVX512VPOPCNTDQ);
        enable(flags, Feature.WAITPKG);
        enable(flags, Feature.WBNOINVD);
        enable(flags, Feature.WIDEKL);
        enable(flags, Feature.X87);
        enable(flags, Feature.XOP);
        enable(flags, Feature.XSAVE);
        enable(flags, Feature.XSAVEC);
        enable(flags, Feature.XSAVEOPT);
        enable(flags, Feature.XSAVES);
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
