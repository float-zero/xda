# GENERATED directly by LLVM 17.0.6 -gen-xda-fixed-catalog.
import tables from "../../core/exec";
import names from "../../core/names";
import regs from "../../core/regs";
@repr(USize) enum Register {
    NoRegister = 0,
    APSR = 1,
    APSR_NZCV = 2,
    CPSR = 3,
    FPCXTNS = 4,
    FPCXTS = 5,
    FPEXC = 6,
    FPINST = 7,
    FPSCR = 8,
    FPSCR_NZCV = 9,
    FPSCR_NZCVQC = 10,
    FPSID = 11,
    ITSTATE = 12,
    LR = 13,
    PC = 14,
    RA_AUTH_CODE = 15,
    SP = 16,
    SPSR = 17,
    VPR = 18,
    ZR = 19,
    D0 = 20,
    D1 = 21,
    D2 = 22,
    D3 = 23,
    D4 = 24,
    D5 = 25,
    D6 = 26,
    D7 = 27,
    D8 = 28,
    D9 = 29,
    D10 = 30,
    D11 = 31,
    D12 = 32,
    D13 = 33,
    D14 = 34,
    D15 = 35,
    D16 = 36,
    D17 = 37,
    D18 = 38,
    D19 = 39,
    D20 = 40,
    D21 = 41,
    D22 = 42,
    D23 = 43,
    D24 = 44,
    D25 = 45,
    D26 = 46,
    D27 = 47,
    D28 = 48,
    D29 = 49,
    D30 = 50,
    D31 = 51,
    FPINST2 = 52,
    MVFR0 = 53,
    MVFR1 = 54,
    MVFR2 = 55,
    P0 = 56,
    Q0 = 57,
    Q1 = 58,
    Q2 = 59,
    Q3 = 60,
    Q4 = 61,
    Q5 = 62,
    Q6 = 63,
    Q7 = 64,
    Q8 = 65,
    Q9 = 66,
    Q10 = 67,
    Q11 = 68,
    Q12 = 69,
    Q13 = 70,
    Q14 = 71,
    Q15 = 72,
    R0 = 73,
    R1 = 74,
    R2 = 75,
    R3 = 76,
    R4 = 77,
    R5 = 78,
    R6 = 79,
    R7 = 80,
    R8 = 81,
    R9 = 82,
    R10 = 83,
    R11 = 84,
    R12 = 85,
    S0 = 86,
    S1 = 87,
    S2 = 88,
    S3 = 89,
    S4 = 90,
    S5 = 91,
    S6 = 92,
    S7 = 93,
    S8 = 94,
    S9 = 95,
    S10 = 96,
    S11 = 97,
    S12 = 98,
    S13 = 99,
    S14 = 100,
    S15 = 101,
    S16 = 102,
    S17 = 103,
    S18 = 104,
    S19 = 105,
    S20 = 106,
    S21 = 107,
    S22 = 108,
    S23 = 109,
    S24 = 110,
    S25 = 111,
    S26 = 112,
    S27 = 113,
    S28 = 114,
    S29 = 115,
    S30 = 116,
    S31 = 117,
    D0_D2 = 118,
    D1_D3 = 119,
    D2_D4 = 120,
    D3_D5 = 121,
    D4_D6 = 122,
    D5_D7 = 123,
    D6_D8 = 124,
    D7_D9 = 125,
    D8_D10 = 126,
    D9_D11 = 127,
    D10_D12 = 128,
    D11_D13 = 129,
    D12_D14 = 130,
    D13_D15 = 131,
    D14_D16 = 132,
    D15_D17 = 133,
    D16_D18 = 134,
    D17_D19 = 135,
    D18_D20 = 136,
    D19_D21 = 137,
    D20_D22 = 138,
    D21_D23 = 139,
    D22_D24 = 140,
    D23_D25 = 141,
    D24_D26 = 142,
    D25_D27 = 143,
    D26_D28 = 144,
    D27_D29 = 145,
    D28_D30 = 146,
    D29_D31 = 147,
    Q0_Q1 = 148,
    Q1_Q2 = 149,
    Q2_Q3 = 150,
    Q3_Q4 = 151,
    Q4_Q5 = 152,
    Q5_Q6 = 153,
    Q6_Q7 = 154,
    Q7_Q8 = 155,
    Q8_Q9 = 156,
    Q9_Q10 = 157,
    Q10_Q11 = 158,
    Q11_Q12 = 159,
    Q12_Q13 = 160,
    Q13_Q14 = 161,
    Q14_Q15 = 162,
    Q0_Q1_Q2_Q3 = 163,
    Q1_Q2_Q3_Q4 = 164,
    Q2_Q3_Q4_Q5 = 165,
    Q3_Q4_Q5_Q6 = 166,
    Q4_Q5_Q6_Q7 = 167,
    Q5_Q6_Q7_Q8 = 168,
    Q6_Q7_Q8_Q9 = 169,
    Q7_Q8_Q9_Q10 = 170,
    Q8_Q9_Q10_Q11 = 171,
    Q9_Q10_Q11_Q12 = 172,
    Q10_Q11_Q12_Q13 = 173,
    Q11_Q12_Q13_Q14 = 174,
    Q12_Q13_Q14_Q15 = 175,
    R0_R1 = 176,
    R2_R3 = 177,
    R4_R5 = 178,
    R6_R7 = 179,
    R8_R9 = 180,
    R10_R11 = 181,
    R12_SP = 182,
    D0_D1_D2 = 183,
    D1_D2_D3 = 184,
    D2_D3_D4 = 185,
    D3_D4_D5 = 186,
    D4_D5_D6 = 187,
    D5_D6_D7 = 188,
    D6_D7_D8 = 189,
    D7_D8_D9 = 190,
    D8_D9_D10 = 191,
    D9_D10_D11 = 192,
    D10_D11_D12 = 193,
    D11_D12_D13 = 194,
    D12_D13_D14 = 195,
    D13_D14_D15 = 196,
    D14_D15_D16 = 197,
    D15_D16_D17 = 198,
    D16_D17_D18 = 199,
    D17_D18_D19 = 200,
    D18_D19_D20 = 201,
    D19_D20_D21 = 202,
    D20_D21_D22 = 203,
    D21_D22_D23 = 204,
    D22_D23_D24 = 205,
    D23_D24_D25 = 206,
    D24_D25_D26 = 207,
    D25_D26_D27 = 208,
    D26_D27_D28 = 209,
    D27_D28_D29 = 210,
    D28_D29_D30 = 211,
    D29_D30_D31 = 212,
    D0_D2_D4 = 213,
    D1_D3_D5 = 214,
    D2_D4_D6 = 215,
    D3_D5_D7 = 216,
    D4_D6_D8 = 217,
    D5_D7_D9 = 218,
    D6_D8_D10 = 219,
    D7_D9_D11 = 220,
    D8_D10_D12 = 221,
    D9_D11_D13 = 222,
    D10_D12_D14 = 223,
    D11_D13_D15 = 224,
    D12_D14_D16 = 225,
    D13_D15_D17 = 226,
    D14_D16_D18 = 227,
    D15_D17_D19 = 228,
    D16_D18_D20 = 229,
    D17_D19_D21 = 230,
    D18_D20_D22 = 231,
    D19_D21_D23 = 232,
    D20_D22_D24 = 233,
    D21_D23_D25 = 234,
    D22_D24_D26 = 235,
    D23_D25_D27 = 236,
    D24_D26_D28 = 237,
    D25_D27_D29 = 238,
    D26_D28_D30 = 239,
    D27_D29_D31 = 240,
    D0_D2_D4_D6 = 241,
    D1_D3_D5_D7 = 242,
    D2_D4_D6_D8 = 243,
    D3_D5_D7_D9 = 244,
    D4_D6_D8_D10 = 245,
    D5_D7_D9_D11 = 246,
    D6_D8_D10_D12 = 247,
    D7_D9_D11_D13 = 248,
    D8_D10_D12_D14 = 249,
    D9_D11_D13_D15 = 250,
    D10_D12_D14_D16 = 251,
    D11_D13_D15_D17 = 252,
    D12_D14_D16_D18 = 253,
    D13_D15_D17_D19 = 254,
    D14_D16_D18_D20 = 255,
    D15_D17_D19_D21 = 256,
    D16_D18_D20_D22 = 257,
    D17_D19_D21_D23 = 258,
    D18_D20_D22_D24 = 259,
    D19_D21_D23_D25 = 260,
    D20_D22_D24_D26 = 261,
    D21_D23_D25_D27 = 262,
    D22_D24_D26_D28 = 263,
    D23_D25_D27_D29 = 264,
    D24_D26_D28_D30 = 265,
    D25_D27_D29_D31 = 266,
    D1_D2 = 267,
    D3_D4 = 268,
    D5_D6 = 269,
    D7_D8 = 270,
    D9_D10 = 271,
    D11_D12 = 272,
    D13_D14 = 273,
    D15_D16 = 274,
    D17_D18 = 275,
    D19_D20 = 276,
    D21_D22 = 277,
    D23_D24 = 278,
    D25_D26 = 279,
    D27_D28 = 280,
    D29_D30 = 281,
    D1_D2_D3_D4 = 282,
    D3_D4_D5_D6 = 283,
    D5_D6_D7_D8 = 284,
    D7_D8_D9_D10 = 285,
    D9_D10_D11_D12 = 286,
    D11_D12_D13_D14 = 287,
    D13_D14_D15_D16 = 288,
    D15_D16_D17_D18 = 289,
    D17_D18_D19_D20 = 290,
    D19_D20_D21_D22 = 291,
    D21_D22_D23_D24 = 292,
    D23_D24_D25_D26 = 293,
    D25_D26_D27_D28 = 294,
    D27_D28_D29_D30 = 295,
    Unknown = 2147483647,
};
impl Register {
    func name(self):Str {
        match self do {
            Register.NoRegister => {
                Str("")
            },
            Register.APSR => {
                Str("apsr")
            },
            Register.APSR_NZCV => {
                Str("apsr_nzcv")
            },
            Register.CPSR => {
                Str("cpsr")
            },
            Register.FPCXTNS => {
                Str("fpcxtns")
            },
            Register.FPCXTS => {
                Str("fpcxts")
            },
            Register.FPEXC => {
                Str("fpexc")
            },
            Register.FPINST => {
                Str("fpinst")
            },
            Register.FPSCR => {
                Str("fpscr")
            },
            Register.FPSCR_NZCV => {
                Str("fpscr_nzcv")
            },
            Register.FPSCR_NZCVQC => {
                Str("fpscr_nzcvqc")
            },
            Register.FPSID => {
                Str("fpsid")
            },
            Register.ITSTATE => {
                Str("itstate")
            },
            Register.LR => {
                Str("lr")
            },
            Register.PC => {
                Str("pc")
            },
            Register.RA_AUTH_CODE => {
                Str("ra_auth_code")
            },
            Register.SP => {
                Str("sp")
            },
            Register.SPSR => {
                Str("spsr")
            },
            Register.VPR => {
                Str("vpr")
            },
            Register.ZR => {
                Str("zr")
            },
            Register.D0 => {
                Str("d0")
            },
            Register.D1 => {
                Str("d1")
            },
            Register.D2 => {
                Str("d2")
            },
            Register.D3 => {
                Str("d3")
            },
            Register.D4 => {
                Str("d4")
            },
            Register.D5 => {
                Str("d5")
            },
            Register.D6 => {
                Str("d6")
            },
            Register.D7 => {
                Str("d7")
            },
            Register.D8 => {
                Str("d8")
            },
            Register.D9 => {
                Str("d9")
            },
            Register.D10 => {
                Str("d10")
            },
            Register.D11 => {
                Str("d11")
            },
            Register.D12 => {
                Str("d12")
            },
            Register.D13 => {
                Str("d13")
            },
            Register.D14 => {
                Str("d14")
            },
            Register.D15 => {
                Str("d15")
            },
            Register.D16 => {
                Str("d16")
            },
            Register.D17 => {
                Str("d17")
            },
            Register.D18 => {
                Str("d18")
            },
            Register.D19 => {
                Str("d19")
            },
            Register.D20 => {
                Str("d20")
            },
            Register.D21 => {
                Str("d21")
            },
            Register.D22 => {
                Str("d22")
            },
            Register.D23 => {
                Str("d23")
            },
            Register.D24 => {
                Str("d24")
            },
            Register.D25 => {
                Str("d25")
            },
            Register.D26 => {
                Str("d26")
            },
            Register.D27 => {
                Str("d27")
            },
            Register.D28 => {
                Str("d28")
            },
            Register.D29 => {
                Str("d29")
            },
            Register.D30 => {
                Str("d30")
            },
            Register.D31 => {
                Str("d31")
            },
            Register.FPINST2 => {
                Str("fpinst2")
            },
            Register.MVFR0 => {
                Str("mvfr0")
            },
            Register.MVFR1 => {
                Str("mvfr1")
            },
            Register.MVFR2 => {
                Str("mvfr2")
            },
            Register.P0 => {
                Str("p0")
            },
            Register.Q0 => {
                Str("q0")
            },
            Register.Q1 => {
                Str("q1")
            },
            Register.Q2 => {
                Str("q2")
            },
            Register.Q3 => {
                Str("q3")
            },
            Register.Q4 => {
                Str("q4")
            },
            Register.Q5 => {
                Str("q5")
            },
            Register.Q6 => {
                Str("q6")
            },
            Register.Q7 => {
                Str("q7")
            },
            Register.Q8 => {
                Str("q8")
            },
            Register.Q9 => {
                Str("q9")
            },
            Register.Q10 => {
                Str("q10")
            },
            Register.Q11 => {
                Str("q11")
            },
            Register.Q12 => {
                Str("q12")
            },
            Register.Q13 => {
                Str("q13")
            },
            Register.Q14 => {
                Str("q14")
            },
            Register.Q15 => {
                Str("q15")
            },
            Register.R0 => {
                Str("r0")
            },
            Register.R1 => {
                Str("r1")
            },
            Register.R2 => {
                Str("r2")
            },
            Register.R3 => {
                Str("r3")
            },
            Register.R4 => {
                Str("r4")
            },
            Register.R5 => {
                Str("r5")
            },
            Register.R6 => {
                Str("r6")
            },
            Register.R7 => {
                Str("r7")
            },
            Register.R8 => {
                Str("r8")
            },
            Register.R9 => {
                Str("r9")
            },
            Register.R10 => {
                Str("r10")
            },
            Register.R11 => {
                Str("r11")
            },
            Register.R12 => {
                Str("r12")
            },
            Register.S0 => {
                Str("s0")
            },
            Register.S1 => {
                Str("s1")
            },
            Register.S2 => {
                Str("s2")
            },
            Register.S3 => {
                Str("s3")
            },
            Register.S4 => {
                Str("s4")
            },
            Register.S5 => {
                Str("s5")
            },
            Register.S6 => {
                Str("s6")
            },
            Register.S7 => {
                Str("s7")
            },
            Register.S8 => {
                Str("s8")
            },
            Register.S9 => {
                Str("s9")
            },
            Register.S10 => {
                Str("s10")
            },
            Register.S11 => {
                Str("s11")
            },
            Register.S12 => {
                Str("s12")
            },
            Register.S13 => {
                Str("s13")
            },
            Register.S14 => {
                Str("s14")
            },
            Register.S15 => {
                Str("s15")
            },
            Register.S16 => {
                Str("s16")
            },
            Register.S17 => {
                Str("s17")
            },
            Register.S18 => {
                Str("s18")
            },
            Register.S19 => {
                Str("s19")
            },
            Register.S20 => {
                Str("s20")
            },
            Register.S21 => {
                Str("s21")
            },
            Register.S22 => {
                Str("s22")
            },
            Register.S23 => {
                Str("s23")
            },
            Register.S24 => {
                Str("s24")
            },
            Register.S25 => {
                Str("s25")
            },
            Register.S26 => {
                Str("s26")
            },
            Register.S27 => {
                Str("s27")
            },
            Register.S28 => {
                Str("s28")
            },
            Register.S29 => {
                Str("s29")
            },
            Register.S30 => {
                Str("s30")
            },
            Register.S31 => {
                Str("s31")
            },
            Register.D0_D2 => {
                Str("d0_d2")
            },
            Register.D1_D3 => {
                Str("d1_d3")
            },
            Register.D2_D4 => {
                Str("d2_d4")
            },
            Register.D3_D5 => {
                Str("d3_d5")
            },
            Register.D4_D6 => {
                Str("d4_d6")
            },
            Register.D5_D7 => {
                Str("d5_d7")
            },
            Register.D6_D8 => {
                Str("d6_d8")
            },
            Register.D7_D9 => {
                Str("d7_d9")
            },
            Register.D8_D10 => {
                Str("d8_d10")
            },
            Register.D9_D11 => {
                Str("d9_d11")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            Register.D10_D12 => {
                Str("d10_d12")
            },
            Register.D11_D13 => {
                Str("d11_d13")
            },
            Register.D12_D14 => {
                Str("d12_d14")
            },
            Register.D13_D15 => {
                Str("d13_d15")
            },
            Register.D14_D16 => {
                Str("d14_d16")
            },
            Register.D15_D17 => {
                Str("d15_d17")
            },
            Register.D16_D18 => {
                Str("d16_d18")
            },
            Register.D17_D19 => {
                Str("d17_d19")
            },
            Register.D18_D20 => {
                Str("d18_d20")
            },
            Register.D19_D21 => {
                Str("d19_d21")
            },
            Register.D20_D22 => {
                Str("d20_d22")
            },
            Register.D21_D23 => {
                Str("d21_d23")
            },
            Register.D22_D24 => {
                Str("d22_d24")
            },
            Register.D23_D25 => {
                Str("d23_d25")
            },
            Register.D24_D26 => {
                Str("d24_d26")
            },
            Register.D25_D27 => {
                Str("d25_d27")
            },
            Register.D26_D28 => {
                Str("d26_d28")
            },
            Register.D27_D29 => {
                Str("d27_d29")
            },
            Register.D28_D30 => {
                Str("d28_d30")
            },
            Register.D29_D31 => {
                Str("d29_d31")
            },
            Register.Q0_Q1 => {
                Str("q0_q1")
            },
            Register.Q1_Q2 => {
                Str("q1_q2")
            },
            Register.Q2_Q3 => {
                Str("q2_q3")
            },
            Register.Q3_Q4 => {
                Str("q3_q4")
            },
            Register.Q4_Q5 => {
                Str("q4_q5")
            },
            Register.Q5_Q6 => {
                Str("q5_q6")
            },
            Register.Q6_Q7 => {
                Str("q6_q7")
            },
            Register.Q7_Q8 => {
                Str("q7_q8")
            },
            Register.Q8_Q9 => {
                Str("q8_q9")
            },
            Register.Q9_Q10 => {
                Str("q9_q10")
            },
            Register.Q10_Q11 => {
                Str("q10_q11")
            },
            Register.Q11_Q12 => {
                Str("q11_q12")
            },
            Register.Q12_Q13 => {
                Str("q12_q13")
            },
            Register.Q13_Q14 => {
                Str("q13_q14")
            },
            Register.Q14_Q15 => {
                Str("q14_q15")
            },
            Register.Q0_Q1_Q2_Q3 => {
                Str("q0_q1_q2_q3")
            },
            Register.Q1_Q2_Q3_Q4 => {
                Str("q1_q2_q3_q4")
            },
            Register.Q2_Q3_Q4_Q5 => {
                Str("q2_q3_q4_q5")
            },
            Register.Q3_Q4_Q5_Q6 => {
                Str("q3_q4_q5_q6")
            },
            Register.Q4_Q5_Q6_Q7 => {
                Str("q4_q5_q6_q7")
            },
            Register.Q5_Q6_Q7_Q8 => {
                Str("q5_q6_q7_q8")
            },
            Register.Q6_Q7_Q8_Q9 => {
                Str("q6_q7_q8_q9")
            },
            Register.Q7_Q8_Q9_Q10 => {
                Str("q7_q8_q9_q10")
            },
            Register.Q8_Q9_Q10_Q11 => {
                Str("q8_q9_q10_q11")
            },
            Register.Q9_Q10_Q11_Q12 => {
                Str("q9_q10_q11_q12")
            },
            Register.Q10_Q11_Q12_Q13 => {
                Str("q10_q11_q12_q13")
            },
            Register.Q11_Q12_Q13_Q14 => {
                Str("q11_q12_q13_q14")
            },
            Register.Q12_Q13_Q14_Q15 => {
                Str("q12_q13_q14_q15")
            },
            Register.R0_R1 => {
                Str("r0_r1")
            },
            Register.R2_R3 => {
                Str("r2_r3")
            },
            Register.R4_R5 => {
                Str("r4_r5")
            },
            Register.R6_R7 => {
                Str("r6_r7")
            },
            Register.R8_R9 => {
                Str("r8_r9")
            },
            Register.R10_R11 => {
                Str("r10_r11")
            },
            Register.R12_SP => {
                Str("r12_sp")
            },
            Register.D0_D1_D2 => {
                Str("d0_d1_d2")
            },
            Register.D1_D2_D3 => {
                Str("d1_d2_d3")
            },
            Register.D2_D3_D4 => {
                Str("d2_d3_d4")
            },
            Register.D3_D4_D5 => {
                Str("d3_d4_d5")
            },
            Register.D4_D5_D6 => {
                Str("d4_d5_d6")
            },
            Register.D5_D6_D7 => {
                Str("d5_d6_d7")
            },
            Register.D6_D7_D8 => {
                Str("d6_d7_d8")
            },
            Register.D7_D8_D9 => {
                Str("d7_d8_d9")
            },
            Register.D8_D9_D10 => {
                Str("d8_d9_d10")
            },
            Register.D9_D10_D11 => {
                Str("d9_d10_d11")
            },
            Register.D10_D11_D12 => {
                Str("d10_d11_d12")
            },
            Register.D11_D12_D13 => {
                Str("d11_d12_d13")
            },
            Register.D12_D13_D14 => {
                Str("d12_d13_d14")
            },
            Register.D13_D14_D15 => {
                Str("d13_d14_d15")
            },
            Register.D14_D15_D16 => {
                Str("d14_d15_d16")
            },
            Register.D15_D16_D17 => {
                Str("d15_d16_d17")
            },
            Register.D16_D17_D18 => {
                Str("d16_d17_d18")
            },
            Register.D17_D18_D19 => {
                Str("d17_d18_d19")
            },
            Register.D18_D19_D20 => {
                Str("d18_d19_d20")
            },
            Register.D19_D20_D21 => {
                Str("d19_d20_d21")
            },
            Register.D20_D21_D22 => {
                Str("d20_d21_d22")
            },
            Register.D21_D22_D23 => {
                Str("d21_d22_d23")
            },
            Register.D22_D23_D24 => {
                Str("d22_d23_d24")
            },
            Register.D23_D24_D25 => {
                Str("d23_d24_d25")
            },
            Register.D24_D25_D26 => {
                Str("d24_d25_d26")
            },
            Register.D25_D26_D27 => {
                Str("d25_d26_d27")
            },
            Register.D26_D27_D28 => {
                Str("d26_d27_d28")
            },
            Register.D27_D28_D29 => {
                Str("d27_d28_d29")
            },
            Register.D28_D29_D30 => {
                Str("d28_d29_d30")
            },
            Register.D29_D30_D31 => {
                Str("d29_d30_d31")
            },
            Register.D0_D2_D4 => {
                Str("d0_d2_d4")
            },
            Register.D1_D3_D5 => {
                Str("d1_d3_d5")
            },
            Register.D2_D4_D6 => {
                Str("d2_d4_d6")
            },
            Register.D3_D5_D7 => {
                Str("d3_d5_d7")
            },
            Register.D4_D6_D8 => {
                Str("d4_d6_d8")
            },
            Register.D5_D7_D9 => {
                Str("d5_d7_d9")
            },
            Register.D6_D8_D10 => {
                Str("d6_d8_d10")
            },
            Register.D7_D9_D11 => {
                Str("d7_d9_d11")
            },
            Register.D8_D10_D12 => {
                Str("d8_d10_d12")
            },
            Register.D9_D11_D13 => {
                Str("d9_d11_d13")
            },
            Register.D10_D12_D14 => {
                Str("d10_d12_d14")
            },
            Register.D11_D13_D15 => {
                Str("d11_d13_d15")
            },
            Register.D12_D14_D16 => {
                Str("d12_d14_d16")
            },
            Register.D13_D15_D17 => {
                Str("d13_d15_d17")
            },
            Register.D14_D16_D18 => {
                Str("d14_d16_d18")
            },
            Register.D15_D17_D19 => {
                Str("d15_d17_d19")
            },
            Register.D16_D18_D20 => {
                Str("d16_d18_d20")
            },
            Register.D17_D19_D21 => {
                Str("d17_d19_d21")
            },
            Register.D18_D20_D22 => {
                Str("d18_d20_d22")
            },
            Register.D19_D21_D23 => {
                Str("d19_d21_d23")
            },
            Register.D20_D22_D24 => {
                Str("d20_d22_d24")
            },
            Register.D21_D23_D25 => {
                Str("d21_d23_d25")
            },
            Register.D22_D24_D26 => {
                Str("d22_d24_d26")
            },
            Register.D23_D25_D27 => {
                Str("d23_d25_d27")
            },
            Register.D24_D26_D28 => {
                Str("d24_d26_d28")
            },
            Register.D25_D27_D29 => {
                Str("d25_d27_d29")
            },
            Register.D26_D28_D30 => {
                Str("d26_d28_d30")
            },
            Register.D27_D29_D31 => {
                Str("d27_d29_d31")
            },
            Register.D0_D2_D4_D6 => {
                Str("d0_d2_d4_d6")
            },
            Register.D1_D3_D5_D7 => {
                Str("d1_d3_d5_d7")
            },
            Register.D2_D4_D6_D8 => {
                Str("d2_d4_d6_d8")
            },
            Register.D3_D5_D7_D9 => {
                Str("d3_d5_d7_d9")
            },
            Register.D4_D6_D8_D10 => {
                Str("d4_d6_d8_d10")
            },
            Register.D5_D7_D9_D11 => {
                Str("d5_d7_d9_d11")
            },
            Register.D6_D8_D10_D12 => {
                Str("d6_d8_d10_d12")
            },
            Register.D7_D9_D11_D13 => {
                Str("d7_d9_d11_d13")
            },
            Register.D8_D10_D12_D14 => {
                Str("d8_d10_d12_d14")
            },
            Register.D9_D11_D13_D15 => {
                Str("d9_d11_d13_d15")
            },
            Register.D10_D12_D14_D16 => {
                Str("d10_d12_d14_d16")
            },
            Register.D11_D13_D15_D17 => {
                Str("d11_d13_d15_d17")
            },
            Register.D12_D14_D16_D18 => {
                Str("d12_d14_d16_d18")
            },
            Register.D13_D15_D17_D19 => {
                Str("d13_d15_d17_d19")
            },
            Register.D14_D16_D18_D20 => {
                Str("d14_d16_d18_d20")
            },
            _ => {
                self.name_page2()
            },
        }
    };
    func name_page2(self):Str {
        match self do {
            Register.D15_D17_D19_D21 => {
                Str("d15_d17_d19_d21")
            },
            Register.D16_D18_D20_D22 => {
                Str("d16_d18_d20_d22")
            },
            Register.D17_D19_D21_D23 => {
                Str("d17_d19_d21_d23")
            },
            Register.D18_D20_D22_D24 => {
                Str("d18_d20_d22_d24")
            },
            Register.D19_D21_D23_D25 => {
                Str("d19_d21_d23_d25")
            },
            Register.D20_D22_D24_D26 => {
                Str("d20_d22_d24_d26")
            },
            Register.D21_D23_D25_D27 => {
                Str("d21_d23_d25_d27")
            },
            Register.D22_D24_D26_D28 => {
                Str("d22_d24_d26_d28")
            },
            Register.D23_D25_D27_D29 => {
                Str("d23_d25_d27_d29")
            },
            Register.D24_D26_D28_D30 => {
                Str("d24_d26_d28_d30")
            },
            Register.D25_D27_D29_D31 => {
                Str("d25_d27_d29_d31")
            },
            Register.D1_D2 => {
                Str("d1_d2")
            },
            Register.D3_D4 => {
                Str("d3_d4")
            },
            Register.D5_D6 => {
                Str("d5_d6")
            },
            Register.D7_D8 => {
                Str("d7_d8")
            },
            Register.D9_D10 => {
                Str("d9_d10")
            },
            Register.D11_D12 => {
                Str("d11_d12")
            },
            Register.D13_D14 => {
                Str("d13_d14")
            },
            Register.D15_D16 => {
                Str("d15_d16")
            },
            Register.D17_D18 => {
                Str("d17_d18")
            },
            Register.D19_D20 => {
                Str("d19_d20")
            },
            Register.D21_D22 => {
                Str("d21_d22")
            },
            Register.D23_D24 => {
                Str("d23_d24")
            },
            Register.D25_D26 => {
                Str("d25_d26")
            },
            Register.D27_D28 => {
                Str("d27_d28")
            },
            Register.D29_D30 => {
                Str("d29_d30")
            },
            Register.D1_D2_D3_D4 => {
                Str("d1_d2_d3_d4")
            },
            Register.D3_D4_D5_D6 => {
                Str("d3_d4_d5_d6")
            },
            Register.D5_D6_D7_D8 => {
                Str("d5_d6_d7_d8")
            },
            Register.D7_D8_D9_D10 => {
                Str("d7_d8_d9_d10")
            },
            Register.D9_D10_D11_D12 => {
                Str("d9_d10_d11_d12")
            },
            Register.D11_D12_D13_D14 => {
                Str("d11_d12_d13_d14")
            },
            Register.D13_D14_D15_D16 => {
                Str("d13_d14_d15_d16")
            },
            Register.D15_D16_D17_D18 => {
                Str("d15_d16_d17_d18")
            },
            Register.D17_D18_D19_D20 => {
                Str("d17_d18_d19_d20")
            },
            Register.D19_D20_D21_D22 => {
                Str("d19_d20_d21_d22")
            },
            Register.D21_D22_D23_D24 => {
                Str("d21_d22_d23_d24")
            },
            Register.D23_D24_D25_D26 => {
                Str("d23_d24_d25_d26")
            },
            Register.D25_D26_D27_D28 => {
                Str("d25_d26_d27_d28")
            },
            Register.D27_D28_D29_D30 => {
                Str("d27_d28_d29_d30")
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
func register_from_id_page0(value:USize):Register {
    match value do {
        0u => {
            Register.NoRegister
        },
        1u => {
            Register.APSR
        },
        2u => {
            Register.APSR_NZCV
        },
        3u => {
            Register.CPSR
        },
        4u => {
            Register.FPCXTNS
        },
        5u => {
            Register.FPCXTS
        },
        6u => {
            Register.FPEXC
        },
        7u => {
            Register.FPINST
        },
        8u => {
            Register.FPSCR
        },
        9u => {
            Register.FPSCR_NZCV
        },
        10u => {
            Register.FPSCR_NZCVQC
        },
        11u => {
            Register.FPSID
        },
        12u => {
            Register.ITSTATE
        },
        13u => {
            Register.LR
        },
        14u => {
            Register.PC
        },
        15u => {
            Register.RA_AUTH_CODE
        },
        16u => {
            Register.SP
        },
        17u => {
            Register.SPSR
        },
        18u => {
            Register.VPR
        },
        19u => {
            Register.ZR
        },
        20u => {
            Register.D0
        },
        21u => {
            Register.D1
        },
        22u => {
            Register.D2
        },
        23u => {
            Register.D3
        },
        24u => {
            Register.D4
        },
        25u => {
            Register.D5
        },
        26u => {
            Register.D6
        },
        27u => {
            Register.D7
        },
        28u => {
            Register.D8
        },
        29u => {
            Register.D9
        },
        30u => {
            Register.D10
        },
        31u => {
            Register.D11
        },
        32u => {
            Register.D12
        },
        33u => {
            Register.D13
        },
        34u => {
            Register.D14
        },
        35u => {
            Register.D15
        },
        36u => {
            Register.D16
        },
        37u => {
            Register.D17
        },
        38u => {
            Register.D18
        },
        39u => {
            Register.D19
        },
        40u => {
            Register.D20
        },
        41u => {
            Register.D21
        },
        42u => {
            Register.D22
        },
        43u => {
            Register.D23
        },
        44u => {
            Register.D24
        },
        45u => {
            Register.D25
        },
        46u => {
            Register.D26
        },
        47u => {
            Register.D27
        },
        48u => {
            Register.D28
        },
        49u => {
            Register.D29
        },
        50u => {
            Register.D30
        },
        51u => {
            Register.D31
        },
        52u => {
            Register.FPINST2
        },
        53u => {
            Register.MVFR0
        },
        54u => {
            Register.MVFR1
        },
        55u => {
            Register.MVFR2
        },
        56u => {
            Register.P0
        },
        57u => {
            Register.Q0
        },
        58u => {
            Register.Q1
        },
        59u => {
            Register.Q2
        },
        60u => {
            Register.Q3
        },
        61u => {
            Register.Q4
        },
        62u => {
            Register.Q5
        },
        63u => {
            Register.Q6
        },
        64u => {
            Register.Q7
        },
        65u => {
            Register.Q8
        },
        66u => {
            Register.Q9
        },
        67u => {
            Register.Q10
        },
        68u => {
            Register.Q11
        },
        69u => {
            Register.Q12
        },
        70u => {
            Register.Q13
        },
        71u => {
            Register.Q14
        },
        72u => {
            Register.Q15
        },
        73u => {
            Register.R0
        },
        74u => {
            Register.R1
        },
        75u => {
            Register.R2
        },
        76u => {
            Register.R3
        },
        77u => {
            Register.R4
        },
        78u => {
            Register.R5
        },
        79u => {
            Register.R6
        },
        80u => {
            Register.R7
        },
        81u => {
            Register.R8
        },
        82u => {
            Register.R9
        },
        83u => {
            Register.R10
        },
        84u => {
            Register.R11
        },
        85u => {
            Register.R12
        },
        86u => {
            Register.S0
        },
        87u => {
            Register.S1
        },
        88u => {
            Register.S2
        },
        89u => {
            Register.S3
        },
        90u => {
            Register.S4
        },
        91u => {
            Register.S5
        },
        92u => {
            Register.S6
        },
        93u => {
            Register.S7
        },
        94u => {
            Register.S8
        },
        95u => {
            Register.S9
        },
        96u => {
            Register.S10
        },
        97u => {
            Register.S11
        },
        98u => {
            Register.S12
        },
        99u => {
            Register.S13
        },
        100u => {
            Register.S14
        },
        101u => {
            Register.S15
        },
        102u => {
            Register.S16
        },
        103u => {
            Register.S17
        },
        104u => {
            Register.S18
        },
        105u => {
            Register.S19
        },
        106u => {
            Register.S20
        },
        107u => {
            Register.S21
        },
        108u => {
            Register.S22
        },
        109u => {
            Register.S23
        },
        110u => {
            Register.S24
        },
        111u => {
            Register.S25
        },
        112u => {
            Register.S26
        },
        113u => {
            Register.S27
        },
        114u => {
            Register.S28
        },
        115u => {
            Register.S29
        },
        116u => {
            Register.S30
        },
        117u => {
            Register.S31
        },
        118u => {
            Register.D0_D2
        },
        119u => {
            Register.D1_D3
        },
        120u => {
            Register.D2_D4
        },
        121u => {
            Register.D3_D5
        },
        122u => {
            Register.D4_D6
        },
        123u => {
            Register.D5_D7
        },
        124u => {
            Register.D6_D8
        },
        125u => {
            Register.D7_D9
        },
        126u => {
            Register.D8_D10
        },
        127u => {
            Register.D9_D11
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page1(value:USize):Register {
    match value do {
        128u => {
            Register.D10_D12
        },
        129u => {
            Register.D11_D13
        },
        130u => {
            Register.D12_D14
        },
        131u => {
            Register.D13_D15
        },
        132u => {
            Register.D14_D16
        },
        133u => {
            Register.D15_D17
        },
        134u => {
            Register.D16_D18
        },
        135u => {
            Register.D17_D19
        },
        136u => {
            Register.D18_D20
        },
        137u => {
            Register.D19_D21
        },
        138u => {
            Register.D20_D22
        },
        139u => {
            Register.D21_D23
        },
        140u => {
            Register.D22_D24
        },
        141u => {
            Register.D23_D25
        },
        142u => {
            Register.D24_D26
        },
        143u => {
            Register.D25_D27
        },
        144u => {
            Register.D26_D28
        },
        145u => {
            Register.D27_D29
        },
        146u => {
            Register.D28_D30
        },
        147u => {
            Register.D29_D31
        },
        148u => {
            Register.Q0_Q1
        },
        149u => {
            Register.Q1_Q2
        },
        150u => {
            Register.Q2_Q3
        },
        151u => {
            Register.Q3_Q4
        },
        152u => {
            Register.Q4_Q5
        },
        153u => {
            Register.Q5_Q6
        },
        154u => {
            Register.Q6_Q7
        },
        155u => {
            Register.Q7_Q8
        },
        156u => {
            Register.Q8_Q9
        },
        157u => {
            Register.Q9_Q10
        },
        158u => {
            Register.Q10_Q11
        },
        159u => {
            Register.Q11_Q12
        },
        160u => {
            Register.Q12_Q13
        },
        161u => {
            Register.Q13_Q14
        },
        162u => {
            Register.Q14_Q15
        },
        163u => {
            Register.Q0_Q1_Q2_Q3
        },
        164u => {
            Register.Q1_Q2_Q3_Q4
        },
        165u => {
            Register.Q2_Q3_Q4_Q5
        },
        166u => {
            Register.Q3_Q4_Q5_Q6
        },
        167u => {
            Register.Q4_Q5_Q6_Q7
        },
        168u => {
            Register.Q5_Q6_Q7_Q8
        },
        169u => {
            Register.Q6_Q7_Q8_Q9
        },
        170u => {
            Register.Q7_Q8_Q9_Q10
        },
        171u => {
            Register.Q8_Q9_Q10_Q11
        },
        172u => {
            Register.Q9_Q10_Q11_Q12
        },
        173u => {
            Register.Q10_Q11_Q12_Q13
        },
        174u => {
            Register.Q11_Q12_Q13_Q14
        },
        175u => {
            Register.Q12_Q13_Q14_Q15
        },
        176u => {
            Register.R0_R1
        },
        177u => {
            Register.R2_R3
        },
        178u => {
            Register.R4_R5
        },
        179u => {
            Register.R6_R7
        },
        180u => {
            Register.R8_R9
        },
        181u => {
            Register.R10_R11
        },
        182u => {
            Register.R12_SP
        },
        183u => {
            Register.D0_D1_D2
        },
        184u => {
            Register.D1_D2_D3
        },
        185u => {
            Register.D2_D3_D4
        },
        186u => {
            Register.D3_D4_D5
        },
        187u => {
            Register.D4_D5_D6
        },
        188u => {
            Register.D5_D6_D7
        },
        189u => {
            Register.D6_D7_D8
        },
        190u => {
            Register.D7_D8_D9
        },
        191u => {
            Register.D8_D9_D10
        },
        192u => {
            Register.D9_D10_D11
        },
        193u => {
            Register.D10_D11_D12
        },
        194u => {
            Register.D11_D12_D13
        },
        195u => {
            Register.D12_D13_D14
        },
        196u => {
            Register.D13_D14_D15
        },
        197u => {
            Register.D14_D15_D16
        },
        198u => {
            Register.D15_D16_D17
        },
        199u => {
            Register.D16_D17_D18
        },
        200u => {
            Register.D17_D18_D19
        },
        201u => {
            Register.D18_D19_D20
        },
        202u => {
            Register.D19_D20_D21
        },
        203u => {
            Register.D20_D21_D22
        },
        204u => {
            Register.D21_D22_D23
        },
        205u => {
            Register.D22_D23_D24
        },
        206u => {
            Register.D23_D24_D25
        },
        207u => {
            Register.D24_D25_D26
        },
        208u => {
            Register.D25_D26_D27
        },
        209u => {
            Register.D26_D27_D28
        },
        210u => {
            Register.D27_D28_D29
        },
        211u => {
            Register.D28_D29_D30
        },
        212u => {
            Register.D29_D30_D31
        },
        213u => {
            Register.D0_D2_D4
        },
        214u => {
            Register.D1_D3_D5
        },
        215u => {
            Register.D2_D4_D6
        },
        216u => {
            Register.D3_D5_D7
        },
        217u => {
            Register.D4_D6_D8
        },
        218u => {
            Register.D5_D7_D9
        },
        219u => {
            Register.D6_D8_D10
        },
        220u => {
            Register.D7_D9_D11
        },
        221u => {
            Register.D8_D10_D12
        },
        222u => {
            Register.D9_D11_D13
        },
        223u => {
            Register.D10_D12_D14
        },
        224u => {
            Register.D11_D13_D15
        },
        225u => {
            Register.D12_D14_D16
        },
        226u => {
            Register.D13_D15_D17
        },
        227u => {
            Register.D14_D16_D18
        },
        228u => {
            Register.D15_D17_D19
        },
        229u => {
            Register.D16_D18_D20
        },
        230u => {
            Register.D17_D19_D21
        },
        231u => {
            Register.D18_D20_D22
        },
        232u => {
            Register.D19_D21_D23
        },
        233u => {
            Register.D20_D22_D24
        },
        234u => {
            Register.D21_D23_D25
        },
        235u => {
            Register.D22_D24_D26
        },
        236u => {
            Register.D23_D25_D27
        },
        237u => {
            Register.D24_D26_D28
        },
        238u => {
            Register.D25_D27_D29
        },
        239u => {
            Register.D26_D28_D30
        },
        240u => {
            Register.D27_D29_D31
        },
        241u => {
            Register.D0_D2_D4_D6
        },
        242u => {
            Register.D1_D3_D5_D7
        },
        243u => {
            Register.D2_D4_D6_D8
        },
        244u => {
            Register.D3_D5_D7_D9
        },
        245u => {
            Register.D4_D6_D8_D10
        },
        246u => {
            Register.D5_D7_D9_D11
        },
        247u => {
            Register.D6_D8_D10_D12
        },
        248u => {
            Register.D7_D9_D11_D13
        },
        249u => {
            Register.D8_D10_D12_D14
        },
        250u => {
            Register.D9_D11_D13_D15
        },
        251u => {
            Register.D10_D12_D14_D16
        },
        252u => {
            Register.D11_D13_D15_D17
        },
        253u => {
            Register.D12_D14_D16_D18
        },
        254u => {
            Register.D13_D15_D17_D19
        },
        255u => {
            Register.D14_D16_D18_D20
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page2(value:USize):Register {
    match value do {
        256u => {
            Register.D15_D17_D19_D21
        },
        257u => {
            Register.D16_D18_D20_D22
        },
        258u => {
            Register.D17_D19_D21_D23
        },
        259u => {
            Register.D18_D20_D22_D24
        },
        260u => {
            Register.D19_D21_D23_D25
        },
        261u => {
            Register.D20_D22_D24_D26
        },
        262u => {
            Register.D21_D23_D25_D27
        },
        263u => {
            Register.D22_D24_D26_D28
        },
        264u => {
            Register.D23_D25_D27_D29
        },
        265u => {
            Register.D24_D26_D28_D30
        },
        266u => {
            Register.D25_D27_D29_D31
        },
        267u => {
            Register.D1_D2
        },
        268u => {
            Register.D3_D4
        },
        269u => {
            Register.D5_D6
        },
        270u => {
            Register.D7_D8
        },
        271u => {
            Register.D9_D10
        },
        272u => {
            Register.D11_D12
        },
        273u => {
            Register.D13_D14
        },
        274u => {
            Register.D15_D16
        },
        275u => {
            Register.D17_D18
        },
        276u => {
            Register.D19_D20
        },
        277u => {
            Register.D21_D22
        },
        278u => {
            Register.D23_D24
        },
        279u => {
            Register.D25_D26
        },
        280u => {
            Register.D27_D28
        },
        281u => {
            Register.D29_D30
        },
        282u => {
            Register.D1_D2_D3_D4
        },
        283u => {
            Register.D3_D4_D5_D6
        },
        284u => {
            Register.D5_D6_D7_D8
        },
        285u => {
            Register.D7_D8_D9_D10
        },
        286u => {
            Register.D9_D10_D11_D12
        },
        287u => {
            Register.D11_D12_D13_D14
        },
        288u => {
            Register.D13_D14_D15_D16
        },
        289u => {
            Register.D15_D16_D17_D18
        },
        290u => {
            Register.D17_D18_D19_D20
        },
        291u => {
            Register.D19_D20_D21_D22
        },
        292u => {
            Register.D21_D22_D23_D24
        },
        293u => {
            Register.D23_D24_D25_D26
        },
        294u => {
            Register.D25_D26_D27_D28
        },
        295u => {
            Register.D27_D28_D29_D30
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id(value:USize):Register {
    match value / 128u do {
        0u => {
            register_from_id_page0(value)
        },
        1u => {
            register_from_id_page1(value)
        },
        2u => {
            register_from_id_page2(value)
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_catalog():names.Catalog {
    names.Catalog {
        used = 296u,
        lookup = $(index) {
            register_from_id(index).name()
        },
    }
};
const register_map_values_chunk0:Array[USize] = [
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 73u, 74u, 75u, 76u, 77u, 78u, 79u, 80u,
81u, 82u, 83u, 84u, 85u, 16u, 13u, 14u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
86u, 87u, 88u, 89u, 90u, 91u, 92u, 93u, 94u, 95u, 96u, 97u,
98u, 99u, 100u, 101u, 102u, 103u, 104u, 105u, 106u, 107u, 108u, 109u,
110u, 111u, 112u, 113u, 114u, 115u, 116u, 117u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 32u, 33u, 34u, 35u,
36u, 37u, 38u, 39u, 40u, 41u, 42u, 43u, 44u, 45u, 46u, 47u,
48u, 49u, 50u, 51u, 57u, 58u, 59u, 60u, 61u, 62u, 63u, 64u,
65u, 66u, 67u, 68u, 69u, 70u, 71u, 72u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u
];
func register_map_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 288u do {
        data[0u + i] = register_map_values_chunk0[i];
        i = i + 1u;
    };
};
func register_map_values():Dsa[USize] {
    let data = Dsa[USize; 288u];
    register_map_values_copy0(data);
    data
};
func register_map():regs.UList {
    let data = register_map_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
@repr(USize) enum RegisterAlias {
    r14 = 0,
    r15 = 1,
    r13 = 2,
    Unknown = 2147483647,
};
impl RegisterAlias {
    func name(self):Str {
        match self do {
            RegisterAlias.r14 => {
                Str("r14")
            },
            RegisterAlias.r15 => {
                Str("r15")
            },
            RegisterAlias.r13 => {
                Str("r13")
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
func registeralias_from_id_page0(value:USize):RegisterAlias {
    match value do {
        0u => {
            RegisterAlias.r14
        },
        1u => {
            RegisterAlias.r15
        },
        2u => {
            RegisterAlias.r13
        },
        _ => {
            RegisterAlias.Unknown
        },
    }
};
func registeralias_from_id(value:USize):RegisterAlias {
    match value / 128u do {
        0u => {
            registeralias_from_id_page0(value)
        },
        _ => {
            RegisterAlias.Unknown
        },
    }
};
func alias_catalog():names.Catalog {
    names.Catalog {
        used = 3u,
        lookup = $(index) {
            registeralias_from_id(index).name()
        },
    }
};
const alias_regs_values_chunk0:Array[USize] = [
13u, 14u, 16u
];
func alias_regs_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 3u do {
        data[0u + i] = alias_regs_values_chunk0[i];
        i = i + 1u;
    };
};
func alias_regs_values():Dsa[USize] {
    let data = Dsa[USize; 3u];
    alias_regs_values_copy0(data);
    data
};
func alias_regs():regs.UList {
    let data = alias_regs_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
func build():tables.Tables {
    tables.Tables {
        arch = 3u,
        names = register_catalog(),
        registers = register_map().data,
        aliases = alias_catalog(),
        alias_regs = alias_regs().data,
        rows = Dsa[tables.Instruction; 0u]
    }
};
export {
    build,
    Register,
    RegisterAlias,
    register_from_id,
    registeralias_from_id
};
