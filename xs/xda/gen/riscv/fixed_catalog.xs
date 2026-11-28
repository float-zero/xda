# GENERATED directly by LLVM 17.0.6 -gen-xda-fixed-catalog.
import tables from "../../core/exec";
import names from "../../core/names";
import regs from "../../core/regs";
@repr(USize) enum Register {
    NoRegister = 0,
    FFLAGS = 1,
    FRM = 2,
    VL = 3,
    VLENB = 4,
    VTYPE = 5,
    VXRM = 6,
    VXSAT = 7,
    DUMMY_REG_PAIR_WITH_X0 = 8,
    V0 = 9,
    V1 = 10,
    V2 = 11,
    V3 = 12,
    V4 = 13,
    V5 = 14,
    V6 = 15,
    V7 = 16,
    V8 = 17,
    V9 = 18,
    V10 = 19,
    V11 = 20,
    V12 = 21,
    V13 = 22,
    V14 = 23,
    V15 = 24,
    V16 = 25,
    V17 = 26,
    V18 = 27,
    V19 = 28,
    V20 = 29,
    V21 = 30,
    V22 = 31,
    V23 = 32,
    V24 = 33,
    V25 = 34,
    V26 = 35,
    V27 = 36,
    V28 = 37,
    V29 = 38,
    V30 = 39,
    V31 = 40,
    X0 = 41,
    X1 = 42,
    X2 = 43,
    X3 = 44,
    X4 = 45,
    X5 = 46,
    X6 = 47,
    X7 = 48,
    X8 = 49,
    X9 = 50,
    X10 = 51,
    X11 = 52,
    X12 = 53,
    X13 = 54,
    X14 = 55,
    X15 = 56,
    X16 = 57,
    X17 = 58,
    X18 = 59,
    X19 = 60,
    X20 = 61,
    X21 = 62,
    X22 = 63,
    X23 = 64,
    X24 = 65,
    X25 = 66,
    X26 = 67,
    X27 = 68,
    X28 = 69,
    X29 = 70,
    X30 = 71,
    X31 = 72,
    F0_D = 73,
    F1_D = 74,
    F2_D = 75,
    F3_D = 76,
    F4_D = 77,
    F5_D = 78,
    F6_D = 79,
    F7_D = 80,
    F8_D = 81,
    F9_D = 82,
    F10_D = 83,
    F11_D = 84,
    F12_D = 85,
    F13_D = 86,
    F14_D = 87,
    F15_D = 88,
    F16_D = 89,
    F17_D = 90,
    F18_D = 91,
    F19_D = 92,
    F20_D = 93,
    F21_D = 94,
    F22_D = 95,
    F23_D = 96,
    F24_D = 97,
    F25_D = 98,
    F26_D = 99,
    F27_D = 100,
    F28_D = 101,
    F29_D = 102,
    F30_D = 103,
    F31_D = 104,
    F0_F = 105,
    F1_F = 106,
    F2_F = 107,
    F3_F = 108,
    F4_F = 109,
    F5_F = 110,
    F6_F = 111,
    F7_F = 112,
    F8_F = 113,
    F9_F = 114,
    F10_F = 115,
    F11_F = 116,
    F12_F = 117,
    F13_F = 118,
    F14_F = 119,
    F15_F = 120,
    F16_F = 121,
    F17_F = 122,
    F18_F = 123,
    F19_F = 124,
    F20_F = 125,
    F21_F = 126,
    F22_F = 127,
    F23_F = 128,
    F24_F = 129,
    F25_F = 130,
    F26_F = 131,
    F27_F = 132,
    F28_F = 133,
    F29_F = 134,
    F30_F = 135,
    F31_F = 136,
    F0_H = 137,
    F1_H = 138,
    F2_H = 139,
    F3_H = 140,
    F4_H = 141,
    F5_H = 142,
    F6_H = 143,
    F7_H = 144,
    F8_H = 145,
    F9_H = 146,
    F10_H = 147,
    F11_H = 148,
    F12_H = 149,
    F13_H = 150,
    F14_H = 151,
    F15_H = 152,
    F16_H = 153,
    F17_H = 154,
    F18_H = 155,
    F19_H = 156,
    F20_H = 157,
    F21_H = 158,
    F22_H = 159,
    F23_H = 160,
    F24_H = 161,
    F25_H = 162,
    F26_H = 163,
    F27_H = 164,
    F28_H = 165,
    F29_H = 166,
    F30_H = 167,
    F31_H = 168,
    X0_PD = 169,
    X2_PD = 170,
    X4_PD = 171,
    X6_PD = 172,
    X8_PD = 173,
    X10_PD = 174,
    X12_PD = 175,
    X14_PD = 176,
    X16_PD = 177,
    X18_PD = 178,
    X20_PD = 179,
    X22_PD = 180,
    X24_PD = 181,
    X26_PD = 182,
    X28_PD = 183,
    X30_PD = 184,
    V0M2 = 185,
    V0M4 = 186,
    V0M8 = 187,
    V2M2 = 188,
    V4M2 = 189,
    V4M4 = 190,
    V6M2 = 191,
    V8M2 = 192,
    V8M4 = 193,
    V8M8 = 194,
    V10M2 = 195,
    V12M2 = 196,
    V12M4 = 197,
    V14M2 = 198,
    V16M2 = 199,
    V16M4 = 200,
    V16M8 = 201,
    V18M2 = 202,
    V20M2 = 203,
    V20M4 = 204,
    V22M2 = 205,
    V24M2 = 206,
    V24M4 = 207,
    V24M8 = 208,
    V26M2 = 209,
    V28M2 = 210,
    V28M4 = 211,
    V30M2 = 212,
    V1_V2 = 213,
    V2_V3 = 214,
    V3_V4 = 215,
    V4_V5 = 216,
    V5_V6 = 217,
    V6_V7 = 218,
    V7_V8 = 219,
    V8_V9 = 220,
    V9_V10 = 221,
    V10_V11 = 222,
    V11_V12 = 223,
    V12_V13 = 224,
    V13_V14 = 225,
    V14_V15 = 226,
    V15_V16 = 227,
    V16_V17 = 228,
    V17_V18 = 229,
    V18_V19 = 230,
    V19_V20 = 231,
    V20_V21 = 232,
    V21_V22 = 233,
    V22_V23 = 234,
    V23_V24 = 235,
    V24_V25 = 236,
    V25_V26 = 237,
    V26_V27 = 238,
    V27_V28 = 239,
    V28_V29 = 240,
    V29_V30 = 241,
    V30_V31 = 242,
    V0_V1 = 243,
    V2M2_V4M2 = 244,
    V4M2_V6M2 = 245,
    V6M2_V8M2 = 246,
    V8M2_V10M2 = 247,
    V10M2_V12M2 = 248,
    V12M2_V14M2 = 249,
    V14M2_V16M2 = 250,
    V16M2_V18M2 = 251,
    V18M2_V20M2 = 252,
    V20M2_V22M2 = 253,
    V22M2_V24M2 = 254,
    V24M2_V26M2 = 255,
    V26M2_V28M2 = 256,
    V28M2_V30M2 = 257,
    V0M2_V2M2 = 258,
    V4M4_V8M4 = 259,
    V8M4_V12M4 = 260,
    V12M4_V16M4 = 261,
    V16M4_V20M4 = 262,
    V20M4_V24M4 = 263,
    V24M4_V28M4 = 264,
    V0M4_V4M4 = 265,
    V1_V2_V3 = 266,
    V2_V3_V4 = 267,
    V3_V4_V5 = 268,
    V4_V5_V6 = 269,
    V5_V6_V7 = 270,
    V6_V7_V8 = 271,
    V7_V8_V9 = 272,
    V8_V9_V10 = 273,
    V9_V10_V11 = 274,
    V10_V11_V12 = 275,
    V11_V12_V13 = 276,
    V12_V13_V14 = 277,
    V13_V14_V15 = 278,
    V14_V15_V16 = 279,
    V15_V16_V17 = 280,
    V16_V17_V18 = 281,
    V17_V18_V19 = 282,
    V18_V19_V20 = 283,
    V19_V20_V21 = 284,
    V20_V21_V22 = 285,
    V21_V22_V23 = 286,
    V22_V23_V24 = 287,
    V23_V24_V25 = 288,
    V24_V25_V26 = 289,
    V25_V26_V27 = 290,
    V26_V27_V28 = 291,
    V27_V28_V29 = 292,
    V28_V29_V30 = 293,
    V29_V30_V31 = 294,
    V0_V1_V2 = 295,
    V2M2_V4M2_V6M2 = 296,
    V4M2_V6M2_V8M2 = 297,
    V6M2_V8M2_V10M2 = 298,
    V8M2_V10M2_V12M2 = 299,
    V10M2_V12M2_V14M2 = 300,
    V12M2_V14M2_V16M2 = 301,
    V14M2_V16M2_V18M2 = 302,
    V16M2_V18M2_V20M2 = 303,
    V18M2_V20M2_V22M2 = 304,
    V20M2_V22M2_V24M2 = 305,
    V22M2_V24M2_V26M2 = 306,
    V24M2_V26M2_V28M2 = 307,
    V26M2_V28M2_V30M2 = 308,
    V0M2_V2M2_V4M2 = 309,
    V1_V2_V3_V4 = 310,
    V2_V3_V4_V5 = 311,
    V3_V4_V5_V6 = 312,
    V4_V5_V6_V7 = 313,
    V5_V6_V7_V8 = 314,
    V6_V7_V8_V9 = 315,
    V7_V8_V9_V10 = 316,
    V8_V9_V10_V11 = 317,
    V9_V10_V11_V12 = 318,
    V10_V11_V12_V13 = 319,
    V11_V12_V13_V14 = 320,
    V12_V13_V14_V15 = 321,
    V13_V14_V15_V16 = 322,
    V14_V15_V16_V17 = 323,
    V15_V16_V17_V18 = 324,
    V16_V17_V18_V19 = 325,
    V17_V18_V19_V20 = 326,
    V18_V19_V20_V21 = 327,
    V19_V20_V21_V22 = 328,
    V20_V21_V22_V23 = 329,
    V21_V22_V23_V24 = 330,
    V22_V23_V24_V25 = 331,
    V23_V24_V25_V26 = 332,
    V24_V25_V26_V27 = 333,
    V25_V26_V27_V28 = 334,
    V26_V27_V28_V29 = 335,
    V27_V28_V29_V30 = 336,
    V28_V29_V30_V31 = 337,
    V0_V1_V2_V3 = 338,
    V2M2_V4M2_V6M2_V8M2 = 339,
    V4M2_V6M2_V8M2_V10M2 = 340,
    V6M2_V8M2_V10M2_V12M2 = 341,
    V8M2_V10M2_V12M2_V14M2 = 342,
    V10M2_V12M2_V14M2_V16M2 = 343,
    V12M2_V14M2_V16M2_V18M2 = 344,
    V14M2_V16M2_V18M2_V20M2 = 345,
    V16M2_V18M2_V20M2_V22M2 = 346,
    V18M2_V20M2_V22M2_V24M2 = 347,
    V20M2_V22M2_V24M2_V26M2 = 348,
    V22M2_V24M2_V26M2_V28M2 = 349,
    V24M2_V26M2_V28M2_V30M2 = 350,
    V0M2_V2M2_V4M2_V6M2 = 351,
    V1_V2_V3_V4_V5 = 352,
    V2_V3_V4_V5_V6 = 353,
    V3_V4_V5_V6_V7 = 354,
    V4_V5_V6_V7_V8 = 355,
    V5_V6_V7_V8_V9 = 356,
    V6_V7_V8_V9_V10 = 357,
    V7_V8_V9_V10_V11 = 358,
    V8_V9_V10_V11_V12 = 359,
    V9_V10_V11_V12_V13 = 360,
    V10_V11_V12_V13_V14 = 361,
    V11_V12_V13_V14_V15 = 362,
    V12_V13_V14_V15_V16 = 363,
    V13_V14_V15_V16_V17 = 364,
    V14_V15_V16_V17_V18 = 365,
    V15_V16_V17_V18_V19 = 366,
    V16_V17_V18_V19_V20 = 367,
    V17_V18_V19_V20_V21 = 368,
    V18_V19_V20_V21_V22 = 369,
    V19_V20_V21_V22_V23 = 370,
    V20_V21_V22_V23_V24 = 371,
    V21_V22_V23_V24_V25 = 372,
    V22_V23_V24_V25_V26 = 373,
    V23_V24_V25_V26_V27 = 374,
    V24_V25_V26_V27_V28 = 375,
    V25_V26_V27_V28_V29 = 376,
    V26_V27_V28_V29_V30 = 377,
    V27_V28_V29_V30_V31 = 378,
    V0_V1_V2_V3_V4 = 379,
    V1_V2_V3_V4_V5_V6 = 380,
    V2_V3_V4_V5_V6_V7 = 381,
    V3_V4_V5_V6_V7_V8 = 382,
    V4_V5_V6_V7_V8_V9 = 383,
    V5_V6_V7_V8_V9_V10 = 384,
    V6_V7_V8_V9_V10_V11 = 385,
    V7_V8_V9_V10_V11_V12 = 386,
    V8_V9_V10_V11_V12_V13 = 387,
    V9_V10_V11_V12_V13_V14 = 388,
    V10_V11_V12_V13_V14_V15 = 389,
    V11_V12_V13_V14_V15_V16 = 390,
    V12_V13_V14_V15_V16_V17 = 391,
    V13_V14_V15_V16_V17_V18 = 392,
    V14_V15_V16_V17_V18_V19 = 393,
    V15_V16_V17_V18_V19_V20 = 394,
    V16_V17_V18_V19_V20_V21 = 395,
    V17_V18_V19_V20_V21_V22 = 396,
    V18_V19_V20_V21_V22_V23 = 397,
    V19_V20_V21_V22_V23_V24 = 398,
    V20_V21_V22_V23_V24_V25 = 399,
    V21_V22_V23_V24_V25_V26 = 400,
    V22_V23_V24_V25_V26_V27 = 401,
    V23_V24_V25_V26_V27_V28 = 402,
    V24_V25_V26_V27_V28_V29 = 403,
    V25_V26_V27_V28_V29_V30 = 404,
    V26_V27_V28_V29_V30_V31 = 405,
    V0_V1_V2_V3_V4_V5 = 406,
    V1_V2_V3_V4_V5_V6_V7 = 407,
    V2_V3_V4_V5_V6_V7_V8 = 408,
    V3_V4_V5_V6_V7_V8_V9 = 409,
    V4_V5_V6_V7_V8_V9_V10 = 410,
    V5_V6_V7_V8_V9_V10_V11 = 411,
    V6_V7_V8_V9_V10_V11_V12 = 412,
    V7_V8_V9_V10_V11_V12_V13 = 413,
    V8_V9_V10_V11_V12_V13_V14 = 414,
    V9_V10_V11_V12_V13_V14_V15 = 415,
    V10_V11_V12_V13_V14_V15_V16 = 416,
    V11_V12_V13_V14_V15_V16_V17 = 417,
    V12_V13_V14_V15_V16_V17_V18 = 418,
    V13_V14_V15_V16_V17_V18_V19 = 419,
    V14_V15_V16_V17_V18_V19_V20 = 420,
    V15_V16_V17_V18_V19_V20_V21 = 421,
    V16_V17_V18_V19_V20_V21_V22 = 422,
    V17_V18_V19_V20_V21_V22_V23 = 423,
    V18_V19_V20_V21_V22_V23_V24 = 424,
    V19_V20_V21_V22_V23_V24_V25 = 425,
    V20_V21_V22_V23_V24_V25_V26 = 426,
    V21_V22_V23_V24_V25_V26_V27 = 427,
    V22_V23_V24_V25_V26_V27_V28 = 428,
    V23_V24_V25_V26_V27_V28_V29 = 429,
    V24_V25_V26_V27_V28_V29_V30 = 430,
    V25_V26_V27_V28_V29_V30_V31 = 431,
    V0_V1_V2_V3_V4_V5_V6 = 432,
    V1_V2_V3_V4_V5_V6_V7_V8 = 433,
    V2_V3_V4_V5_V6_V7_V8_V9 = 434,
    V3_V4_V5_V6_V7_V8_V9_V10 = 435,
    V4_V5_V6_V7_V8_V9_V10_V11 = 436,
    V5_V6_V7_V8_V9_V10_V11_V12 = 437,
    V6_V7_V8_V9_V10_V11_V12_V13 = 438,
    V7_V8_V9_V10_V11_V12_V13_V14 = 439,
    V8_V9_V10_V11_V12_V13_V14_V15 = 440,
    V9_V10_V11_V12_V13_V14_V15_V16 = 441,
    V10_V11_V12_V13_V14_V15_V16_V17 = 442,
    V11_V12_V13_V14_V15_V16_V17_V18 = 443,
    V12_V13_V14_V15_V16_V17_V18_V19 = 444,
    V13_V14_V15_V16_V17_V18_V19_V20 = 445,
    V14_V15_V16_V17_V18_V19_V20_V21 = 446,
    V15_V16_V17_V18_V19_V20_V21_V22 = 447,
    V16_V17_V18_V19_V20_V21_V22_V23 = 448,
    V17_V18_V19_V20_V21_V22_V23_V24 = 449,
    V18_V19_V20_V21_V22_V23_V24_V25 = 450,
    V19_V20_V21_V22_V23_V24_V25_V26 = 451,
    V20_V21_V22_V23_V24_V25_V26_V27 = 452,
    V21_V22_V23_V24_V25_V26_V27_V28 = 453,
    V22_V23_V24_V25_V26_V27_V28_V29 = 454,
    V23_V24_V25_V26_V27_V28_V29_V30 = 455,
    V24_V25_V26_V27_V28_V29_V30_V31 = 456,
    V0_V1_V2_V3_V4_V5_V6_V7 = 457,
    Unknown = 2147483647,
};
impl Register {
    func name(self):Str {
        match self do {
            Register.NoRegister => {
                Str("")
            },
            Register.FFLAGS => {
                Str("fflags")
            },
            Register.FRM => {
                Str("frm")
            },
            Register.VL => {
                Str("vl")
            },
            Register.VLENB => {
                Str("vlenb")
            },
            Register.VTYPE => {
                Str("vtype")
            },
            Register.VXRM => {
                Str("vxrm")
            },
            Register.VXSAT => {
                Str("vxsat")
            },
            Register.DUMMY_REG_PAIR_WITH_X0 => {
                Str("dummy_reg_pair_with_x0")
            },
            Register.V0 => {
                Str("v0")
            },
            Register.V1 => {
                Str("v1")
            },
            Register.V2 => {
                Str("v2")
            },
            Register.V3 => {
                Str("v3")
            },
            Register.V4 => {
                Str("v4")
            },
            Register.V5 => {
                Str("v5")
            },
            Register.V6 => {
                Str("v6")
            },
            Register.V7 => {
                Str("v7")
            },
            Register.V8 => {
                Str("v8")
            },
            Register.V9 => {
                Str("v9")
            },
            Register.V10 => {
                Str("v10")
            },
            Register.V11 => {
                Str("v11")
            },
            Register.V12 => {
                Str("v12")
            },
            Register.V13 => {
                Str("v13")
            },
            Register.V14 => {
                Str("v14")
            },
            Register.V15 => {
                Str("v15")
            },
            Register.V16 => {
                Str("v16")
            },
            Register.V17 => {
                Str("v17")
            },
            Register.V18 => {
                Str("v18")
            },
            Register.V19 => {
                Str("v19")
            },
            Register.V20 => {
                Str("v20")
            },
            Register.V21 => {
                Str("v21")
            },
            Register.V22 => {
                Str("v22")
            },
            Register.V23 => {
                Str("v23")
            },
            Register.V24 => {
                Str("v24")
            },
            Register.V25 => {
                Str("v25")
            },
            Register.V26 => {
                Str("v26")
            },
            Register.V27 => {
                Str("v27")
            },
            Register.V28 => {
                Str("v28")
            },
            Register.V29 => {
                Str("v29")
            },
            Register.V30 => {
                Str("v30")
            },
            Register.V31 => {
                Str("v31")
            },
            Register.X0 => {
                Str("x0")
            },
            Register.X1 => {
                Str("x1")
            },
            Register.X2 => {
                Str("x2")
            },
            Register.X3 => {
                Str("x3")
            },
            Register.X4 => {
                Str("x4")
            },
            Register.X5 => {
                Str("x5")
            },
            Register.X6 => {
                Str("x6")
            },
            Register.X7 => {
                Str("x7")
            },
            Register.X8 => {
                Str("x8")
            },
            Register.X9 => {
                Str("x9")
            },
            Register.X10 => {
                Str("x10")
            },
            Register.X11 => {
                Str("x11")
            },
            Register.X12 => {
                Str("x12")
            },
            Register.X13 => {
                Str("x13")
            },
            Register.X14 => {
                Str("x14")
            },
            Register.X15 => {
                Str("x15")
            },
            Register.X16 => {
                Str("x16")
            },
            Register.X17 => {
                Str("x17")
            },
            Register.X18 => {
                Str("x18")
            },
            Register.X19 => {
                Str("x19")
            },
            Register.X20 => {
                Str("x20")
            },
            Register.X21 => {
                Str("x21")
            },
            Register.X22 => {
                Str("x22")
            },
            Register.X23 => {
                Str("x23")
            },
            Register.X24 => {
                Str("x24")
            },
            Register.X25 => {
                Str("x25")
            },
            Register.X26 => {
                Str("x26")
            },
            Register.X27 => {
                Str("x27")
            },
            Register.X28 => {
                Str("x28")
            },
            Register.X29 => {
                Str("x29")
            },
            Register.X30 => {
                Str("x30")
            },
            Register.X31 => {
                Str("x31")
            },
            Register.F0_D => {
                Str("f0")
            },
            Register.F1_D => {
                Str("f1")
            },
            Register.F2_D => {
                Str("f2")
            },
            Register.F3_D => {
                Str("f3")
            },
            Register.F4_D => {
                Str("f4")
            },
            Register.F5_D => {
                Str("f5")
            },
            Register.F6_D => {
                Str("f6")
            },
            Register.F7_D => {
                Str("f7")
            },
            Register.F8_D => {
                Str("f8")
            },
            Register.F9_D => {
                Str("f9")
            },
            Register.F10_D => {
                Str("f10")
            },
            Register.F11_D => {
                Str("f11")
            },
            Register.F12_D => {
                Str("f12")
            },
            Register.F13_D => {
                Str("f13")
            },
            Register.F14_D => {
                Str("f14")
            },
            Register.F15_D => {
                Str("f15")
            },
            Register.F16_D => {
                Str("f16")
            },
            Register.F17_D => {
                Str("f17")
            },
            Register.F18_D => {
                Str("f18")
            },
            Register.F19_D => {
                Str("f19")
            },
            Register.F20_D => {
                Str("f20")
            },
            Register.F21_D => {
                Str("f21")
            },
            Register.F22_D => {
                Str("f22")
            },
            Register.F23_D => {
                Str("f23")
            },
            Register.F24_D => {
                Str("f24")
            },
            Register.F25_D => {
                Str("f25")
            },
            Register.F26_D => {
                Str("f26")
            },
            Register.F27_D => {
                Str("f27")
            },
            Register.F28_D => {
                Str("f28")
            },
            Register.F29_D => {
                Str("f29")
            },
            Register.F30_D => {
                Str("f30")
            },
            Register.F31_D => {
                Str("f31")
            },
            Register.F0_F => {
                Str("f0")
            },
            Register.F1_F => {
                Str("f1")
            },
            Register.F2_F => {
                Str("f2")
            },
            Register.F3_F => {
                Str("f3")
            },
            Register.F4_F => {
                Str("f4")
            },
            Register.F5_F => {
                Str("f5")
            },
            Register.F6_F => {
                Str("f6")
            },
            Register.F7_F => {
                Str("f7")
            },
            Register.F8_F => {
                Str("f8")
            },
            Register.F9_F => {
                Str("f9")
            },
            Register.F10_F => {
                Str("f10")
            },
            Register.F11_F => {
                Str("f11")
            },
            Register.F12_F => {
                Str("f12")
            },
            Register.F13_F => {
                Str("f13")
            },
            Register.F14_F => {
                Str("f14")
            },
            Register.F15_F => {
                Str("f15")
            },
            Register.F16_F => {
                Str("f16")
            },
            Register.F17_F => {
                Str("f17")
            },
            Register.F18_F => {
                Str("f18")
            },
            Register.F19_F => {
                Str("f19")
            },
            Register.F20_F => {
                Str("f20")
            },
            Register.F21_F => {
                Str("f21")
            },
            Register.F22_F => {
                Str("f22")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            Register.F23_F => {
                Str("f23")
            },
            Register.F24_F => {
                Str("f24")
            },
            Register.F25_F => {
                Str("f25")
            },
            Register.F26_F => {
                Str("f26")
            },
            Register.F27_F => {
                Str("f27")
            },
            Register.F28_F => {
                Str("f28")
            },
            Register.F29_F => {
                Str("f29")
            },
            Register.F30_F => {
                Str("f30")
            },
            Register.F31_F => {
                Str("f31")
            },
            Register.F0_H => {
                Str("f0_h")
            },
            Register.F1_H => {
                Str("f1_h")
            },
            Register.F2_H => {
                Str("f2_h")
            },
            Register.F3_H => {
                Str("f3_h")
            },
            Register.F4_H => {
                Str("f4_h")
            },
            Register.F5_H => {
                Str("f5_h")
            },
            Register.F6_H => {
                Str("f6_h")
            },
            Register.F7_H => {
                Str("f7_h")
            },
            Register.F8_H => {
                Str("f8_h")
            },
            Register.F9_H => {
                Str("f9_h")
            },
            Register.F10_H => {
                Str("f10_h")
            },
            Register.F11_H => {
                Str("f11_h")
            },
            Register.F12_H => {
                Str("f12_h")
            },
            Register.F13_H => {
                Str("f13_h")
            },
            Register.F14_H => {
                Str("f14_h")
            },
            Register.F15_H => {
                Str("f15_h")
            },
            Register.F16_H => {
                Str("f16_h")
            },
            Register.F17_H => {
                Str("f17_h")
            },
            Register.F18_H => {
                Str("f18_h")
            },
            Register.F19_H => {
                Str("f19_h")
            },
            Register.F20_H => {
                Str("f20_h")
            },
            Register.F21_H => {
                Str("f21_h")
            },
            Register.F22_H => {
                Str("f22_h")
            },
            Register.F23_H => {
                Str("f23_h")
            },
            Register.F24_H => {
                Str("f24_h")
            },
            Register.F25_H => {
                Str("f25_h")
            },
            Register.F26_H => {
                Str("f26_h")
            },
            Register.F27_H => {
                Str("f27_h")
            },
            Register.F28_H => {
                Str("f28_h")
            },
            Register.F29_H => {
                Str("f29_h")
            },
            Register.F30_H => {
                Str("f30_h")
            },
            Register.F31_H => {
                Str("f31_h")
            },
            Register.X0_PD => {
                Str("x0_pd")
            },
            Register.X2_PD => {
                Str("x2_pd")
            },
            Register.X4_PD => {
                Str("x4_pd")
            },
            Register.X6_PD => {
                Str("x6_pd")
            },
            Register.X8_PD => {
                Str("x8_pd")
            },
            Register.X10_PD => {
                Str("x10_pd")
            },
            Register.X12_PD => {
                Str("x12_pd")
            },
            Register.X14_PD => {
                Str("x14_pd")
            },
            Register.X16_PD => {
                Str("x16_pd")
            },
            Register.X18_PD => {
                Str("x18_pd")
            },
            Register.X20_PD => {
                Str("x20_pd")
            },
            Register.X22_PD => {
                Str("x22_pd")
            },
            Register.X24_PD => {
                Str("x24_pd")
            },
            Register.X26_PD => {
                Str("x26_pd")
            },
            Register.X28_PD => {
                Str("x28_pd")
            },
            Register.X30_PD => {
                Str("x30_pd")
            },
            Register.V0M2 => {
                Str("v0m2")
            },
            Register.V0M4 => {
                Str("v0m4")
            },
            Register.V0M8 => {
                Str("v0m8")
            },
            Register.V2M2 => {
                Str("v2m2")
            },
            Register.V4M2 => {
                Str("v4m2")
            },
            Register.V4M4 => {
                Str("v4m4")
            },
            Register.V6M2 => {
                Str("v6m2")
            },
            Register.V8M2 => {
                Str("v8m2")
            },
            Register.V8M4 => {
                Str("v8m4")
            },
            Register.V8M8 => {
                Str("v8m8")
            },
            Register.V10M2 => {
                Str("v10m2")
            },
            Register.V12M2 => {
                Str("v12m2")
            },
            Register.V12M4 => {
                Str("v12m4")
            },
            Register.V14M2 => {
                Str("v14m2")
            },
            Register.V16M2 => {
                Str("v16m2")
            },
            Register.V16M4 => {
                Str("v16m4")
            },
            Register.V16M8 => {
                Str("v16m8")
            },
            Register.V18M2 => {
                Str("v18m2")
            },
            Register.V20M2 => {
                Str("v20m2")
            },
            Register.V20M4 => {
                Str("v20m4")
            },
            Register.V22M2 => {
                Str("v22m2")
            },
            Register.V24M2 => {
                Str("v24m2")
            },
            Register.V24M4 => {
                Str("v24m4")
            },
            Register.V24M8 => {
                Str("v24m8")
            },
            Register.V26M2 => {
                Str("v26m2")
            },
            Register.V28M2 => {
                Str("v28m2")
            },
            Register.V28M4 => {
                Str("v28m4")
            },
            Register.V30M2 => {
                Str("v30m2")
            },
            Register.V1_V2 => {
                Str("v1_v2")
            },
            Register.V2_V3 => {
                Str("v2_v3")
            },
            Register.V3_V4 => {
                Str("v3_v4")
            },
            Register.V4_V5 => {
                Str("v4_v5")
            },
            Register.V5_V6 => {
                Str("v5_v6")
            },
            Register.V6_V7 => {
                Str("v6_v7")
            },
            Register.V7_V8 => {
                Str("v7_v8")
            },
            Register.V8_V9 => {
                Str("v8_v9")
            },
            Register.V9_V10 => {
                Str("v9_v10")
            },
            Register.V10_V11 => {
                Str("v10_v11")
            },
            Register.V11_V12 => {
                Str("v11_v12")
            },
            Register.V12_V13 => {
                Str("v12_v13")
            },
            Register.V13_V14 => {
                Str("v13_v14")
            },
            Register.V14_V15 => {
                Str("v14_v15")
            },
            Register.V15_V16 => {
                Str("v15_v16")
            },
            Register.V16_V17 => {
                Str("v16_v17")
            },
            Register.V17_V18 => {
                Str("v17_v18")
            },
            Register.V18_V19 => {
                Str("v18_v19")
            },
            Register.V19_V20 => {
                Str("v19_v20")
            },
            Register.V20_V21 => {
                Str("v20_v21")
            },
            Register.V21_V22 => {
                Str("v21_v22")
            },
            Register.V22_V23 => {
                Str("v22_v23")
            },
            Register.V23_V24 => {
                Str("v23_v24")
            },
            Register.V24_V25 => {
                Str("v24_v25")
            },
            Register.V25_V26 => {
                Str("v25_v26")
            },
            Register.V26_V27 => {
                Str("v26_v27")
            },
            Register.V27_V28 => {
                Str("v27_v28")
            },
            Register.V28_V29 => {
                Str("v28_v29")
            },
            Register.V29_V30 => {
                Str("v29_v30")
            },
            Register.V30_V31 => {
                Str("v30_v31")
            },
            Register.V0_V1 => {
                Str("v0_v1")
            },
            Register.V2M2_V4M2 => {
                Str("v2m2_v4m2")
            },
            Register.V4M2_V6M2 => {
                Str("v4m2_v6m2")
            },
            Register.V6M2_V8M2 => {
                Str("v6m2_v8m2")
            },
            Register.V8M2_V10M2 => {
                Str("v8m2_v10m2")
            },
            Register.V10M2_V12M2 => {
                Str("v10m2_v12m2")
            },
            Register.V12M2_V14M2 => {
                Str("v12m2_v14m2")
            },
            Register.V14M2_V16M2 => {
                Str("v14m2_v16m2")
            },
            Register.V16M2_V18M2 => {
                Str("v16m2_v18m2")
            },
            Register.V18M2_V20M2 => {
                Str("v18m2_v20m2")
            },
            Register.V20M2_V22M2 => {
                Str("v20m2_v22m2")
            },
            Register.V22M2_V24M2 => {
                Str("v22m2_v24m2")
            },
            Register.V24M2_V26M2 => {
                Str("v24m2_v26m2")
            },
            _ => {
                self.name_page2()
            },
        }
    };
    func name_page2(self):Str {
        match self do {
            Register.V26M2_V28M2 => {
                Str("v26m2_v28m2")
            },
            Register.V28M2_V30M2 => {
                Str("v28m2_v30m2")
            },
            Register.V0M2_V2M2 => {
                Str("v0m2_v2m2")
            },
            Register.V4M4_V8M4 => {
                Str("v4m4_v8m4")
            },
            Register.V8M4_V12M4 => {
                Str("v8m4_v12m4")
            },
            Register.V12M4_V16M4 => {
                Str("v12m4_v16m4")
            },
            Register.V16M4_V20M4 => {
                Str("v16m4_v20m4")
            },
            Register.V20M4_V24M4 => {
                Str("v20m4_v24m4")
            },
            Register.V24M4_V28M4 => {
                Str("v24m4_v28m4")
            },
            Register.V0M4_V4M4 => {
                Str("v0m4_v4m4")
            },
            Register.V1_V2_V3 => {
                Str("v1_v2_v3")
            },
            Register.V2_V3_V4 => {
                Str("v2_v3_v4")
            },
            Register.V3_V4_V5 => {
                Str("v3_v4_v5")
            },
            Register.V4_V5_V6 => {
                Str("v4_v5_v6")
            },
            Register.V5_V6_V7 => {
                Str("v5_v6_v7")
            },
            Register.V6_V7_V8 => {
                Str("v6_v7_v8")
            },
            Register.V7_V8_V9 => {
                Str("v7_v8_v9")
            },
            Register.V8_V9_V10 => {
                Str("v8_v9_v10")
            },
            Register.V9_V10_V11 => {
                Str("v9_v10_v11")
            },
            Register.V10_V11_V12 => {
                Str("v10_v11_v12")
            },
            Register.V11_V12_V13 => {
                Str("v11_v12_v13")
            },
            Register.V12_V13_V14 => {
                Str("v12_v13_v14")
            },
            Register.V13_V14_V15 => {
                Str("v13_v14_v15")
            },
            Register.V14_V15_V16 => {
                Str("v14_v15_v16")
            },
            Register.V15_V16_V17 => {
                Str("v15_v16_v17")
            },
            Register.V16_V17_V18 => {
                Str("v16_v17_v18")
            },
            Register.V17_V18_V19 => {
                Str("v17_v18_v19")
            },
            Register.V18_V19_V20 => {
                Str("v18_v19_v20")
            },
            Register.V19_V20_V21 => {
                Str("v19_v20_v21")
            },
            Register.V20_V21_V22 => {
                Str("v20_v21_v22")
            },
            Register.V21_V22_V23 => {
                Str("v21_v22_v23")
            },
            Register.V22_V23_V24 => {
                Str("v22_v23_v24")
            },
            Register.V23_V24_V25 => {
                Str("v23_v24_v25")
            },
            Register.V24_V25_V26 => {
                Str("v24_v25_v26")
            },
            Register.V25_V26_V27 => {
                Str("v25_v26_v27")
            },
            Register.V26_V27_V28 => {
                Str("v26_v27_v28")
            },
            Register.V27_V28_V29 => {
                Str("v27_v28_v29")
            },
            Register.V28_V29_V30 => {
                Str("v28_v29_v30")
            },
            Register.V29_V30_V31 => {
                Str("v29_v30_v31")
            },
            Register.V0_V1_V2 => {
                Str("v0_v1_v2")
            },
            Register.V2M2_V4M2_V6M2 => {
                Str("v2m2_v4m2_v6m2")
            },
            Register.V4M2_V6M2_V8M2 => {
                Str("v4m2_v6m2_v8m2")
            },
            Register.V6M2_V8M2_V10M2 => {
                Str("v6m2_v8m2_v10m2")
            },
            Register.V8M2_V10M2_V12M2 => {
                Str("v8m2_v10m2_v12m2")
            },
            Register.V10M2_V12M2_V14M2 => {
                Str("v10m2_v12m2_v14m2")
            },
            Register.V12M2_V14M2_V16M2 => {
                Str("v12m2_v14m2_v16m2")
            },
            Register.V14M2_V16M2_V18M2 => {
                Str("v14m2_v16m2_v18m2")
            },
            Register.V16M2_V18M2_V20M2 => {
                Str("v16m2_v18m2_v20m2")
            },
            Register.V18M2_V20M2_V22M2 => {
                Str("v18m2_v20m2_v22m2")
            },
            Register.V20M2_V22M2_V24M2 => {
                Str("v20m2_v22m2_v24m2")
            },
            Register.V22M2_V24M2_V26M2 => {
                Str("v22m2_v24m2_v26m2")
            },
            Register.V24M2_V26M2_V28M2 => {
                Str("v24m2_v26m2_v28m2")
            },
            Register.V26M2_V28M2_V30M2 => {
                Str("v26m2_v28m2_v30m2")
            },
            Register.V0M2_V2M2_V4M2 => {
                Str("v0m2_v2m2_v4m2")
            },
            Register.V1_V2_V3_V4 => {
                Str("v1_v2_v3_v4")
            },
            Register.V2_V3_V4_V5 => {
                Str("v2_v3_v4_v5")
            },
            Register.V3_V4_V5_V6 => {
                Str("v3_v4_v5_v6")
            },
            Register.V4_V5_V6_V7 => {
                Str("v4_v5_v6_v7")
            },
            Register.V5_V6_V7_V8 => {
                Str("v5_v6_v7_v8")
            },
            Register.V6_V7_V8_V9 => {
                Str("v6_v7_v8_v9")
            },
            Register.V7_V8_V9_V10 => {
                Str("v7_v8_v9_v10")
            },
            Register.V8_V9_V10_V11 => {
                Str("v8_v9_v10_v11")
            },
            Register.V9_V10_V11_V12 => {
                Str("v9_v10_v11_v12")
            },
            Register.V10_V11_V12_V13 => {
                Str("v10_v11_v12_v13")
            },
            Register.V11_V12_V13_V14 => {
                Str("v11_v12_v13_v14")
            },
            Register.V12_V13_V14_V15 => {
                Str("v12_v13_v14_v15")
            },
            Register.V13_V14_V15_V16 => {
                Str("v13_v14_v15_v16")
            },
            Register.V14_V15_V16_V17 => {
                Str("v14_v15_v16_v17")
            },
            Register.V15_V16_V17_V18 => {
                Str("v15_v16_v17_v18")
            },
            Register.V16_V17_V18_V19 => {
                Str("v16_v17_v18_v19")
            },
            Register.V17_V18_V19_V20 => {
                Str("v17_v18_v19_v20")
            },
            Register.V18_V19_V20_V21 => {
                Str("v18_v19_v20_v21")
            },
            Register.V19_V20_V21_V22 => {
                Str("v19_v20_v21_v22")
            },
            Register.V20_V21_V22_V23 => {
                Str("v20_v21_v22_v23")
            },
            Register.V21_V22_V23_V24 => {
                Str("v21_v22_v23_v24")
            },
            Register.V22_V23_V24_V25 => {
                Str("v22_v23_v24_v25")
            },
            Register.V23_V24_V25_V26 => {
                Str("v23_v24_v25_v26")
            },
            Register.V24_V25_V26_V27 => {
                Str("v24_v25_v26_v27")
            },
            Register.V25_V26_V27_V28 => {
                Str("v25_v26_v27_v28")
            },
            Register.V26_V27_V28_V29 => {
                Str("v26_v27_v28_v29")
            },
            Register.V27_V28_V29_V30 => {
                Str("v27_v28_v29_v30")
            },
            Register.V28_V29_V30_V31 => {
                Str("v28_v29_v30_v31")
            },
            Register.V0_V1_V2_V3 => {
                Str("v0_v1_v2_v3")
            },
            Register.V2M2_V4M2_V6M2_V8M2 => {
                Str("v2m2_v4m2_v6m2_v8m2")
            },
            Register.V4M2_V6M2_V8M2_V10M2 => {
                Str("v4m2_v6m2_v8m2_v10m2")
            },
            Register.V6M2_V8M2_V10M2_V12M2 => {
                Str("v6m2_v8m2_v10m2_v12m2")
            },
            Register.V8M2_V10M2_V12M2_V14M2 => {
                Str("v8m2_v10m2_v12m2_v14m2")
            },
            Register.V10M2_V12M2_V14M2_V16M2 => {
                Str("v10m2_v12m2_v14m2_v16m2")
            },
            Register.V12M2_V14M2_V16M2_V18M2 => {
                Str("v12m2_v14m2_v16m2_v18m2")
            },
            Register.V14M2_V16M2_V18M2_V20M2 => {
                Str("v14m2_v16m2_v18m2_v20m2")
            },
            Register.V16M2_V18M2_V20M2_V22M2 => {
                Str("v16m2_v18m2_v20m2_v22m2")
            },
            Register.V18M2_V20M2_V22M2_V24M2 => {
                Str("v18m2_v20m2_v22m2_v24m2")
            },
            Register.V20M2_V22M2_V24M2_V26M2 => {
                Str("v20m2_v22m2_v24m2_v26m2")
            },
            Register.V22M2_V24M2_V26M2_V28M2 => {
                Str("v22m2_v24m2_v26m2_v28m2")
            },
            Register.V24M2_V26M2_V28M2_V30M2 => {
                Str("v24m2_v26m2_v28m2_v30m2")
            },
            Register.V0M2_V2M2_V4M2_V6M2 => {
                Str("v0m2_v2m2_v4m2_v6m2")
            },
            Register.V1_V2_V3_V4_V5 => {
                Str("v1_v2_v3_v4_v5")
            },
            Register.V2_V3_V4_V5_V6 => {
                Str("v2_v3_v4_v5_v6")
            },
            Register.V3_V4_V5_V6_V7 => {
                Str("v3_v4_v5_v6_v7")
            },
            Register.V4_V5_V6_V7_V8 => {
                Str("v4_v5_v6_v7_v8")
            },
            Register.V5_V6_V7_V8_V9 => {
                Str("v5_v6_v7_v8_v9")
            },
            Register.V6_V7_V8_V9_V10 => {
                Str("v6_v7_v8_v9_v10")
            },
            Register.V7_V8_V9_V10_V11 => {
                Str("v7_v8_v9_v10_v11")
            },
            Register.V8_V9_V10_V11_V12 => {
                Str("v8_v9_v10_v11_v12")
            },
            Register.V9_V10_V11_V12_V13 => {
                Str("v9_v10_v11_v12_v13")
            },
            Register.V10_V11_V12_V13_V14 => {
                Str("v10_v11_v12_v13_v14")
            },
            Register.V11_V12_V13_V14_V15 => {
                Str("v11_v12_v13_v14_v15")
            },
            Register.V12_V13_V14_V15_V16 => {
                Str("v12_v13_v14_v15_v16")
            },
            Register.V13_V14_V15_V16_V17 => {
                Str("v13_v14_v15_v16_v17")
            },
            Register.V14_V15_V16_V17_V18 => {
                Str("v14_v15_v16_v17_v18")
            },
            Register.V15_V16_V17_V18_V19 => {
                Str("v15_v16_v17_v18_v19")
            },
            Register.V16_V17_V18_V19_V20 => {
                Str("v16_v17_v18_v19_v20")
            },
            Register.V17_V18_V19_V20_V21 => {
                Str("v17_v18_v19_v20_v21")
            },
            Register.V18_V19_V20_V21_V22 => {
                Str("v18_v19_v20_v21_v22")
            },
            Register.V19_V20_V21_V22_V23 => {
                Str("v19_v20_v21_v22_v23")
            },
            Register.V20_V21_V22_V23_V24 => {
                Str("v20_v21_v22_v23_v24")
            },
            Register.V21_V22_V23_V24_V25 => {
                Str("v21_v22_v23_v24_v25")
            },
            Register.V22_V23_V24_V25_V26 => {
                Str("v22_v23_v24_v25_v26")
            },
            Register.V23_V24_V25_V26_V27 => {
                Str("v23_v24_v25_v26_v27")
            },
            Register.V24_V25_V26_V27_V28 => {
                Str("v24_v25_v26_v27_v28")
            },
            Register.V25_V26_V27_V28_V29 => {
                Str("v25_v26_v27_v28_v29")
            },
            Register.V26_V27_V28_V29_V30 => {
                Str("v26_v27_v28_v29_v30")
            },
            Register.V27_V28_V29_V30_V31 => {
                Str("v27_v28_v29_v30_v31")
            },
            Register.V0_V1_V2_V3_V4 => {
                Str("v0_v1_v2_v3_v4")
            },
            Register.V1_V2_V3_V4_V5_V6 => {
                Str("v1_v2_v3_v4_v5_v6")
            },
            Register.V2_V3_V4_V5_V6_V7 => {
                Str("v2_v3_v4_v5_v6_v7")
            },
            Register.V3_V4_V5_V6_V7_V8 => {
                Str("v3_v4_v5_v6_v7_v8")
            },
            Register.V4_V5_V6_V7_V8_V9 => {
                Str("v4_v5_v6_v7_v8_v9")
            },
            _ => {
                self.name_page3()
            },
        }
    };
    func name_page3(self):Str {
        match self do {
            Register.V5_V6_V7_V8_V9_V10 => {
                Str("v5_v6_v7_v8_v9_v10")
            },
            Register.V6_V7_V8_V9_V10_V11 => {
                Str("v6_v7_v8_v9_v10_v11")
            },
            Register.V7_V8_V9_V10_V11_V12 => {
                Str("v7_v8_v9_v10_v11_v12")
            },
            Register.V8_V9_V10_V11_V12_V13 => {
                Str("v8_v9_v10_v11_v12_v13")
            },
            Register.V9_V10_V11_V12_V13_V14 => {
                Str("v9_v10_v11_v12_v13_v14")
            },
            Register.V10_V11_V12_V13_V14_V15 => {
                Str("v10_v11_v12_v13_v14_v15")
            },
            Register.V11_V12_V13_V14_V15_V16 => {
                Str("v11_v12_v13_v14_v15_v16")
            },
            Register.V12_V13_V14_V15_V16_V17 => {
                Str("v12_v13_v14_v15_v16_v17")
            },
            Register.V13_V14_V15_V16_V17_V18 => {
                Str("v13_v14_v15_v16_v17_v18")
            },
            Register.V14_V15_V16_V17_V18_V19 => {
                Str("v14_v15_v16_v17_v18_v19")
            },
            Register.V15_V16_V17_V18_V19_V20 => {
                Str("v15_v16_v17_v18_v19_v20")
            },
            Register.V16_V17_V18_V19_V20_V21 => {
                Str("v16_v17_v18_v19_v20_v21")
            },
            Register.V17_V18_V19_V20_V21_V22 => {
                Str("v17_v18_v19_v20_v21_v22")
            },
            Register.V18_V19_V20_V21_V22_V23 => {
                Str("v18_v19_v20_v21_v22_v23")
            },
            Register.V19_V20_V21_V22_V23_V24 => {
                Str("v19_v20_v21_v22_v23_v24")
            },
            Register.V20_V21_V22_V23_V24_V25 => {
                Str("v20_v21_v22_v23_v24_v25")
            },
            Register.V21_V22_V23_V24_V25_V26 => {
                Str("v21_v22_v23_v24_v25_v26")
            },
            Register.V22_V23_V24_V25_V26_V27 => {
                Str("v22_v23_v24_v25_v26_v27")
            },
            Register.V23_V24_V25_V26_V27_V28 => {
                Str("v23_v24_v25_v26_v27_v28")
            },
            Register.V24_V25_V26_V27_V28_V29 => {
                Str("v24_v25_v26_v27_v28_v29")
            },
            Register.V25_V26_V27_V28_V29_V30 => {
                Str("v25_v26_v27_v28_v29_v30")
            },
            Register.V26_V27_V28_V29_V30_V31 => {
                Str("v26_v27_v28_v29_v30_v31")
            },
            Register.V0_V1_V2_V3_V4_V5 => {
                Str("v0_v1_v2_v3_v4_v5")
            },
            Register.V1_V2_V3_V4_V5_V6_V7 => {
                Str("v1_v2_v3_v4_v5_v6_v7")
            },
            Register.V2_V3_V4_V5_V6_V7_V8 => {
                Str("v2_v3_v4_v5_v6_v7_v8")
            },
            Register.V3_V4_V5_V6_V7_V8_V9 => {
                Str("v3_v4_v5_v6_v7_v8_v9")
            },
            Register.V4_V5_V6_V7_V8_V9_V10 => {
                Str("v4_v5_v6_v7_v8_v9_v10")
            },
            Register.V5_V6_V7_V8_V9_V10_V11 => {
                Str("v5_v6_v7_v8_v9_v10_v11")
            },
            Register.V6_V7_V8_V9_V10_V11_V12 => {
                Str("v6_v7_v8_v9_v10_v11_v12")
            },
            Register.V7_V8_V9_V10_V11_V12_V13 => {
                Str("v7_v8_v9_v10_v11_v12_v13")
            },
            Register.V8_V9_V10_V11_V12_V13_V14 => {
                Str("v8_v9_v10_v11_v12_v13_v14")
            },
            Register.V9_V10_V11_V12_V13_V14_V15 => {
                Str("v9_v10_v11_v12_v13_v14_v15")
            },
            Register.V10_V11_V12_V13_V14_V15_V16 => {
                Str("v10_v11_v12_v13_v14_v15_v16")
            },
            Register.V11_V12_V13_V14_V15_V16_V17 => {
                Str("v11_v12_v13_v14_v15_v16_v17")
            },
            Register.V12_V13_V14_V15_V16_V17_V18 => {
                Str("v12_v13_v14_v15_v16_v17_v18")
            },
            Register.V13_V14_V15_V16_V17_V18_V19 => {
                Str("v13_v14_v15_v16_v17_v18_v19")
            },
            Register.V14_V15_V16_V17_V18_V19_V20 => {
                Str("v14_v15_v16_v17_v18_v19_v20")
            },
            Register.V15_V16_V17_V18_V19_V20_V21 => {
                Str("v15_v16_v17_v18_v19_v20_v21")
            },
            Register.V16_V17_V18_V19_V20_V21_V22 => {
                Str("v16_v17_v18_v19_v20_v21_v22")
            },
            Register.V17_V18_V19_V20_V21_V22_V23 => {
                Str("v17_v18_v19_v20_v21_v22_v23")
            },
            Register.V18_V19_V20_V21_V22_V23_V24 => {
                Str("v18_v19_v20_v21_v22_v23_v24")
            },
            Register.V19_V20_V21_V22_V23_V24_V25 => {
                Str("v19_v20_v21_v22_v23_v24_v25")
            },
            Register.V20_V21_V22_V23_V24_V25_V26 => {
                Str("v20_v21_v22_v23_v24_v25_v26")
            },
            Register.V21_V22_V23_V24_V25_V26_V27 => {
                Str("v21_v22_v23_v24_v25_v26_v27")
            },
            Register.V22_V23_V24_V25_V26_V27_V28 => {
                Str("v22_v23_v24_v25_v26_v27_v28")
            },
            Register.V23_V24_V25_V26_V27_V28_V29 => {
                Str("v23_v24_v25_v26_v27_v28_v29")
            },
            Register.V24_V25_V26_V27_V28_V29_V30 => {
                Str("v24_v25_v26_v27_v28_v29_v30")
            },
            Register.V25_V26_V27_V28_V29_V30_V31 => {
                Str("v25_v26_v27_v28_v29_v30_v31")
            },
            Register.V0_V1_V2_V3_V4_V5_V6 => {
                Str("v0_v1_v2_v3_v4_v5_v6")
            },
            Register.V1_V2_V3_V4_V5_V6_V7_V8 => {
                Str("v1_v2_v3_v4_v5_v6_v7_v8")
            },
            Register.V2_V3_V4_V5_V6_V7_V8_V9 => {
                Str("v2_v3_v4_v5_v6_v7_v8_v9")
            },
            Register.V3_V4_V5_V6_V7_V8_V9_V10 => {
                Str("v3_v4_v5_v6_v7_v8_v9_v10")
            },
            Register.V4_V5_V6_V7_V8_V9_V10_V11 => {
                Str("v4_v5_v6_v7_v8_v9_v10_v11")
            },
            Register.V5_V6_V7_V8_V9_V10_V11_V12 => {
                Str("v5_v6_v7_v8_v9_v10_v11_v12")
            },
            Register.V6_V7_V8_V9_V10_V11_V12_V13 => {
                Str("v6_v7_v8_v9_v10_v11_v12_v13")
            },
            Register.V7_V8_V9_V10_V11_V12_V13_V14 => {
                Str("v7_v8_v9_v10_v11_v12_v13_v14")
            },
            Register.V8_V9_V10_V11_V12_V13_V14_V15 => {
                Str("v8_v9_v10_v11_v12_v13_v14_v15")
            },
            Register.V9_V10_V11_V12_V13_V14_V15_V16 => {
                Str("v9_v10_v11_v12_v13_v14_v15_v16")
            },
            Register.V10_V11_V12_V13_V14_V15_V16_V17 => {
                Str("v10_v11_v12_v13_v14_v15_v16_v17")
            },
            Register.V11_V12_V13_V14_V15_V16_V17_V18 => {
                Str("v11_v12_v13_v14_v15_v16_v17_v18")
            },
            Register.V12_V13_V14_V15_V16_V17_V18_V19 => {
                Str("v12_v13_v14_v15_v16_v17_v18_v19")
            },
            Register.V13_V14_V15_V16_V17_V18_V19_V20 => {
                Str("v13_v14_v15_v16_v17_v18_v19_v20")
            },
            Register.V14_V15_V16_V17_V18_V19_V20_V21 => {
                Str("v14_v15_v16_v17_v18_v19_v20_v21")
            },
            Register.V15_V16_V17_V18_V19_V20_V21_V22 => {
                Str("v15_v16_v17_v18_v19_v20_v21_v22")
            },
            Register.V16_V17_V18_V19_V20_V21_V22_V23 => {
                Str("v16_v17_v18_v19_v20_v21_v22_v23")
            },
            Register.V17_V18_V19_V20_V21_V22_V23_V24 => {
                Str("v17_v18_v19_v20_v21_v22_v23_v24")
            },
            Register.V18_V19_V20_V21_V22_V23_V24_V25 => {
                Str("v18_v19_v20_v21_v22_v23_v24_v25")
            },
            Register.V19_V20_V21_V22_V23_V24_V25_V26 => {
                Str("v19_v20_v21_v22_v23_v24_v25_v26")
            },
            Register.V20_V21_V22_V23_V24_V25_V26_V27 => {
                Str("v20_v21_v22_v23_v24_v25_v26_v27")
            },
            Register.V21_V22_V23_V24_V25_V26_V27_V28 => {
                Str("v21_v22_v23_v24_v25_v26_v27_v28")
            },
            Register.V22_V23_V24_V25_V26_V27_V28_V29 => {
                Str("v22_v23_v24_v25_v26_v27_v28_v29")
            },
            Register.V23_V24_V25_V26_V27_V28_V29_V30 => {
                Str("v23_v24_v25_v26_v27_v28_v29_v30")
            },
            Register.V24_V25_V26_V27_V28_V29_V30_V31 => {
                Str("v24_v25_v26_v27_v28_v29_v30_v31")
            },
            Register.V0_V1_V2_V3_V4_V5_V6_V7 => {
                Str("v0_v1_v2_v3_v4_v5_v6_v7")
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
            Register.FFLAGS
        },
        2u => {
            Register.FRM
        },
        3u => {
            Register.VL
        },
        4u => {
            Register.VLENB
        },
        5u => {
            Register.VTYPE
        },
        6u => {
            Register.VXRM
        },
        7u => {
            Register.VXSAT
        },
        8u => {
            Register.DUMMY_REG_PAIR_WITH_X0
        },
        9u => {
            Register.V0
        },
        10u => {
            Register.V1
        },
        11u => {
            Register.V2
        },
        12u => {
            Register.V3
        },
        13u => {
            Register.V4
        },
        14u => {
            Register.V5
        },
        15u => {
            Register.V6
        },
        16u => {
            Register.V7
        },
        17u => {
            Register.V8
        },
        18u => {
            Register.V9
        },
        19u => {
            Register.V10
        },
        20u => {
            Register.V11
        },
        21u => {
            Register.V12
        },
        22u => {
            Register.V13
        },
        23u => {
            Register.V14
        },
        24u => {
            Register.V15
        },
        25u => {
            Register.V16
        },
        26u => {
            Register.V17
        },
        27u => {
            Register.V18
        },
        28u => {
            Register.V19
        },
        29u => {
            Register.V20
        },
        30u => {
            Register.V21
        },
        31u => {
            Register.V22
        },
        32u => {
            Register.V23
        },
        33u => {
            Register.V24
        },
        34u => {
            Register.V25
        },
        35u => {
            Register.V26
        },
        36u => {
            Register.V27
        },
        37u => {
            Register.V28
        },
        38u => {
            Register.V29
        },
        39u => {
            Register.V30
        },
        40u => {
            Register.V31
        },
        41u => {
            Register.X0
        },
        42u => {
            Register.X1
        },
        43u => {
            Register.X2
        },
        44u => {
            Register.X3
        },
        45u => {
            Register.X4
        },
        46u => {
            Register.X5
        },
        47u => {
            Register.X6
        },
        48u => {
            Register.X7
        },
        49u => {
            Register.X8
        },
        50u => {
            Register.X9
        },
        51u => {
            Register.X10
        },
        52u => {
            Register.X11
        },
        53u => {
            Register.X12
        },
        54u => {
            Register.X13
        },
        55u => {
            Register.X14
        },
        56u => {
            Register.X15
        },
        57u => {
            Register.X16
        },
        58u => {
            Register.X17
        },
        59u => {
            Register.X18
        },
        60u => {
            Register.X19
        },
        61u => {
            Register.X20
        },
        62u => {
            Register.X21
        },
        63u => {
            Register.X22
        },
        64u => {
            Register.X23
        },
        65u => {
            Register.X24
        },
        66u => {
            Register.X25
        },
        67u => {
            Register.X26
        },
        68u => {
            Register.X27
        },
        69u => {
            Register.X28
        },
        70u => {
            Register.X29
        },
        71u => {
            Register.X30
        },
        72u => {
            Register.X31
        },
        73u => {
            Register.F0_D
        },
        74u => {
            Register.F1_D
        },
        75u => {
            Register.F2_D
        },
        76u => {
            Register.F3_D
        },
        77u => {
            Register.F4_D
        },
        78u => {
            Register.F5_D
        },
        79u => {
            Register.F6_D
        },
        80u => {
            Register.F7_D
        },
        81u => {
            Register.F8_D
        },
        82u => {
            Register.F9_D
        },
        83u => {
            Register.F10_D
        },
        84u => {
            Register.F11_D
        },
        85u => {
            Register.F12_D
        },
        86u => {
            Register.F13_D
        },
        87u => {
            Register.F14_D
        },
        88u => {
            Register.F15_D
        },
        89u => {
            Register.F16_D
        },
        90u => {
            Register.F17_D
        },
        91u => {
            Register.F18_D
        },
        92u => {
            Register.F19_D
        },
        93u => {
            Register.F20_D
        },
        94u => {
            Register.F21_D
        },
        95u => {
            Register.F22_D
        },
        96u => {
            Register.F23_D
        },
        97u => {
            Register.F24_D
        },
        98u => {
            Register.F25_D
        },
        99u => {
            Register.F26_D
        },
        100u => {
            Register.F27_D
        },
        101u => {
            Register.F28_D
        },
        102u => {
            Register.F29_D
        },
        103u => {
            Register.F30_D
        },
        104u => {
            Register.F31_D
        },
        105u => {
            Register.F0_F
        },
        106u => {
            Register.F1_F
        },
        107u => {
            Register.F2_F
        },
        108u => {
            Register.F3_F
        },
        109u => {
            Register.F4_F
        },
        110u => {
            Register.F5_F
        },
        111u => {
            Register.F6_F
        },
        112u => {
            Register.F7_F
        },
        113u => {
            Register.F8_F
        },
        114u => {
            Register.F9_F
        },
        115u => {
            Register.F10_F
        },
        116u => {
            Register.F11_F
        },
        117u => {
            Register.F12_F
        },
        118u => {
            Register.F13_F
        },
        119u => {
            Register.F14_F
        },
        120u => {
            Register.F15_F
        },
        121u => {
            Register.F16_F
        },
        122u => {
            Register.F17_F
        },
        123u => {
            Register.F18_F
        },
        124u => {
            Register.F19_F
        },
        125u => {
            Register.F20_F
        },
        126u => {
            Register.F21_F
        },
        127u => {
            Register.F22_F
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page1(value:USize):Register {
    match value do {
        128u => {
            Register.F23_F
        },
        129u => {
            Register.F24_F
        },
        130u => {
            Register.F25_F
        },
        131u => {
            Register.F26_F
        },
        132u => {
            Register.F27_F
        },
        133u => {
            Register.F28_F
        },
        134u => {
            Register.F29_F
        },
        135u => {
            Register.F30_F
        },
        136u => {
            Register.F31_F
        },
        137u => {
            Register.F0_H
        },
        138u => {
            Register.F1_H
        },
        139u => {
            Register.F2_H
        },
        140u => {
            Register.F3_H
        },
        141u => {
            Register.F4_H
        },
        142u => {
            Register.F5_H
        },
        143u => {
            Register.F6_H
        },
        144u => {
            Register.F7_H
        },
        145u => {
            Register.F8_H
        },
        146u => {
            Register.F9_H
        },
        147u => {
            Register.F10_H
        },
        148u => {
            Register.F11_H
        },
        149u => {
            Register.F12_H
        },
        150u => {
            Register.F13_H
        },
        151u => {
            Register.F14_H
        },
        152u => {
            Register.F15_H
        },
        153u => {
            Register.F16_H
        },
        154u => {
            Register.F17_H
        },
        155u => {
            Register.F18_H
        },
        156u => {
            Register.F19_H
        },
        157u => {
            Register.F20_H
        },
        158u => {
            Register.F21_H
        },
        159u => {
            Register.F22_H
        },
        160u => {
            Register.F23_H
        },
        161u => {
            Register.F24_H
        },
        162u => {
            Register.F25_H
        },
        163u => {
            Register.F26_H
        },
        164u => {
            Register.F27_H
        },
        165u => {
            Register.F28_H
        },
        166u => {
            Register.F29_H
        },
        167u => {
            Register.F30_H
        },
        168u => {
            Register.F31_H
        },
        169u => {
            Register.X0_PD
        },
        170u => {
            Register.X2_PD
        },
        171u => {
            Register.X4_PD
        },
        172u => {
            Register.X6_PD
        },
        173u => {
            Register.X8_PD
        },
        174u => {
            Register.X10_PD
        },
        175u => {
            Register.X12_PD
        },
        176u => {
            Register.X14_PD
        },
        177u => {
            Register.X16_PD
        },
        178u => {
            Register.X18_PD
        },
        179u => {
            Register.X20_PD
        },
        180u => {
            Register.X22_PD
        },
        181u => {
            Register.X24_PD
        },
        182u => {
            Register.X26_PD
        },
        183u => {
            Register.X28_PD
        },
        184u => {
            Register.X30_PD
        },
        185u => {
            Register.V0M2
        },
        186u => {
            Register.V0M4
        },
        187u => {
            Register.V0M8
        },
        188u => {
            Register.V2M2
        },
        189u => {
            Register.V4M2
        },
        190u => {
            Register.V4M4
        },
        191u => {
            Register.V6M2
        },
        192u => {
            Register.V8M2
        },
        193u => {
            Register.V8M4
        },
        194u => {
            Register.V8M8
        },
        195u => {
            Register.V10M2
        },
        196u => {
            Register.V12M2
        },
        197u => {
            Register.V12M4
        },
        198u => {
            Register.V14M2
        },
        199u => {
            Register.V16M2
        },
        200u => {
            Register.V16M4
        },
        201u => {
            Register.V16M8
        },
        202u => {
            Register.V18M2
        },
        203u => {
            Register.V20M2
        },
        204u => {
            Register.V20M4
        },
        205u => {
            Register.V22M2
        },
        206u => {
            Register.V24M2
        },
        207u => {
            Register.V24M4
        },
        208u => {
            Register.V24M8
        },
        209u => {
            Register.V26M2
        },
        210u => {
            Register.V28M2
        },
        211u => {
            Register.V28M4
        },
        212u => {
            Register.V30M2
        },
        213u => {
            Register.V1_V2
        },
        214u => {
            Register.V2_V3
        },
        215u => {
            Register.V3_V4
        },
        216u => {
            Register.V4_V5
        },
        217u => {
            Register.V5_V6
        },
        218u => {
            Register.V6_V7
        },
        219u => {
            Register.V7_V8
        },
        220u => {
            Register.V8_V9
        },
        221u => {
            Register.V9_V10
        },
        222u => {
            Register.V10_V11
        },
        223u => {
            Register.V11_V12
        },
        224u => {
            Register.V12_V13
        },
        225u => {
            Register.V13_V14
        },
        226u => {
            Register.V14_V15
        },
        227u => {
            Register.V15_V16
        },
        228u => {
            Register.V16_V17
        },
        229u => {
            Register.V17_V18
        },
        230u => {
            Register.V18_V19
        },
        231u => {
            Register.V19_V20
        },
        232u => {
            Register.V20_V21
        },
        233u => {
            Register.V21_V22
        },
        234u => {
            Register.V22_V23
        },
        235u => {
            Register.V23_V24
        },
        236u => {
            Register.V24_V25
        },
        237u => {
            Register.V25_V26
        },
        238u => {
            Register.V26_V27
        },
        239u => {
            Register.V27_V28
        },
        240u => {
            Register.V28_V29
        },
        241u => {
            Register.V29_V30
        },
        242u => {
            Register.V30_V31
        },
        243u => {
            Register.V0_V1
        },
        244u => {
            Register.V2M2_V4M2
        },
        245u => {
            Register.V4M2_V6M2
        },
        246u => {
            Register.V6M2_V8M2
        },
        247u => {
            Register.V8M2_V10M2
        },
        248u => {
            Register.V10M2_V12M2
        },
        249u => {
            Register.V12M2_V14M2
        },
        250u => {
            Register.V14M2_V16M2
        },
        251u => {
            Register.V16M2_V18M2
        },
        252u => {
            Register.V18M2_V20M2
        },
        253u => {
            Register.V20M2_V22M2
        },
        254u => {
            Register.V22M2_V24M2
        },
        255u => {
            Register.V24M2_V26M2
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page2(value:USize):Register {
    match value do {
        256u => {
            Register.V26M2_V28M2
        },
        257u => {
            Register.V28M2_V30M2
        },
        258u => {
            Register.V0M2_V2M2
        },
        259u => {
            Register.V4M4_V8M4
        },
        260u => {
            Register.V8M4_V12M4
        },
        261u => {
            Register.V12M4_V16M4
        },
        262u => {
            Register.V16M4_V20M4
        },
        263u => {
            Register.V20M4_V24M4
        },
        264u => {
            Register.V24M4_V28M4
        },
        265u => {
            Register.V0M4_V4M4
        },
        266u => {
            Register.V1_V2_V3
        },
        267u => {
            Register.V2_V3_V4
        },
        268u => {
            Register.V3_V4_V5
        },
        269u => {
            Register.V4_V5_V6
        },
        270u => {
            Register.V5_V6_V7
        },
        271u => {
            Register.V6_V7_V8
        },
        272u => {
            Register.V7_V8_V9
        },
        273u => {
            Register.V8_V9_V10
        },
        274u => {
            Register.V9_V10_V11
        },
        275u => {
            Register.V10_V11_V12
        },
        276u => {
            Register.V11_V12_V13
        },
        277u => {
            Register.V12_V13_V14
        },
        278u => {
            Register.V13_V14_V15
        },
        279u => {
            Register.V14_V15_V16
        },
        280u => {
            Register.V15_V16_V17
        },
        281u => {
            Register.V16_V17_V18
        },
        282u => {
            Register.V17_V18_V19
        },
        283u => {
            Register.V18_V19_V20
        },
        284u => {
            Register.V19_V20_V21
        },
        285u => {
            Register.V20_V21_V22
        },
        286u => {
            Register.V21_V22_V23
        },
        287u => {
            Register.V22_V23_V24
        },
        288u => {
            Register.V23_V24_V25
        },
        289u => {
            Register.V24_V25_V26
        },
        290u => {
            Register.V25_V26_V27
        },
        291u => {
            Register.V26_V27_V28
        },
        292u => {
            Register.V27_V28_V29
        },
        293u => {
            Register.V28_V29_V30
        },
        294u => {
            Register.V29_V30_V31
        },
        295u => {
            Register.V0_V1_V2
        },
        296u => {
            Register.V2M2_V4M2_V6M2
        },
        297u => {
            Register.V4M2_V6M2_V8M2
        },
        298u => {
            Register.V6M2_V8M2_V10M2
        },
        299u => {
            Register.V8M2_V10M2_V12M2
        },
        300u => {
            Register.V10M2_V12M2_V14M2
        },
        301u => {
            Register.V12M2_V14M2_V16M2
        },
        302u => {
            Register.V14M2_V16M2_V18M2
        },
        303u => {
            Register.V16M2_V18M2_V20M2
        },
        304u => {
            Register.V18M2_V20M2_V22M2
        },
        305u => {
            Register.V20M2_V22M2_V24M2
        },
        306u => {
            Register.V22M2_V24M2_V26M2
        },
        307u => {
            Register.V24M2_V26M2_V28M2
        },
        308u => {
            Register.V26M2_V28M2_V30M2
        },
        309u => {
            Register.V0M2_V2M2_V4M2
        },
        310u => {
            Register.V1_V2_V3_V4
        },
        311u => {
            Register.V2_V3_V4_V5
        },
        312u => {
            Register.V3_V4_V5_V6
        },
        313u => {
            Register.V4_V5_V6_V7
        },
        314u => {
            Register.V5_V6_V7_V8
        },
        315u => {
            Register.V6_V7_V8_V9
        },
        316u => {
            Register.V7_V8_V9_V10
        },
        317u => {
            Register.V8_V9_V10_V11
        },
        318u => {
            Register.V9_V10_V11_V12
        },
        319u => {
            Register.V10_V11_V12_V13
        },
        320u => {
            Register.V11_V12_V13_V14
        },
        321u => {
            Register.V12_V13_V14_V15
        },
        322u => {
            Register.V13_V14_V15_V16
        },
        323u => {
            Register.V14_V15_V16_V17
        },
        324u => {
            Register.V15_V16_V17_V18
        },
        325u => {
            Register.V16_V17_V18_V19
        },
        326u => {
            Register.V17_V18_V19_V20
        },
        327u => {
            Register.V18_V19_V20_V21
        },
        328u => {
            Register.V19_V20_V21_V22
        },
        329u => {
            Register.V20_V21_V22_V23
        },
        330u => {
            Register.V21_V22_V23_V24
        },
        331u => {
            Register.V22_V23_V24_V25
        },
        332u => {
            Register.V23_V24_V25_V26
        },
        333u => {
            Register.V24_V25_V26_V27
        },
        334u => {
            Register.V25_V26_V27_V28
        },
        335u => {
            Register.V26_V27_V28_V29
        },
        336u => {
            Register.V27_V28_V29_V30
        },
        337u => {
            Register.V28_V29_V30_V31
        },
        338u => {
            Register.V0_V1_V2_V3
        },
        339u => {
            Register.V2M2_V4M2_V6M2_V8M2
        },
        340u => {
            Register.V4M2_V6M2_V8M2_V10M2
        },
        341u => {
            Register.V6M2_V8M2_V10M2_V12M2
        },
        342u => {
            Register.V8M2_V10M2_V12M2_V14M2
        },
        343u => {
            Register.V10M2_V12M2_V14M2_V16M2
        },
        344u => {
            Register.V12M2_V14M2_V16M2_V18M2
        },
        345u => {
            Register.V14M2_V16M2_V18M2_V20M2
        },
        346u => {
            Register.V16M2_V18M2_V20M2_V22M2
        },
        347u => {
            Register.V18M2_V20M2_V22M2_V24M2
        },
        348u => {
            Register.V20M2_V22M2_V24M2_V26M2
        },
        349u => {
            Register.V22M2_V24M2_V26M2_V28M2
        },
        350u => {
            Register.V24M2_V26M2_V28M2_V30M2
        },
        351u => {
            Register.V0M2_V2M2_V4M2_V6M2
        },
        352u => {
            Register.V1_V2_V3_V4_V5
        },
        353u => {
            Register.V2_V3_V4_V5_V6
        },
        354u => {
            Register.V3_V4_V5_V6_V7
        },
        355u => {
            Register.V4_V5_V6_V7_V8
        },
        356u => {
            Register.V5_V6_V7_V8_V9
        },
        357u => {
            Register.V6_V7_V8_V9_V10
        },
        358u => {
            Register.V7_V8_V9_V10_V11
        },
        359u => {
            Register.V8_V9_V10_V11_V12
        },
        360u => {
            Register.V9_V10_V11_V12_V13
        },
        361u => {
            Register.V10_V11_V12_V13_V14
        },
        362u => {
            Register.V11_V12_V13_V14_V15
        },
        363u => {
            Register.V12_V13_V14_V15_V16
        },
        364u => {
            Register.V13_V14_V15_V16_V17
        },
        365u => {
            Register.V14_V15_V16_V17_V18
        },
        366u => {
            Register.V15_V16_V17_V18_V19
        },
        367u => {
            Register.V16_V17_V18_V19_V20
        },
        368u => {
            Register.V17_V18_V19_V20_V21
        },
        369u => {
            Register.V18_V19_V20_V21_V22
        },
        370u => {
            Register.V19_V20_V21_V22_V23
        },
        371u => {
            Register.V20_V21_V22_V23_V24
        },
        372u => {
            Register.V21_V22_V23_V24_V25
        },
        373u => {
            Register.V22_V23_V24_V25_V26
        },
        374u => {
            Register.V23_V24_V25_V26_V27
        },
        375u => {
            Register.V24_V25_V26_V27_V28
        },
        376u => {
            Register.V25_V26_V27_V28_V29
        },
        377u => {
            Register.V26_V27_V28_V29_V30
        },
        378u => {
            Register.V27_V28_V29_V30_V31
        },
        379u => {
            Register.V0_V1_V2_V3_V4
        },
        380u => {
            Register.V1_V2_V3_V4_V5_V6
        },
        381u => {
            Register.V2_V3_V4_V5_V6_V7
        },
        382u => {
            Register.V3_V4_V5_V6_V7_V8
        },
        383u => {
            Register.V4_V5_V6_V7_V8_V9
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page3(value:USize):Register {
    match value do {
        384u => {
            Register.V5_V6_V7_V8_V9_V10
        },
        385u => {
            Register.V6_V7_V8_V9_V10_V11
        },
        386u => {
            Register.V7_V8_V9_V10_V11_V12
        },
        387u => {
            Register.V8_V9_V10_V11_V12_V13
        },
        388u => {
            Register.V9_V10_V11_V12_V13_V14
        },
        389u => {
            Register.V10_V11_V12_V13_V14_V15
        },
        390u => {
            Register.V11_V12_V13_V14_V15_V16
        },
        391u => {
            Register.V12_V13_V14_V15_V16_V17
        },
        392u => {
            Register.V13_V14_V15_V16_V17_V18
        },
        393u => {
            Register.V14_V15_V16_V17_V18_V19
        },
        394u => {
            Register.V15_V16_V17_V18_V19_V20
        },
        395u => {
            Register.V16_V17_V18_V19_V20_V21
        },
        396u => {
            Register.V17_V18_V19_V20_V21_V22
        },
        397u => {
            Register.V18_V19_V20_V21_V22_V23
        },
        398u => {
            Register.V19_V20_V21_V22_V23_V24
        },
        399u => {
            Register.V20_V21_V22_V23_V24_V25
        },
        400u => {
            Register.V21_V22_V23_V24_V25_V26
        },
        401u => {
            Register.V22_V23_V24_V25_V26_V27
        },
        402u => {
            Register.V23_V24_V25_V26_V27_V28
        },
        403u => {
            Register.V24_V25_V26_V27_V28_V29
        },
        404u => {
            Register.V25_V26_V27_V28_V29_V30
        },
        405u => {
            Register.V26_V27_V28_V29_V30_V31
        },
        406u => {
            Register.V0_V1_V2_V3_V4_V5
        },
        407u => {
            Register.V1_V2_V3_V4_V5_V6_V7
        },
        408u => {
            Register.V2_V3_V4_V5_V6_V7_V8
        },
        409u => {
            Register.V3_V4_V5_V6_V7_V8_V9
        },
        410u => {
            Register.V4_V5_V6_V7_V8_V9_V10
        },
        411u => {
            Register.V5_V6_V7_V8_V9_V10_V11
        },
        412u => {
            Register.V6_V7_V8_V9_V10_V11_V12
        },
        413u => {
            Register.V7_V8_V9_V10_V11_V12_V13
        },
        414u => {
            Register.V8_V9_V10_V11_V12_V13_V14
        },
        415u => {
            Register.V9_V10_V11_V12_V13_V14_V15
        },
        416u => {
            Register.V10_V11_V12_V13_V14_V15_V16
        },
        417u => {
            Register.V11_V12_V13_V14_V15_V16_V17
        },
        418u => {
            Register.V12_V13_V14_V15_V16_V17_V18
        },
        419u => {
            Register.V13_V14_V15_V16_V17_V18_V19
        },
        420u => {
            Register.V14_V15_V16_V17_V18_V19_V20
        },
        421u => {
            Register.V15_V16_V17_V18_V19_V20_V21
        },
        422u => {
            Register.V16_V17_V18_V19_V20_V21_V22
        },
        423u => {
            Register.V17_V18_V19_V20_V21_V22_V23
        },
        424u => {
            Register.V18_V19_V20_V21_V22_V23_V24
        },
        425u => {
            Register.V19_V20_V21_V22_V23_V24_V25
        },
        426u => {
            Register.V20_V21_V22_V23_V24_V25_V26
        },
        427u => {
            Register.V21_V22_V23_V24_V25_V26_V27
        },
        428u => {
            Register.V22_V23_V24_V25_V26_V27_V28
        },
        429u => {
            Register.V23_V24_V25_V26_V27_V28_V29
        },
        430u => {
            Register.V24_V25_V26_V27_V28_V29_V30
        },
        431u => {
            Register.V25_V26_V27_V28_V29_V30_V31
        },
        432u => {
            Register.V0_V1_V2_V3_V4_V5_V6
        },
        433u => {
            Register.V1_V2_V3_V4_V5_V6_V7_V8
        },
        434u => {
            Register.V2_V3_V4_V5_V6_V7_V8_V9
        },
        435u => {
            Register.V3_V4_V5_V6_V7_V8_V9_V10
        },
        436u => {
            Register.V4_V5_V6_V7_V8_V9_V10_V11
        },
        437u => {
            Register.V5_V6_V7_V8_V9_V10_V11_V12
        },
        438u => {
            Register.V6_V7_V8_V9_V10_V11_V12_V13
        },
        439u => {
            Register.V7_V8_V9_V10_V11_V12_V13_V14
        },
        440u => {
            Register.V8_V9_V10_V11_V12_V13_V14_V15
        },
        441u => {
            Register.V9_V10_V11_V12_V13_V14_V15_V16
        },
        442u => {
            Register.V10_V11_V12_V13_V14_V15_V16_V17
        },
        443u => {
            Register.V11_V12_V13_V14_V15_V16_V17_V18
        },
        444u => {
            Register.V12_V13_V14_V15_V16_V17_V18_V19
        },
        445u => {
            Register.V13_V14_V15_V16_V17_V18_V19_V20
        },
        446u => {
            Register.V14_V15_V16_V17_V18_V19_V20_V21
        },
        447u => {
            Register.V15_V16_V17_V18_V19_V20_V21_V22
        },
        448u => {
            Register.V16_V17_V18_V19_V20_V21_V22_V23
        },
        449u => {
            Register.V17_V18_V19_V20_V21_V22_V23_V24
        },
        450u => {
            Register.V18_V19_V20_V21_V22_V23_V24_V25
        },
        451u => {
            Register.V19_V20_V21_V22_V23_V24_V25_V26
        },
        452u => {
            Register.V20_V21_V22_V23_V24_V25_V26_V27
        },
        453u => {
            Register.V21_V22_V23_V24_V25_V26_V27_V28
        },
        454u => {
            Register.V22_V23_V24_V25_V26_V27_V28_V29
        },
        455u => {
            Register.V23_V24_V25_V26_V27_V28_V29_V30
        },
        456u => {
            Register.V24_V25_V26_V27_V28_V29_V30_V31
        },
        457u => {
            Register.V0_V1_V2_V3_V4_V5_V6_V7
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
        3u => {
            register_from_id_page3(value)
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_catalog():names.Catalog {
    names.Catalog {
        used = 458u,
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
0u, 0u, 0u, 0u, 41u, 42u, 43u, 44u, 45u, 46u, 47u, 48u,
49u, 50u, 51u, 52u, 53u, 54u, 55u, 56u, 57u, 58u, 59u, 60u,
61u, 62u, 63u, 64u, 65u, 66u, 67u, 68u, 69u, 70u, 71u, 72u,
105u, 106u, 107u, 108u, 109u, 110u, 111u, 112u, 113u, 114u, 115u, 116u,
117u, 118u, 119u, 120u, 121u, 122u, 123u, 124u, 125u, 126u, 127u, 128u,
129u, 130u, 131u, 132u, 133u, 134u, 135u, 136u, 73u, 74u, 75u, 76u,
77u, 78u, 79u, 80u, 81u, 82u, 83u, 84u, 85u, 86u, 87u, 88u,
89u, 90u, 91u, 92u, 93u, 94u, 95u, 96u, 97u, 98u, 99u, 100u,
101u, 102u, 103u, 104u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u,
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
    zero = 0,
    ra = 1,
    sp = 2,
    gp = 3,
    tp = 4,
    t0 = 5,
    t1 = 6,
    t2 = 7,
    s0 = 8,
    fp = 9,
    s1 = 10,
    a0 = 11,
    a1 = 12,
    a2 = 13,
    a3 = 14,
    a4 = 15,
    a5 = 16,
    a6 = 17,
    a7 = 18,
    s2 = 19,
    s3 = 20,
    s4 = 21,
    s5 = 22,
    s6 = 23,
    s7 = 24,
    s8 = 25,
    s9 = 26,
    s10 = 27,
    s11 = 28,
    t3 = 29,
    t4 = 30,
    t5 = 31,
    t6 = 32,
    ft0 = 33,
    ft1 = 34,
    ft2 = 35,
    ft3 = 36,
    ft4 = 37,
    ft5 = 38,
    ft6 = 39,
    ft7 = 40,
    fs0 = 41,
    fs1 = 42,
    fa0 = 43,
    fa1 = 44,
    fa2 = 45,
    fa3 = 46,
    fa4 = 47,
    fa5 = 48,
    fa6 = 49,
    fa7 = 50,
    fs2 = 51,
    fs3 = 52,
    fs4 = 53,
    fs5 = 54,
    fs6 = 55,
    fs7 = 56,
    fs8 = 57,
    fs9 = 58,
    fs10 = 59,
    fs11 = 60,
    ft8 = 61,
    ft9 = 62,
    ft10 = 63,
    ft11 = 64,
    ft0_65 = 65,
    ft1_66 = 66,
    ft2_67 = 67,
    ft3_68 = 68,
    ft4_69 = 69,
    ft5_70 = 70,
    ft6_71 = 71,
    ft7_72 = 72,
    fs0_73 = 73,
    fs1_74 = 74,
    fa0_75 = 75,
    fa1_76 = 76,
    fa2_77 = 77,
    fa3_78 = 78,
    fa4_79 = 79,
    fa5_80 = 80,
    fa6_81 = 81,
    fa7_82 = 82,
    fs2_83 = 83,
    fs3_84 = 84,
    fs4_85 = 85,
    fs5_86 = 86,
    fs6_87 = 87,
    fs7_88 = 88,
    fs8_89 = 89,
    fs9_90 = 90,
    fs10_91 = 91,
    fs11_92 = 92,
    ft8_93 = 93,
    ft9_94 = 94,
    ft10_95 = 95,
    ft11_96 = 96,
    ft0_97 = 97,
    ft1_98 = 98,
    ft2_99 = 99,
    ft3_100 = 100,
    ft4_101 = 101,
    ft5_102 = 102,
    ft6_103 = 103,
    ft7_104 = 104,
    fs0_105 = 105,
    fs1_106 = 106,
    fa0_107 = 107,
    fa1_108 = 108,
    fa2_109 = 109,
    fa3_110 = 110,
    fa4_111 = 111,
    fa5_112 = 112,
    fa6_113 = 113,
    fa7_114 = 114,
    fs2_115 = 115,
    fs3_116 = 116,
    fs4_117 = 117,
    fs5_118 = 118,
    fs6_119 = 119,
    fs7_120 = 120,
    fs8_121 = 121,
    fs9_122 = 122,
    fs10_123 = 123,
    fs11_124 = 124,
    ft8_125 = 125,
    ft9_126 = 126,
    ft10_127 = 127,
    ft11_128 = 128,
    zero_129 = 129,
    sp_130 = 130,
    tp_131 = 131,
    t1_132 = 132,
    s0_133 = 133,
    fp_134 = 134,
    a0_135 = 135,
    a2_136 = 136,
    a4_137 = 137,
    a6_138 = 138,
    s2_139 = 139,
    s4_140 = 140,
    s6_141 = 141,
    s8_142 = 142,
    s10_143 = 143,
    t3_144 = 144,
    t5_145 = 145,
    Unknown = 2147483647,
};
impl RegisterAlias {
    func name(self):Str {
        match self do {
            RegisterAlias.zero => {
                Str("zero")
            },
            RegisterAlias.ra => {
                Str("ra")
            },
            RegisterAlias.sp => {
                Str("sp")
            },
            RegisterAlias.gp => {
                Str("gp")
            },
            RegisterAlias.tp => {
                Str("tp")
            },
            RegisterAlias.t0 => {
                Str("t0")
            },
            RegisterAlias.t1 => {
                Str("t1")
            },
            RegisterAlias.t2 => {
                Str("t2")
            },
            RegisterAlias.s0 => {
                Str("s0")
            },
            RegisterAlias.fp => {
                Str("fp")
            },
            RegisterAlias.s1 => {
                Str("s1")
            },
            RegisterAlias.a0 => {
                Str("a0")
            },
            RegisterAlias.a1 => {
                Str("a1")
            },
            RegisterAlias.a2 => {
                Str("a2")
            },
            RegisterAlias.a3 => {
                Str("a3")
            },
            RegisterAlias.a4 => {
                Str("a4")
            },
            RegisterAlias.a5 => {
                Str("a5")
            },
            RegisterAlias.a6 => {
                Str("a6")
            },
            RegisterAlias.a7 => {
                Str("a7")
            },
            RegisterAlias.s2 => {
                Str("s2")
            },
            RegisterAlias.s3 => {
                Str("s3")
            },
            RegisterAlias.s4 => {
                Str("s4")
            },
            RegisterAlias.s5 => {
                Str("s5")
            },
            RegisterAlias.s6 => {
                Str("s6")
            },
            RegisterAlias.s7 => {
                Str("s7")
            },
            RegisterAlias.s8 => {
                Str("s8")
            },
            RegisterAlias.s9 => {
                Str("s9")
            },
            RegisterAlias.s10 => {
                Str("s10")
            },
            RegisterAlias.s11 => {
                Str("s11")
            },
            RegisterAlias.t3 => {
                Str("t3")
            },
            RegisterAlias.t4 => {
                Str("t4")
            },
            RegisterAlias.t5 => {
                Str("t5")
            },
            RegisterAlias.t6 => {
                Str("t6")
            },
            RegisterAlias.ft0 => {
                Str("ft0")
            },
            RegisterAlias.ft1 => {
                Str("ft1")
            },
            RegisterAlias.ft2 => {
                Str("ft2")
            },
            RegisterAlias.ft3 => {
                Str("ft3")
            },
            RegisterAlias.ft4 => {
                Str("ft4")
            },
            RegisterAlias.ft5 => {
                Str("ft5")
            },
            RegisterAlias.ft6 => {
                Str("ft6")
            },
            RegisterAlias.ft7 => {
                Str("ft7")
            },
            RegisterAlias.fs0 => {
                Str("fs0")
            },
            RegisterAlias.fs1 => {
                Str("fs1")
            },
            RegisterAlias.fa0 => {
                Str("fa0")
            },
            RegisterAlias.fa1 => {
                Str("fa1")
            },
            RegisterAlias.fa2 => {
                Str("fa2")
            },
            RegisterAlias.fa3 => {
                Str("fa3")
            },
            RegisterAlias.fa4 => {
                Str("fa4")
            },
            RegisterAlias.fa5 => {
                Str("fa5")
            },
            RegisterAlias.fa6 => {
                Str("fa6")
            },
            RegisterAlias.fa7 => {
                Str("fa7")
            },
            RegisterAlias.fs2 => {
                Str("fs2")
            },
            RegisterAlias.fs3 => {
                Str("fs3")
            },
            RegisterAlias.fs4 => {
                Str("fs4")
            },
            RegisterAlias.fs5 => {
                Str("fs5")
            },
            RegisterAlias.fs6 => {
                Str("fs6")
            },
            RegisterAlias.fs7 => {
                Str("fs7")
            },
            RegisterAlias.fs8 => {
                Str("fs8")
            },
            RegisterAlias.fs9 => {
                Str("fs9")
            },
            RegisterAlias.fs10 => {
                Str("fs10")
            },
            RegisterAlias.fs11 => {
                Str("fs11")
            },
            RegisterAlias.ft8 => {
                Str("ft8")
            },
            RegisterAlias.ft9 => {
                Str("ft9")
            },
            RegisterAlias.ft10 => {
                Str("ft10")
            },
            RegisterAlias.ft11 => {
                Str("ft11")
            },
            RegisterAlias.ft0_65 => {
                Str("ft0")
            },
            RegisterAlias.ft1_66 => {
                Str("ft1")
            },
            RegisterAlias.ft2_67 => {
                Str("ft2")
            },
            RegisterAlias.ft3_68 => {
                Str("ft3")
            },
            RegisterAlias.ft4_69 => {
                Str("ft4")
            },
            RegisterAlias.ft5_70 => {
                Str("ft5")
            },
            RegisterAlias.ft6_71 => {
                Str("ft6")
            },
            RegisterAlias.ft7_72 => {
                Str("ft7")
            },
            RegisterAlias.fs0_73 => {
                Str("fs0")
            },
            RegisterAlias.fs1_74 => {
                Str("fs1")
            },
            RegisterAlias.fa0_75 => {
                Str("fa0")
            },
            RegisterAlias.fa1_76 => {
                Str("fa1")
            },
            RegisterAlias.fa2_77 => {
                Str("fa2")
            },
            RegisterAlias.fa3_78 => {
                Str("fa3")
            },
            RegisterAlias.fa4_79 => {
                Str("fa4")
            },
            RegisterAlias.fa5_80 => {
                Str("fa5")
            },
            RegisterAlias.fa6_81 => {
                Str("fa6")
            },
            RegisterAlias.fa7_82 => {
                Str("fa7")
            },
            RegisterAlias.fs2_83 => {
                Str("fs2")
            },
            RegisterAlias.fs3_84 => {
                Str("fs3")
            },
            RegisterAlias.fs4_85 => {
                Str("fs4")
            },
            RegisterAlias.fs5_86 => {
                Str("fs5")
            },
            RegisterAlias.fs6_87 => {
                Str("fs6")
            },
            RegisterAlias.fs7_88 => {
                Str("fs7")
            },
            RegisterAlias.fs8_89 => {
                Str("fs8")
            },
            RegisterAlias.fs9_90 => {
                Str("fs9")
            },
            RegisterAlias.fs10_91 => {
                Str("fs10")
            },
            RegisterAlias.fs11_92 => {
                Str("fs11")
            },
            RegisterAlias.ft8_93 => {
                Str("ft8")
            },
            RegisterAlias.ft9_94 => {
                Str("ft9")
            },
            RegisterAlias.ft10_95 => {
                Str("ft10")
            },
            RegisterAlias.ft11_96 => {
                Str("ft11")
            },
            RegisterAlias.ft0_97 => {
                Str("ft0")
            },
            RegisterAlias.ft1_98 => {
                Str("ft1")
            },
            RegisterAlias.ft2_99 => {
                Str("ft2")
            },
            RegisterAlias.ft3_100 => {
                Str("ft3")
            },
            RegisterAlias.ft4_101 => {
                Str("ft4")
            },
            RegisterAlias.ft5_102 => {
                Str("ft5")
            },
            RegisterAlias.ft6_103 => {
                Str("ft6")
            },
            RegisterAlias.ft7_104 => {
                Str("ft7")
            },
            RegisterAlias.fs0_105 => {
                Str("fs0")
            },
            RegisterAlias.fs1_106 => {
                Str("fs1")
            },
            RegisterAlias.fa0_107 => {
                Str("fa0")
            },
            RegisterAlias.fa1_108 => {
                Str("fa1")
            },
            RegisterAlias.fa2_109 => {
                Str("fa2")
            },
            RegisterAlias.fa3_110 => {
                Str("fa3")
            },
            RegisterAlias.fa4_111 => {
                Str("fa4")
            },
            RegisterAlias.fa5_112 => {
                Str("fa5")
            },
            RegisterAlias.fa6_113 => {
                Str("fa6")
            },
            RegisterAlias.fa7_114 => {
                Str("fa7")
            },
            RegisterAlias.fs2_115 => {
                Str("fs2")
            },
            RegisterAlias.fs3_116 => {
                Str("fs3")
            },
            RegisterAlias.fs4_117 => {
                Str("fs4")
            },
            RegisterAlias.fs5_118 => {
                Str("fs5")
            },
            RegisterAlias.fs6_119 => {
                Str("fs6")
            },
            RegisterAlias.fs7_120 => {
                Str("fs7")
            },
            RegisterAlias.fs8_121 => {
                Str("fs8")
            },
            RegisterAlias.fs9_122 => {
                Str("fs9")
            },
            RegisterAlias.fs10_123 => {
                Str("fs10")
            },
            RegisterAlias.fs11_124 => {
                Str("fs11")
            },
            RegisterAlias.ft8_125 => {
                Str("ft8")
            },
            RegisterAlias.ft9_126 => {
                Str("ft9")
            },
            RegisterAlias.ft10_127 => {
                Str("ft10")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            RegisterAlias.ft11_128 => {
                Str("ft11")
            },
            RegisterAlias.zero_129 => {
                Str("zero")
            },
            RegisterAlias.sp_130 => {
                Str("sp")
            },
            RegisterAlias.tp_131 => {
                Str("tp")
            },
            RegisterAlias.t1_132 => {
                Str("t1")
            },
            RegisterAlias.s0_133 => {
                Str("s0")
            },
            RegisterAlias.fp_134 => {
                Str("fp")
            },
            RegisterAlias.a0_135 => {
                Str("a0")
            },
            RegisterAlias.a2_136 => {
                Str("a2")
            },
            RegisterAlias.a4_137 => {
                Str("a4")
            },
            RegisterAlias.a6_138 => {
                Str("a6")
            },
            RegisterAlias.s2_139 => {
                Str("s2")
            },
            RegisterAlias.s4_140 => {
                Str("s4")
            },
            RegisterAlias.s6_141 => {
                Str("s6")
            },
            RegisterAlias.s8_142 => {
                Str("s8")
            },
            RegisterAlias.s10_143 => {
                Str("s10")
            },
            RegisterAlias.t3_144 => {
                Str("t3")
            },
            RegisterAlias.t5_145 => {
                Str("t5")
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
            RegisterAlias.zero
        },
        1u => {
            RegisterAlias.ra
        },
        2u => {
            RegisterAlias.sp
        },
        3u => {
            RegisterAlias.gp
        },
        4u => {
            RegisterAlias.tp
        },
        5u => {
            RegisterAlias.t0
        },
        6u => {
            RegisterAlias.t1
        },
        7u => {
            RegisterAlias.t2
        },
        8u => {
            RegisterAlias.s0
        },
        9u => {
            RegisterAlias.fp
        },
        10u => {
            RegisterAlias.s1
        },
        11u => {
            RegisterAlias.a0
        },
        12u => {
            RegisterAlias.a1
        },
        13u => {
            RegisterAlias.a2
        },
        14u => {
            RegisterAlias.a3
        },
        15u => {
            RegisterAlias.a4
        },
        16u => {
            RegisterAlias.a5
        },
        17u => {
            RegisterAlias.a6
        },
        18u => {
            RegisterAlias.a7
        },
        19u => {
            RegisterAlias.s2
        },
        20u => {
            RegisterAlias.s3
        },
        21u => {
            RegisterAlias.s4
        },
        22u => {
            RegisterAlias.s5
        },
        23u => {
            RegisterAlias.s6
        },
        24u => {
            RegisterAlias.s7
        },
        25u => {
            RegisterAlias.s8
        },
        26u => {
            RegisterAlias.s9
        },
        27u => {
            RegisterAlias.s10
        },
        28u => {
            RegisterAlias.s11
        },
        29u => {
            RegisterAlias.t3
        },
        30u => {
            RegisterAlias.t4
        },
        31u => {
            RegisterAlias.t5
        },
        32u => {
            RegisterAlias.t6
        },
        33u => {
            RegisterAlias.ft0
        },
        34u => {
            RegisterAlias.ft1
        },
        35u => {
            RegisterAlias.ft2
        },
        36u => {
            RegisterAlias.ft3
        },
        37u => {
            RegisterAlias.ft4
        },
        38u => {
            RegisterAlias.ft5
        },
        39u => {
            RegisterAlias.ft6
        },
        40u => {
            RegisterAlias.ft7
        },
        41u => {
            RegisterAlias.fs0
        },
        42u => {
            RegisterAlias.fs1
        },
        43u => {
            RegisterAlias.fa0
        },
        44u => {
            RegisterAlias.fa1
        },
        45u => {
            RegisterAlias.fa2
        },
        46u => {
            RegisterAlias.fa3
        },
        47u => {
            RegisterAlias.fa4
        },
        48u => {
            RegisterAlias.fa5
        },
        49u => {
            RegisterAlias.fa6
        },
        50u => {
            RegisterAlias.fa7
        },
        51u => {
            RegisterAlias.fs2
        },
        52u => {
            RegisterAlias.fs3
        },
        53u => {
            RegisterAlias.fs4
        },
        54u => {
            RegisterAlias.fs5
        },
        55u => {
            RegisterAlias.fs6
        },
        56u => {
            RegisterAlias.fs7
        },
        57u => {
            RegisterAlias.fs8
        },
        58u => {
            RegisterAlias.fs9
        },
        59u => {
            RegisterAlias.fs10
        },
        60u => {
            RegisterAlias.fs11
        },
        61u => {
            RegisterAlias.ft8
        },
        62u => {
            RegisterAlias.ft9
        },
        63u => {
            RegisterAlias.ft10
        },
        64u => {
            RegisterAlias.ft11
        },
        65u => {
            RegisterAlias.ft0_65
        },
        66u => {
            RegisterAlias.ft1_66
        },
        67u => {
            RegisterAlias.ft2_67
        },
        68u => {
            RegisterAlias.ft3_68
        },
        69u => {
            RegisterAlias.ft4_69
        },
        70u => {
            RegisterAlias.ft5_70
        },
        71u => {
            RegisterAlias.ft6_71
        },
        72u => {
            RegisterAlias.ft7_72
        },
        73u => {
            RegisterAlias.fs0_73
        },
        74u => {
            RegisterAlias.fs1_74
        },
        75u => {
            RegisterAlias.fa0_75
        },
        76u => {
            RegisterAlias.fa1_76
        },
        77u => {
            RegisterAlias.fa2_77
        },
        78u => {
            RegisterAlias.fa3_78
        },
        79u => {
            RegisterAlias.fa4_79
        },
        80u => {
            RegisterAlias.fa5_80
        },
        81u => {
            RegisterAlias.fa6_81
        },
        82u => {
            RegisterAlias.fa7_82
        },
        83u => {
            RegisterAlias.fs2_83
        },
        84u => {
            RegisterAlias.fs3_84
        },
        85u => {
            RegisterAlias.fs4_85
        },
        86u => {
            RegisterAlias.fs5_86
        },
        87u => {
            RegisterAlias.fs6_87
        },
        88u => {
            RegisterAlias.fs7_88
        },
        89u => {
            RegisterAlias.fs8_89
        },
        90u => {
            RegisterAlias.fs9_90
        },
        91u => {
            RegisterAlias.fs10_91
        },
        92u => {
            RegisterAlias.fs11_92
        },
        93u => {
            RegisterAlias.ft8_93
        },
        94u => {
            RegisterAlias.ft9_94
        },
        95u => {
            RegisterAlias.ft10_95
        },
        96u => {
            RegisterAlias.ft11_96
        },
        97u => {
            RegisterAlias.ft0_97
        },
        98u => {
            RegisterAlias.ft1_98
        },
        99u => {
            RegisterAlias.ft2_99
        },
        100u => {
            RegisterAlias.ft3_100
        },
        101u => {
            RegisterAlias.ft4_101
        },
        102u => {
            RegisterAlias.ft5_102
        },
        103u => {
            RegisterAlias.ft6_103
        },
        104u => {
            RegisterAlias.ft7_104
        },
        105u => {
            RegisterAlias.fs0_105
        },
        106u => {
            RegisterAlias.fs1_106
        },
        107u => {
            RegisterAlias.fa0_107
        },
        108u => {
            RegisterAlias.fa1_108
        },
        109u => {
            RegisterAlias.fa2_109
        },
        110u => {
            RegisterAlias.fa3_110
        },
        111u => {
            RegisterAlias.fa4_111
        },
        112u => {
            RegisterAlias.fa5_112
        },
        113u => {
            RegisterAlias.fa6_113
        },
        114u => {
            RegisterAlias.fa7_114
        },
        115u => {
            RegisterAlias.fs2_115
        },
        116u => {
            RegisterAlias.fs3_116
        },
        117u => {
            RegisterAlias.fs4_117
        },
        118u => {
            RegisterAlias.fs5_118
        },
        119u => {
            RegisterAlias.fs6_119
        },
        120u => {
            RegisterAlias.fs7_120
        },
        121u => {
            RegisterAlias.fs8_121
        },
        122u => {
            RegisterAlias.fs9_122
        },
        123u => {
            RegisterAlias.fs10_123
        },
        124u => {
            RegisterAlias.fs11_124
        },
        125u => {
            RegisterAlias.ft8_125
        },
        126u => {
            RegisterAlias.ft9_126
        },
        127u => {
            RegisterAlias.ft10_127
        },
        _ => {
            RegisterAlias.Unknown
        },
    }
};
func registeralias_from_id_page1(value:USize):RegisterAlias {
    match value do {
        128u => {
            RegisterAlias.ft11_128
        },
        129u => {
            RegisterAlias.zero_129
        },
        130u => {
            RegisterAlias.sp_130
        },
        131u => {
            RegisterAlias.tp_131
        },
        132u => {
            RegisterAlias.t1_132
        },
        133u => {
            RegisterAlias.s0_133
        },
        134u => {
            RegisterAlias.fp_134
        },
        135u => {
            RegisterAlias.a0_135
        },
        136u => {
            RegisterAlias.a2_136
        },
        137u => {
            RegisterAlias.a4_137
        },
        138u => {
            RegisterAlias.a6_138
        },
        139u => {
            RegisterAlias.s2_139
        },
        140u => {
            RegisterAlias.s4_140
        },
        141u => {
            RegisterAlias.s6_141
        },
        142u => {
            RegisterAlias.s8_142
        },
        143u => {
            RegisterAlias.s10_143
        },
        144u => {
            RegisterAlias.t3_144
        },
        145u => {
            RegisterAlias.t5_145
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
        1u => {
            registeralias_from_id_page1(value)
        },
        _ => {
            RegisterAlias.Unknown
        },
    }
};
func alias_catalog():names.Catalog {
    names.Catalog {
        used = 146u,
        lookup = $(index) {
            registeralias_from_id(index).name()
        },
    }
};
const alias_regs_values_chunk0:Array[USize] = [
41u, 42u, 43u, 44u, 45u, 46u, 47u, 48u, 49u, 49u, 50u, 51u,
52u, 53u, 54u, 55u, 56u, 57u, 58u, 59u, 60u, 61u, 62u, 63u,
64u, 65u, 66u, 67u, 68u, 69u, 70u, 71u, 72u, 73u, 74u, 75u,
76u, 77u, 78u, 79u, 80u, 81u, 82u, 83u, 84u, 85u, 86u, 87u,
88u, 89u, 90u, 91u, 92u, 93u, 94u, 95u, 96u, 97u, 98u, 99u,
100u, 101u, 102u, 103u, 104u, 105u, 106u, 107u, 108u, 109u, 110u, 111u,
112u, 113u, 114u, 115u, 116u, 117u, 118u, 119u, 120u, 121u, 122u, 123u,
124u, 125u, 126u, 127u, 128u, 129u, 130u, 131u, 132u, 133u, 134u, 135u,
136u, 137u, 138u, 139u, 140u, 141u, 142u, 143u, 144u, 145u, 146u, 147u,
148u, 149u, 150u, 151u, 152u, 153u, 154u, 155u, 156u, 157u, 158u, 159u,
160u, 161u, 162u, 163u, 164u, 165u, 166u, 167u, 168u, 169u, 170u, 171u,
172u, 173u, 173u, 174u, 175u, 176u, 177u, 178u, 179u, 180u, 181u, 182u,
183u, 184u
];
func alias_regs_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 146u do {
        data[0u + i] = alias_regs_values_chunk0[i];
        i = i + 1u;
    };
};
func alias_regs_values():Dsa[USize] {
    let data = Dsa[USize; 146u];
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
        arch = 4u,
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
