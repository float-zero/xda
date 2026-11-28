# GENERATED from LLVM 17.0.6 register records.
import regs from "../../core/regs";
import names from "../../core/names";
@repr(USize) enum Register {
    NoRegister = 0,
    FFR = 1,
    FP = 2,
    FPCR = 3,
    LR = 4,
    NZCV = 5,
    SP = 6,
    VG = 7,
    WSP = 8,
    WZR = 9,
    XZR = 10,
    ZA = 11,
    B0 = 12,
    B1 = 13,
    B2 = 14,
    B3 = 15,
    B4 = 16,
    B5 = 17,
    B6 = 18,
    B7 = 19,
    B8 = 20,
    B9 = 21,
    B10 = 22,
    B11 = 23,
    B12 = 24,
    B13 = 25,
    B14 = 26,
    B15 = 27,
    B16 = 28,
    B17 = 29,
    B18 = 30,
    B19 = 31,
    B20 = 32,
    B21 = 33,
    B22 = 34,
    B23 = 35,
    B24 = 36,
    B25 = 37,
    B26 = 38,
    B27 = 39,
    B28 = 40,
    B29 = 41,
    B30 = 42,
    B31 = 43,
    D0 = 44,
    D1 = 45,
    D2 = 46,
    D3 = 47,
    D4 = 48,
    D5 = 49,
    D6 = 50,
    D7 = 51,
    D8 = 52,
    D9 = 53,
    D10 = 54,
    D11 = 55,
    D12 = 56,
    D13 = 57,
    D14 = 58,
    D15 = 59,
    D16 = 60,
    D17 = 61,
    D18 = 62,
    D19 = 63,
    D20 = 64,
    D21 = 65,
    D22 = 66,
    D23 = 67,
    D24 = 68,
    D25 = 69,
    D26 = 70,
    D27 = 71,
    D28 = 72,
    D29 = 73,
    D30 = 74,
    D31 = 75,
    H0 = 76,
    H1 = 77,
    H2 = 78,
    H3 = 79,
    H4 = 80,
    H5 = 81,
    H6 = 82,
    H7 = 83,
    H8 = 84,
    H9 = 85,
    H10 = 86,
    H11 = 87,
    H12 = 88,
    H13 = 89,
    H14 = 90,
    H15 = 91,
    H16 = 92,
    H17 = 93,
    H18 = 94,
    H19 = 95,
    H20 = 96,
    H21 = 97,
    H22 = 98,
    H23 = 99,
    H24 = 100,
    H25 = 101,
    H26 = 102,
    H27 = 103,
    H28 = 104,
    H29 = 105,
    H30 = 106,
    H31 = 107,
    P0 = 108,
    P1 = 109,
    P2 = 110,
    P3 = 111,
    P4 = 112,
    P5 = 113,
    P6 = 114,
    P7 = 115,
    P8 = 116,
    P9 = 117,
    P10 = 118,
    P11 = 119,
    P12 = 120,
    P13 = 121,
    P14 = 122,
    P15 = 123,
    Q0 = 124,
    Q1 = 125,
    Q2 = 126,
    Q3 = 127,
    Q4 = 128,
    Q5 = 129,
    Q6 = 130,
    Q7 = 131,
    Q8 = 132,
    Q9 = 133,
    Q10 = 134,
    Q11 = 135,
    Q12 = 136,
    Q13 = 137,
    Q14 = 138,
    Q15 = 139,
    Q16 = 140,
    Q17 = 141,
    Q18 = 142,
    Q19 = 143,
    Q20 = 144,
    Q21 = 145,
    Q22 = 146,
    Q23 = 147,
    Q24 = 148,
    Q25 = 149,
    Q26 = 150,
    Q27 = 151,
    Q28 = 152,
    Q29 = 153,
    Q30 = 154,
    Q31 = 155,
    S0 = 156,
    S1 = 157,
    S2 = 158,
    S3 = 159,
    S4 = 160,
    S5 = 161,
    S6 = 162,
    S7 = 163,
    S8 = 164,
    S9 = 165,
    S10 = 166,
    S11 = 167,
    S12 = 168,
    S13 = 169,
    S14 = 170,
    S15 = 171,
    S16 = 172,
    S17 = 173,
    S18 = 174,
    S19 = 175,
    S20 = 176,
    S21 = 177,
    S22 = 178,
    S23 = 179,
    S24 = 180,
    S25 = 181,
    S26 = 182,
    S27 = 183,
    S28 = 184,
    S29 = 185,
    S30 = 186,
    S31 = 187,
    W0 = 188,
    W1 = 189,
    W2 = 190,
    W3 = 191,
    W4 = 192,
    W5 = 193,
    W6 = 194,
    W7 = 195,
    W8 = 196,
    W9 = 197,
    W10 = 198,
    W11 = 199,
    W12 = 200,
    W13 = 201,
    W14 = 202,
    W15 = 203,
    W16 = 204,
    W17 = 205,
    W18 = 206,
    W19 = 207,
    W20 = 208,
    W21 = 209,
    W22 = 210,
    W23 = 211,
    W24 = 212,
    W25 = 213,
    W26 = 214,
    W27 = 215,
    W28 = 216,
    W29 = 217,
    W30 = 218,
    X0 = 219,
    X1 = 220,
    X2 = 221,
    X3 = 222,
    X4 = 223,
    X5 = 224,
    X6 = 225,
    X7 = 226,
    X8 = 227,
    X9 = 228,
    X10 = 229,
    X11 = 230,
    X12 = 231,
    X13 = 232,
    X14 = 233,
    X15 = 234,
    X16 = 235,
    X17 = 236,
    X18 = 237,
    X19 = 238,
    X20 = 239,
    X21 = 240,
    X22 = 241,
    X23 = 242,
    X24 = 243,
    X25 = 244,
    X26 = 245,
    X27 = 246,
    X28 = 247,
    Z0 = 248,
    Z1 = 249,
    Z2 = 250,
    Z3 = 251,
    Z4 = 252,
    Z5 = 253,
    Z6 = 254,
    Z7 = 255,
    Z8 = 256,
    Z9 = 257,
    Z10 = 258,
    Z11 = 259,
    Z12 = 260,
    Z13 = 261,
    Z14 = 262,
    Z15 = 263,
    Z16 = 264,
    Z17 = 265,
    Z18 = 266,
    Z19 = 267,
    Z20 = 268,
    Z21 = 269,
    Z22 = 270,
    Z23 = 271,
    Z24 = 272,
    Z25 = 273,
    Z26 = 274,
    Z27 = 275,
    Z28 = 276,
    Z29 = 277,
    Z30 = 278,
    Z31 = 279,
    ZAB0 = 280,
    ZAD0 = 281,
    ZAD1 = 282,
    ZAD2 = 283,
    ZAD3 = 284,
    ZAD4 = 285,
    ZAD5 = 286,
    ZAD6 = 287,
    ZAD7 = 288,
    ZAH0 = 289,
    ZAH1 = 290,
    ZAQ0 = 291,
    ZAQ1 = 292,
    ZAQ2 = 293,
    ZAQ3 = 294,
    ZAQ4 = 295,
    ZAQ5 = 296,
    ZAQ6 = 297,
    ZAQ7 = 298,
    ZAQ8 = 299,
    ZAQ9 = 300,
    ZAQ10 = 301,
    ZAQ11 = 302,
    ZAQ12 = 303,
    ZAQ13 = 304,
    ZAQ14 = 305,
    ZAQ15 = 306,
    ZAS0 = 307,
    ZAS1 = 308,
    ZAS2 = 309,
    ZAS3 = 310,
    ZT0 = 311,
    Z0_HI = 312,
    Z1_HI = 313,
    Z2_HI = 314,
    Z3_HI = 315,
    Z4_HI = 316,
    Z5_HI = 317,
    Z6_HI = 318,
    Z7_HI = 319,
    Z8_HI = 320,
    Z9_HI = 321,
    Z10_HI = 322,
    Z11_HI = 323,
    Z12_HI = 324,
    Z13_HI = 325,
    Z14_HI = 326,
    Z15_HI = 327,
    Z16_HI = 328,
    Z17_HI = 329,
    Z18_HI = 330,
    Z19_HI = 331,
    Z20_HI = 332,
    Z21_HI = 333,
    Z22_HI = 334,
    Z23_HI = 335,
    Z24_HI = 336,
    Z25_HI = 337,
    Z26_HI = 338,
    Z27_HI = 339,
    Z28_HI = 340,
    Z29_HI = 341,
    Z30_HI = 342,
    Z31_HI = 343,
    D0_D1 = 344,
    D1_D2 = 345,
    D2_D3 = 346,
    D3_D4 = 347,
    D4_D5 = 348,
    D5_D6 = 349,
    D6_D7 = 350,
    D7_D8 = 351,
    D8_D9 = 352,
    D9_D10 = 353,
    D10_D11 = 354,
    D11_D12 = 355,
    D12_D13 = 356,
    D13_D14 = 357,
    D14_D15 = 358,
    D15_D16 = 359,
    D16_D17 = 360,
    D17_D18 = 361,
    D18_D19 = 362,
    D19_D20 = 363,
    D20_D21 = 364,
    D21_D22 = 365,
    D22_D23 = 366,
    D23_D24 = 367,
    D24_D25 = 368,
    D25_D26 = 369,
    D26_D27 = 370,
    D27_D28 = 371,
    D28_D29 = 372,
    D29_D30 = 373,
    D30_D31 = 374,
    D31_D0 = 375,
    D0_D1_D2_D3 = 376,
    D1_D2_D3_D4 = 377,
    D2_D3_D4_D5 = 378,
    D3_D4_D5_D6 = 379,
    D4_D5_D6_D7 = 380,
    D5_D6_D7_D8 = 381,
    D6_D7_D8_D9 = 382,
    D7_D8_D9_D10 = 383,
    D8_D9_D10_D11 = 384,
    D9_D10_D11_D12 = 385,
    D10_D11_D12_D13 = 386,
    D11_D12_D13_D14 = 387,
    D12_D13_D14_D15 = 388,
    D13_D14_D15_D16 = 389,
    D14_D15_D16_D17 = 390,
    D15_D16_D17_D18 = 391,
    D16_D17_D18_D19 = 392,
    D17_D18_D19_D20 = 393,
    D18_D19_D20_D21 = 394,
    D19_D20_D21_D22 = 395,
    D20_D21_D22_D23 = 396,
    D21_D22_D23_D24 = 397,
    D22_D23_D24_D25 = 398,
    D23_D24_D25_D26 = 399,
    D24_D25_D26_D27 = 400,
    D25_D26_D27_D28 = 401,
    D26_D27_D28_D29 = 402,
    D27_D28_D29_D30 = 403,
    D28_D29_D30_D31 = 404,
    D29_D30_D31_D0 = 405,
    D30_D31_D0_D1 = 406,
    D31_D0_D1_D2 = 407,
    D0_D1_D2 = 408,
    D1_D2_D3 = 409,
    D2_D3_D4 = 410,
    D3_D4_D5 = 411,
    D4_D5_D6 = 412,
    D5_D6_D7 = 413,
    D6_D7_D8 = 414,
    D7_D8_D9 = 415,
    D8_D9_D10 = 416,
    D9_D10_D11 = 417,
    D10_D11_D12 = 418,
    D11_D12_D13 = 419,
    D12_D13_D14 = 420,
    D13_D14_D15 = 421,
    D14_D15_D16 = 422,
    D15_D16_D17 = 423,
    D16_D17_D18 = 424,
    D17_D18_D19 = 425,
    D18_D19_D20 = 426,
    D19_D20_D21 = 427,
    D20_D21_D22 = 428,
    D21_D22_D23 = 429,
    D22_D23_D24 = 430,
    D23_D24_D25 = 431,
    D24_D25_D26 = 432,
    D25_D26_D27 = 433,
    D26_D27_D28 = 434,
    D27_D28_D29 = 435,
    D28_D29_D30 = 436,
    D29_D30_D31 = 437,
    D30_D31_D0 = 438,
    D31_D0_D1 = 439,
    P0_P1 = 440,
    P1_P2 = 441,
    P2_P3 = 442,
    P3_P4 = 443,
    P4_P5 = 444,
    P5_P6 = 445,
    P6_P7 = 446,
    P7_P8 = 447,
    P8_P9 = 448,
    P9_P10 = 449,
    P10_P11 = 450,
    P11_P12 = 451,
    P12_P13 = 452,
    P13_P14 = 453,
    P14_P15 = 454,
    P15_P0 = 455,
    Q0_Q1 = 456,
    Q1_Q2 = 457,
    Q2_Q3 = 458,
    Q3_Q4 = 459,
    Q4_Q5 = 460,
    Q5_Q6 = 461,
    Q6_Q7 = 462,
    Q7_Q8 = 463,
    Q8_Q9 = 464,
    Q9_Q10 = 465,
    Q10_Q11 = 466,
    Q11_Q12 = 467,
    Q12_Q13 = 468,
    Q13_Q14 = 469,
    Q14_Q15 = 470,
    Q15_Q16 = 471,
    Q16_Q17 = 472,
    Q17_Q18 = 473,
    Q18_Q19 = 474,
    Q19_Q20 = 475,
    Q20_Q21 = 476,
    Q21_Q22 = 477,
    Q22_Q23 = 478,
    Q23_Q24 = 479,
    Q24_Q25 = 480,
    Q25_Q26 = 481,
    Q26_Q27 = 482,
    Q27_Q28 = 483,
    Q28_Q29 = 484,
    Q29_Q30 = 485,
    Q30_Q31 = 486,
    Q31_Q0 = 487,
    Q0_Q1_Q2_Q3 = 488,
    Q1_Q2_Q3_Q4 = 489,
    Q2_Q3_Q4_Q5 = 490,
    Q3_Q4_Q5_Q6 = 491,
    Q4_Q5_Q6_Q7 = 492,
    Q5_Q6_Q7_Q8 = 493,
    Q6_Q7_Q8_Q9 = 494,
    Q7_Q8_Q9_Q10 = 495,
    Q8_Q9_Q10_Q11 = 496,
    Q9_Q10_Q11_Q12 = 497,
    Q10_Q11_Q12_Q13 = 498,
    Q11_Q12_Q13_Q14 = 499,
    Q12_Q13_Q14_Q15 = 500,
    Q13_Q14_Q15_Q16 = 501,
    Q14_Q15_Q16_Q17 = 502,
    Q15_Q16_Q17_Q18 = 503,
    Q16_Q17_Q18_Q19 = 504,
    Q17_Q18_Q19_Q20 = 505,
    Q18_Q19_Q20_Q21 = 506,
    Q19_Q20_Q21_Q22 = 507,
    Q20_Q21_Q22_Q23 = 508,
    Q21_Q22_Q23_Q24 = 509,
    Q22_Q23_Q24_Q25 = 510,
    Q23_Q24_Q25_Q26 = 511,
    Q24_Q25_Q26_Q27 = 512,
    Q25_Q26_Q27_Q28 = 513,
    Q26_Q27_Q28_Q29 = 514,
    Q27_Q28_Q29_Q30 = 515,
    Q28_Q29_Q30_Q31 = 516,
    Q29_Q30_Q31_Q0 = 517,
    Q30_Q31_Q0_Q1 = 518,
    Q31_Q0_Q1_Q2 = 519,
    Q0_Q1_Q2 = 520,
    Q1_Q2_Q3 = 521,
    Q2_Q3_Q4 = 522,
    Q3_Q4_Q5 = 523,
    Q4_Q5_Q6 = 524,
    Q5_Q6_Q7 = 525,
    Q6_Q7_Q8 = 526,
    Q7_Q8_Q9 = 527,
    Q8_Q9_Q10 = 528,
    Q9_Q10_Q11 = 529,
    Q10_Q11_Q12 = 530,
    Q11_Q12_Q13 = 531,
    Q12_Q13_Q14 = 532,
    Q13_Q14_Q15 = 533,
    Q14_Q15_Q16 = 534,
    Q15_Q16_Q17 = 535,
    Q16_Q17_Q18 = 536,
    Q17_Q18_Q19 = 537,
    Q18_Q19_Q20 = 538,
    Q19_Q20_Q21 = 539,
    Q20_Q21_Q22 = 540,
    Q21_Q22_Q23 = 541,
    Q22_Q23_Q24 = 542,
    Q23_Q24_Q25 = 543,
    Q24_Q25_Q26 = 544,
    Q25_Q26_Q27 = 545,
    Q26_Q27_Q28 = 546,
    Q27_Q28_Q29 = 547,
    Q28_Q29_Q30 = 548,
    Q29_Q30_Q31 = 549,
    Q30_Q31_Q0 = 550,
    Q31_Q0_Q1 = 551,
    X22_X23_X24_X25_X26_X27_X28_FP = 552,
    X0_X1_X2_X3_X4_X5_X6_X7 = 553,
    X2_X3_X4_X5_X6_X7_X8_X9 = 554,
    X4_X5_X6_X7_X8_X9_X10_X11 = 555,
    X6_X7_X8_X9_X10_X11_X12_X13 = 556,
    X8_X9_X10_X11_X12_X13_X14_X15 = 557,
    X10_X11_X12_X13_X14_X15_X16_X17 = 558,
    X12_X13_X14_X15_X16_X17_X18_X19 = 559,
    X14_X15_X16_X17_X18_X19_X20_X21 = 560,
    X16_X17_X18_X19_X20_X21_X22_X23 = 561,
    X18_X19_X20_X21_X22_X23_X24_X25 = 562,
    X20_X21_X22_X23_X24_X25_X26_X27 = 563,
    W30_WZR = 564,
    W0_W1 = 565,
    W2_W3 = 566,
    W4_W5 = 567,
    W6_W7 = 568,
    W8_W9 = 569,
    W10_W11 = 570,
    W12_W13 = 571,
    W14_W15 = 572,
    W16_W17 = 573,
    W18_W19 = 574,
    W20_W21 = 575,
    W22_W23 = 576,
    W24_W25 = 577,
    W26_W27 = 578,
    W28_W29 = 579,
    LR_XZR = 580,
    X28_FP = 581,
    X0_X1 = 582,
    X2_X3 = 583,
    X4_X5 = 584,
    X6_X7 = 585,
    X8_X9 = 586,
    X10_X11 = 587,
    X12_X13 = 588,
    X14_X15 = 589,
    X16_X17 = 590,
    X18_X19 = 591,
    X20_X21 = 592,
    X22_X23 = 593,
    X24_X25 = 594,
    X26_X27 = 595,
    Z0_Z1 = 596,
    Z1_Z2 = 597,
    Z2_Z3 = 598,
    Z3_Z4 = 599,
    Z4_Z5 = 600,
    Z5_Z6 = 601,
    Z6_Z7 = 602,
    Z7_Z8 = 603,
    Z8_Z9 = 604,
    Z9_Z10 = 605,
    Z10_Z11 = 606,
    Z11_Z12 = 607,
    Z12_Z13 = 608,
    Z13_Z14 = 609,
    Z14_Z15 = 610,
    Z15_Z16 = 611,
    Z16_Z17 = 612,
    Z17_Z18 = 613,
    Z18_Z19 = 614,
    Z19_Z20 = 615,
    Z20_Z21 = 616,
    Z21_Z22 = 617,
    Z22_Z23 = 618,
    Z23_Z24 = 619,
    Z24_Z25 = 620,
    Z25_Z26 = 621,
    Z26_Z27 = 622,
    Z27_Z28 = 623,
    Z28_Z29 = 624,
    Z29_Z30 = 625,
    Z30_Z31 = 626,
    Z31_Z0 = 627,
    Z0_Z1_Z2_Z3 = 628,
    Z1_Z2_Z3_Z4 = 629,
    Z2_Z3_Z4_Z5 = 630,
    Z3_Z4_Z5_Z6 = 631,
    Z4_Z5_Z6_Z7 = 632,
    Z5_Z6_Z7_Z8 = 633,
    Z6_Z7_Z8_Z9 = 634,
    Z7_Z8_Z9_Z10 = 635,
    Z8_Z9_Z10_Z11 = 636,
    Z9_Z10_Z11_Z12 = 637,
    Z10_Z11_Z12_Z13 = 638,
    Z11_Z12_Z13_Z14 = 639,
    Z12_Z13_Z14_Z15 = 640,
    Z13_Z14_Z15_Z16 = 641,
    Z14_Z15_Z16_Z17 = 642,
    Z15_Z16_Z17_Z18 = 643,
    Z16_Z17_Z18_Z19 = 644,
    Z17_Z18_Z19_Z20 = 645,
    Z18_Z19_Z20_Z21 = 646,
    Z19_Z20_Z21_Z22 = 647,
    Z20_Z21_Z22_Z23 = 648,
    Z21_Z22_Z23_Z24 = 649,
    Z22_Z23_Z24_Z25 = 650,
    Z23_Z24_Z25_Z26 = 651,
    Z24_Z25_Z26_Z27 = 652,
    Z25_Z26_Z27_Z28 = 653,
    Z26_Z27_Z28_Z29 = 654,
    Z27_Z28_Z29_Z30 = 655,
    Z28_Z29_Z30_Z31 = 656,
    Z29_Z30_Z31_Z0 = 657,
    Z30_Z31_Z0_Z1 = 658,
    Z31_Z0_Z1_Z2 = 659,
    Z0_Z1_Z2 = 660,
    Z1_Z2_Z3 = 661,
    Z2_Z3_Z4 = 662,
    Z3_Z4_Z5 = 663,
    Z4_Z5_Z6 = 664,
    Z5_Z6_Z7 = 665,
    Z6_Z7_Z8 = 666,
    Z7_Z8_Z9 = 667,
    Z8_Z9_Z10 = 668,
    Z9_Z10_Z11 = 669,
    Z10_Z11_Z12 = 670,
    Z11_Z12_Z13 = 671,
    Z12_Z13_Z14 = 672,
    Z13_Z14_Z15 = 673,
    Z14_Z15_Z16 = 674,
    Z15_Z16_Z17 = 675,
    Z16_Z17_Z18 = 676,
    Z17_Z18_Z19 = 677,
    Z18_Z19_Z20 = 678,
    Z19_Z20_Z21 = 679,
    Z20_Z21_Z22 = 680,
    Z21_Z22_Z23 = 681,
    Z22_Z23_Z24 = 682,
    Z23_Z24_Z25 = 683,
    Z24_Z25_Z26 = 684,
    Z25_Z26_Z27 = 685,
    Z26_Z27_Z28 = 686,
    Z27_Z28_Z29 = 687,
    Z28_Z29_Z30 = 688,
    Z29_Z30_Z31 = 689,
    Z30_Z31_Z0 = 690,
    Z31_Z0_Z1 = 691,
    Z16_Z24 = 692,
    Z17_Z25 = 693,
    Z18_Z26 = 694,
    Z19_Z27 = 695,
    Z20_Z28 = 696,
    Z21_Z29 = 697,
    Z22_Z30 = 698,
    Z23_Z31 = 699,
    Z0_Z8 = 700,
    Z1_Z9 = 701,
    Z2_Z10 = 702,
    Z3_Z11 = 703,
    Z4_Z12 = 704,
    Z5_Z13 = 705,
    Z6_Z14 = 706,
    Z7_Z15 = 707,
    Z16_Z20_Z24_Z28 = 708,
    Z17_Z21_Z25_Z29 = 709,
    Z18_Z22_Z26_Z30 = 710,
    Z19_Z23_Z27_Z31 = 711,
    Z0_Z4_Z8_Z12 = 712,
    Z1_Z5_Z9_Z13 = 713,
    Z2_Z6_Z10_Z14 = 714,
    Z3_Z7_Z11_Z15 = 715,
    NUM_TARGET_REGS = 716,
    Unknown = 2147483647,
};
impl Register {
    func name(self):Str {
        match self do {
            Register.NoRegister => {
                Str("NoRegister")
            },
            Register.FFR => {
                Str("FFR")
            },
            Register.FP => {
                Str("FP")
            },
            Register.FPCR => {
                Str("FPCR")
            },
            Register.LR => {
                Str("LR")
            },
            Register.NZCV => {
                Str("NZCV")
            },
            Register.SP => {
                Str("SP")
            },
            Register.VG => {
                Str("VG")
            },
            Register.WSP => {
                Str("WSP")
            },
            Register.WZR => {
                Str("WZR")
            },
            Register.XZR => {
                Str("XZR")
            },
            Register.ZA => {
                Str("ZA")
            },
            Register.B0 => {
                Str("B0")
            },
            Register.B1 => {
                Str("B1")
            },
            Register.B2 => {
                Str("B2")
            },
            Register.B3 => {
                Str("B3")
            },
            Register.B4 => {
                Str("B4")
            },
            Register.B5 => {
                Str("B5")
            },
            Register.B6 => {
                Str("B6")
            },
            Register.B7 => {
                Str("B7")
            },
            Register.B8 => {
                Str("B8")
            },
            Register.B9 => {
                Str("B9")
            },
            Register.B10 => {
                Str("B10")
            },
            Register.B11 => {
                Str("B11")
            },
            Register.B12 => {
                Str("B12")
            },
            Register.B13 => {
                Str("B13")
            },
            Register.B14 => {
                Str("B14")
            },
            Register.B15 => {
                Str("B15")
            },
            Register.B16 => {
                Str("B16")
            },
            Register.B17 => {
                Str("B17")
            },
            Register.B18 => {
                Str("B18")
            },
            Register.B19 => {
                Str("B19")
            },
            Register.B20 => {
                Str("B20")
            },
            Register.B21 => {
                Str("B21")
            },
            Register.B22 => {
                Str("B22")
            },
            Register.B23 => {
                Str("B23")
            },
            Register.B24 => {
                Str("B24")
            },
            Register.B25 => {
                Str("B25")
            },
            Register.B26 => {
                Str("B26")
            },
            Register.B27 => {
                Str("B27")
            },
            Register.B28 => {
                Str("B28")
            },
            Register.B29 => {
                Str("B29")
            },
            Register.B30 => {
                Str("B30")
            },
            Register.B31 => {
                Str("B31")
            },
            Register.D0 => {
                Str("D0")
            },
            Register.D1 => {
                Str("D1")
            },
            Register.D2 => {
                Str("D2")
            },
            Register.D3 => {
                Str("D3")
            },
            Register.D4 => {
                Str("D4")
            },
            Register.D5 => {
                Str("D5")
            },
            Register.D6 => {
                Str("D6")
            },
            Register.D7 => {
                Str("D7")
            },
            Register.D8 => {
                Str("D8")
            },
            Register.D9 => {
                Str("D9")
            },
            Register.D10 => {
                Str("D10")
            },
            Register.D11 => {
                Str("D11")
            },
            Register.D12 => {
                Str("D12")
            },
            Register.D13 => {
                Str("D13")
            },
            Register.D14 => {
                Str("D14")
            },
            Register.D15 => {
                Str("D15")
            },
            Register.D16 => {
                Str("D16")
            },
            Register.D17 => {
                Str("D17")
            },
            Register.D18 => {
                Str("D18")
            },
            Register.D19 => {
                Str("D19")
            },
            Register.D20 => {
                Str("D20")
            },
            Register.D21 => {
                Str("D21")
            },
            Register.D22 => {
                Str("D22")
            },
            Register.D23 => {
                Str("D23")
            },
            Register.D24 => {
                Str("D24")
            },
            Register.D25 => {
                Str("D25")
            },
            Register.D26 => {
                Str("D26")
            },
            Register.D27 => {
                Str("D27")
            },
            Register.D28 => {
                Str("D28")
            },
            Register.D29 => {
                Str("D29")
            },
            Register.D30 => {
                Str("D30")
            },
            Register.D31 => {
                Str("D31")
            },
            Register.H0 => {
                Str("H0")
            },
            Register.H1 => {
                Str("H1")
            },
            Register.H2 => {
                Str("H2")
            },
            Register.H3 => {
                Str("H3")
            },
            Register.H4 => {
                Str("H4")
            },
            Register.H5 => {
                Str("H5")
            },
            Register.H6 => {
                Str("H6")
            },
            Register.H7 => {
                Str("H7")
            },
            Register.H8 => {
                Str("H8")
            },
            Register.H9 => {
                Str("H9")
            },
            Register.H10 => {
                Str("H10")
            },
            Register.H11 => {
                Str("H11")
            },
            Register.H12 => {
                Str("H12")
            },
            Register.H13 => {
                Str("H13")
            },
            Register.H14 => {
                Str("H14")
            },
            Register.H15 => {
                Str("H15")
            },
            Register.H16 => {
                Str("H16")
            },
            Register.H17 => {
                Str("H17")
            },
            Register.H18 => {
                Str("H18")
            },
            Register.H19 => {
                Str("H19")
            },
            Register.H20 => {
                Str("H20")
            },
            Register.H21 => {
                Str("H21")
            },
            Register.H22 => {
                Str("H22")
            },
            Register.H23 => {
                Str("H23")
            },
            Register.H24 => {
                Str("H24")
            },
            Register.H25 => {
                Str("H25")
            },
            Register.H26 => {
                Str("H26")
            },
            Register.H27 => {
                Str("H27")
            },
            Register.H28 => {
                Str("H28")
            },
            Register.H29 => {
                Str("H29")
            },
            Register.H30 => {
                Str("H30")
            },
            Register.H31 => {
                Str("H31")
            },
            Register.P0 => {
                Str("P0")
            },
            Register.P1 => {
                Str("P1")
            },
            Register.P2 => {
                Str("P2")
            },
            Register.P3 => {
                Str("P3")
            },
            Register.P4 => {
                Str("P4")
            },
            Register.P5 => {
                Str("P5")
            },
            Register.P6 => {
                Str("P6")
            },
            Register.P7 => {
                Str("P7")
            },
            Register.P8 => {
                Str("P8")
            },
            Register.P9 => {
                Str("P9")
            },
            Register.P10 => {
                Str("P10")
            },
            Register.P11 => {
                Str("P11")
            },
            Register.P12 => {
                Str("P12")
            },
            Register.P13 => {
                Str("P13")
            },
            Register.P14 => {
                Str("P14")
            },
            Register.P15 => {
                Str("P15")
            },
            Register.Q0 => {
                Str("Q0")
            },
            Register.Q1 => {
                Str("Q1")
            },
            Register.Q2 => {
                Str("Q2")
            },
            Register.Q3 => {
                Str("Q3")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            Register.Q4 => {
                Str("Q4")
            },
            Register.Q5 => {
                Str("Q5")
            },
            Register.Q6 => {
                Str("Q6")
            },
            Register.Q7 => {
                Str("Q7")
            },
            Register.Q8 => {
                Str("Q8")
            },
            Register.Q9 => {
                Str("Q9")
            },
            Register.Q10 => {
                Str("Q10")
            },
            Register.Q11 => {
                Str("Q11")
            },
            Register.Q12 => {
                Str("Q12")
            },
            Register.Q13 => {
                Str("Q13")
            },
            Register.Q14 => {
                Str("Q14")
            },
            Register.Q15 => {
                Str("Q15")
            },
            Register.Q16 => {
                Str("Q16")
            },
            Register.Q17 => {
                Str("Q17")
            },
            Register.Q18 => {
                Str("Q18")
            },
            Register.Q19 => {
                Str("Q19")
            },
            Register.Q20 => {
                Str("Q20")
            },
            Register.Q21 => {
                Str("Q21")
            },
            Register.Q22 => {
                Str("Q22")
            },
            Register.Q23 => {
                Str("Q23")
            },
            Register.Q24 => {
                Str("Q24")
            },
            Register.Q25 => {
                Str("Q25")
            },
            Register.Q26 => {
                Str("Q26")
            },
            Register.Q27 => {
                Str("Q27")
            },
            Register.Q28 => {
                Str("Q28")
            },
            Register.Q29 => {
                Str("Q29")
            },
            Register.Q30 => {
                Str("Q30")
            },
            Register.Q31 => {
                Str("Q31")
            },
            Register.S0 => {
                Str("S0")
            },
            Register.S1 => {
                Str("S1")
            },
            Register.S2 => {
                Str("S2")
            },
            Register.S3 => {
                Str("S3")
            },
            Register.S4 => {
                Str("S4")
            },
            Register.S5 => {
                Str("S5")
            },
            Register.S6 => {
                Str("S6")
            },
            Register.S7 => {
                Str("S7")
            },
            Register.S8 => {
                Str("S8")
            },
            Register.S9 => {
                Str("S9")
            },
            Register.S10 => {
                Str("S10")
            },
            Register.S11 => {
                Str("S11")
            },
            Register.S12 => {
                Str("S12")
            },
            Register.S13 => {
                Str("S13")
            },
            Register.S14 => {
                Str("S14")
            },
            Register.S15 => {
                Str("S15")
            },
            Register.S16 => {
                Str("S16")
            },
            Register.S17 => {
                Str("S17")
            },
            Register.S18 => {
                Str("S18")
            },
            Register.S19 => {
                Str("S19")
            },
            Register.S20 => {
                Str("S20")
            },
            Register.S21 => {
                Str("S21")
            },
            Register.S22 => {
                Str("S22")
            },
            Register.S23 => {
                Str("S23")
            },
            Register.S24 => {
                Str("S24")
            },
            Register.S25 => {
                Str("S25")
            },
            Register.S26 => {
                Str("S26")
            },
            Register.S27 => {
                Str("S27")
            },
            Register.S28 => {
                Str("S28")
            },
            Register.S29 => {
                Str("S29")
            },
            Register.S30 => {
                Str("S30")
            },
            Register.S31 => {
                Str("S31")
            },
            Register.W0 => {
                Str("W0")
            },
            Register.W1 => {
                Str("W1")
            },
            Register.W2 => {
                Str("W2")
            },
            Register.W3 => {
                Str("W3")
            },
            Register.W4 => {
                Str("W4")
            },
            Register.W5 => {
                Str("W5")
            },
            Register.W6 => {
                Str("W6")
            },
            Register.W7 => {
                Str("W7")
            },
            Register.W8 => {
                Str("W8")
            },
            Register.W9 => {
                Str("W9")
            },
            Register.W10 => {
                Str("W10")
            },
            Register.W11 => {
                Str("W11")
            },
            Register.W12 => {
                Str("W12")
            },
            Register.W13 => {
                Str("W13")
            },
            Register.W14 => {
                Str("W14")
            },
            Register.W15 => {
                Str("W15")
            },
            Register.W16 => {
                Str("W16")
            },
            Register.W17 => {
                Str("W17")
            },
            Register.W18 => {
                Str("W18")
            },
            Register.W19 => {
                Str("W19")
            },
            Register.W20 => {
                Str("W20")
            },
            Register.W21 => {
                Str("W21")
            },
            Register.W22 => {
                Str("W22")
            },
            Register.W23 => {
                Str("W23")
            },
            Register.W24 => {
                Str("W24")
            },
            Register.W25 => {
                Str("W25")
            },
            Register.W26 => {
                Str("W26")
            },
            Register.W27 => {
                Str("W27")
            },
            Register.W28 => {
                Str("W28")
            },
            Register.W29 => {
                Str("W29")
            },
            Register.W30 => {
                Str("W30")
            },
            Register.X0 => {
                Str("X0")
            },
            Register.X1 => {
                Str("X1")
            },
            Register.X2 => {
                Str("X2")
            },
            Register.X3 => {
                Str("X3")
            },
            Register.X4 => {
                Str("X4")
            },
            Register.X5 => {
                Str("X5")
            },
            Register.X6 => {
                Str("X6")
            },
            Register.X7 => {
                Str("X7")
            },
            Register.X8 => {
                Str("X8")
            },
            Register.X9 => {
                Str("X9")
            },
            Register.X10 => {
                Str("X10")
            },
            Register.X11 => {
                Str("X11")
            },
            Register.X12 => {
                Str("X12")
            },
            Register.X13 => {
                Str("X13")
            },
            Register.X14 => {
                Str("X14")
            },
            Register.X15 => {
                Str("X15")
            },
            Register.X16 => {
                Str("X16")
            },
            Register.X17 => {
                Str("X17")
            },
            Register.X18 => {
                Str("X18")
            },
            Register.X19 => {
                Str("X19")
            },
            Register.X20 => {
                Str("X20")
            },
            Register.X21 => {
                Str("X21")
            },
            Register.X22 => {
                Str("X22")
            },
            Register.X23 => {
                Str("X23")
            },
            Register.X24 => {
                Str("X24")
            },
            Register.X25 => {
                Str("X25")
            },
            Register.X26 => {
                Str("X26")
            },
            Register.X27 => {
                Str("X27")
            },
            Register.X28 => {
                Str("X28")
            },
            Register.Z0 => {
                Str("Z0")
            },
            Register.Z1 => {
                Str("Z1")
            },
            Register.Z2 => {
                Str("Z2")
            },
            Register.Z3 => {
                Str("Z3")
            },
            Register.Z4 => {
                Str("Z4")
            },
            Register.Z5 => {
                Str("Z5")
            },
            Register.Z6 => {
                Str("Z6")
            },
            Register.Z7 => {
                Str("Z7")
            },
            _ => {
                self.name_page2()
            },
        }
    };
    func name_page2(self):Str {
        match self do {
            Register.Z8 => {
                Str("Z8")
            },
            Register.Z9 => {
                Str("Z9")
            },
            Register.Z10 => {
                Str("Z10")
            },
            Register.Z11 => {
                Str("Z11")
            },
            Register.Z12 => {
                Str("Z12")
            },
            Register.Z13 => {
                Str("Z13")
            },
            Register.Z14 => {
                Str("Z14")
            },
            Register.Z15 => {
                Str("Z15")
            },
            Register.Z16 => {
                Str("Z16")
            },
            Register.Z17 => {
                Str("Z17")
            },
            Register.Z18 => {
                Str("Z18")
            },
            Register.Z19 => {
                Str("Z19")
            },
            Register.Z20 => {
                Str("Z20")
            },
            Register.Z21 => {
                Str("Z21")
            },
            Register.Z22 => {
                Str("Z22")
            },
            Register.Z23 => {
                Str("Z23")
            },
            Register.Z24 => {
                Str("Z24")
            },
            Register.Z25 => {
                Str("Z25")
            },
            Register.Z26 => {
                Str("Z26")
            },
            Register.Z27 => {
                Str("Z27")
            },
            Register.Z28 => {
                Str("Z28")
            },
            Register.Z29 => {
                Str("Z29")
            },
            Register.Z30 => {
                Str("Z30")
            },
            Register.Z31 => {
                Str("Z31")
            },
            Register.ZAB0 => {
                Str("ZAB0")
            },
            Register.ZAD0 => {
                Str("ZAD0")
            },
            Register.ZAD1 => {
                Str("ZAD1")
            },
            Register.ZAD2 => {
                Str("ZAD2")
            },
            Register.ZAD3 => {
                Str("ZAD3")
            },
            Register.ZAD4 => {
                Str("ZAD4")
            },
            Register.ZAD5 => {
                Str("ZAD5")
            },
            Register.ZAD6 => {
                Str("ZAD6")
            },
            Register.ZAD7 => {
                Str("ZAD7")
            },
            Register.ZAH0 => {
                Str("ZAH0")
            },
            Register.ZAH1 => {
                Str("ZAH1")
            },
            Register.ZAQ0 => {
                Str("ZAQ0")
            },
            Register.ZAQ1 => {
                Str("ZAQ1")
            },
            Register.ZAQ2 => {
                Str("ZAQ2")
            },
            Register.ZAQ3 => {
                Str("ZAQ3")
            },
            Register.ZAQ4 => {
                Str("ZAQ4")
            },
            Register.ZAQ5 => {
                Str("ZAQ5")
            },
            Register.ZAQ6 => {
                Str("ZAQ6")
            },
            Register.ZAQ7 => {
                Str("ZAQ7")
            },
            Register.ZAQ8 => {
                Str("ZAQ8")
            },
            Register.ZAQ9 => {
                Str("ZAQ9")
            },
            Register.ZAQ10 => {
                Str("ZAQ10")
            },
            Register.ZAQ11 => {
                Str("ZAQ11")
            },
            Register.ZAQ12 => {
                Str("ZAQ12")
            },
            Register.ZAQ13 => {
                Str("ZAQ13")
            },
            Register.ZAQ14 => {
                Str("ZAQ14")
            },
            Register.ZAQ15 => {
                Str("ZAQ15")
            },
            Register.ZAS0 => {
                Str("ZAS0")
            },
            Register.ZAS1 => {
                Str("ZAS1")
            },
            Register.ZAS2 => {
                Str("ZAS2")
            },
            Register.ZAS3 => {
                Str("ZAS3")
            },
            Register.ZT0 => {
                Str("ZT0")
            },
            Register.Z0_HI => {
                Str("Z0_HI")
            },
            Register.Z1_HI => {
                Str("Z1_HI")
            },
            Register.Z2_HI => {
                Str("Z2_HI")
            },
            Register.Z3_HI => {
                Str("Z3_HI")
            },
            Register.Z4_HI => {
                Str("Z4_HI")
            },
            Register.Z5_HI => {
                Str("Z5_HI")
            },
            Register.Z6_HI => {
                Str("Z6_HI")
            },
            Register.Z7_HI => {
                Str("Z7_HI")
            },
            Register.Z8_HI => {
                Str("Z8_HI")
            },
            Register.Z9_HI => {
                Str("Z9_HI")
            },
            Register.Z10_HI => {
                Str("Z10_HI")
            },
            Register.Z11_HI => {
                Str("Z11_HI")
            },
            Register.Z12_HI => {
                Str("Z12_HI")
            },
            Register.Z13_HI => {
                Str("Z13_HI")
            },
            Register.Z14_HI => {
                Str("Z14_HI")
            },
            Register.Z15_HI => {
                Str("Z15_HI")
            },
            Register.Z16_HI => {
                Str("Z16_HI")
            },
            Register.Z17_HI => {
                Str("Z17_HI")
            },
            Register.Z18_HI => {
                Str("Z18_HI")
            },
            Register.Z19_HI => {
                Str("Z19_HI")
            },
            Register.Z20_HI => {
                Str("Z20_HI")
            },
            Register.Z21_HI => {
                Str("Z21_HI")
            },
            Register.Z22_HI => {
                Str("Z22_HI")
            },
            Register.Z23_HI => {
                Str("Z23_HI")
            },
            Register.Z24_HI => {
                Str("Z24_HI")
            },
            Register.Z25_HI => {
                Str("Z25_HI")
            },
            Register.Z26_HI => {
                Str("Z26_HI")
            },
            Register.Z27_HI => {
                Str("Z27_HI")
            },
            Register.Z28_HI => {
                Str("Z28_HI")
            },
            Register.Z29_HI => {
                Str("Z29_HI")
            },
            Register.Z30_HI => {
                Str("Z30_HI")
            },
            Register.Z31_HI => {
                Str("Z31_HI")
            },
            Register.D0_D1 => {
                Str("D0_D1")
            },
            Register.D1_D2 => {
                Str("D1_D2")
            },
            Register.D2_D3 => {
                Str("D2_D3")
            },
            Register.D3_D4 => {
                Str("D3_D4")
            },
            Register.D4_D5 => {
                Str("D4_D5")
            },
            Register.D5_D6 => {
                Str("D5_D6")
            },
            Register.D6_D7 => {
                Str("D6_D7")
            },
            Register.D7_D8 => {
                Str("D7_D8")
            },
            Register.D8_D9 => {
                Str("D8_D9")
            },
            Register.D9_D10 => {
                Str("D9_D10")
            },
            Register.D10_D11 => {
                Str("D10_D11")
            },
            Register.D11_D12 => {
                Str("D11_D12")
            },
            Register.D12_D13 => {
                Str("D12_D13")
            },
            Register.D13_D14 => {
                Str("D13_D14")
            },
            Register.D14_D15 => {
                Str("D14_D15")
            },
            Register.D15_D16 => {
                Str("D15_D16")
            },
            Register.D16_D17 => {
                Str("D16_D17")
            },
            Register.D17_D18 => {
                Str("D17_D18")
            },
            Register.D18_D19 => {
                Str("D18_D19")
            },
            Register.D19_D20 => {
                Str("D19_D20")
            },
            Register.D20_D21 => {
                Str("D20_D21")
            },
            Register.D21_D22 => {
                Str("D21_D22")
            },
            Register.D22_D23 => {
                Str("D22_D23")
            },
            Register.D23_D24 => {
                Str("D23_D24")
            },
            Register.D24_D25 => {
                Str("D24_D25")
            },
            Register.D25_D26 => {
                Str("D25_D26")
            },
            Register.D26_D27 => {
                Str("D26_D27")
            },
            Register.D27_D28 => {
                Str("D27_D28")
            },
            Register.D28_D29 => {
                Str("D28_D29")
            },
            Register.D29_D30 => {
                Str("D29_D30")
            },
            Register.D30_D31 => {
                Str("D30_D31")
            },
            Register.D31_D0 => {
                Str("D31_D0")
            },
            Register.D0_D1_D2_D3 => {
                Str("D0_D1_D2_D3")
            },
            Register.D1_D2_D3_D4 => {
                Str("D1_D2_D3_D4")
            },
            Register.D2_D3_D4_D5 => {
                Str("D2_D3_D4_D5")
            },
            Register.D3_D4_D5_D6 => {
                Str("D3_D4_D5_D6")
            },
            Register.D4_D5_D6_D7 => {
                Str("D4_D5_D6_D7")
            },
            Register.D5_D6_D7_D8 => {
                Str("D5_D6_D7_D8")
            },
            Register.D6_D7_D8_D9 => {
                Str("D6_D7_D8_D9")
            },
            Register.D7_D8_D9_D10 => {
                Str("D7_D8_D9_D10")
            },
            _ => {
                self.name_page3()
            },
        }
    };
    func name_page3(self):Str {
        match self do {
            Register.D8_D9_D10_D11 => {
                Str("D8_D9_D10_D11")
            },
            Register.D9_D10_D11_D12 => {
                Str("D9_D10_D11_D12")
            },
            Register.D10_D11_D12_D13 => {
                Str("D10_D11_D12_D13")
            },
            Register.D11_D12_D13_D14 => {
                Str("D11_D12_D13_D14")
            },
            Register.D12_D13_D14_D15 => {
                Str("D12_D13_D14_D15")
            },
            Register.D13_D14_D15_D16 => {
                Str("D13_D14_D15_D16")
            },
            Register.D14_D15_D16_D17 => {
                Str("D14_D15_D16_D17")
            },
            Register.D15_D16_D17_D18 => {
                Str("D15_D16_D17_D18")
            },
            Register.D16_D17_D18_D19 => {
                Str("D16_D17_D18_D19")
            },
            Register.D17_D18_D19_D20 => {
                Str("D17_D18_D19_D20")
            },
            Register.D18_D19_D20_D21 => {
                Str("D18_D19_D20_D21")
            },
            Register.D19_D20_D21_D22 => {
                Str("D19_D20_D21_D22")
            },
            Register.D20_D21_D22_D23 => {
                Str("D20_D21_D22_D23")
            },
            Register.D21_D22_D23_D24 => {
                Str("D21_D22_D23_D24")
            },
            Register.D22_D23_D24_D25 => {
                Str("D22_D23_D24_D25")
            },
            Register.D23_D24_D25_D26 => {
                Str("D23_D24_D25_D26")
            },
            Register.D24_D25_D26_D27 => {
                Str("D24_D25_D26_D27")
            },
            Register.D25_D26_D27_D28 => {
                Str("D25_D26_D27_D28")
            },
            Register.D26_D27_D28_D29 => {
                Str("D26_D27_D28_D29")
            },
            Register.D27_D28_D29_D30 => {
                Str("D27_D28_D29_D30")
            },
            Register.D28_D29_D30_D31 => {
                Str("D28_D29_D30_D31")
            },
            Register.D29_D30_D31_D0 => {
                Str("D29_D30_D31_D0")
            },
            Register.D30_D31_D0_D1 => {
                Str("D30_D31_D0_D1")
            },
            Register.D31_D0_D1_D2 => {
                Str("D31_D0_D1_D2")
            },
            Register.D0_D1_D2 => {
                Str("D0_D1_D2")
            },
            Register.D1_D2_D3 => {
                Str("D1_D2_D3")
            },
            Register.D2_D3_D4 => {
                Str("D2_D3_D4")
            },
            Register.D3_D4_D5 => {
                Str("D3_D4_D5")
            },
            Register.D4_D5_D6 => {
                Str("D4_D5_D6")
            },
            Register.D5_D6_D7 => {
                Str("D5_D6_D7")
            },
            Register.D6_D7_D8 => {
                Str("D6_D7_D8")
            },
            Register.D7_D8_D9 => {
                Str("D7_D8_D9")
            },
            Register.D8_D9_D10 => {
                Str("D8_D9_D10")
            },
            Register.D9_D10_D11 => {
                Str("D9_D10_D11")
            },
            Register.D10_D11_D12 => {
                Str("D10_D11_D12")
            },
            Register.D11_D12_D13 => {
                Str("D11_D12_D13")
            },
            Register.D12_D13_D14 => {
                Str("D12_D13_D14")
            },
            Register.D13_D14_D15 => {
                Str("D13_D14_D15")
            },
            Register.D14_D15_D16 => {
                Str("D14_D15_D16")
            },
            Register.D15_D16_D17 => {
                Str("D15_D16_D17")
            },
            Register.D16_D17_D18 => {
                Str("D16_D17_D18")
            },
            Register.D17_D18_D19 => {
                Str("D17_D18_D19")
            },
            Register.D18_D19_D20 => {
                Str("D18_D19_D20")
            },
            Register.D19_D20_D21 => {
                Str("D19_D20_D21")
            },
            Register.D20_D21_D22 => {
                Str("D20_D21_D22")
            },
            Register.D21_D22_D23 => {
                Str("D21_D22_D23")
            },
            Register.D22_D23_D24 => {
                Str("D22_D23_D24")
            },
            Register.D23_D24_D25 => {
                Str("D23_D24_D25")
            },
            Register.D24_D25_D26 => {
                Str("D24_D25_D26")
            },
            Register.D25_D26_D27 => {
                Str("D25_D26_D27")
            },
            Register.D26_D27_D28 => {
                Str("D26_D27_D28")
            },
            Register.D27_D28_D29 => {
                Str("D27_D28_D29")
            },
            Register.D28_D29_D30 => {
                Str("D28_D29_D30")
            },
            Register.D29_D30_D31 => {
                Str("D29_D30_D31")
            },
            Register.D30_D31_D0 => {
                Str("D30_D31_D0")
            },
            Register.D31_D0_D1 => {
                Str("D31_D0_D1")
            },
            Register.P0_P1 => {
                Str("P0_P1")
            },
            Register.P1_P2 => {
                Str("P1_P2")
            },
            Register.P2_P3 => {
                Str("P2_P3")
            },
            Register.P3_P4 => {
                Str("P3_P4")
            },
            Register.P4_P5 => {
                Str("P4_P5")
            },
            Register.P5_P6 => {
                Str("P5_P6")
            },
            Register.P6_P7 => {
                Str("P6_P7")
            },
            Register.P7_P8 => {
                Str("P7_P8")
            },
            Register.P8_P9 => {
                Str("P8_P9")
            },
            Register.P9_P10 => {
                Str("P9_P10")
            },
            Register.P10_P11 => {
                Str("P10_P11")
            },
            Register.P11_P12 => {
                Str("P11_P12")
            },
            Register.P12_P13 => {
                Str("P12_P13")
            },
            Register.P13_P14 => {
                Str("P13_P14")
            },
            Register.P14_P15 => {
                Str("P14_P15")
            },
            Register.P15_P0 => {
                Str("P15_P0")
            },
            Register.Q0_Q1 => {
                Str("Q0_Q1")
            },
            Register.Q1_Q2 => {
                Str("Q1_Q2")
            },
            Register.Q2_Q3 => {
                Str("Q2_Q3")
            },
            Register.Q3_Q4 => {
                Str("Q3_Q4")
            },
            Register.Q4_Q5 => {
                Str("Q4_Q5")
            },
            Register.Q5_Q6 => {
                Str("Q5_Q6")
            },
            Register.Q6_Q7 => {
                Str("Q6_Q7")
            },
            Register.Q7_Q8 => {
                Str("Q7_Q8")
            },
            Register.Q8_Q9 => {
                Str("Q8_Q9")
            },
            Register.Q9_Q10 => {
                Str("Q9_Q10")
            },
            Register.Q10_Q11 => {
                Str("Q10_Q11")
            },
            Register.Q11_Q12 => {
                Str("Q11_Q12")
            },
            Register.Q12_Q13 => {
                Str("Q12_Q13")
            },
            Register.Q13_Q14 => {
                Str("Q13_Q14")
            },
            Register.Q14_Q15 => {
                Str("Q14_Q15")
            },
            Register.Q15_Q16 => {
                Str("Q15_Q16")
            },
            Register.Q16_Q17 => {
                Str("Q16_Q17")
            },
            Register.Q17_Q18 => {
                Str("Q17_Q18")
            },
            Register.Q18_Q19 => {
                Str("Q18_Q19")
            },
            Register.Q19_Q20 => {
                Str("Q19_Q20")
            },
            Register.Q20_Q21 => {
                Str("Q20_Q21")
            },
            Register.Q21_Q22 => {
                Str("Q21_Q22")
            },
            Register.Q22_Q23 => {
                Str("Q22_Q23")
            },
            Register.Q23_Q24 => {
                Str("Q23_Q24")
            },
            Register.Q24_Q25 => {
                Str("Q24_Q25")
            },
            Register.Q25_Q26 => {
                Str("Q25_Q26")
            },
            Register.Q26_Q27 => {
                Str("Q26_Q27")
            },
            Register.Q27_Q28 => {
                Str("Q27_Q28")
            },
            Register.Q28_Q29 => {
                Str("Q28_Q29")
            },
            Register.Q29_Q30 => {
                Str("Q29_Q30")
            },
            Register.Q30_Q31 => {
                Str("Q30_Q31")
            },
            Register.Q31_Q0 => {
                Str("Q31_Q0")
            },
            Register.Q0_Q1_Q2_Q3 => {
                Str("Q0_Q1_Q2_Q3")
            },
            Register.Q1_Q2_Q3_Q4 => {
                Str("Q1_Q2_Q3_Q4")
            },
            Register.Q2_Q3_Q4_Q5 => {
                Str("Q2_Q3_Q4_Q5")
            },
            Register.Q3_Q4_Q5_Q6 => {
                Str("Q3_Q4_Q5_Q6")
            },
            Register.Q4_Q5_Q6_Q7 => {
                Str("Q4_Q5_Q6_Q7")
            },
            Register.Q5_Q6_Q7_Q8 => {
                Str("Q5_Q6_Q7_Q8")
            },
            Register.Q6_Q7_Q8_Q9 => {
                Str("Q6_Q7_Q8_Q9")
            },
            Register.Q7_Q8_Q9_Q10 => {
                Str("Q7_Q8_Q9_Q10")
            },
            Register.Q8_Q9_Q10_Q11 => {
                Str("Q8_Q9_Q10_Q11")
            },
            Register.Q9_Q10_Q11_Q12 => {
                Str("Q9_Q10_Q11_Q12")
            },
            Register.Q10_Q11_Q12_Q13 => {
                Str("Q10_Q11_Q12_Q13")
            },
            Register.Q11_Q12_Q13_Q14 => {
                Str("Q11_Q12_Q13_Q14")
            },
            Register.Q12_Q13_Q14_Q15 => {
                Str("Q12_Q13_Q14_Q15")
            },
            Register.Q13_Q14_Q15_Q16 => {
                Str("Q13_Q14_Q15_Q16")
            },
            Register.Q14_Q15_Q16_Q17 => {
                Str("Q14_Q15_Q16_Q17")
            },
            Register.Q15_Q16_Q17_Q18 => {
                Str("Q15_Q16_Q17_Q18")
            },
            Register.Q16_Q17_Q18_Q19 => {
                Str("Q16_Q17_Q18_Q19")
            },
            Register.Q17_Q18_Q19_Q20 => {
                Str("Q17_Q18_Q19_Q20")
            },
            Register.Q18_Q19_Q20_Q21 => {
                Str("Q18_Q19_Q20_Q21")
            },
            Register.Q19_Q20_Q21_Q22 => {
                Str("Q19_Q20_Q21_Q22")
            },
            Register.Q20_Q21_Q22_Q23 => {
                Str("Q20_Q21_Q22_Q23")
            },
            Register.Q21_Q22_Q23_Q24 => {
                Str("Q21_Q22_Q23_Q24")
            },
            Register.Q22_Q23_Q24_Q25 => {
                Str("Q22_Q23_Q24_Q25")
            },
            Register.Q23_Q24_Q25_Q26 => {
                Str("Q23_Q24_Q25_Q26")
            },
            _ => {
                self.name_page4()
            },
        }
    };
    func name_page4(self):Str {
        match self do {
            Register.Q24_Q25_Q26_Q27 => {
                Str("Q24_Q25_Q26_Q27")
            },
            Register.Q25_Q26_Q27_Q28 => {
                Str("Q25_Q26_Q27_Q28")
            },
            Register.Q26_Q27_Q28_Q29 => {
                Str("Q26_Q27_Q28_Q29")
            },
            Register.Q27_Q28_Q29_Q30 => {
                Str("Q27_Q28_Q29_Q30")
            },
            Register.Q28_Q29_Q30_Q31 => {
                Str("Q28_Q29_Q30_Q31")
            },
            Register.Q29_Q30_Q31_Q0 => {
                Str("Q29_Q30_Q31_Q0")
            },
            Register.Q30_Q31_Q0_Q1 => {
                Str("Q30_Q31_Q0_Q1")
            },
            Register.Q31_Q0_Q1_Q2 => {
                Str("Q31_Q0_Q1_Q2")
            },
            Register.Q0_Q1_Q2 => {
                Str("Q0_Q1_Q2")
            },
            Register.Q1_Q2_Q3 => {
                Str("Q1_Q2_Q3")
            },
            Register.Q2_Q3_Q4 => {
                Str("Q2_Q3_Q4")
            },
            Register.Q3_Q4_Q5 => {
                Str("Q3_Q4_Q5")
            },
            Register.Q4_Q5_Q6 => {
                Str("Q4_Q5_Q6")
            },
            Register.Q5_Q6_Q7 => {
                Str("Q5_Q6_Q7")
            },
            Register.Q6_Q7_Q8 => {
                Str("Q6_Q7_Q8")
            },
            Register.Q7_Q8_Q9 => {
                Str("Q7_Q8_Q9")
            },
            Register.Q8_Q9_Q10 => {
                Str("Q8_Q9_Q10")
            },
            Register.Q9_Q10_Q11 => {
                Str("Q9_Q10_Q11")
            },
            Register.Q10_Q11_Q12 => {
                Str("Q10_Q11_Q12")
            },
            Register.Q11_Q12_Q13 => {
                Str("Q11_Q12_Q13")
            },
            Register.Q12_Q13_Q14 => {
                Str("Q12_Q13_Q14")
            },
            Register.Q13_Q14_Q15 => {
                Str("Q13_Q14_Q15")
            },
            Register.Q14_Q15_Q16 => {
                Str("Q14_Q15_Q16")
            },
            Register.Q15_Q16_Q17 => {
                Str("Q15_Q16_Q17")
            },
            Register.Q16_Q17_Q18 => {
                Str("Q16_Q17_Q18")
            },
            Register.Q17_Q18_Q19 => {
                Str("Q17_Q18_Q19")
            },
            Register.Q18_Q19_Q20 => {
                Str("Q18_Q19_Q20")
            },
            Register.Q19_Q20_Q21 => {
                Str("Q19_Q20_Q21")
            },
            Register.Q20_Q21_Q22 => {
                Str("Q20_Q21_Q22")
            },
            Register.Q21_Q22_Q23 => {
                Str("Q21_Q22_Q23")
            },
            Register.Q22_Q23_Q24 => {
                Str("Q22_Q23_Q24")
            },
            Register.Q23_Q24_Q25 => {
                Str("Q23_Q24_Q25")
            },
            Register.Q24_Q25_Q26 => {
                Str("Q24_Q25_Q26")
            },
            Register.Q25_Q26_Q27 => {
                Str("Q25_Q26_Q27")
            },
            Register.Q26_Q27_Q28 => {
                Str("Q26_Q27_Q28")
            },
            Register.Q27_Q28_Q29 => {
                Str("Q27_Q28_Q29")
            },
            Register.Q28_Q29_Q30 => {
                Str("Q28_Q29_Q30")
            },
            Register.Q29_Q30_Q31 => {
                Str("Q29_Q30_Q31")
            },
            Register.Q30_Q31_Q0 => {
                Str("Q30_Q31_Q0")
            },
            Register.Q31_Q0_Q1 => {
                Str("Q31_Q0_Q1")
            },
            Register.X22_X23_X24_X25_X26_X27_X28_FP => {
                Str("X22_X23_X24_X25_X26_X27_X28_FP")
            },
            Register.X0_X1_X2_X3_X4_X5_X6_X7 => {
                Str("X0_X1_X2_X3_X4_X5_X6_X7")
            },
            Register.X2_X3_X4_X5_X6_X7_X8_X9 => {
                Str("X2_X3_X4_X5_X6_X7_X8_X9")
            },
            Register.X4_X5_X6_X7_X8_X9_X10_X11 => {
                Str("X4_X5_X6_X7_X8_X9_X10_X11")
            },
            Register.X6_X7_X8_X9_X10_X11_X12_X13 => {
                Str("X6_X7_X8_X9_X10_X11_X12_X13")
            },
            Register.X8_X9_X10_X11_X12_X13_X14_X15 => {
                Str("X8_X9_X10_X11_X12_X13_X14_X15")
            },
            Register.X10_X11_X12_X13_X14_X15_X16_X17 => {
                Str("X10_X11_X12_X13_X14_X15_X16_X17")
            },
            Register.X12_X13_X14_X15_X16_X17_X18_X19 => {
                Str("X12_X13_X14_X15_X16_X17_X18_X19")
            },
            Register.X14_X15_X16_X17_X18_X19_X20_X21 => {
                Str("X14_X15_X16_X17_X18_X19_X20_X21")
            },
            Register.X16_X17_X18_X19_X20_X21_X22_X23 => {
                Str("X16_X17_X18_X19_X20_X21_X22_X23")
            },
            Register.X18_X19_X20_X21_X22_X23_X24_X25 => {
                Str("X18_X19_X20_X21_X22_X23_X24_X25")
            },
            Register.X20_X21_X22_X23_X24_X25_X26_X27 => {
                Str("X20_X21_X22_X23_X24_X25_X26_X27")
            },
            Register.W30_WZR => {
                Str("W30_WZR")
            },
            Register.W0_W1 => {
                Str("W0_W1")
            },
            Register.W2_W3 => {
                Str("W2_W3")
            },
            Register.W4_W5 => {
                Str("W4_W5")
            },
            Register.W6_W7 => {
                Str("W6_W7")
            },
            Register.W8_W9 => {
                Str("W8_W9")
            },
            Register.W10_W11 => {
                Str("W10_W11")
            },
            Register.W12_W13 => {
                Str("W12_W13")
            },
            Register.W14_W15 => {
                Str("W14_W15")
            },
            Register.W16_W17 => {
                Str("W16_W17")
            },
            Register.W18_W19 => {
                Str("W18_W19")
            },
            Register.W20_W21 => {
                Str("W20_W21")
            },
            Register.W22_W23 => {
                Str("W22_W23")
            },
            Register.W24_W25 => {
                Str("W24_W25")
            },
            Register.W26_W27 => {
                Str("W26_W27")
            },
            Register.W28_W29 => {
                Str("W28_W29")
            },
            Register.LR_XZR => {
                Str("LR_XZR")
            },
            Register.X28_FP => {
                Str("X28_FP")
            },
            Register.X0_X1 => {
                Str("X0_X1")
            },
            Register.X2_X3 => {
                Str("X2_X3")
            },
            Register.X4_X5 => {
                Str("X4_X5")
            },
            Register.X6_X7 => {
                Str("X6_X7")
            },
            Register.X8_X9 => {
                Str("X8_X9")
            },
            Register.X10_X11 => {
                Str("X10_X11")
            },
            Register.X12_X13 => {
                Str("X12_X13")
            },
            Register.X14_X15 => {
                Str("X14_X15")
            },
            Register.X16_X17 => {
                Str("X16_X17")
            },
            Register.X18_X19 => {
                Str("X18_X19")
            },
            Register.X20_X21 => {
                Str("X20_X21")
            },
            Register.X22_X23 => {
                Str("X22_X23")
            },
            Register.X24_X25 => {
                Str("X24_X25")
            },
            Register.X26_X27 => {
                Str("X26_X27")
            },
            Register.Z0_Z1 => {
                Str("Z0_Z1")
            },
            Register.Z1_Z2 => {
                Str("Z1_Z2")
            },
            Register.Z2_Z3 => {
                Str("Z2_Z3")
            },
            Register.Z3_Z4 => {
                Str("Z3_Z4")
            },
            Register.Z4_Z5 => {
                Str("Z4_Z5")
            },
            Register.Z5_Z6 => {
                Str("Z5_Z6")
            },
            Register.Z6_Z7 => {
                Str("Z6_Z7")
            },
            Register.Z7_Z8 => {
                Str("Z7_Z8")
            },
            Register.Z8_Z9 => {
                Str("Z8_Z9")
            },
            Register.Z9_Z10 => {
                Str("Z9_Z10")
            },
            Register.Z10_Z11 => {
                Str("Z10_Z11")
            },
            Register.Z11_Z12 => {
                Str("Z11_Z12")
            },
            Register.Z12_Z13 => {
                Str("Z12_Z13")
            },
            Register.Z13_Z14 => {
                Str("Z13_Z14")
            },
            Register.Z14_Z15 => {
                Str("Z14_Z15")
            },
            Register.Z15_Z16 => {
                Str("Z15_Z16")
            },
            Register.Z16_Z17 => {
                Str("Z16_Z17")
            },
            Register.Z17_Z18 => {
                Str("Z17_Z18")
            },
            Register.Z18_Z19 => {
                Str("Z18_Z19")
            },
            Register.Z19_Z20 => {
                Str("Z19_Z20")
            },
            Register.Z20_Z21 => {
                Str("Z20_Z21")
            },
            Register.Z21_Z22 => {
                Str("Z21_Z22")
            },
            Register.Z22_Z23 => {
                Str("Z22_Z23")
            },
            Register.Z23_Z24 => {
                Str("Z23_Z24")
            },
            Register.Z24_Z25 => {
                Str("Z24_Z25")
            },
            Register.Z25_Z26 => {
                Str("Z25_Z26")
            },
            Register.Z26_Z27 => {
                Str("Z26_Z27")
            },
            Register.Z27_Z28 => {
                Str("Z27_Z28")
            },
            Register.Z28_Z29 => {
                Str("Z28_Z29")
            },
            Register.Z29_Z30 => {
                Str("Z29_Z30")
            },
            Register.Z30_Z31 => {
                Str("Z30_Z31")
            },
            Register.Z31_Z0 => {
                Str("Z31_Z0")
            },
            Register.Z0_Z1_Z2_Z3 => {
                Str("Z0_Z1_Z2_Z3")
            },
            Register.Z1_Z2_Z3_Z4 => {
                Str("Z1_Z2_Z3_Z4")
            },
            Register.Z2_Z3_Z4_Z5 => {
                Str("Z2_Z3_Z4_Z5")
            },
            Register.Z3_Z4_Z5_Z6 => {
                Str("Z3_Z4_Z5_Z6")
            },
            Register.Z4_Z5_Z6_Z7 => {
                Str("Z4_Z5_Z6_Z7")
            },
            Register.Z5_Z6_Z7_Z8 => {
                Str("Z5_Z6_Z7_Z8")
            },
            Register.Z6_Z7_Z8_Z9 => {
                Str("Z6_Z7_Z8_Z9")
            },
            Register.Z7_Z8_Z9_Z10 => {
                Str("Z7_Z8_Z9_Z10")
            },
            Register.Z8_Z9_Z10_Z11 => {
                Str("Z8_Z9_Z10_Z11")
            },
            Register.Z9_Z10_Z11_Z12 => {
                Str("Z9_Z10_Z11_Z12")
            },
            Register.Z10_Z11_Z12_Z13 => {
                Str("Z10_Z11_Z12_Z13")
            },
            Register.Z11_Z12_Z13_Z14 => {
                Str("Z11_Z12_Z13_Z14")
            },
            _ => {
                self.name_page5()
            },
        }
    };
    func name_page5(self):Str {
        match self do {
            Register.Z12_Z13_Z14_Z15 => {
                Str("Z12_Z13_Z14_Z15")
            },
            Register.Z13_Z14_Z15_Z16 => {
                Str("Z13_Z14_Z15_Z16")
            },
            Register.Z14_Z15_Z16_Z17 => {
                Str("Z14_Z15_Z16_Z17")
            },
            Register.Z15_Z16_Z17_Z18 => {
                Str("Z15_Z16_Z17_Z18")
            },
            Register.Z16_Z17_Z18_Z19 => {
                Str("Z16_Z17_Z18_Z19")
            },
            Register.Z17_Z18_Z19_Z20 => {
                Str("Z17_Z18_Z19_Z20")
            },
            Register.Z18_Z19_Z20_Z21 => {
                Str("Z18_Z19_Z20_Z21")
            },
            Register.Z19_Z20_Z21_Z22 => {
                Str("Z19_Z20_Z21_Z22")
            },
            Register.Z20_Z21_Z22_Z23 => {
                Str("Z20_Z21_Z22_Z23")
            },
            Register.Z21_Z22_Z23_Z24 => {
                Str("Z21_Z22_Z23_Z24")
            },
            Register.Z22_Z23_Z24_Z25 => {
                Str("Z22_Z23_Z24_Z25")
            },
            Register.Z23_Z24_Z25_Z26 => {
                Str("Z23_Z24_Z25_Z26")
            },
            Register.Z24_Z25_Z26_Z27 => {
                Str("Z24_Z25_Z26_Z27")
            },
            Register.Z25_Z26_Z27_Z28 => {
                Str("Z25_Z26_Z27_Z28")
            },
            Register.Z26_Z27_Z28_Z29 => {
                Str("Z26_Z27_Z28_Z29")
            },
            Register.Z27_Z28_Z29_Z30 => {
                Str("Z27_Z28_Z29_Z30")
            },
            Register.Z28_Z29_Z30_Z31 => {
                Str("Z28_Z29_Z30_Z31")
            },
            Register.Z29_Z30_Z31_Z0 => {
                Str("Z29_Z30_Z31_Z0")
            },
            Register.Z30_Z31_Z0_Z1 => {
                Str("Z30_Z31_Z0_Z1")
            },
            Register.Z31_Z0_Z1_Z2 => {
                Str("Z31_Z0_Z1_Z2")
            },
            Register.Z0_Z1_Z2 => {
                Str("Z0_Z1_Z2")
            },
            Register.Z1_Z2_Z3 => {
                Str("Z1_Z2_Z3")
            },
            Register.Z2_Z3_Z4 => {
                Str("Z2_Z3_Z4")
            },
            Register.Z3_Z4_Z5 => {
                Str("Z3_Z4_Z5")
            },
            Register.Z4_Z5_Z6 => {
                Str("Z4_Z5_Z6")
            },
            Register.Z5_Z6_Z7 => {
                Str("Z5_Z6_Z7")
            },
            Register.Z6_Z7_Z8 => {
                Str("Z6_Z7_Z8")
            },
            Register.Z7_Z8_Z9 => {
                Str("Z7_Z8_Z9")
            },
            Register.Z8_Z9_Z10 => {
                Str("Z8_Z9_Z10")
            },
            Register.Z9_Z10_Z11 => {
                Str("Z9_Z10_Z11")
            },
            Register.Z10_Z11_Z12 => {
                Str("Z10_Z11_Z12")
            },
            Register.Z11_Z12_Z13 => {
                Str("Z11_Z12_Z13")
            },
            Register.Z12_Z13_Z14 => {
                Str("Z12_Z13_Z14")
            },
            Register.Z13_Z14_Z15 => {
                Str("Z13_Z14_Z15")
            },
            Register.Z14_Z15_Z16 => {
                Str("Z14_Z15_Z16")
            },
            Register.Z15_Z16_Z17 => {
                Str("Z15_Z16_Z17")
            },
            Register.Z16_Z17_Z18 => {
                Str("Z16_Z17_Z18")
            },
            Register.Z17_Z18_Z19 => {
                Str("Z17_Z18_Z19")
            },
            Register.Z18_Z19_Z20 => {
                Str("Z18_Z19_Z20")
            },
            Register.Z19_Z20_Z21 => {
                Str("Z19_Z20_Z21")
            },
            Register.Z20_Z21_Z22 => {
                Str("Z20_Z21_Z22")
            },
            Register.Z21_Z22_Z23 => {
                Str("Z21_Z22_Z23")
            },
            Register.Z22_Z23_Z24 => {
                Str("Z22_Z23_Z24")
            },
            Register.Z23_Z24_Z25 => {
                Str("Z23_Z24_Z25")
            },
            Register.Z24_Z25_Z26 => {
                Str("Z24_Z25_Z26")
            },
            Register.Z25_Z26_Z27 => {
                Str("Z25_Z26_Z27")
            },
            Register.Z26_Z27_Z28 => {
                Str("Z26_Z27_Z28")
            },
            Register.Z27_Z28_Z29 => {
                Str("Z27_Z28_Z29")
            },
            Register.Z28_Z29_Z30 => {
                Str("Z28_Z29_Z30")
            },
            Register.Z29_Z30_Z31 => {
                Str("Z29_Z30_Z31")
            },
            Register.Z30_Z31_Z0 => {
                Str("Z30_Z31_Z0")
            },
            Register.Z31_Z0_Z1 => {
                Str("Z31_Z0_Z1")
            },
            Register.Z16_Z24 => {
                Str("Z16_Z24")
            },
            Register.Z17_Z25 => {
                Str("Z17_Z25")
            },
            Register.Z18_Z26 => {
                Str("Z18_Z26")
            },
            Register.Z19_Z27 => {
                Str("Z19_Z27")
            },
            Register.Z20_Z28 => {
                Str("Z20_Z28")
            },
            Register.Z21_Z29 => {
                Str("Z21_Z29")
            },
            Register.Z22_Z30 => {
                Str("Z22_Z30")
            },
            Register.Z23_Z31 => {
                Str("Z23_Z31")
            },
            Register.Z0_Z8 => {
                Str("Z0_Z8")
            },
            Register.Z1_Z9 => {
                Str("Z1_Z9")
            },
            Register.Z2_Z10 => {
                Str("Z2_Z10")
            },
            Register.Z3_Z11 => {
                Str("Z3_Z11")
            },
            Register.Z4_Z12 => {
                Str("Z4_Z12")
            },
            Register.Z5_Z13 => {
                Str("Z5_Z13")
            },
            Register.Z6_Z14 => {
                Str("Z6_Z14")
            },
            Register.Z7_Z15 => {
                Str("Z7_Z15")
            },
            Register.Z16_Z20_Z24_Z28 => {
                Str("Z16_Z20_Z24_Z28")
            },
            Register.Z17_Z21_Z25_Z29 => {
                Str("Z17_Z21_Z25_Z29")
            },
            Register.Z18_Z22_Z26_Z30 => {
                Str("Z18_Z22_Z26_Z30")
            },
            Register.Z19_Z23_Z27_Z31 => {
                Str("Z19_Z23_Z27_Z31")
            },
            Register.Z0_Z4_Z8_Z12 => {
                Str("Z0_Z4_Z8_Z12")
            },
            Register.Z1_Z5_Z9_Z13 => {
                Str("Z1_Z5_Z9_Z13")
            },
            Register.Z2_Z6_Z10_Z14 => {
                Str("Z2_Z6_Z10_Z14")
            },
            Register.Z3_Z7_Z11_Z15 => {
                Str("Z3_Z7_Z11_Z15")
            },
            Register.NUM_TARGET_REGS => {
                Str("NUM_TARGET_REGS")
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
            Register.FFR
        },
        2u => {
            Register.FP
        },
        3u => {
            Register.FPCR
        },
        4u => {
            Register.LR
        },
        5u => {
            Register.NZCV
        },
        6u => {
            Register.SP
        },
        7u => {
            Register.VG
        },
        8u => {
            Register.WSP
        },
        9u => {
            Register.WZR
        },
        10u => {
            Register.XZR
        },
        11u => {
            Register.ZA
        },
        12u => {
            Register.B0
        },
        13u => {
            Register.B1
        },
        14u => {
            Register.B2
        },
        15u => {
            Register.B3
        },
        16u => {
            Register.B4
        },
        17u => {
            Register.B5
        },
        18u => {
            Register.B6
        },
        19u => {
            Register.B7
        },
        20u => {
            Register.B8
        },
        21u => {
            Register.B9
        },
        22u => {
            Register.B10
        },
        23u => {
            Register.B11
        },
        24u => {
            Register.B12
        },
        25u => {
            Register.B13
        },
        26u => {
            Register.B14
        },
        27u => {
            Register.B15
        },
        28u => {
            Register.B16
        },
        29u => {
            Register.B17
        },
        30u => {
            Register.B18
        },
        31u => {
            Register.B19
        },
        32u => {
            Register.B20
        },
        33u => {
            Register.B21
        },
        34u => {
            Register.B22
        },
        35u => {
            Register.B23
        },
        36u => {
            Register.B24
        },
        37u => {
            Register.B25
        },
        38u => {
            Register.B26
        },
        39u => {
            Register.B27
        },
        40u => {
            Register.B28
        },
        41u => {
            Register.B29
        },
        42u => {
            Register.B30
        },
        43u => {
            Register.B31
        },
        44u => {
            Register.D0
        },
        45u => {
            Register.D1
        },
        46u => {
            Register.D2
        },
        47u => {
            Register.D3
        },
        48u => {
            Register.D4
        },
        49u => {
            Register.D5
        },
        50u => {
            Register.D6
        },
        51u => {
            Register.D7
        },
        52u => {
            Register.D8
        },
        53u => {
            Register.D9
        },
        54u => {
            Register.D10
        },
        55u => {
            Register.D11
        },
        56u => {
            Register.D12
        },
        57u => {
            Register.D13
        },
        58u => {
            Register.D14
        },
        59u => {
            Register.D15
        },
        60u => {
            Register.D16
        },
        61u => {
            Register.D17
        },
        62u => {
            Register.D18
        },
        63u => {
            Register.D19
        },
        64u => {
            Register.D20
        },
        65u => {
            Register.D21
        },
        66u => {
            Register.D22
        },
        67u => {
            Register.D23
        },
        68u => {
            Register.D24
        },
        69u => {
            Register.D25
        },
        70u => {
            Register.D26
        },
        71u => {
            Register.D27
        },
        72u => {
            Register.D28
        },
        73u => {
            Register.D29
        },
        74u => {
            Register.D30
        },
        75u => {
            Register.D31
        },
        76u => {
            Register.H0
        },
        77u => {
            Register.H1
        },
        78u => {
            Register.H2
        },
        79u => {
            Register.H3
        },
        80u => {
            Register.H4
        },
        81u => {
            Register.H5
        },
        82u => {
            Register.H6
        },
        83u => {
            Register.H7
        },
        84u => {
            Register.H8
        },
        85u => {
            Register.H9
        },
        86u => {
            Register.H10
        },
        87u => {
            Register.H11
        },
        88u => {
            Register.H12
        },
        89u => {
            Register.H13
        },
        90u => {
            Register.H14
        },
        91u => {
            Register.H15
        },
        92u => {
            Register.H16
        },
        93u => {
            Register.H17
        },
        94u => {
            Register.H18
        },
        95u => {
            Register.H19
        },
        96u => {
            Register.H20
        },
        97u => {
            Register.H21
        },
        98u => {
            Register.H22
        },
        99u => {
            Register.H23
        },
        100u => {
            Register.H24
        },
        101u => {
            Register.H25
        },
        102u => {
            Register.H26
        },
        103u => {
            Register.H27
        },
        104u => {
            Register.H28
        },
        105u => {
            Register.H29
        },
        106u => {
            Register.H30
        },
        107u => {
            Register.H31
        },
        108u => {
            Register.P0
        },
        109u => {
            Register.P1
        },
        110u => {
            Register.P2
        },
        111u => {
            Register.P3
        },
        112u => {
            Register.P4
        },
        113u => {
            Register.P5
        },
        114u => {
            Register.P6
        },
        115u => {
            Register.P7
        },
        116u => {
            Register.P8
        },
        117u => {
            Register.P9
        },
        118u => {
            Register.P10
        },
        119u => {
            Register.P11
        },
        120u => {
            Register.P12
        },
        121u => {
            Register.P13
        },
        122u => {
            Register.P14
        },
        123u => {
            Register.P15
        },
        124u => {
            Register.Q0
        },
        125u => {
            Register.Q1
        },
        126u => {
            Register.Q2
        },
        127u => {
            Register.Q3
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page1(value:USize):Register {
    match value do {
        128u => {
            Register.Q4
        },
        129u => {
            Register.Q5
        },
        130u => {
            Register.Q6
        },
        131u => {
            Register.Q7
        },
        132u => {
            Register.Q8
        },
        133u => {
            Register.Q9
        },
        134u => {
            Register.Q10
        },
        135u => {
            Register.Q11
        },
        136u => {
            Register.Q12
        },
        137u => {
            Register.Q13
        },
        138u => {
            Register.Q14
        },
        139u => {
            Register.Q15
        },
        140u => {
            Register.Q16
        },
        141u => {
            Register.Q17
        },
        142u => {
            Register.Q18
        },
        143u => {
            Register.Q19
        },
        144u => {
            Register.Q20
        },
        145u => {
            Register.Q21
        },
        146u => {
            Register.Q22
        },
        147u => {
            Register.Q23
        },
        148u => {
            Register.Q24
        },
        149u => {
            Register.Q25
        },
        150u => {
            Register.Q26
        },
        151u => {
            Register.Q27
        },
        152u => {
            Register.Q28
        },
        153u => {
            Register.Q29
        },
        154u => {
            Register.Q30
        },
        155u => {
            Register.Q31
        },
        156u => {
            Register.S0
        },
        157u => {
            Register.S1
        },
        158u => {
            Register.S2
        },
        159u => {
            Register.S3
        },
        160u => {
            Register.S4
        },
        161u => {
            Register.S5
        },
        162u => {
            Register.S6
        },
        163u => {
            Register.S7
        },
        164u => {
            Register.S8
        },
        165u => {
            Register.S9
        },
        166u => {
            Register.S10
        },
        167u => {
            Register.S11
        },
        168u => {
            Register.S12
        },
        169u => {
            Register.S13
        },
        170u => {
            Register.S14
        },
        171u => {
            Register.S15
        },
        172u => {
            Register.S16
        },
        173u => {
            Register.S17
        },
        174u => {
            Register.S18
        },
        175u => {
            Register.S19
        },
        176u => {
            Register.S20
        },
        177u => {
            Register.S21
        },
        178u => {
            Register.S22
        },
        179u => {
            Register.S23
        },
        180u => {
            Register.S24
        },
        181u => {
            Register.S25
        },
        182u => {
            Register.S26
        },
        183u => {
            Register.S27
        },
        184u => {
            Register.S28
        },
        185u => {
            Register.S29
        },
        186u => {
            Register.S30
        },
        187u => {
            Register.S31
        },
        188u => {
            Register.W0
        },
        189u => {
            Register.W1
        },
        190u => {
            Register.W2
        },
        191u => {
            Register.W3
        },
        192u => {
            Register.W4
        },
        193u => {
            Register.W5
        },
        194u => {
            Register.W6
        },
        195u => {
            Register.W7
        },
        196u => {
            Register.W8
        },
        197u => {
            Register.W9
        },
        198u => {
            Register.W10
        },
        199u => {
            Register.W11
        },
        200u => {
            Register.W12
        },
        201u => {
            Register.W13
        },
        202u => {
            Register.W14
        },
        203u => {
            Register.W15
        },
        204u => {
            Register.W16
        },
        205u => {
            Register.W17
        },
        206u => {
            Register.W18
        },
        207u => {
            Register.W19
        },
        208u => {
            Register.W20
        },
        209u => {
            Register.W21
        },
        210u => {
            Register.W22
        },
        211u => {
            Register.W23
        },
        212u => {
            Register.W24
        },
        213u => {
            Register.W25
        },
        214u => {
            Register.W26
        },
        215u => {
            Register.W27
        },
        216u => {
            Register.W28
        },
        217u => {
            Register.W29
        },
        218u => {
            Register.W30
        },
        219u => {
            Register.X0
        },
        220u => {
            Register.X1
        },
        221u => {
            Register.X2
        },
        222u => {
            Register.X3
        },
        223u => {
            Register.X4
        },
        224u => {
            Register.X5
        },
        225u => {
            Register.X6
        },
        226u => {
            Register.X7
        },
        227u => {
            Register.X8
        },
        228u => {
            Register.X9
        },
        229u => {
            Register.X10
        },
        230u => {
            Register.X11
        },
        231u => {
            Register.X12
        },
        232u => {
            Register.X13
        },
        233u => {
            Register.X14
        },
        234u => {
            Register.X15
        },
        235u => {
            Register.X16
        },
        236u => {
            Register.X17
        },
        237u => {
            Register.X18
        },
        238u => {
            Register.X19
        },
        239u => {
            Register.X20
        },
        240u => {
            Register.X21
        },
        241u => {
            Register.X22
        },
        242u => {
            Register.X23
        },
        243u => {
            Register.X24
        },
        244u => {
            Register.X25
        },
        245u => {
            Register.X26
        },
        246u => {
            Register.X27
        },
        247u => {
            Register.X28
        },
        248u => {
            Register.Z0
        },
        249u => {
            Register.Z1
        },
        250u => {
            Register.Z2
        },
        251u => {
            Register.Z3
        },
        252u => {
            Register.Z4
        },
        253u => {
            Register.Z5
        },
        254u => {
            Register.Z6
        },
        255u => {
            Register.Z7
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page2(value:USize):Register {
    match value do {
        256u => {
            Register.Z8
        },
        257u => {
            Register.Z9
        },
        258u => {
            Register.Z10
        },
        259u => {
            Register.Z11
        },
        260u => {
            Register.Z12
        },
        261u => {
            Register.Z13
        },
        262u => {
            Register.Z14
        },
        263u => {
            Register.Z15
        },
        264u => {
            Register.Z16
        },
        265u => {
            Register.Z17
        },
        266u => {
            Register.Z18
        },
        267u => {
            Register.Z19
        },
        268u => {
            Register.Z20
        },
        269u => {
            Register.Z21
        },
        270u => {
            Register.Z22
        },
        271u => {
            Register.Z23
        },
        272u => {
            Register.Z24
        },
        273u => {
            Register.Z25
        },
        274u => {
            Register.Z26
        },
        275u => {
            Register.Z27
        },
        276u => {
            Register.Z28
        },
        277u => {
            Register.Z29
        },
        278u => {
            Register.Z30
        },
        279u => {
            Register.Z31
        },
        280u => {
            Register.ZAB0
        },
        281u => {
            Register.ZAD0
        },
        282u => {
            Register.ZAD1
        },
        283u => {
            Register.ZAD2
        },
        284u => {
            Register.ZAD3
        },
        285u => {
            Register.ZAD4
        },
        286u => {
            Register.ZAD5
        },
        287u => {
            Register.ZAD6
        },
        288u => {
            Register.ZAD7
        },
        289u => {
            Register.ZAH0
        },
        290u => {
            Register.ZAH1
        },
        291u => {
            Register.ZAQ0
        },
        292u => {
            Register.ZAQ1
        },
        293u => {
            Register.ZAQ2
        },
        294u => {
            Register.ZAQ3
        },
        295u => {
            Register.ZAQ4
        },
        296u => {
            Register.ZAQ5
        },
        297u => {
            Register.ZAQ6
        },
        298u => {
            Register.ZAQ7
        },
        299u => {
            Register.ZAQ8
        },
        300u => {
            Register.ZAQ9
        },
        301u => {
            Register.ZAQ10
        },
        302u => {
            Register.ZAQ11
        },
        303u => {
            Register.ZAQ12
        },
        304u => {
            Register.ZAQ13
        },
        305u => {
            Register.ZAQ14
        },
        306u => {
            Register.ZAQ15
        },
        307u => {
            Register.ZAS0
        },
        308u => {
            Register.ZAS1
        },
        309u => {
            Register.ZAS2
        },
        310u => {
            Register.ZAS3
        },
        311u => {
            Register.ZT0
        },
        312u => {
            Register.Z0_HI
        },
        313u => {
            Register.Z1_HI
        },
        314u => {
            Register.Z2_HI
        },
        315u => {
            Register.Z3_HI
        },
        316u => {
            Register.Z4_HI
        },
        317u => {
            Register.Z5_HI
        },
        318u => {
            Register.Z6_HI
        },
        319u => {
            Register.Z7_HI
        },
        320u => {
            Register.Z8_HI
        },
        321u => {
            Register.Z9_HI
        },
        322u => {
            Register.Z10_HI
        },
        323u => {
            Register.Z11_HI
        },
        324u => {
            Register.Z12_HI
        },
        325u => {
            Register.Z13_HI
        },
        326u => {
            Register.Z14_HI
        },
        327u => {
            Register.Z15_HI
        },
        328u => {
            Register.Z16_HI
        },
        329u => {
            Register.Z17_HI
        },
        330u => {
            Register.Z18_HI
        },
        331u => {
            Register.Z19_HI
        },
        332u => {
            Register.Z20_HI
        },
        333u => {
            Register.Z21_HI
        },
        334u => {
            Register.Z22_HI
        },
        335u => {
            Register.Z23_HI
        },
        336u => {
            Register.Z24_HI
        },
        337u => {
            Register.Z25_HI
        },
        338u => {
            Register.Z26_HI
        },
        339u => {
            Register.Z27_HI
        },
        340u => {
            Register.Z28_HI
        },
        341u => {
            Register.Z29_HI
        },
        342u => {
            Register.Z30_HI
        },
        343u => {
            Register.Z31_HI
        },
        344u => {
            Register.D0_D1
        },
        345u => {
            Register.D1_D2
        },
        346u => {
            Register.D2_D3
        },
        347u => {
            Register.D3_D4
        },
        348u => {
            Register.D4_D5
        },
        349u => {
            Register.D5_D6
        },
        350u => {
            Register.D6_D7
        },
        351u => {
            Register.D7_D8
        },
        352u => {
            Register.D8_D9
        },
        353u => {
            Register.D9_D10
        },
        354u => {
            Register.D10_D11
        },
        355u => {
            Register.D11_D12
        },
        356u => {
            Register.D12_D13
        },
        357u => {
            Register.D13_D14
        },
        358u => {
            Register.D14_D15
        },
        359u => {
            Register.D15_D16
        },
        360u => {
            Register.D16_D17
        },
        361u => {
            Register.D17_D18
        },
        362u => {
            Register.D18_D19
        },
        363u => {
            Register.D19_D20
        },
        364u => {
            Register.D20_D21
        },
        365u => {
            Register.D21_D22
        },
        366u => {
            Register.D22_D23
        },
        367u => {
            Register.D23_D24
        },
        368u => {
            Register.D24_D25
        },
        369u => {
            Register.D25_D26
        },
        370u => {
            Register.D26_D27
        },
        371u => {
            Register.D27_D28
        },
        372u => {
            Register.D28_D29
        },
        373u => {
            Register.D29_D30
        },
        374u => {
            Register.D30_D31
        },
        375u => {
            Register.D31_D0
        },
        376u => {
            Register.D0_D1_D2_D3
        },
        377u => {
            Register.D1_D2_D3_D4
        },
        378u => {
            Register.D2_D3_D4_D5
        },
        379u => {
            Register.D3_D4_D5_D6
        },
        380u => {
            Register.D4_D5_D6_D7
        },
        381u => {
            Register.D5_D6_D7_D8
        },
        382u => {
            Register.D6_D7_D8_D9
        },
        383u => {
            Register.D7_D8_D9_D10
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page3(value:USize):Register {
    match value do {
        384u => {
            Register.D8_D9_D10_D11
        },
        385u => {
            Register.D9_D10_D11_D12
        },
        386u => {
            Register.D10_D11_D12_D13
        },
        387u => {
            Register.D11_D12_D13_D14
        },
        388u => {
            Register.D12_D13_D14_D15
        },
        389u => {
            Register.D13_D14_D15_D16
        },
        390u => {
            Register.D14_D15_D16_D17
        },
        391u => {
            Register.D15_D16_D17_D18
        },
        392u => {
            Register.D16_D17_D18_D19
        },
        393u => {
            Register.D17_D18_D19_D20
        },
        394u => {
            Register.D18_D19_D20_D21
        },
        395u => {
            Register.D19_D20_D21_D22
        },
        396u => {
            Register.D20_D21_D22_D23
        },
        397u => {
            Register.D21_D22_D23_D24
        },
        398u => {
            Register.D22_D23_D24_D25
        },
        399u => {
            Register.D23_D24_D25_D26
        },
        400u => {
            Register.D24_D25_D26_D27
        },
        401u => {
            Register.D25_D26_D27_D28
        },
        402u => {
            Register.D26_D27_D28_D29
        },
        403u => {
            Register.D27_D28_D29_D30
        },
        404u => {
            Register.D28_D29_D30_D31
        },
        405u => {
            Register.D29_D30_D31_D0
        },
        406u => {
            Register.D30_D31_D0_D1
        },
        407u => {
            Register.D31_D0_D1_D2
        },
        408u => {
            Register.D0_D1_D2
        },
        409u => {
            Register.D1_D2_D3
        },
        410u => {
            Register.D2_D3_D4
        },
        411u => {
            Register.D3_D4_D5
        },
        412u => {
            Register.D4_D5_D6
        },
        413u => {
            Register.D5_D6_D7
        },
        414u => {
            Register.D6_D7_D8
        },
        415u => {
            Register.D7_D8_D9
        },
        416u => {
            Register.D8_D9_D10
        },
        417u => {
            Register.D9_D10_D11
        },
        418u => {
            Register.D10_D11_D12
        },
        419u => {
            Register.D11_D12_D13
        },
        420u => {
            Register.D12_D13_D14
        },
        421u => {
            Register.D13_D14_D15
        },
        422u => {
            Register.D14_D15_D16
        },
        423u => {
            Register.D15_D16_D17
        },
        424u => {
            Register.D16_D17_D18
        },
        425u => {
            Register.D17_D18_D19
        },
        426u => {
            Register.D18_D19_D20
        },
        427u => {
            Register.D19_D20_D21
        },
        428u => {
            Register.D20_D21_D22
        },
        429u => {
            Register.D21_D22_D23
        },
        430u => {
            Register.D22_D23_D24
        },
        431u => {
            Register.D23_D24_D25
        },
        432u => {
            Register.D24_D25_D26
        },
        433u => {
            Register.D25_D26_D27
        },
        434u => {
            Register.D26_D27_D28
        },
        435u => {
            Register.D27_D28_D29
        },
        436u => {
            Register.D28_D29_D30
        },
        437u => {
            Register.D29_D30_D31
        },
        438u => {
            Register.D30_D31_D0
        },
        439u => {
            Register.D31_D0_D1
        },
        440u => {
            Register.P0_P1
        },
        441u => {
            Register.P1_P2
        },
        442u => {
            Register.P2_P3
        },
        443u => {
            Register.P3_P4
        },
        444u => {
            Register.P4_P5
        },
        445u => {
            Register.P5_P6
        },
        446u => {
            Register.P6_P7
        },
        447u => {
            Register.P7_P8
        },
        448u => {
            Register.P8_P9
        },
        449u => {
            Register.P9_P10
        },
        450u => {
            Register.P10_P11
        },
        451u => {
            Register.P11_P12
        },
        452u => {
            Register.P12_P13
        },
        453u => {
            Register.P13_P14
        },
        454u => {
            Register.P14_P15
        },
        455u => {
            Register.P15_P0
        },
        456u => {
            Register.Q0_Q1
        },
        457u => {
            Register.Q1_Q2
        },
        458u => {
            Register.Q2_Q3
        },
        459u => {
            Register.Q3_Q4
        },
        460u => {
            Register.Q4_Q5
        },
        461u => {
            Register.Q5_Q6
        },
        462u => {
            Register.Q6_Q7
        },
        463u => {
            Register.Q7_Q8
        },
        464u => {
            Register.Q8_Q9
        },
        465u => {
            Register.Q9_Q10
        },
        466u => {
            Register.Q10_Q11
        },
        467u => {
            Register.Q11_Q12
        },
        468u => {
            Register.Q12_Q13
        },
        469u => {
            Register.Q13_Q14
        },
        470u => {
            Register.Q14_Q15
        },
        471u => {
            Register.Q15_Q16
        },
        472u => {
            Register.Q16_Q17
        },
        473u => {
            Register.Q17_Q18
        },
        474u => {
            Register.Q18_Q19
        },
        475u => {
            Register.Q19_Q20
        },
        476u => {
            Register.Q20_Q21
        },
        477u => {
            Register.Q21_Q22
        },
        478u => {
            Register.Q22_Q23
        },
        479u => {
            Register.Q23_Q24
        },
        480u => {
            Register.Q24_Q25
        },
        481u => {
            Register.Q25_Q26
        },
        482u => {
            Register.Q26_Q27
        },
        483u => {
            Register.Q27_Q28
        },
        484u => {
            Register.Q28_Q29
        },
        485u => {
            Register.Q29_Q30
        },
        486u => {
            Register.Q30_Q31
        },
        487u => {
            Register.Q31_Q0
        },
        488u => {
            Register.Q0_Q1_Q2_Q3
        },
        489u => {
            Register.Q1_Q2_Q3_Q4
        },
        490u => {
            Register.Q2_Q3_Q4_Q5
        },
        491u => {
            Register.Q3_Q4_Q5_Q6
        },
        492u => {
            Register.Q4_Q5_Q6_Q7
        },
        493u => {
            Register.Q5_Q6_Q7_Q8
        },
        494u => {
            Register.Q6_Q7_Q8_Q9
        },
        495u => {
            Register.Q7_Q8_Q9_Q10
        },
        496u => {
            Register.Q8_Q9_Q10_Q11
        },
        497u => {
            Register.Q9_Q10_Q11_Q12
        },
        498u => {
            Register.Q10_Q11_Q12_Q13
        },
        499u => {
            Register.Q11_Q12_Q13_Q14
        },
        500u => {
            Register.Q12_Q13_Q14_Q15
        },
        501u => {
            Register.Q13_Q14_Q15_Q16
        },
        502u => {
            Register.Q14_Q15_Q16_Q17
        },
        503u => {
            Register.Q15_Q16_Q17_Q18
        },
        504u => {
            Register.Q16_Q17_Q18_Q19
        },
        505u => {
            Register.Q17_Q18_Q19_Q20
        },
        506u => {
            Register.Q18_Q19_Q20_Q21
        },
        507u => {
            Register.Q19_Q20_Q21_Q22
        },
        508u => {
            Register.Q20_Q21_Q22_Q23
        },
        509u => {
            Register.Q21_Q22_Q23_Q24
        },
        510u => {
            Register.Q22_Q23_Q24_Q25
        },
        511u => {
            Register.Q23_Q24_Q25_Q26
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page4(value:USize):Register {
    match value do {
        512u => {
            Register.Q24_Q25_Q26_Q27
        },
        513u => {
            Register.Q25_Q26_Q27_Q28
        },
        514u => {
            Register.Q26_Q27_Q28_Q29
        },
        515u => {
            Register.Q27_Q28_Q29_Q30
        },
        516u => {
            Register.Q28_Q29_Q30_Q31
        },
        517u => {
            Register.Q29_Q30_Q31_Q0
        },
        518u => {
            Register.Q30_Q31_Q0_Q1
        },
        519u => {
            Register.Q31_Q0_Q1_Q2
        },
        520u => {
            Register.Q0_Q1_Q2
        },
        521u => {
            Register.Q1_Q2_Q3
        },
        522u => {
            Register.Q2_Q3_Q4
        },
        523u => {
            Register.Q3_Q4_Q5
        },
        524u => {
            Register.Q4_Q5_Q6
        },
        525u => {
            Register.Q5_Q6_Q7
        },
        526u => {
            Register.Q6_Q7_Q8
        },
        527u => {
            Register.Q7_Q8_Q9
        },
        528u => {
            Register.Q8_Q9_Q10
        },
        529u => {
            Register.Q9_Q10_Q11
        },
        530u => {
            Register.Q10_Q11_Q12
        },
        531u => {
            Register.Q11_Q12_Q13
        },
        532u => {
            Register.Q12_Q13_Q14
        },
        533u => {
            Register.Q13_Q14_Q15
        },
        534u => {
            Register.Q14_Q15_Q16
        },
        535u => {
            Register.Q15_Q16_Q17
        },
        536u => {
            Register.Q16_Q17_Q18
        },
        537u => {
            Register.Q17_Q18_Q19
        },
        538u => {
            Register.Q18_Q19_Q20
        },
        539u => {
            Register.Q19_Q20_Q21
        },
        540u => {
            Register.Q20_Q21_Q22
        },
        541u => {
            Register.Q21_Q22_Q23
        },
        542u => {
            Register.Q22_Q23_Q24
        },
        543u => {
            Register.Q23_Q24_Q25
        },
        544u => {
            Register.Q24_Q25_Q26
        },
        545u => {
            Register.Q25_Q26_Q27
        },
        546u => {
            Register.Q26_Q27_Q28
        },
        547u => {
            Register.Q27_Q28_Q29
        },
        548u => {
            Register.Q28_Q29_Q30
        },
        549u => {
            Register.Q29_Q30_Q31
        },
        550u => {
            Register.Q30_Q31_Q0
        },
        551u => {
            Register.Q31_Q0_Q1
        },
        552u => {
            Register.X22_X23_X24_X25_X26_X27_X28_FP
        },
        553u => {
            Register.X0_X1_X2_X3_X4_X5_X6_X7
        },
        554u => {
            Register.X2_X3_X4_X5_X6_X7_X8_X9
        },
        555u => {
            Register.X4_X5_X6_X7_X8_X9_X10_X11
        },
        556u => {
            Register.X6_X7_X8_X9_X10_X11_X12_X13
        },
        557u => {
            Register.X8_X9_X10_X11_X12_X13_X14_X15
        },
        558u => {
            Register.X10_X11_X12_X13_X14_X15_X16_X17
        },
        559u => {
            Register.X12_X13_X14_X15_X16_X17_X18_X19
        },
        560u => {
            Register.X14_X15_X16_X17_X18_X19_X20_X21
        },
        561u => {
            Register.X16_X17_X18_X19_X20_X21_X22_X23
        },
        562u => {
            Register.X18_X19_X20_X21_X22_X23_X24_X25
        },
        563u => {
            Register.X20_X21_X22_X23_X24_X25_X26_X27
        },
        564u => {
            Register.W30_WZR
        },
        565u => {
            Register.W0_W1
        },
        566u => {
            Register.W2_W3
        },
        567u => {
            Register.W4_W5
        },
        568u => {
            Register.W6_W7
        },
        569u => {
            Register.W8_W9
        },
        570u => {
            Register.W10_W11
        },
        571u => {
            Register.W12_W13
        },
        572u => {
            Register.W14_W15
        },
        573u => {
            Register.W16_W17
        },
        574u => {
            Register.W18_W19
        },
        575u => {
            Register.W20_W21
        },
        576u => {
            Register.W22_W23
        },
        577u => {
            Register.W24_W25
        },
        578u => {
            Register.W26_W27
        },
        579u => {
            Register.W28_W29
        },
        580u => {
            Register.LR_XZR
        },
        581u => {
            Register.X28_FP
        },
        582u => {
            Register.X0_X1
        },
        583u => {
            Register.X2_X3
        },
        584u => {
            Register.X4_X5
        },
        585u => {
            Register.X6_X7
        },
        586u => {
            Register.X8_X9
        },
        587u => {
            Register.X10_X11
        },
        588u => {
            Register.X12_X13
        },
        589u => {
            Register.X14_X15
        },
        590u => {
            Register.X16_X17
        },
        591u => {
            Register.X18_X19
        },
        592u => {
            Register.X20_X21
        },
        593u => {
            Register.X22_X23
        },
        594u => {
            Register.X24_X25
        },
        595u => {
            Register.X26_X27
        },
        596u => {
            Register.Z0_Z1
        },
        597u => {
            Register.Z1_Z2
        },
        598u => {
            Register.Z2_Z3
        },
        599u => {
            Register.Z3_Z4
        },
        600u => {
            Register.Z4_Z5
        },
        601u => {
            Register.Z5_Z6
        },
        602u => {
            Register.Z6_Z7
        },
        603u => {
            Register.Z7_Z8
        },
        604u => {
            Register.Z8_Z9
        },
        605u => {
            Register.Z9_Z10
        },
        606u => {
            Register.Z10_Z11
        },
        607u => {
            Register.Z11_Z12
        },
        608u => {
            Register.Z12_Z13
        },
        609u => {
            Register.Z13_Z14
        },
        610u => {
            Register.Z14_Z15
        },
        611u => {
            Register.Z15_Z16
        },
        612u => {
            Register.Z16_Z17
        },
        613u => {
            Register.Z17_Z18
        },
        614u => {
            Register.Z18_Z19
        },
        615u => {
            Register.Z19_Z20
        },
        616u => {
            Register.Z20_Z21
        },
        617u => {
            Register.Z21_Z22
        },
        618u => {
            Register.Z22_Z23
        },
        619u => {
            Register.Z23_Z24
        },
        620u => {
            Register.Z24_Z25
        },
        621u => {
            Register.Z25_Z26
        },
        622u => {
            Register.Z26_Z27
        },
        623u => {
            Register.Z27_Z28
        },
        624u => {
            Register.Z28_Z29
        },
        625u => {
            Register.Z29_Z30
        },
        626u => {
            Register.Z30_Z31
        },
        627u => {
            Register.Z31_Z0
        },
        628u => {
            Register.Z0_Z1_Z2_Z3
        },
        629u => {
            Register.Z1_Z2_Z3_Z4
        },
        630u => {
            Register.Z2_Z3_Z4_Z5
        },
        631u => {
            Register.Z3_Z4_Z5_Z6
        },
        632u => {
            Register.Z4_Z5_Z6_Z7
        },
        633u => {
            Register.Z5_Z6_Z7_Z8
        },
        634u => {
            Register.Z6_Z7_Z8_Z9
        },
        635u => {
            Register.Z7_Z8_Z9_Z10
        },
        636u => {
            Register.Z8_Z9_Z10_Z11
        },
        637u => {
            Register.Z9_Z10_Z11_Z12
        },
        638u => {
            Register.Z10_Z11_Z12_Z13
        },
        639u => {
            Register.Z11_Z12_Z13_Z14
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_from_id_page5(value:USize):Register {
    match value do {
        640u => {
            Register.Z12_Z13_Z14_Z15
        },
        641u => {
            Register.Z13_Z14_Z15_Z16
        },
        642u => {
            Register.Z14_Z15_Z16_Z17
        },
        643u => {
            Register.Z15_Z16_Z17_Z18
        },
        644u => {
            Register.Z16_Z17_Z18_Z19
        },
        645u => {
            Register.Z17_Z18_Z19_Z20
        },
        646u => {
            Register.Z18_Z19_Z20_Z21
        },
        647u => {
            Register.Z19_Z20_Z21_Z22
        },
        648u => {
            Register.Z20_Z21_Z22_Z23
        },
        649u => {
            Register.Z21_Z22_Z23_Z24
        },
        650u => {
            Register.Z22_Z23_Z24_Z25
        },
        651u => {
            Register.Z23_Z24_Z25_Z26
        },
        652u => {
            Register.Z24_Z25_Z26_Z27
        },
        653u => {
            Register.Z25_Z26_Z27_Z28
        },
        654u => {
            Register.Z26_Z27_Z28_Z29
        },
        655u => {
            Register.Z27_Z28_Z29_Z30
        },
        656u => {
            Register.Z28_Z29_Z30_Z31
        },
        657u => {
            Register.Z29_Z30_Z31_Z0
        },
        658u => {
            Register.Z30_Z31_Z0_Z1
        },
        659u => {
            Register.Z31_Z0_Z1_Z2
        },
        660u => {
            Register.Z0_Z1_Z2
        },
        661u => {
            Register.Z1_Z2_Z3
        },
        662u => {
            Register.Z2_Z3_Z4
        },
        663u => {
            Register.Z3_Z4_Z5
        },
        664u => {
            Register.Z4_Z5_Z6
        },
        665u => {
            Register.Z5_Z6_Z7
        },
        666u => {
            Register.Z6_Z7_Z8
        },
        667u => {
            Register.Z7_Z8_Z9
        },
        668u => {
            Register.Z8_Z9_Z10
        },
        669u => {
            Register.Z9_Z10_Z11
        },
        670u => {
            Register.Z10_Z11_Z12
        },
        671u => {
            Register.Z11_Z12_Z13
        },
        672u => {
            Register.Z12_Z13_Z14
        },
        673u => {
            Register.Z13_Z14_Z15
        },
        674u => {
            Register.Z14_Z15_Z16
        },
        675u => {
            Register.Z15_Z16_Z17
        },
        676u => {
            Register.Z16_Z17_Z18
        },
        677u => {
            Register.Z17_Z18_Z19
        },
        678u => {
            Register.Z18_Z19_Z20
        },
        679u => {
            Register.Z19_Z20_Z21
        },
        680u => {
            Register.Z20_Z21_Z22
        },
        681u => {
            Register.Z21_Z22_Z23
        },
        682u => {
            Register.Z22_Z23_Z24
        },
        683u => {
            Register.Z23_Z24_Z25
        },
        684u => {
            Register.Z24_Z25_Z26
        },
        685u => {
            Register.Z25_Z26_Z27
        },
        686u => {
            Register.Z26_Z27_Z28
        },
        687u => {
            Register.Z27_Z28_Z29
        },
        688u => {
            Register.Z28_Z29_Z30
        },
        689u => {
            Register.Z29_Z30_Z31
        },
        690u => {
            Register.Z30_Z31_Z0
        },
        691u => {
            Register.Z31_Z0_Z1
        },
        692u => {
            Register.Z16_Z24
        },
        693u => {
            Register.Z17_Z25
        },
        694u => {
            Register.Z18_Z26
        },
        695u => {
            Register.Z19_Z27
        },
        696u => {
            Register.Z20_Z28
        },
        697u => {
            Register.Z21_Z29
        },
        698u => {
            Register.Z22_Z30
        },
        699u => {
            Register.Z23_Z31
        },
        700u => {
            Register.Z0_Z8
        },
        701u => {
            Register.Z1_Z9
        },
        702u => {
            Register.Z2_Z10
        },
        703u => {
            Register.Z3_Z11
        },
        704u => {
            Register.Z4_Z12
        },
        705u => {
            Register.Z5_Z13
        },
        706u => {
            Register.Z6_Z14
        },
        707u => {
            Register.Z7_Z15
        },
        708u => {
            Register.Z16_Z20_Z24_Z28
        },
        709u => {
            Register.Z17_Z21_Z25_Z29
        },
        710u => {
            Register.Z18_Z22_Z26_Z30
        },
        711u => {
            Register.Z19_Z23_Z27_Z31
        },
        712u => {
            Register.Z0_Z4_Z8_Z12
        },
        713u => {
            Register.Z1_Z5_Z9_Z13
        },
        714u => {
            Register.Z2_Z6_Z10_Z14
        },
        715u => {
            Register.Z3_Z7_Z11_Z15
        },
        716u => {
            Register.NUM_TARGET_REGS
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
        4u => {
            register_from_id_page4(value)
        },
        5u => {
            register_from_id_page5(value)
        },
        _ => {
            Register.Unknown
        },
    }
};
func register_catalog():names.Catalog {
    names.Catalog {
        used = 717u,
        lookup = $(index) {
            register_from_id(index).name()
        },
    }
};
impl Register {
    func asm_name(self):Str {
        match self do {
            Register.NoRegister => {
                Str("?")
            },
            Register.FFR => {
                Str("ffr")
            },
            Register.FP => {
                Str("x29")
            },
            Register.FPCR => {
                Str("fpcr")
            },
            Register.LR => {
                Str("x30")
            },
            Register.NZCV => {
                Str("nzcv")
            },
            Register.SP => {
                Str("sp")
            },
            Register.VG => {
                Str("vg")
            },
            Register.WSP => {
                Str("wsp")
            },
            Register.WZR => {
                Str("wzr")
            },
            Register.XZR => {
                Str("xzr")
            },
            Register.ZA => {
                Str("za")
            },
            Register.B0 => {
                Str("b0")
            },
            Register.B1 => {
                Str("b1")
            },
            Register.B2 => {
                Str("b2")
            },
            Register.B3 => {
                Str("b3")
            },
            Register.B4 => {
                Str("b4")
            },
            Register.B5 => {
                Str("b5")
            },
            Register.B6 => {
                Str("b6")
            },
            Register.B7 => {
                Str("b7")
            },
            Register.B8 => {
                Str("b8")
            },
            Register.B9 => {
                Str("b9")
            },
            Register.B10 => {
                Str("b10")
            },
            Register.B11 => {
                Str("b11")
            },
            Register.B12 => {
                Str("b12")
            },
            Register.B13 => {
                Str("b13")
            },
            Register.B14 => {
                Str("b14")
            },
            Register.B15 => {
                Str("b15")
            },
            Register.B16 => {
                Str("b16")
            },
            Register.B17 => {
                Str("b17")
            },
            Register.B18 => {
                Str("b18")
            },
            Register.B19 => {
                Str("b19")
            },
            Register.B20 => {
                Str("b20")
            },
            Register.B21 => {
                Str("b21")
            },
            Register.B22 => {
                Str("b22")
            },
            Register.B23 => {
                Str("b23")
            },
            Register.B24 => {
                Str("b24")
            },
            Register.B25 => {
                Str("b25")
            },
            Register.B26 => {
                Str("b26")
            },
            Register.B27 => {
                Str("b27")
            },
            Register.B28 => {
                Str("b28")
            },
            Register.B29 => {
                Str("b29")
            },
            Register.B30 => {
                Str("b30")
            },
            Register.B31 => {
                Str("b31")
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
            Register.H0 => {
                Str("h0")
            },
            Register.H1 => {
                Str("h1")
            },
            Register.H2 => {
                Str("h2")
            },
            Register.H3 => {
                Str("h3")
            },
            Register.H4 => {
                Str("h4")
            },
            Register.H5 => {
                Str("h5")
            },
            Register.H6 => {
                Str("h6")
            },
            Register.H7 => {
                Str("h7")
            },
            Register.H8 => {
                Str("h8")
            },
            Register.H9 => {
                Str("h9")
            },
            Register.H10 => {
                Str("h10")
            },
            Register.H11 => {
                Str("h11")
            },
            Register.H12 => {
                Str("h12")
            },
            Register.H13 => {
                Str("h13")
            },
            Register.H14 => {
                Str("h14")
            },
            Register.H15 => {
                Str("h15")
            },
            Register.H16 => {
                Str("h16")
            },
            Register.H17 => {
                Str("h17")
            },
            Register.H18 => {
                Str("h18")
            },
            Register.H19 => {
                Str("h19")
            },
            Register.H20 => {
                Str("h20")
            },
            Register.H21 => {
                Str("h21")
            },
            Register.H22 => {
                Str("h22")
            },
            Register.H23 => {
                Str("h23")
            },
            Register.H24 => {
                Str("h24")
            },
            Register.H25 => {
                Str("h25")
            },
            Register.H26 => {
                Str("h26")
            },
            Register.H27 => {
                Str("h27")
            },
            Register.H28 => {
                Str("h28")
            },
            Register.H29 => {
                Str("h29")
            },
            Register.H30 => {
                Str("h30")
            },
            Register.H31 => {
                Str("h31")
            },
            Register.P0 => {
                Str("p0")
            },
            Register.P1 => {
                Str("p1")
            },
            Register.P2 => {
                Str("p2")
            },
            Register.P3 => {
                Str("p3")
            },
            Register.P4 => {
                Str("p4")
            },
            Register.P5 => {
                Str("p5")
            },
            Register.P6 => {
                Str("p6")
            },
            Register.P7 => {
                Str("p7")
            },
            Register.P8 => {
                Str("p8")
            },
            Register.P9 => {
                Str("p9")
            },
            Register.P10 => {
                Str("p10")
            },
            Register.P11 => {
                Str("p11")
            },
            Register.P12 => {
                Str("p12")
            },
            Register.P13 => {
                Str("p13")
            },
            Register.P14 => {
                Str("p14")
            },
            Register.P15 => {
                Str("p15")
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
            _ => {
                self.asm_name_page1()
            },
        }
    };
    func asm_name_page1(self):Str {
        match self do {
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
            Register.Q16 => {
                Str("q16")
            },
            Register.Q17 => {
                Str("q17")
            },
            Register.Q18 => {
                Str("q18")
            },
            Register.Q19 => {
                Str("q19")
            },
            Register.Q20 => {
                Str("q20")
            },
            Register.Q21 => {
                Str("q21")
            },
            Register.Q22 => {
                Str("q22")
            },
            Register.Q23 => {
                Str("q23")
            },
            Register.Q24 => {
                Str("q24")
            },
            Register.Q25 => {
                Str("q25")
            },
            Register.Q26 => {
                Str("q26")
            },
            Register.Q27 => {
                Str("q27")
            },
            Register.Q28 => {
                Str("q28")
            },
            Register.Q29 => {
                Str("q29")
            },
            Register.Q30 => {
                Str("q30")
            },
            Register.Q31 => {
                Str("q31")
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
            Register.W0 => {
                Str("w0")
            },
            Register.W1 => {
                Str("w1")
            },
            Register.W2 => {
                Str("w2")
            },
            Register.W3 => {
                Str("w3")
            },
            Register.W4 => {
                Str("w4")
            },
            Register.W5 => {
                Str("w5")
            },
            Register.W6 => {
                Str("w6")
            },
            Register.W7 => {
                Str("w7")
            },
            Register.W8 => {
                Str("w8")
            },
            Register.W9 => {
                Str("w9")
            },
            Register.W10 => {
                Str("w10")
            },
            Register.W11 => {
                Str("w11")
            },
            Register.W12 => {
                Str("w12")
            },
            Register.W13 => {
                Str("w13")
            },
            Register.W14 => {
                Str("w14")
            },
            Register.W15 => {
                Str("w15")
            },
            Register.W16 => {
                Str("w16")
            },
            Register.W17 => {
                Str("w17")
            },
            Register.W18 => {
                Str("w18")
            },
            Register.W19 => {
                Str("w19")
            },
            Register.W20 => {
                Str("w20")
            },
            Register.W21 => {
                Str("w21")
            },
            Register.W22 => {
                Str("w22")
            },
            Register.W23 => {
                Str("w23")
            },
            Register.W24 => {
                Str("w24")
            },
            Register.W25 => {
                Str("w25")
            },
            Register.W26 => {
                Str("w26")
            },
            Register.W27 => {
                Str("w27")
            },
            Register.W28 => {
                Str("w28")
            },
            Register.W29 => {
                Str("w29")
            },
            Register.W30 => {
                Str("w30")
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
            Register.Z0 => {
                Str("z0")
            },
            Register.Z1 => {
                Str("z1")
            },
            Register.Z2 => {
                Str("z2")
            },
            Register.Z3 => {
                Str("z3")
            },
            Register.Z4 => {
                Str("z4")
            },
            Register.Z5 => {
                Str("z5")
            },
            Register.Z6 => {
                Str("z6")
            },
            Register.Z7 => {
                Str("z7")
            },
            _ => {
                self.asm_name_page2()
            },
        }
    };
    func asm_name_page2(self):Str {
        match self do {
            Register.Z8 => {
                Str("z8")
            },
            Register.Z9 => {
                Str("z9")
            },
            Register.Z10 => {
                Str("z10")
            },
            Register.Z11 => {
                Str("z11")
            },
            Register.Z12 => {
                Str("z12")
            },
            Register.Z13 => {
                Str("z13")
            },
            Register.Z14 => {
                Str("z14")
            },
            Register.Z15 => {
                Str("z15")
            },
            Register.Z16 => {
                Str("z16")
            },
            Register.Z17 => {
                Str("z17")
            },
            Register.Z18 => {
                Str("z18")
            },
            Register.Z19 => {
                Str("z19")
            },
            Register.Z20 => {
                Str("z20")
            },
            Register.Z21 => {
                Str("z21")
            },
            Register.Z22 => {
                Str("z22")
            },
            Register.Z23 => {
                Str("z23")
            },
            Register.Z24 => {
                Str("z24")
            },
            Register.Z25 => {
                Str("z25")
            },
            Register.Z26 => {
                Str("z26")
            },
            Register.Z27 => {
                Str("z27")
            },
            Register.Z28 => {
                Str("z28")
            },
            Register.Z29 => {
                Str("z29")
            },
            Register.Z30 => {
                Str("z30")
            },
            Register.Z31 => {
                Str("z31")
            },
            Register.ZAB0 => {
                Str("za0.b")
            },
            Register.ZAD0 => {
                Str("za0.d")
            },
            Register.ZAD1 => {
                Str("za1.d")
            },
            Register.ZAD2 => {
                Str("za2.d")
            },
            Register.ZAD3 => {
                Str("za3.d")
            },
            Register.ZAD4 => {
                Str("za4.d")
            },
            Register.ZAD5 => {
                Str("za5.d")
            },
            Register.ZAD6 => {
                Str("za6.d")
            },
            Register.ZAD7 => {
                Str("za7.d")
            },
            Register.ZAH0 => {
                Str("za0.h")
            },
            Register.ZAH1 => {
                Str("za1.h")
            },
            Register.ZAQ0 => {
                Str("za0.q")
            },
            Register.ZAQ1 => {
                Str("za1.q")
            },
            Register.ZAQ2 => {
                Str("za2.q")
            },
            Register.ZAQ3 => {
                Str("za3.q")
            },
            Register.ZAQ4 => {
                Str("za4.q")
            },
            Register.ZAQ5 => {
                Str("za5.q")
            },
            Register.ZAQ6 => {
                Str("za6.q")
            },
            Register.ZAQ7 => {
                Str("za7.q")
            },
            Register.ZAQ8 => {
                Str("za8.q")
            },
            Register.ZAQ9 => {
                Str("za9.q")
            },
            Register.ZAQ10 => {
                Str("za10.q")
            },
            Register.ZAQ11 => {
                Str("za11.q")
            },
            Register.ZAQ12 => {
                Str("za12.q")
            },
            Register.ZAQ13 => {
                Str("za13.q")
            },
            Register.ZAQ14 => {
                Str("za14.q")
            },
            Register.ZAQ15 => {
                Str("za15.q")
            },
            Register.ZAS0 => {
                Str("za0.s")
            },
            Register.ZAS1 => {
                Str("za1.s")
            },
            Register.ZAS2 => {
                Str("za2.s")
            },
            Register.ZAS3 => {
                Str("za3.s")
            },
            Register.ZT0 => {
                Str("zt0")
            },
            Register.Z0_HI => {
                Str("z0_hi")
            },
            Register.Z1_HI => {
                Str("z1_hi")
            },
            Register.Z2_HI => {
                Str("z2_hi")
            },
            Register.Z3_HI => {
                Str("z3_hi")
            },
            Register.Z4_HI => {
                Str("z4_hi")
            },
            Register.Z5_HI => {
                Str("z5_hi")
            },
            Register.Z6_HI => {
                Str("z6_hi")
            },
            Register.Z7_HI => {
                Str("z7_hi")
            },
            Register.Z8_HI => {
                Str("z8_hi")
            },
            Register.Z9_HI => {
                Str("z9_hi")
            },
            Register.Z10_HI => {
                Str("z10_hi")
            },
            Register.Z11_HI => {
                Str("z11_hi")
            },
            Register.Z12_HI => {
                Str("z12_hi")
            },
            Register.Z13_HI => {
                Str("z13_hi")
            },
            Register.Z14_HI => {
                Str("z14_hi")
            },
            Register.Z15_HI => {
                Str("z15_hi")
            },
            Register.Z16_HI => {
                Str("z16_hi")
            },
            Register.Z17_HI => {
                Str("z17_hi")
            },
            Register.Z18_HI => {
                Str("z18_hi")
            },
            Register.Z19_HI => {
                Str("z19_hi")
            },
            Register.Z20_HI => {
                Str("z20_hi")
            },
            Register.Z21_HI => {
                Str("z21_hi")
            },
            Register.Z22_HI => {
                Str("z22_hi")
            },
            Register.Z23_HI => {
                Str("z23_hi")
            },
            Register.Z24_HI => {
                Str("z24_hi")
            },
            Register.Z25_HI => {
                Str("z25_hi")
            },
            Register.Z26_HI => {
                Str("z26_hi")
            },
            Register.Z27_HI => {
                Str("z27_hi")
            },
            Register.Z28_HI => {
                Str("z28_hi")
            },
            Register.Z29_HI => {
                Str("z29_hi")
            },
            Register.Z30_HI => {
                Str("z30_hi")
            },
            Register.Z31_HI => {
                Str("z31_hi")
            },
            Register.D0_D1 => {
                Str("D0_D1")
            },
            Register.D1_D2 => {
                Str("D1_D2")
            },
            Register.D2_D3 => {
                Str("D2_D3")
            },
            Register.D3_D4 => {
                Str("D3_D4")
            },
            Register.D4_D5 => {
                Str("D4_D5")
            },
            Register.D5_D6 => {
                Str("D5_D6")
            },
            Register.D6_D7 => {
                Str("D6_D7")
            },
            Register.D7_D8 => {
                Str("D7_D8")
            },
            Register.D8_D9 => {
                Str("D8_D9")
            },
            Register.D9_D10 => {
                Str("D9_D10")
            },
            Register.D10_D11 => {
                Str("D10_D11")
            },
            Register.D11_D12 => {
                Str("D11_D12")
            },
            Register.D12_D13 => {
                Str("D12_D13")
            },
            Register.D13_D14 => {
                Str("D13_D14")
            },
            Register.D14_D15 => {
                Str("D14_D15")
            },
            Register.D15_D16 => {
                Str("D15_D16")
            },
            Register.D16_D17 => {
                Str("D16_D17")
            },
            Register.D17_D18 => {
                Str("D17_D18")
            },
            Register.D18_D19 => {
                Str("D18_D19")
            },
            Register.D19_D20 => {
                Str("D19_D20")
            },
            Register.D20_D21 => {
                Str("D20_D21")
            },
            Register.D21_D22 => {
                Str("D21_D22")
            },
            Register.D22_D23 => {
                Str("D22_D23")
            },
            Register.D23_D24 => {
                Str("D23_D24")
            },
            Register.D24_D25 => {
                Str("D24_D25")
            },
            Register.D25_D26 => {
                Str("D25_D26")
            },
            Register.D26_D27 => {
                Str("D26_D27")
            },
            Register.D27_D28 => {
                Str("D27_D28")
            },
            Register.D28_D29 => {
                Str("D28_D29")
            },
            Register.D29_D30 => {
                Str("D29_D30")
            },
            Register.D30_D31 => {
                Str("D30_D31")
            },
            Register.D31_D0 => {
                Str("D31_D0")
            },
            Register.D0_D1_D2_D3 => {
                Str("D0_D1_D2_D3")
            },
            Register.D1_D2_D3_D4 => {
                Str("D1_D2_D3_D4")
            },
            Register.D2_D3_D4_D5 => {
                Str("D2_D3_D4_D5")
            },
            Register.D3_D4_D5_D6 => {
                Str("D3_D4_D5_D6")
            },
            Register.D4_D5_D6_D7 => {
                Str("D4_D5_D6_D7")
            },
            Register.D5_D6_D7_D8 => {
                Str("D5_D6_D7_D8")
            },
            Register.D6_D7_D8_D9 => {
                Str("D6_D7_D8_D9")
            },
            Register.D7_D8_D9_D10 => {
                Str("D7_D8_D9_D10")
            },
            _ => {
                self.asm_name_page3()
            },
        }
    };
    func asm_name_page3(self):Str {
        match self do {
            Register.D8_D9_D10_D11 => {
                Str("D8_D9_D10_D11")
            },
            Register.D9_D10_D11_D12 => {
                Str("D9_D10_D11_D12")
            },
            Register.D10_D11_D12_D13 => {
                Str("D10_D11_D12_D13")
            },
            Register.D11_D12_D13_D14 => {
                Str("D11_D12_D13_D14")
            },
            Register.D12_D13_D14_D15 => {
                Str("D12_D13_D14_D15")
            },
            Register.D13_D14_D15_D16 => {
                Str("D13_D14_D15_D16")
            },
            Register.D14_D15_D16_D17 => {
                Str("D14_D15_D16_D17")
            },
            Register.D15_D16_D17_D18 => {
                Str("D15_D16_D17_D18")
            },
            Register.D16_D17_D18_D19 => {
                Str("D16_D17_D18_D19")
            },
            Register.D17_D18_D19_D20 => {
                Str("D17_D18_D19_D20")
            },
            Register.D18_D19_D20_D21 => {
                Str("D18_D19_D20_D21")
            },
            Register.D19_D20_D21_D22 => {
                Str("D19_D20_D21_D22")
            },
            Register.D20_D21_D22_D23 => {
                Str("D20_D21_D22_D23")
            },
            Register.D21_D22_D23_D24 => {
                Str("D21_D22_D23_D24")
            },
            Register.D22_D23_D24_D25 => {
                Str("D22_D23_D24_D25")
            },
            Register.D23_D24_D25_D26 => {
                Str("D23_D24_D25_D26")
            },
            Register.D24_D25_D26_D27 => {
                Str("D24_D25_D26_D27")
            },
            Register.D25_D26_D27_D28 => {
                Str("D25_D26_D27_D28")
            },
            Register.D26_D27_D28_D29 => {
                Str("D26_D27_D28_D29")
            },
            Register.D27_D28_D29_D30 => {
                Str("D27_D28_D29_D30")
            },
            Register.D28_D29_D30_D31 => {
                Str("D28_D29_D30_D31")
            },
            Register.D29_D30_D31_D0 => {
                Str("D29_D30_D31_D0")
            },
            Register.D30_D31_D0_D1 => {
                Str("D30_D31_D0_D1")
            },
            Register.D31_D0_D1_D2 => {
                Str("D31_D0_D1_D2")
            },
            Register.D0_D1_D2 => {
                Str("D0_D1_D2")
            },
            Register.D1_D2_D3 => {
                Str("D1_D2_D3")
            },
            Register.D2_D3_D4 => {
                Str("D2_D3_D4")
            },
            Register.D3_D4_D5 => {
                Str("D3_D4_D5")
            },
            Register.D4_D5_D6 => {
                Str("D4_D5_D6")
            },
            Register.D5_D6_D7 => {
                Str("D5_D6_D7")
            },
            Register.D6_D7_D8 => {
                Str("D6_D7_D8")
            },
            Register.D7_D8_D9 => {
                Str("D7_D8_D9")
            },
            Register.D8_D9_D10 => {
                Str("D8_D9_D10")
            },
            Register.D9_D10_D11 => {
                Str("D9_D10_D11")
            },
            Register.D10_D11_D12 => {
                Str("D10_D11_D12")
            },
            Register.D11_D12_D13 => {
                Str("D11_D12_D13")
            },
            Register.D12_D13_D14 => {
                Str("D12_D13_D14")
            },
            Register.D13_D14_D15 => {
                Str("D13_D14_D15")
            },
            Register.D14_D15_D16 => {
                Str("D14_D15_D16")
            },
            Register.D15_D16_D17 => {
                Str("D15_D16_D17")
            },
            Register.D16_D17_D18 => {
                Str("D16_D17_D18")
            },
            Register.D17_D18_D19 => {
                Str("D17_D18_D19")
            },
            Register.D18_D19_D20 => {
                Str("D18_D19_D20")
            },
            Register.D19_D20_D21 => {
                Str("D19_D20_D21")
            },
            Register.D20_D21_D22 => {
                Str("D20_D21_D22")
            },
            Register.D21_D22_D23 => {
                Str("D21_D22_D23")
            },
            Register.D22_D23_D24 => {
                Str("D22_D23_D24")
            },
            Register.D23_D24_D25 => {
                Str("D23_D24_D25")
            },
            Register.D24_D25_D26 => {
                Str("D24_D25_D26")
            },
            Register.D25_D26_D27 => {
                Str("D25_D26_D27")
            },
            Register.D26_D27_D28 => {
                Str("D26_D27_D28")
            },
            Register.D27_D28_D29 => {
                Str("D27_D28_D29")
            },
            Register.D28_D29_D30 => {
                Str("D28_D29_D30")
            },
            Register.D29_D30_D31 => {
                Str("D29_D30_D31")
            },
            Register.D30_D31_D0 => {
                Str("D30_D31_D0")
            },
            Register.D31_D0_D1 => {
                Str("D31_D0_D1")
            },
            Register.P0_P1 => {
                Str("P0_P1")
            },
            Register.P1_P2 => {
                Str("P1_P2")
            },
            Register.P2_P3 => {
                Str("P2_P3")
            },
            Register.P3_P4 => {
                Str("P3_P4")
            },
            Register.P4_P5 => {
                Str("P4_P5")
            },
            Register.P5_P6 => {
                Str("P5_P6")
            },
            Register.P6_P7 => {
                Str("P6_P7")
            },
            Register.P7_P8 => {
                Str("P7_P8")
            },
            Register.P8_P9 => {
                Str("P8_P9")
            },
            Register.P9_P10 => {
                Str("P9_P10")
            },
            Register.P10_P11 => {
                Str("P10_P11")
            },
            Register.P11_P12 => {
                Str("P11_P12")
            },
            Register.P12_P13 => {
                Str("P12_P13")
            },
            Register.P13_P14 => {
                Str("P13_P14")
            },
            Register.P14_P15 => {
                Str("P14_P15")
            },
            Register.P15_P0 => {
                Str("P15_P0")
            },
            Register.Q0_Q1 => {
                Str("Q0_Q1")
            },
            Register.Q1_Q2 => {
                Str("Q1_Q2")
            },
            Register.Q2_Q3 => {
                Str("Q2_Q3")
            },
            Register.Q3_Q4 => {
                Str("Q3_Q4")
            },
            Register.Q4_Q5 => {
                Str("Q4_Q5")
            },
            Register.Q5_Q6 => {
                Str("Q5_Q6")
            },
            Register.Q6_Q7 => {
                Str("Q6_Q7")
            },
            Register.Q7_Q8 => {
                Str("Q7_Q8")
            },
            Register.Q8_Q9 => {
                Str("Q8_Q9")
            },
            Register.Q9_Q10 => {
                Str("Q9_Q10")
            },
            Register.Q10_Q11 => {
                Str("Q10_Q11")
            },
            Register.Q11_Q12 => {
                Str("Q11_Q12")
            },
            Register.Q12_Q13 => {
                Str("Q12_Q13")
            },
            Register.Q13_Q14 => {
                Str("Q13_Q14")
            },
            Register.Q14_Q15 => {
                Str("Q14_Q15")
            },
            Register.Q15_Q16 => {
                Str("Q15_Q16")
            },
            Register.Q16_Q17 => {
                Str("Q16_Q17")
            },
            Register.Q17_Q18 => {
                Str("Q17_Q18")
            },
            Register.Q18_Q19 => {
                Str("Q18_Q19")
            },
            Register.Q19_Q20 => {
                Str("Q19_Q20")
            },
            Register.Q20_Q21 => {
                Str("Q20_Q21")
            },
            Register.Q21_Q22 => {
                Str("Q21_Q22")
            },
            Register.Q22_Q23 => {
                Str("Q22_Q23")
            },
            Register.Q23_Q24 => {
                Str("Q23_Q24")
            },
            Register.Q24_Q25 => {
                Str("Q24_Q25")
            },
            Register.Q25_Q26 => {
                Str("Q25_Q26")
            },
            Register.Q26_Q27 => {
                Str("Q26_Q27")
            },
            Register.Q27_Q28 => {
                Str("Q27_Q28")
            },
            Register.Q28_Q29 => {
                Str("Q28_Q29")
            },
            Register.Q29_Q30 => {
                Str("Q29_Q30")
            },
            Register.Q30_Q31 => {
                Str("Q30_Q31")
            },
            Register.Q31_Q0 => {
                Str("Q31_Q0")
            },
            Register.Q0_Q1_Q2_Q3 => {
                Str("Q0_Q1_Q2_Q3")
            },
            Register.Q1_Q2_Q3_Q4 => {
                Str("Q1_Q2_Q3_Q4")
            },
            Register.Q2_Q3_Q4_Q5 => {
                Str("Q2_Q3_Q4_Q5")
            },
            Register.Q3_Q4_Q5_Q6 => {
                Str("Q3_Q4_Q5_Q6")
            },
            Register.Q4_Q5_Q6_Q7 => {
                Str("Q4_Q5_Q6_Q7")
            },
            Register.Q5_Q6_Q7_Q8 => {
                Str("Q5_Q6_Q7_Q8")
            },
            Register.Q6_Q7_Q8_Q9 => {
                Str("Q6_Q7_Q8_Q9")
            },
            Register.Q7_Q8_Q9_Q10 => {
                Str("Q7_Q8_Q9_Q10")
            },
            Register.Q8_Q9_Q10_Q11 => {
                Str("Q8_Q9_Q10_Q11")
            },
            Register.Q9_Q10_Q11_Q12 => {
                Str("Q9_Q10_Q11_Q12")
            },
            Register.Q10_Q11_Q12_Q13 => {
                Str("Q10_Q11_Q12_Q13")
            },
            Register.Q11_Q12_Q13_Q14 => {
                Str("Q11_Q12_Q13_Q14")
            },
            Register.Q12_Q13_Q14_Q15 => {
                Str("Q12_Q13_Q14_Q15")
            },
            Register.Q13_Q14_Q15_Q16 => {
                Str("Q13_Q14_Q15_Q16")
            },
            Register.Q14_Q15_Q16_Q17 => {
                Str("Q14_Q15_Q16_Q17")
            },
            Register.Q15_Q16_Q17_Q18 => {
                Str("Q15_Q16_Q17_Q18")
            },
            Register.Q16_Q17_Q18_Q19 => {
                Str("Q16_Q17_Q18_Q19")
            },
            Register.Q17_Q18_Q19_Q20 => {
                Str("Q17_Q18_Q19_Q20")
            },
            Register.Q18_Q19_Q20_Q21 => {
                Str("Q18_Q19_Q20_Q21")
            },
            Register.Q19_Q20_Q21_Q22 => {
                Str("Q19_Q20_Q21_Q22")
            },
            Register.Q20_Q21_Q22_Q23 => {
                Str("Q20_Q21_Q22_Q23")
            },
            Register.Q21_Q22_Q23_Q24 => {
                Str("Q21_Q22_Q23_Q24")
            },
            Register.Q22_Q23_Q24_Q25 => {
                Str("Q22_Q23_Q24_Q25")
            },
            Register.Q23_Q24_Q25_Q26 => {
                Str("Q23_Q24_Q25_Q26")
            },
            _ => {
                self.asm_name_page4()
            },
        }
    };
    func asm_name_page4(self):Str {
        match self do {
            Register.Q24_Q25_Q26_Q27 => {
                Str("Q24_Q25_Q26_Q27")
            },
            Register.Q25_Q26_Q27_Q28 => {
                Str("Q25_Q26_Q27_Q28")
            },
            Register.Q26_Q27_Q28_Q29 => {
                Str("Q26_Q27_Q28_Q29")
            },
            Register.Q27_Q28_Q29_Q30 => {
                Str("Q27_Q28_Q29_Q30")
            },
            Register.Q28_Q29_Q30_Q31 => {
                Str("Q28_Q29_Q30_Q31")
            },
            Register.Q29_Q30_Q31_Q0 => {
                Str("Q29_Q30_Q31_Q0")
            },
            Register.Q30_Q31_Q0_Q1 => {
                Str("Q30_Q31_Q0_Q1")
            },
            Register.Q31_Q0_Q1_Q2 => {
                Str("Q31_Q0_Q1_Q2")
            },
            Register.Q0_Q1_Q2 => {
                Str("Q0_Q1_Q2")
            },
            Register.Q1_Q2_Q3 => {
                Str("Q1_Q2_Q3")
            },
            Register.Q2_Q3_Q4 => {
                Str("Q2_Q3_Q4")
            },
            Register.Q3_Q4_Q5 => {
                Str("Q3_Q4_Q5")
            },
            Register.Q4_Q5_Q6 => {
                Str("Q4_Q5_Q6")
            },
            Register.Q5_Q6_Q7 => {
                Str("Q5_Q6_Q7")
            },
            Register.Q6_Q7_Q8 => {
                Str("Q6_Q7_Q8")
            },
            Register.Q7_Q8_Q9 => {
                Str("Q7_Q8_Q9")
            },
            Register.Q8_Q9_Q10 => {
                Str("Q8_Q9_Q10")
            },
            Register.Q9_Q10_Q11 => {
                Str("Q9_Q10_Q11")
            },
            Register.Q10_Q11_Q12 => {
                Str("Q10_Q11_Q12")
            },
            Register.Q11_Q12_Q13 => {
                Str("Q11_Q12_Q13")
            },
            Register.Q12_Q13_Q14 => {
                Str("Q12_Q13_Q14")
            },
            Register.Q13_Q14_Q15 => {
                Str("Q13_Q14_Q15")
            },
            Register.Q14_Q15_Q16 => {
                Str("Q14_Q15_Q16")
            },
            Register.Q15_Q16_Q17 => {
                Str("Q15_Q16_Q17")
            },
            Register.Q16_Q17_Q18 => {
                Str("Q16_Q17_Q18")
            },
            Register.Q17_Q18_Q19 => {
                Str("Q17_Q18_Q19")
            },
            Register.Q18_Q19_Q20 => {
                Str("Q18_Q19_Q20")
            },
            Register.Q19_Q20_Q21 => {
                Str("Q19_Q20_Q21")
            },
            Register.Q20_Q21_Q22 => {
                Str("Q20_Q21_Q22")
            },
            Register.Q21_Q22_Q23 => {
                Str("Q21_Q22_Q23")
            },
            Register.Q22_Q23_Q24 => {
                Str("Q22_Q23_Q24")
            },
            Register.Q23_Q24_Q25 => {
                Str("Q23_Q24_Q25")
            },
            Register.Q24_Q25_Q26 => {
                Str("Q24_Q25_Q26")
            },
            Register.Q25_Q26_Q27 => {
                Str("Q25_Q26_Q27")
            },
            Register.Q26_Q27_Q28 => {
                Str("Q26_Q27_Q28")
            },
            Register.Q27_Q28_Q29 => {
                Str("Q27_Q28_Q29")
            },
            Register.Q28_Q29_Q30 => {
                Str("Q28_Q29_Q30")
            },
            Register.Q29_Q30_Q31 => {
                Str("Q29_Q30_Q31")
            },
            Register.Q30_Q31_Q0 => {
                Str("Q30_Q31_Q0")
            },
            Register.Q31_Q0_Q1 => {
                Str("Q31_Q0_Q1")
            },
            Register.X22_X23_X24_X25_X26_X27_X28_FP => {
                Str("X22_X23_X24_X25_X26_X27_X28_FP")
            },
            Register.X0_X1_X2_X3_X4_X5_X6_X7 => {
                Str("X0_X1_X2_X3_X4_X5_X6_X7")
            },
            Register.X2_X3_X4_X5_X6_X7_X8_X9 => {
                Str("X2_X3_X4_X5_X6_X7_X8_X9")
            },
            Register.X4_X5_X6_X7_X8_X9_X10_X11 => {
                Str("X4_X5_X6_X7_X8_X9_X10_X11")
            },
            Register.X6_X7_X8_X9_X10_X11_X12_X13 => {
                Str("X6_X7_X8_X9_X10_X11_X12_X13")
            },
            Register.X8_X9_X10_X11_X12_X13_X14_X15 => {
                Str("X8_X9_X10_X11_X12_X13_X14_X15")
            },
            Register.X10_X11_X12_X13_X14_X15_X16_X17 => {
                Str("X10_X11_X12_X13_X14_X15_X16_X17")
            },
            Register.X12_X13_X14_X15_X16_X17_X18_X19 => {
                Str("X12_X13_X14_X15_X16_X17_X18_X19")
            },
            Register.X14_X15_X16_X17_X18_X19_X20_X21 => {
                Str("X14_X15_X16_X17_X18_X19_X20_X21")
            },
            Register.X16_X17_X18_X19_X20_X21_X22_X23 => {
                Str("X16_X17_X18_X19_X20_X21_X22_X23")
            },
            Register.X18_X19_X20_X21_X22_X23_X24_X25 => {
                Str("X18_X19_X20_X21_X22_X23_X24_X25")
            },
            Register.X20_X21_X22_X23_X24_X25_X26_X27 => {
                Str("X20_X21_X22_X23_X24_X25_X26_X27")
            },
            Register.W30_WZR => {
                Str("W30_WZR")
            },
            Register.W0_W1 => {
                Str("W0_W1")
            },
            Register.W2_W3 => {
                Str("W2_W3")
            },
            Register.W4_W5 => {
                Str("W4_W5")
            },
            Register.W6_W7 => {
                Str("W6_W7")
            },
            Register.W8_W9 => {
                Str("W8_W9")
            },
            Register.W10_W11 => {
                Str("W10_W11")
            },
            Register.W12_W13 => {
                Str("W12_W13")
            },
            Register.W14_W15 => {
                Str("W14_W15")
            },
            Register.W16_W17 => {
                Str("W16_W17")
            },
            Register.W18_W19 => {
                Str("W18_W19")
            },
            Register.W20_W21 => {
                Str("W20_W21")
            },
            Register.W22_W23 => {
                Str("W22_W23")
            },
            Register.W24_W25 => {
                Str("W24_W25")
            },
            Register.W26_W27 => {
                Str("W26_W27")
            },
            Register.W28_W29 => {
                Str("W28_W29")
            },
            Register.LR_XZR => {
                Str("LR_XZR")
            },
            Register.X28_FP => {
                Str("X28_FP")
            },
            Register.X0_X1 => {
                Str("X0_X1")
            },
            Register.X2_X3 => {
                Str("X2_X3")
            },
            Register.X4_X5 => {
                Str("X4_X5")
            },
            Register.X6_X7 => {
                Str("X6_X7")
            },
            Register.X8_X9 => {
                Str("X8_X9")
            },
            Register.X10_X11 => {
                Str("X10_X11")
            },
            Register.X12_X13 => {
                Str("X12_X13")
            },
            Register.X14_X15 => {
                Str("X14_X15")
            },
            Register.X16_X17 => {
                Str("X16_X17")
            },
            Register.X18_X19 => {
                Str("X18_X19")
            },
            Register.X20_X21 => {
                Str("X20_X21")
            },
            Register.X22_X23 => {
                Str("X22_X23")
            },
            Register.X24_X25 => {
                Str("X24_X25")
            },
            Register.X26_X27 => {
                Str("X26_X27")
            },
            Register.Z0_Z1 => {
                Str("Z0_Z1")
            },
            Register.Z1_Z2 => {
                Str("Z1_Z2")
            },
            Register.Z2_Z3 => {
                Str("Z2_Z3")
            },
            Register.Z3_Z4 => {
                Str("Z3_Z4")
            },
            Register.Z4_Z5 => {
                Str("Z4_Z5")
            },
            Register.Z5_Z6 => {
                Str("Z5_Z6")
            },
            Register.Z6_Z7 => {
                Str("Z6_Z7")
            },
            Register.Z7_Z8 => {
                Str("Z7_Z8")
            },
            Register.Z8_Z9 => {
                Str("Z8_Z9")
            },
            Register.Z9_Z10 => {
                Str("Z9_Z10")
            },
            Register.Z10_Z11 => {
                Str("Z10_Z11")
            },
            Register.Z11_Z12 => {
                Str("Z11_Z12")
            },
            Register.Z12_Z13 => {
                Str("Z12_Z13")
            },
            Register.Z13_Z14 => {
                Str("Z13_Z14")
            },
            Register.Z14_Z15 => {
                Str("Z14_Z15")
            },
            Register.Z15_Z16 => {
                Str("Z15_Z16")
            },
            Register.Z16_Z17 => {
                Str("Z16_Z17")
            },
            Register.Z17_Z18 => {
                Str("Z17_Z18")
            },
            Register.Z18_Z19 => {
                Str("Z18_Z19")
            },
            Register.Z19_Z20 => {
                Str("Z19_Z20")
            },
            Register.Z20_Z21 => {
                Str("Z20_Z21")
            },
            Register.Z21_Z22 => {
                Str("Z21_Z22")
            },
            Register.Z22_Z23 => {
                Str("Z22_Z23")
            },
            Register.Z23_Z24 => {
                Str("Z23_Z24")
            },
            Register.Z24_Z25 => {
                Str("Z24_Z25")
            },
            Register.Z25_Z26 => {
                Str("Z25_Z26")
            },
            Register.Z26_Z27 => {
                Str("Z26_Z27")
            },
            Register.Z27_Z28 => {
                Str("Z27_Z28")
            },
            Register.Z28_Z29 => {
                Str("Z28_Z29")
            },
            Register.Z29_Z30 => {
                Str("Z29_Z30")
            },
            Register.Z30_Z31 => {
                Str("Z30_Z31")
            },
            Register.Z31_Z0 => {
                Str("Z31_Z0")
            },
            Register.Z0_Z1_Z2_Z3 => {
                Str("Z0_Z1_Z2_Z3")
            },
            Register.Z1_Z2_Z3_Z4 => {
                Str("Z1_Z2_Z3_Z4")
            },
            Register.Z2_Z3_Z4_Z5 => {
                Str("Z2_Z3_Z4_Z5")
            },
            Register.Z3_Z4_Z5_Z6 => {
                Str("Z3_Z4_Z5_Z6")
            },
            Register.Z4_Z5_Z6_Z7 => {
                Str("Z4_Z5_Z6_Z7")
            },
            Register.Z5_Z6_Z7_Z8 => {
                Str("Z5_Z6_Z7_Z8")
            },
            Register.Z6_Z7_Z8_Z9 => {
                Str("Z6_Z7_Z8_Z9")
            },
            Register.Z7_Z8_Z9_Z10 => {
                Str("Z7_Z8_Z9_Z10")
            },
            Register.Z8_Z9_Z10_Z11 => {
                Str("Z8_Z9_Z10_Z11")
            },
            Register.Z9_Z10_Z11_Z12 => {
                Str("Z9_Z10_Z11_Z12")
            },
            Register.Z10_Z11_Z12_Z13 => {
                Str("Z10_Z11_Z12_Z13")
            },
            Register.Z11_Z12_Z13_Z14 => {
                Str("Z11_Z12_Z13_Z14")
            },
            _ => {
                self.asm_name_page5()
            },
        }
    };
    func asm_name_page5(self):Str {
        match self do {
            Register.Z12_Z13_Z14_Z15 => {
                Str("Z12_Z13_Z14_Z15")
            },
            Register.Z13_Z14_Z15_Z16 => {
                Str("Z13_Z14_Z15_Z16")
            },
            Register.Z14_Z15_Z16_Z17 => {
                Str("Z14_Z15_Z16_Z17")
            },
            Register.Z15_Z16_Z17_Z18 => {
                Str("Z15_Z16_Z17_Z18")
            },
            Register.Z16_Z17_Z18_Z19 => {
                Str("Z16_Z17_Z18_Z19")
            },
            Register.Z17_Z18_Z19_Z20 => {
                Str("Z17_Z18_Z19_Z20")
            },
            Register.Z18_Z19_Z20_Z21 => {
                Str("Z18_Z19_Z20_Z21")
            },
            Register.Z19_Z20_Z21_Z22 => {
                Str("Z19_Z20_Z21_Z22")
            },
            Register.Z20_Z21_Z22_Z23 => {
                Str("Z20_Z21_Z22_Z23")
            },
            Register.Z21_Z22_Z23_Z24 => {
                Str("Z21_Z22_Z23_Z24")
            },
            Register.Z22_Z23_Z24_Z25 => {
                Str("Z22_Z23_Z24_Z25")
            },
            Register.Z23_Z24_Z25_Z26 => {
                Str("Z23_Z24_Z25_Z26")
            },
            Register.Z24_Z25_Z26_Z27 => {
                Str("Z24_Z25_Z26_Z27")
            },
            Register.Z25_Z26_Z27_Z28 => {
                Str("Z25_Z26_Z27_Z28")
            },
            Register.Z26_Z27_Z28_Z29 => {
                Str("Z26_Z27_Z28_Z29")
            },
            Register.Z27_Z28_Z29_Z30 => {
                Str("Z27_Z28_Z29_Z30")
            },
            Register.Z28_Z29_Z30_Z31 => {
                Str("Z28_Z29_Z30_Z31")
            },
            Register.Z29_Z30_Z31_Z0 => {
                Str("Z29_Z30_Z31_Z0")
            },
            Register.Z30_Z31_Z0_Z1 => {
                Str("Z30_Z31_Z0_Z1")
            },
            Register.Z31_Z0_Z1_Z2 => {
                Str("Z31_Z0_Z1_Z2")
            },
            Register.Z0_Z1_Z2 => {
                Str("Z0_Z1_Z2")
            },
            Register.Z1_Z2_Z3 => {
                Str("Z1_Z2_Z3")
            },
            Register.Z2_Z3_Z4 => {
                Str("Z2_Z3_Z4")
            },
            Register.Z3_Z4_Z5 => {
                Str("Z3_Z4_Z5")
            },
            Register.Z4_Z5_Z6 => {
                Str("Z4_Z5_Z6")
            },
            Register.Z5_Z6_Z7 => {
                Str("Z5_Z6_Z7")
            },
            Register.Z6_Z7_Z8 => {
                Str("Z6_Z7_Z8")
            },
            Register.Z7_Z8_Z9 => {
                Str("Z7_Z8_Z9")
            },
            Register.Z8_Z9_Z10 => {
                Str("Z8_Z9_Z10")
            },
            Register.Z9_Z10_Z11 => {
                Str("Z9_Z10_Z11")
            },
            Register.Z10_Z11_Z12 => {
                Str("Z10_Z11_Z12")
            },
            Register.Z11_Z12_Z13 => {
                Str("Z11_Z12_Z13")
            },
            Register.Z12_Z13_Z14 => {
                Str("Z12_Z13_Z14")
            },
            Register.Z13_Z14_Z15 => {
                Str("Z13_Z14_Z15")
            },
            Register.Z14_Z15_Z16 => {
                Str("Z14_Z15_Z16")
            },
            Register.Z15_Z16_Z17 => {
                Str("Z15_Z16_Z17")
            },
            Register.Z16_Z17_Z18 => {
                Str("Z16_Z17_Z18")
            },
            Register.Z17_Z18_Z19 => {
                Str("Z17_Z18_Z19")
            },
            Register.Z18_Z19_Z20 => {
                Str("Z18_Z19_Z20")
            },
            Register.Z19_Z20_Z21 => {
                Str("Z19_Z20_Z21")
            },
            Register.Z20_Z21_Z22 => {
                Str("Z20_Z21_Z22")
            },
            Register.Z21_Z22_Z23 => {
                Str("Z21_Z22_Z23")
            },
            Register.Z22_Z23_Z24 => {
                Str("Z22_Z23_Z24")
            },
            Register.Z23_Z24_Z25 => {
                Str("Z23_Z24_Z25")
            },
            Register.Z24_Z25_Z26 => {
                Str("Z24_Z25_Z26")
            },
            Register.Z25_Z26_Z27 => {
                Str("Z25_Z26_Z27")
            },
            Register.Z26_Z27_Z28 => {
                Str("Z26_Z27_Z28")
            },
            Register.Z27_Z28_Z29 => {
                Str("Z27_Z28_Z29")
            },
            Register.Z28_Z29_Z30 => {
                Str("Z28_Z29_Z30")
            },
            Register.Z29_Z30_Z31 => {
                Str("Z29_Z30_Z31")
            },
            Register.Z30_Z31_Z0 => {
                Str("Z30_Z31_Z0")
            },
            Register.Z31_Z0_Z1 => {
                Str("Z31_Z0_Z1")
            },
            Register.Z16_Z24 => {
                Str("Z16_Z24")
            },
            Register.Z17_Z25 => {
                Str("Z17_Z25")
            },
            Register.Z18_Z26 => {
                Str("Z18_Z26")
            },
            Register.Z19_Z27 => {
                Str("Z19_Z27")
            },
            Register.Z20_Z28 => {
                Str("Z20_Z28")
            },
            Register.Z21_Z29 => {
                Str("Z21_Z29")
            },
            Register.Z22_Z30 => {
                Str("Z22_Z30")
            },
            Register.Z23_Z31 => {
                Str("Z23_Z31")
            },
            Register.Z0_Z8 => {
                Str("Z0_Z8")
            },
            Register.Z1_Z9 => {
                Str("Z1_Z9")
            },
            Register.Z2_Z10 => {
                Str("Z2_Z10")
            },
            Register.Z3_Z11 => {
                Str("Z3_Z11")
            },
            Register.Z4_Z12 => {
                Str("Z4_Z12")
            },
            Register.Z5_Z13 => {
                Str("Z5_Z13")
            },
            Register.Z6_Z14 => {
                Str("Z6_Z14")
            },
            Register.Z7_Z15 => {
                Str("Z7_Z15")
            },
            Register.Z16_Z20_Z24_Z28 => {
                Str("Z16_Z20_Z24_Z28")
            },
            Register.Z17_Z21_Z25_Z29 => {
                Str("Z17_Z21_Z25_Z29")
            },
            Register.Z18_Z22_Z26_Z30 => {
                Str("Z18_Z22_Z26_Z30")
            },
            Register.Z19_Z23_Z27_Z31 => {
                Str("Z19_Z23_Z27_Z31")
            },
            Register.Z0_Z4_Z8_Z12 => {
                Str("Z0_Z4_Z8_Z12")
            },
            Register.Z1_Z5_Z9_Z13 => {
                Str("Z1_Z5_Z9_Z13")
            },
            Register.Z2_Z6_Z10_Z14 => {
                Str("Z2_Z6_Z10_Z14")
            },
            Register.Z3_Z7_Z11_Z15 => {
                Str("Z3_Z7_Z11_Z15")
            },
            _ => {
                Str("?")
            },
        }
    };
};
impl Register {
    func vector_name(self):Str {
        match self do {
            Register.D0 => {
                Str("v0")
            },
            Register.D1 => {
                Str("v1")
            },
            Register.D2 => {
                Str("v2")
            },
            Register.D3 => {
                Str("v3")
            },
            Register.D4 => {
                Str("v4")
            },
            Register.D5 => {
                Str("v5")
            },
            Register.D6 => {
                Str("v6")
            },
            Register.D7 => {
                Str("v7")
            },
            Register.D8 => {
                Str("v8")
            },
            Register.D9 => {
                Str("v9")
            },
            Register.D10 => {
                Str("v10")
            },
            Register.D11 => {
                Str("v11")
            },
            Register.D12 => {
                Str("v12")
            },
            Register.D13 => {
                Str("v13")
            },
            Register.D14 => {
                Str("v14")
            },
            Register.D15 => {
                Str("v15")
            },
            Register.D16 => {
                Str("v16")
            },
            Register.D17 => {
                Str("v17")
            },
            Register.D18 => {
                Str("v18")
            },
            Register.D19 => {
                Str("v19")
            },
            Register.D20 => {
                Str("v20")
            },
            Register.D21 => {
                Str("v21")
            },
            Register.D22 => {
                Str("v22")
            },
            Register.D23 => {
                Str("v23")
            },
            Register.D24 => {
                Str("v24")
            },
            Register.D25 => {
                Str("v25")
            },
            Register.D26 => {
                Str("v26")
            },
            Register.D27 => {
                Str("v27")
            },
            Register.D28 => {
                Str("v28")
            },
            Register.D29 => {
                Str("v29")
            },
            Register.D30 => {
                Str("v30")
            },
            Register.D31 => {
                Str("v31")
            },
            Register.Q0 => {
                Str("v0")
            },
            Register.Q1 => {
                Str("v1")
            },
            Register.Q2 => {
                Str("v2")
            },
            Register.Q3 => {
                Str("v3")
            },
            Register.Q4 => {
                Str("v4")
            },
            Register.Q5 => {
                Str("v5")
            },
            Register.Q6 => {
                Str("v6")
            },
            Register.Q7 => {
                Str("v7")
            },
            Register.Q8 => {
                Str("v8")
            },
            Register.Q9 => {
                Str("v9")
            },
            Register.Q10 => {
                Str("v10")
            },
            Register.Q11 => {
                Str("v11")
            },
            Register.Q12 => {
                Str("v12")
            },
            Register.Q13 => {
                Str("v13")
            },
            Register.Q14 => {
                Str("v14")
            },
            Register.Q15 => {
                Str("v15")
            },
            Register.Q16 => {
                Str("v16")
            },
            Register.Q17 => {
                Str("v17")
            },
            Register.Q18 => {
                Str("v18")
            },
            Register.Q19 => {
                Str("v19")
            },
            Register.Q20 => {
                Str("v20")
            },
            Register.Q21 => {
                Str("v21")
            },
            Register.Q22 => {
                Str("v22")
            },
            Register.Q23 => {
                Str("v23")
            },
            Register.Q24 => {
                Str("v24")
            },
            Register.Q25 => {
                Str("v25")
            },
            Register.Q26 => {
                Str("v26")
            },
            Register.Q27 => {
                Str("v27")
            },
            Register.Q28 => {
                Str("v28")
            },
            Register.Q29 => {
                Str("v29")
            },
            Register.Q30 => {
                Str("v30")
            },
            Register.Q31 => {
                Str("v31")
            },
            Register.D0_D1 => {
                Str("v0")
            },
            Register.D1_D2 => {
                Str("v1")
            },
            Register.D2_D3 => {
                Str("v2")
            },
            Register.D3_D4 => {
                Str("v3")
            },
            Register.D4_D5 => {
                Str("v4")
            },
            Register.D5_D6 => {
                Str("v5")
            },
            Register.D6_D7 => {
                Str("v6")
            },
            Register.D7_D8 => {
                Str("v7")
            },
            Register.D8_D9 => {
                Str("v8")
            },
            Register.D9_D10 => {
                Str("v9")
            },
            Register.D10_D11 => {
                Str("v10")
            },
            Register.D11_D12 => {
                Str("v11")
            },
            Register.D12_D13 => {
                Str("v12")
            },
            Register.D13_D14 => {
                Str("v13")
            },
            Register.D14_D15 => {
                Str("v14")
            },
            Register.D15_D16 => {
                Str("v15")
            },
            Register.D16_D17 => {
                Str("v16")
            },
            Register.D17_D18 => {
                Str("v17")
            },
            Register.D18_D19 => {
                Str("v18")
            },
            Register.D19_D20 => {
                Str("v19")
            },
            Register.D20_D21 => {
                Str("v20")
            },
            Register.D21_D22 => {
                Str("v21")
            },
            Register.D22_D23 => {
                Str("v22")
            },
            Register.D23_D24 => {
                Str("v23")
            },
            Register.D24_D25 => {
                Str("v24")
            },
            Register.D25_D26 => {
                Str("v25")
            },
            Register.D26_D27 => {
                Str("v26")
            },
            Register.D27_D28 => {
                Str("v27")
            },
            Register.D28_D29 => {
                Str("v28")
            },
            Register.D29_D30 => {
                Str("v29")
            },
            Register.D30_D31 => {
                Str("v30")
            },
            Register.D31_D0 => {
                Str("v31")
            },
            Register.D0_D1_D2_D3 => {
                Str("v0")
            },
            Register.D1_D2_D3_D4 => {
                Str("v1")
            },
            Register.D2_D3_D4_D5 => {
                Str("v2")
            },
            Register.D3_D4_D5_D6 => {
                Str("v3")
            },
            Register.D4_D5_D6_D7 => {
                Str("v4")
            },
            Register.D5_D6_D7_D8 => {
                Str("v5")
            },
            Register.D6_D7_D8_D9 => {
                Str("v6")
            },
            Register.D7_D8_D9_D10 => {
                Str("v7")
            },
            Register.D8_D9_D10_D11 => {
                Str("v8")
            },
            Register.D9_D10_D11_D12 => {
                Str("v9")
            },
            Register.D10_D11_D12_D13 => {
                Str("v10")
            },
            Register.D11_D12_D13_D14 => {
                Str("v11")
            },
            Register.D12_D13_D14_D15 => {
                Str("v12")
            },
            Register.D13_D14_D15_D16 => {
                Str("v13")
            },
            Register.D14_D15_D16_D17 => {
                Str("v14")
            },
            Register.D15_D16_D17_D18 => {
                Str("v15")
            },
            Register.D16_D17_D18_D19 => {
                Str("v16")
            },
            Register.D17_D18_D19_D20 => {
                Str("v17")
            },
            Register.D18_D19_D20_D21 => {
                Str("v18")
            },
            Register.D19_D20_D21_D22 => {
                Str("v19")
            },
            Register.D20_D21_D22_D23 => {
                Str("v20")
            },
            Register.D21_D22_D23_D24 => {
                Str("v21")
            },
            Register.D22_D23_D24_D25 => {
                Str("v22")
            },
            Register.D23_D24_D25_D26 => {
                Str("v23")
            },
            Register.D24_D25_D26_D27 => {
                Str("v24")
            },
            Register.D25_D26_D27_D28 => {
                Str("v25")
            },
            Register.D26_D27_D28_D29 => {
                Str("v26")
            },
            Register.D27_D28_D29_D30 => {
                Str("v27")
            },
            Register.D28_D29_D30_D31 => {
                Str("v28")
            },
            Register.D29_D30_D31_D0 => {
                Str("v29")
            },
            Register.D30_D31_D0_D1 => {
                Str("v30")
            },
            Register.D31_D0_D1_D2 => {
                Str("v31")
            },
            _ => {
                self.vector_name_page1()
            },
        }
    };
    func vector_name_page1(self):Str {
        match self do {
            Register.D0_D1_D2 => {
                Str("v0")
            },
            Register.D1_D2_D3 => {
                Str("v1")
            },
            Register.D2_D3_D4 => {
                Str("v2")
            },
            Register.D3_D4_D5 => {
                Str("v3")
            },
            Register.D4_D5_D6 => {
                Str("v4")
            },
            Register.D5_D6_D7 => {
                Str("v5")
            },
            Register.D6_D7_D8 => {
                Str("v6")
            },
            Register.D7_D8_D9 => {
                Str("v7")
            },
            Register.D8_D9_D10 => {
                Str("v8")
            },
            Register.D9_D10_D11 => {
                Str("v9")
            },
            Register.D10_D11_D12 => {
                Str("v10")
            },
            Register.D11_D12_D13 => {
                Str("v11")
            },
            Register.D12_D13_D14 => {
                Str("v12")
            },
            Register.D13_D14_D15 => {
                Str("v13")
            },
            Register.D14_D15_D16 => {
                Str("v14")
            },
            Register.D15_D16_D17 => {
                Str("v15")
            },
            Register.D16_D17_D18 => {
                Str("v16")
            },
            Register.D17_D18_D19 => {
                Str("v17")
            },
            Register.D18_D19_D20 => {
                Str("v18")
            },
            Register.D19_D20_D21 => {
                Str("v19")
            },
            Register.D20_D21_D22 => {
                Str("v20")
            },
            Register.D21_D22_D23 => {
                Str("v21")
            },
            Register.D22_D23_D24 => {
                Str("v22")
            },
            Register.D23_D24_D25 => {
                Str("v23")
            },
            Register.D24_D25_D26 => {
                Str("v24")
            },
            Register.D25_D26_D27 => {
                Str("v25")
            },
            Register.D26_D27_D28 => {
                Str("v26")
            },
            Register.D27_D28_D29 => {
                Str("v27")
            },
            Register.D28_D29_D30 => {
                Str("v28")
            },
            Register.D29_D30_D31 => {
                Str("v29")
            },
            Register.D30_D31_D0 => {
                Str("v30")
            },
            Register.D31_D0_D1 => {
                Str("v31")
            },
            Register.Q0_Q1 => {
                Str("v0")
            },
            Register.Q1_Q2 => {
                Str("v1")
            },
            Register.Q2_Q3 => {
                Str("v2")
            },
            Register.Q3_Q4 => {
                Str("v3")
            },
            Register.Q4_Q5 => {
                Str("v4")
            },
            Register.Q5_Q6 => {
                Str("v5")
            },
            Register.Q6_Q7 => {
                Str("v6")
            },
            Register.Q7_Q8 => {
                Str("v7")
            },
            Register.Q8_Q9 => {
                Str("v8")
            },
            Register.Q9_Q10 => {
                Str("v9")
            },
            Register.Q10_Q11 => {
                Str("v10")
            },
            Register.Q11_Q12 => {
                Str("v11")
            },
            Register.Q12_Q13 => {
                Str("v12")
            },
            Register.Q13_Q14 => {
                Str("v13")
            },
            Register.Q14_Q15 => {
                Str("v14")
            },
            Register.Q15_Q16 => {
                Str("v15")
            },
            Register.Q16_Q17 => {
                Str("v16")
            },
            Register.Q17_Q18 => {
                Str("v17")
            },
            Register.Q18_Q19 => {
                Str("v18")
            },
            Register.Q19_Q20 => {
                Str("v19")
            },
            Register.Q20_Q21 => {
                Str("v20")
            },
            Register.Q21_Q22 => {
                Str("v21")
            },
            Register.Q22_Q23 => {
                Str("v22")
            },
            Register.Q23_Q24 => {
                Str("v23")
            },
            Register.Q24_Q25 => {
                Str("v24")
            },
            Register.Q25_Q26 => {
                Str("v25")
            },
            Register.Q26_Q27 => {
                Str("v26")
            },
            Register.Q27_Q28 => {
                Str("v27")
            },
            Register.Q28_Q29 => {
                Str("v28")
            },
            Register.Q29_Q30 => {
                Str("v29")
            },
            Register.Q30_Q31 => {
                Str("v30")
            },
            Register.Q31_Q0 => {
                Str("v31")
            },
            Register.Q0_Q1_Q2_Q3 => {
                Str("v0")
            },
            Register.Q1_Q2_Q3_Q4 => {
                Str("v1")
            },
            Register.Q2_Q3_Q4_Q5 => {
                Str("v2")
            },
            Register.Q3_Q4_Q5_Q6 => {
                Str("v3")
            },
            Register.Q4_Q5_Q6_Q7 => {
                Str("v4")
            },
            Register.Q5_Q6_Q7_Q8 => {
                Str("v5")
            },
            Register.Q6_Q7_Q8_Q9 => {
                Str("v6")
            },
            Register.Q7_Q8_Q9_Q10 => {
                Str("v7")
            },
            Register.Q8_Q9_Q10_Q11 => {
                Str("v8")
            },
            Register.Q9_Q10_Q11_Q12 => {
                Str("v9")
            },
            Register.Q10_Q11_Q12_Q13 => {
                Str("v10")
            },
            Register.Q11_Q12_Q13_Q14 => {
                Str("v11")
            },
            Register.Q12_Q13_Q14_Q15 => {
                Str("v12")
            },
            Register.Q13_Q14_Q15_Q16 => {
                Str("v13")
            },
            Register.Q14_Q15_Q16_Q17 => {
                Str("v14")
            },
            Register.Q15_Q16_Q17_Q18 => {
                Str("v15")
            },
            Register.Q16_Q17_Q18_Q19 => {
                Str("v16")
            },
            Register.Q17_Q18_Q19_Q20 => {
                Str("v17")
            },
            Register.Q18_Q19_Q20_Q21 => {
                Str("v18")
            },
            Register.Q19_Q20_Q21_Q22 => {
                Str("v19")
            },
            Register.Q20_Q21_Q22_Q23 => {
                Str("v20")
            },
            Register.Q21_Q22_Q23_Q24 => {
                Str("v21")
            },
            Register.Q22_Q23_Q24_Q25 => {
                Str("v22")
            },
            Register.Q23_Q24_Q25_Q26 => {
                Str("v23")
            },
            Register.Q24_Q25_Q26_Q27 => {
                Str("v24")
            },
            Register.Q25_Q26_Q27_Q28 => {
                Str("v25")
            },
            Register.Q26_Q27_Q28_Q29 => {
                Str("v26")
            },
            Register.Q27_Q28_Q29_Q30 => {
                Str("v27")
            },
            Register.Q28_Q29_Q30_Q31 => {
                Str("v28")
            },
            Register.Q29_Q30_Q31_Q0 => {
                Str("v29")
            },
            Register.Q30_Q31_Q0_Q1 => {
                Str("v30")
            },
            Register.Q31_Q0_Q1_Q2 => {
                Str("v31")
            },
            Register.Q0_Q1_Q2 => {
                Str("v0")
            },
            Register.Q1_Q2_Q3 => {
                Str("v1")
            },
            Register.Q2_Q3_Q4 => {
                Str("v2")
            },
            Register.Q3_Q4_Q5 => {
                Str("v3")
            },
            Register.Q4_Q5_Q6 => {
                Str("v4")
            },
            Register.Q5_Q6_Q7 => {
                Str("v5")
            },
            Register.Q6_Q7_Q8 => {
                Str("v6")
            },
            Register.Q7_Q8_Q9 => {
                Str("v7")
            },
            Register.Q8_Q9_Q10 => {
                Str("v8")
            },
            Register.Q9_Q10_Q11 => {
                Str("v9")
            },
            Register.Q10_Q11_Q12 => {
                Str("v10")
            },
            Register.Q11_Q12_Q13 => {
                Str("v11")
            },
            Register.Q12_Q13_Q14 => {
                Str("v12")
            },
            Register.Q13_Q14_Q15 => {
                Str("v13")
            },
            Register.Q14_Q15_Q16 => {
                Str("v14")
            },
            Register.Q15_Q16_Q17 => {
                Str("v15")
            },
            Register.Q16_Q17_Q18 => {
                Str("v16")
            },
            Register.Q17_Q18_Q19 => {
                Str("v17")
            },
            Register.Q18_Q19_Q20 => {
                Str("v18")
            },
            Register.Q19_Q20_Q21 => {
                Str("v19")
            },
            Register.Q20_Q21_Q22 => {
                Str("v20")
            },
            Register.Q21_Q22_Q23 => {
                Str("v21")
            },
            Register.Q22_Q23_Q24 => {
                Str("v22")
            },
            Register.Q23_Q24_Q25 => {
                Str("v23")
            },
            Register.Q24_Q25_Q26 => {
                Str("v24")
            },
            Register.Q25_Q26_Q27 => {
                Str("v25")
            },
            Register.Q26_Q27_Q28 => {
                Str("v26")
            },
            Register.Q27_Q28_Q29 => {
                Str("v27")
            },
            Register.Q28_Q29_Q30 => {
                Str("v28")
            },
            Register.Q29_Q30_Q31 => {
                Str("v29")
            },
            Register.Q30_Q31_Q0 => {
                Str("v30")
            },
            Register.Q31_Q0_Q1 => {
                Str("v31")
            },
            _ => {
                Str("")
            },
        }
    };
};
func asm_catalog():names.Catalog {
    names.Catalog {
        used = 716u,
        lookup = $(index) {
            register_from_id(index).asm_name()
        },
    }
};
func vector_catalog():names.Catalog {
    names.Catalog {
        used = 716u,
        lookup = $(index) {
            register_from_id(index).vector_name()
        },
    }
};
@repr(USize) enum RegisterClass {
    FPR8 = 0,
    FPR16 = 1,
    FPR16_lo = 2,
    PPR = 3,
    PPR_3b = 4,
    PPR_p8to15 = 5,
    PPR2 = 6,
    PPR2Mul2 = 7,
    PPR2_with_psub0_in_PPR_3b = 8,
    PPR2_with_psub0_in_PPR_p8to15 = 9,
    PPR2_with_psub1_in_PPR_3b = 10,
    PPR2_with_psub1_in_PPR_p8to15 = 11,
    PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_3b = 12,
    PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_p8to15 = 13,
    PPR2Mul2_and_PPR2_with_psub0_in_PPR_3b = 14,
    PPR2Mul2_and_PPR2_with_psub0_in_PPR_p8to15 = 15,
    PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_p8to15 = 16,
    PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_3b = 17,
    GPR32all = 18,
    FPR32 = 19,
    GPR32 = 20,
    GPR32sp = 21,
    GPR32common = 22,
    FPR32_with_hsub_in_FPR16_lo = 23,
    GPR32arg = 24,
    MatrixIndexGPR32_12_15 = 25,
    MatrixIndexGPR32_8_11 = 26,
    CCR = 27,
    GPR32sponly = 28,
    WSeqPairsClass = 29,
    WSeqPairsClass_with_subo32_in_GPR32common = 30,
    WSeqPairsClass_with_sube32_in_GPR32arg = 31,
    WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_12_15 = 32,
    WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_8_11 = 33,
    GPR64all = 34,
    FPR64 = 35,
    GPR64 = 36,
    GPR64sp = 37,
    GPR64common = 38,
    GPR64noip = 39,
    GPR64common_and_GPR64noip = 40,
    tcGPR64 = 41,
    GPR64noip_and_tcGPR64 = 42,
    FPR64_lo = 43,
    GPR64arg = 44,
    FIXED_REGS = 45,
    GPR64_with_sub_32_in_MatrixIndexGPR32_12_15 = 46,
    GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 47,
    FIXED_REGS_with_sub_32 = 48,
    rtcGPR64 = 49,
    FIXED_REGS_and_GPR64 = 50,
    GPR64sponly = 51,
    DD = 52,
    DD_with_dsub0_in_FPR64_lo = 53,
    DD_with_dsub1_in_FPR64_lo = 54,
    XSeqPairsClass = 55,
    DD_with_dsub0_in_FPR64_lo_and_DD_with_dsub1_in_FPR64_lo = 56,
    XSeqPairsClass_with_subo64_in_GPR64common = 57,
    XSeqPairsClass_with_subo64_in_GPR64noip = 58,
    XSeqPairsClass_with_sube64_in_GPR64noip = 59,
    XSeqPairsClass_with_sube64_in_tcGPR64 = 60,
    XSeqPairsClass_with_sube64_in_GPR64noip_and_tcGPR64 = 61,
    XSeqPairsClass_with_subo64_in_tcGPR64 = 62,
    XSeqPairsClass_with_subo64_in_GPR64noip_and_tcGPR64 = 63,
    XSeqPairsClass_with_sub_32_in_GPR32arg = 64,
    XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_12_15 = 65,
    XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_8_11 = 66,
    XSeqPairsClass_with_sube64_in_rtcGPR64 = 67,
    XSeqPairsClass_with_subo64_in_FIXED_REGS = 68,
    FPR128 = 69,
    ZPR = 70,
    FPR128_lo = 71,
    MPR128 = 72,
    ZPR_4b = 73,
    ZPR_3b = 74,
    DDD = 75,
    DDD_with_dsub0_in_FPR64_lo = 76,
    DDD_with_dsub1_in_FPR64_lo = 77,
    DDD_with_dsub2_in_FPR64_lo = 78,
    DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub1_in_FPR64_lo = 79,
    DDD_with_dsub1_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo = 80,
    DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo = 81,
    DDDD = 82,
    DDDD_with_dsub0_in_FPR64_lo = 83,
    DDDD_with_dsub1_in_FPR64_lo = 84,
    DDDD_with_dsub2_in_FPR64_lo = 85,
    DDDD_with_dsub3_in_FPR64_lo = 86,
    DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub1_in_FPR64_lo = 87,
    DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo = 88,
    DDDD_with_dsub2_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo = 89,
    DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo = 90,
    DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo = 91,
    DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo = 92,
    QQ = 93,
    ZPR2 = 94,
    QQ_with_dsub_in_FPR64_lo = 95,
    QQ_with_qsub1_in_FPR128_lo = 96,
    ZPR2Mul2 = 97,
    ZPR2_with_dsub_in_FPR64_lo = 98,
    ZPR2_with_zsub1_in_ZPR_4b = 99,
    QQ_with_dsub_in_FPR64_lo_and_QQ_with_qsub1_in_FPR128_lo = 100,
    ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_4b = 101,
    ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 102,
    ZPR2_with_zsub0_in_ZPR_3b = 103,
    ZPR2_with_zsub1_in_ZPR_3b = 104,
    ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_3b = 105,
    ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 106,
    ZPR2Strided = 107,
    MPR64 = 108,
    ZPR2Strided_with_dsub_in_FPR64_lo = 109,
    QQQ = 110,
    ZPR3 = 111,
    QQQ_with_dsub_in_FPR64_lo = 112,
    QQQ_with_qsub1_in_FPR128_lo = 113,
    QQQ_with_qsub2_in_FPR128_lo = 114,
    ZPR3_with_dsub_in_FPR64_lo = 115,
    ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 116,
    ZPR3_with_zsub1_in_ZPR_4b = 117,
    ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 118,
    ZPR3_with_zsub2_in_ZPR_4b = 119,
    QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub1_in_FPR128_lo = 120,
    QQQ_with_qsub1_in_FPR128_lo_and_QQQ_with_qsub2_in_FPR128_lo = 121,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_4b = 122,
    ZPR3_with_zsub1_in_ZPR_4b_and_ZPR3_with_zsub2_in_ZPR_4b = 123,
    QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub2_in_FPR128_lo = 124,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_4b = 125,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 126,
    ZPR3_with_zsub0_in_ZPR_3b = 127,
    ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 128,
    ZPR3_with_zsub1_in_ZPR_3b = 129,
    ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 130,
    ZPR3_with_zsub2_in_ZPR_3b = 131,
    ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 132,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_3b = 133,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 134,
    ZPR3_with_zsub1_in_ZPR_3b_and_ZPR3_with_zsub2_in_ZPR_3b = 135,
    ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 136,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_3b = 137,
    ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 138,
    ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 139,
    ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 140,
    ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 141,
    ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 142,
    ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 143,
    QQQQ = 144,
    ZPR4 = 145,
    QQQQ_with_dsub_in_FPR64_lo = 146,
    QQQQ_with_qsub1_in_FPR128_lo = 147,
    QQQQ_with_qsub2_in_FPR128_lo = 148,
    QQQQ_with_qsub3_in_FPR128_lo = 149,
    ZPR4_with_dsub_in_FPR64_lo = 150,
    ZPR4_with_zsub0_zsub1_in_ZPR2Mul2 = 151,
    ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 152,
    ZPR4_with_zsub1_in_ZPR_4b = 153,
    ZPR4_with_zsub2_in_ZPR_4b = 154,
    ZPR4_with_zsub3_in_ZPR_4b = 155,
    QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub1_in_FPR128_lo = 156,
    QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub2_in_FPR128_lo = 157,
    QQQQ_with_qsub2_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo = 158,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_4b = 159,
    ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub2_in_ZPR_4b = 160,
    ZPR4_with_zsub2_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b = 161,
    QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub2_in_FPR128_lo = 162,
    QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo = 163,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_4b = 164,
    ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b = 165,
    QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub3_in_FPR128_lo = 166,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_4b = 167,
    ZPR4Mul4 = 168,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 169,
    ZPR4_with_zsub0_in_ZPR_3b = 170,
    ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 171,
    ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 172,
    ZPR4_with_zsub1_in_ZPR_3b = 173,
    ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 174,
    ZPR4_with_zsub2_in_ZPR_3b = 175,
    ZPR4_with_zsub3_in_ZPR_3b = 176,
    ZPR4_with_zsub3_in_ZPR_4b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 177,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 178,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_3b = 179,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo = 180,
    ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub2_in_ZPR_3b = 181,
    ZPR4_with_zsub1_in_ZPR_4b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 182,
    ZPR4_with_zsub2_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b = 183,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_3b = 184,
    ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 185,
    ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b = 186,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_3b = 187,
    ZPR4Mul4_and_ZPR4_with_dsub_in_FPR64_lo = 188,
    ZPR4_with_dsub_in_FPR64_lo_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 189,
    ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 190,
    ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 191,
    ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 192,
    ZPR4_with_zsub3_in_ZPR_3b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 = 193,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 194,
    ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b = 195,
    ZPR4_with_zsub1_in_ZPR_3b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 196,
    ZPR4Mul4_and_ZPR4_with_zsub0_in_ZPR_3b = 197,
    ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 = 198,
    GPR64x8Class = 199,
    GPR64x8Class_with_x8sub_0_in_GPR64noip = 200,
    GPR64x8Class_with_x8sub_2_in_GPR64noip = 201,
    GPR64x8Class_with_x8sub_4_in_GPR64noip = 202,
    GPR64x8Class_with_x8sub_6_in_GPR64noip = 203,
    GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip = 204,
    GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 205,
    GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 206,
    GPR64x8Class_with_x8sub_0_in_tcGPR64 = 207,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 208,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 209,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 210,
    GPR64x8Class_with_x8sub_0_in_GPR64noip_and_tcGPR64 = 211,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_2_in_GPR64noip = 212,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 213,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 214,
    GPR64x8Class_with_x8sub_1_in_tcGPR64 = 215,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 216,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 217,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 218,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 219,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip = 220,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 221,
    GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 222,
    GPR64x8Class_with_x8sub_1_in_GPR64noip_and_tcGPR64 = 223,
    GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 224,
    GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 225,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 226,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 227,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_tcGPR64 = 228,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 229,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 230,
    ZPR4Strided = 231,
    GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 232,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 233,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 234,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip = 235,
    GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 236,
    GPR64x8Class_with_x8sub_3_in_GPR64noip_and_tcGPR64 = 237,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 238,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 239,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 240,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_tcGPR64 = 241,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 242,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 243,
    GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip = 244,
    GPR64x8Class_with_x8sub_5_in_GPR64noip_and_tcGPR64 = 245,
    GPR64x8Class_with_x8sub_6_in_GPR64noip_and_tcGPR64 = 246,
    GPR64x8Class_with_x8sub_7_in_GPR64noip_and_tcGPR64 = 247,
    GPR64x8Class_with_sub_32_in_GPR32arg = 248,
    MPR32 = 249,
    ZPR4Strided_with_dsub_in_FPR64_lo = 250,
    GPR64x8Class_with_x8sub_2_in_GPR64arg = 251,
    GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_12_15 = 252,
    GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11 = 253,
    GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_12_15 = 254,
    GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 255,
    GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 256,
    GPR64x8Class_with_x8sub_4_in_GPR64arg = 257,
    GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 258,
    GPR64x8Class_with_sub_32_in_GPR32arg_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 259,
    GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 260,
    GPR64x8Class_with_x8sub_0_in_rtcGPR64 = 261,
    GPR64x8Class_with_x8sub_2_in_GPR64arg_and_GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 262,
    GPR64x8Class_with_x8sub_2_in_rtcGPR64 = 263,
    GPR64x8Class_with_x8sub_4_in_GPR64arg_and_GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 = 264,
    GPR64x8Class_with_x8sub_4_in_rtcGPR64 = 265,
    GPR64x8Class_with_x8sub_6_in_GPR64arg = 266,
    GPR64x8Class_with_x8sub_6_in_rtcGPR64 = 267,
    GPR64x8Class_with_x8sub_7_in_FIXED_REGS = 268,
    ZTR = 269,
    MPR16 = 270,
    MPR = 271,
    MPR8 = 272,
    Unknown = 2147483647,
};
impl RegisterClass {
    func name(self):Str {
        match self do {
            RegisterClass.FPR8 => {
                Str("FPR8")
            },
            RegisterClass.FPR16 => {
                Str("FPR16")
            },
            RegisterClass.FPR16_lo => {
                Str("FPR16_lo")
            },
            RegisterClass.PPR => {
                Str("PPR")
            },
            RegisterClass.PPR_3b => {
                Str("PPR_3b")
            },
            RegisterClass.PPR_p8to15 => {
                Str("PPR_p8to15")
            },
            RegisterClass.PPR2 => {
                Str("PPR2")
            },
            RegisterClass.PPR2Mul2 => {
                Str("PPR2Mul2")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_3b => {
                Str("PPR2_with_psub0_in_PPR_3b")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15 => {
                Str("PPR2_with_psub0_in_PPR_p8to15")
            },
            RegisterClass.PPR2_with_psub1_in_PPR_3b => {
                Str("PPR2_with_psub1_in_PPR_3b")
            },
            RegisterClass.PPR2_with_psub1_in_PPR_p8to15 => {
                Str("PPR2_with_psub1_in_PPR_p8to15")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_3b => {
                Str("PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_3b")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_p8to15 => {
                Str("PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_p8to15")
            },
            RegisterClass.PPR2Mul2_and_PPR2_with_psub0_in_PPR_3b => {
                Str("PPR2Mul2_and_PPR2_with_psub0_in_PPR_3b")
            },
            RegisterClass.PPR2Mul2_and_PPR2_with_psub0_in_PPR_p8to15 => {
                Str("PPR2Mul2_and_PPR2_with_psub0_in_PPR_p8to15")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_p8to15 => {
                Str("PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_p8to15")
            },
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_3b => {
                Str("PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_3b")
            },
            RegisterClass.GPR32all => {
                Str("GPR32all")
            },
            RegisterClass.FPR32 => {
                Str("FPR32")
            },
            RegisterClass.GPR32 => {
                Str("GPR32")
            },
            RegisterClass.GPR32sp => {
                Str("GPR32sp")
            },
            RegisterClass.GPR32common => {
                Str("GPR32common")
            },
            RegisterClass.FPR32_with_hsub_in_FPR16_lo => {
                Str("FPR32_with_hsub_in_FPR16_lo")
            },
            RegisterClass.GPR32arg => {
                Str("GPR32arg")
            },
            RegisterClass.MatrixIndexGPR32_12_15 => {
                Str("MatrixIndexGPR32_12_15")
            },
            RegisterClass.MatrixIndexGPR32_8_11 => {
                Str("MatrixIndexGPR32_8_11")
            },
            RegisterClass.CCR => {
                Str("CCR")
            },
            RegisterClass.GPR32sponly => {
                Str("GPR32sponly")
            },
            RegisterClass.WSeqPairsClass => {
                Str("WSeqPairsClass")
            },
            RegisterClass.WSeqPairsClass_with_subo32_in_GPR32common => {
                Str("WSeqPairsClass_with_subo32_in_GPR32common")
            },
            RegisterClass.WSeqPairsClass_with_sube32_in_GPR32arg => {
                Str("WSeqPairsClass_with_sube32_in_GPR32arg")
            },
            RegisterClass.WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_12_15 => {
                Str("WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_12_15")
            },
            RegisterClass.WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_8_11 => {
                Str("WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64all => {
                Str("GPR64all")
            },
            RegisterClass.FPR64 => {
                Str("FPR64")
            },
            RegisterClass.GPR64 => {
                Str("GPR64")
            },
            RegisterClass.GPR64sp => {
                Str("GPR64sp")
            },
            RegisterClass.GPR64common => {
                Str("GPR64common")
            },
            RegisterClass.GPR64noip => {
                Str("GPR64noip")
            },
            RegisterClass.GPR64common_and_GPR64noip => {
                Str("GPR64common_and_GPR64noip")
            },
            RegisterClass.tcGPR64 => {
                Str("tcGPR64")
            },
            RegisterClass.GPR64noip_and_tcGPR64 => {
                Str("GPR64noip_and_tcGPR64")
            },
            RegisterClass.FPR64_lo => {
                Str("FPR64_lo")
            },
            RegisterClass.GPR64arg => {
                Str("GPR64arg")
            },
            RegisterClass.FIXED_REGS => {
                Str("FIXED_REGS")
            },
            RegisterClass.GPR64_with_sub_32_in_MatrixIndexGPR32_12_15 => {
                Str("GPR64_with_sub_32_in_MatrixIndexGPR32_12_15")
            },
            RegisterClass.GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.FIXED_REGS_with_sub_32 => {
                Str("FIXED_REGS_with_sub_32")
            },
            RegisterClass.rtcGPR64 => {
                Str("rtcGPR64")
            },
            RegisterClass.FIXED_REGS_and_GPR64 => {
                Str("FIXED_REGS_and_GPR64")
            },
            RegisterClass.GPR64sponly => {
                Str("GPR64sponly")
            },
            RegisterClass.DD => {
                Str("DD")
            },
            RegisterClass.DD_with_dsub0_in_FPR64_lo => {
                Str("DD_with_dsub0_in_FPR64_lo")
            },
            RegisterClass.DD_with_dsub1_in_FPR64_lo => {
                Str("DD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.XSeqPairsClass => {
                Str("XSeqPairsClass")
            },
            RegisterClass.DD_with_dsub0_in_FPR64_lo_and_DD_with_dsub1_in_FPR64_lo => {
                Str("DD_with_dsub0_in_FPR64_lo_and_DD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64common => {
                Str("XSeqPairsClass_with_subo64_in_GPR64common")
            },
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64noip => {
                Str("XSeqPairsClass_with_subo64_in_GPR64noip")
            },
            RegisterClass.XSeqPairsClass_with_sube64_in_GPR64noip => {
                Str("XSeqPairsClass_with_sube64_in_GPR64noip")
            },
            RegisterClass.XSeqPairsClass_with_sube64_in_tcGPR64 => {
                Str("XSeqPairsClass_with_sube64_in_tcGPR64")
            },
            RegisterClass.XSeqPairsClass_with_sube64_in_GPR64noip_and_tcGPR64 => {
                Str("XSeqPairsClass_with_sube64_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.XSeqPairsClass_with_subo64_in_tcGPR64 => {
                Str("XSeqPairsClass_with_subo64_in_tcGPR64")
            },
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64noip_and_tcGPR64 => {
                Str("XSeqPairsClass_with_subo64_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.XSeqPairsClass_with_sub_32_in_GPR32arg => {
                Str("XSeqPairsClass_with_sub_32_in_GPR32arg")
            },
            RegisterClass.XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_12_15 => {
                Str("XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_12_15")
            },
            RegisterClass.XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.XSeqPairsClass_with_sube64_in_rtcGPR64 => {
                Str("XSeqPairsClass_with_sube64_in_rtcGPR64")
            },
            RegisterClass.XSeqPairsClass_with_subo64_in_FIXED_REGS => {
                Str("XSeqPairsClass_with_subo64_in_FIXED_REGS")
            },
            RegisterClass.FPR128 => {
                Str("FPR128")
            },
            RegisterClass.ZPR => {
                Str("ZPR")
            },
            RegisterClass.FPR128_lo => {
                Str("FPR128_lo")
            },
            RegisterClass.MPR128 => {
                Str("MPR128")
            },
            RegisterClass.ZPR_4b => {
                Str("ZPR_4b")
            },
            RegisterClass.ZPR_3b => {
                Str("ZPR_3b")
            },
            RegisterClass.DDD => {
                Str("DDD")
            },
            RegisterClass.DDD_with_dsub0_in_FPR64_lo => {
                Str("DDD_with_dsub0_in_FPR64_lo")
            },
            RegisterClass.DDD_with_dsub1_in_FPR64_lo => {
                Str("DDD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.DDD_with_dsub2_in_FPR64_lo => {
                Str("DDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub1_in_FPR64_lo => {
                Str("DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.DDD_with_dsub1_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo => {
                Str("DDD_with_dsub1_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo => {
                Str("DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDDD => {
                Str("DDDD")
            },
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo => {
                Str("DDDD_with_dsub0_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo => {
                Str("DDDD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub2_in_FPR64_lo => {
                Str("DDDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub3_in_FPR64_lo => {
                Str("DDDD_with_dsub3_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub1_in_FPR64_lo => {
                Str("DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub1_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo => {
                Str("DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub2_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo => {
                Str("DDDD_with_dsub2_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo => {
                Str("DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo => {
                Str("DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo")
            },
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo => {
                Str("DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo")
            },
            RegisterClass.QQ => {
                Str("QQ")
            },
            RegisterClass.ZPR2 => {
                Str("ZPR2")
            },
            RegisterClass.QQ_with_dsub_in_FPR64_lo => {
                Str("QQ_with_dsub_in_FPR64_lo")
            },
            RegisterClass.QQ_with_qsub1_in_FPR128_lo => {
                Str("QQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.ZPR2Mul2 => {
                Str("ZPR2Mul2")
            },
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR2_with_zsub1_in_ZPR_4b => {
                Str("ZPR2_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.QQ_with_dsub_in_FPR64_lo_and_QQ_with_qsub1_in_FPR128_lo => {
                Str("QQ_with_dsub_in_FPR64_lo_and_QQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_4b => {
                Str("ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR2_with_zsub1_in_ZPR_3b => {
                Str("ZPR2_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_3b => {
                Str("ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR2Strided => {
                Str("ZPR2Strided")
            },
            RegisterClass.MPR64 => {
                Str("MPR64")
            },
            RegisterClass.ZPR2Strided_with_dsub_in_FPR64_lo => {
                Str("ZPR2Strided_with_dsub_in_FPR64_lo")
            },
            RegisterClass.QQQ => {
                Str("QQQ")
            },
            RegisterClass.ZPR3 => {
                Str("ZPR3")
            },
            RegisterClass.QQQ_with_dsub_in_FPR64_lo => {
                Str("QQQ_with_dsub_in_FPR64_lo")
            },
            RegisterClass.QQQ_with_qsub1_in_FPR128_lo => {
                Str("QQQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.QQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_zsub1_in_ZPR_4b => {
                Str("ZPR3_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b => {
                Str("ZPR3_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub1_in_FPR128_lo => {
                Str("QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.QQQ_with_qsub1_in_FPR128_lo_and_QQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQ_with_qsub1_in_FPR128_lo_and_QQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_4b => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.ZPR3_with_zsub1_in_ZPR_4b_and_ZPR3_with_zsub2_in_ZPR_4b => {
                Str("ZPR3_with_zsub1_in_ZPR_4b_and_ZPR3_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_4b => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_zsub0_in_ZPR_3b => {
                Str("ZPR3_with_zsub0_in_ZPR_3b")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR3_with_zsub1_in_ZPR_3b => {
                Str("ZPR3_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b => {
                Str("ZPR3_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_3b => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR3_with_zsub1_in_ZPR_3b_and_ZPR3_with_zsub2_in_ZPR_3b => {
                Str("ZPR3_with_zsub1_in_ZPR_3b_and_ZPR3_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_3b => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.QQQQ => {
                Str("QQQQ")
            },
            RegisterClass.ZPR4 => {
                Str("ZPR4")
            },
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo => {
                Str("QQQQ_with_dsub_in_FPR64_lo")
            },
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo => {
                Str("QQQQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.QQQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.QQQQ_with_qsub3_in_FPR128_lo => {
                Str("QQQQ_with_qsub3_in_FPR128_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b => {
                Str("ZPR4_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.ZPR4_with_zsub2_in_ZPR_4b => {
                Str("ZPR4_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.ZPR4_with_zsub3_in_ZPR_4b => {
                Str("ZPR4_with_zsub3_in_ZPR_4b")
            },
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub1_in_FPR128_lo => {
                Str("QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub1_in_FPR128_lo")
            },
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.QQQQ_with_qsub2_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo => {
                Str("QQQQ_with_qsub2_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_4b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_4b")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub2_in_ZPR_4b => {
                Str("ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.ZPR4_with_zsub2_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b => {
                Str("ZPR4_with_zsub2_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b")
            },
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub2_in_FPR128_lo => {
                Str("QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub2_in_FPR128_lo")
            },
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo => {
                Str("QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_4b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_4b")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b => {
                Str("ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b")
            },
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub3_in_FPR128_lo => {
                Str("QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub3_in_FPR128_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_4b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_4b")
            },
            RegisterClass.ZPR4Mul4 => {
                Str("ZPR4Mul4")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b => {
                Str("ZPR4_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_zsub2_in_ZPR_3b => {
                Str("ZPR4_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub3_in_ZPR_3b => {
                Str("ZPR4_with_zsub3_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub3_in_ZPR_4b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub3_in_ZPR_4b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_3b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub2_in_ZPR_3b => {
                Str("ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub1_in_ZPR_4b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub2_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b => {
                Str("ZPR4_with_zsub2_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_3b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b => {
                Str("ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_3b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_3b")
            },
            RegisterClass.ZPR4Mul4_and_ZPR4_with_dsub_in_FPR64_lo => {
                Str("ZPR4Mul4_and_ZPR4_with_dsub_in_FPR64_lo")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR4_with_dsub_in_FPR64_lo_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub3_in_ZPR_3b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub3_in_ZPR_3b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b => {
                Str("ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR4_with_zsub1_in_ZPR_3b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.ZPR4Mul4_and_ZPR4_with_zsub0_in_ZPR_3b => {
                Str("ZPR4Mul4_and_ZPR4_with_zsub0_in_ZPR_3b")
            },
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2 => {
                Str("ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2")
            },
            RegisterClass.GPR64x8Class => {
                Str("GPR64x8Class")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_0_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_2_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_2_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_1_in_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_1_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_1_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.ZPR4Strided => {
                Str("ZPR4Strided")
            },
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_3_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_3_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip")
            },
            RegisterClass.GPR64x8Class_with_x8sub_5_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_5_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_6_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_7_in_GPR64noip_and_tcGPR64 => {
                Str("GPR64x8Class_with_x8sub_7_in_GPR64noip_and_tcGPR64")
            },
            RegisterClass.GPR64x8Class_with_sub_32_in_GPR32arg => {
                Str("GPR64x8Class_with_sub_32_in_GPR32arg")
            },
            RegisterClass.MPR32 => {
                Str("MPR32")
            },
            RegisterClass.ZPR4Strided_with_dsub_in_FPR64_lo => {
                Str("ZPR4Strided_with_dsub_in_FPR64_lo")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64arg => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64arg")
            },
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_12_15 => {
                Str("GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_12_15")
            },
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_12_15 => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_12_15")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            _ => {
                self.name_page2()
            },
        }
    };
    func name_page2(self):Str {
        match self do {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64arg => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64arg")
            },
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_sub_32_in_GPR32arg_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_sub_32_in_GPR32arg_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_x8sub_0_in_rtcGPR64 => {
                Str("GPR64x8Class_with_x8sub_0_in_rtcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64arg_and_GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_x8sub_2_in_GPR64arg_and_GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_x8sub_2_in_rtcGPR64 => {
                Str("GPR64x8Class_with_x8sub_2_in_rtcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64arg_and_GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11 => {
                Str("GPR64x8Class_with_x8sub_4_in_GPR64arg_and_GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11")
            },
            RegisterClass.GPR64x8Class_with_x8sub_4_in_rtcGPR64 => {
                Str("GPR64x8Class_with_x8sub_4_in_rtcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64arg => {
                Str("GPR64x8Class_with_x8sub_6_in_GPR64arg")
            },
            RegisterClass.GPR64x8Class_with_x8sub_6_in_rtcGPR64 => {
                Str("GPR64x8Class_with_x8sub_6_in_rtcGPR64")
            },
            RegisterClass.GPR64x8Class_with_x8sub_7_in_FIXED_REGS => {
                Str("GPR64x8Class_with_x8sub_7_in_FIXED_REGS")
            },
            RegisterClass.ZTR => {
                Str("ZTR")
            },
            RegisterClass.MPR16 => {
                Str("MPR16")
            },
            RegisterClass.MPR => {
                Str("MPR")
            },
            RegisterClass.MPR8 => {
                Str("MPR8")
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
func registerclass_from_id_page0(value:USize):RegisterClass {
    match value do {
        0u => {
            RegisterClass.FPR8
        },
        1u => {
            RegisterClass.FPR16
        },
        2u => {
            RegisterClass.FPR16_lo
        },
        3u => {
            RegisterClass.PPR
        },
        4u => {
            RegisterClass.PPR_3b
        },
        5u => {
            RegisterClass.PPR_p8to15
        },
        6u => {
            RegisterClass.PPR2
        },
        7u => {
            RegisterClass.PPR2Mul2
        },
        8u => {
            RegisterClass.PPR2_with_psub0_in_PPR_3b
        },
        9u => {
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15
        },
        10u => {
            RegisterClass.PPR2_with_psub1_in_PPR_3b
        },
        11u => {
            RegisterClass.PPR2_with_psub1_in_PPR_p8to15
        },
        12u => {
            RegisterClass.PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_3b
        },
        13u => {
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_p8to15
        },
        14u => {
            RegisterClass.PPR2Mul2_and_PPR2_with_psub0_in_PPR_3b
        },
        15u => {
            RegisterClass.PPR2Mul2_and_PPR2_with_psub0_in_PPR_p8to15
        },
        16u => {
            RegisterClass.PPR2_with_psub0_in_PPR_3b_and_PPR2_with_psub1_in_PPR_p8to15
        },
        17u => {
            RegisterClass.PPR2_with_psub0_in_PPR_p8to15_and_PPR2_with_psub1_in_PPR_3b
        },
        18u => {
            RegisterClass.GPR32all
        },
        19u => {
            RegisterClass.FPR32
        },
        20u => {
            RegisterClass.GPR32
        },
        21u => {
            RegisterClass.GPR32sp
        },
        22u => {
            RegisterClass.GPR32common
        },
        23u => {
            RegisterClass.FPR32_with_hsub_in_FPR16_lo
        },
        24u => {
            RegisterClass.GPR32arg
        },
        25u => {
            RegisterClass.MatrixIndexGPR32_12_15
        },
        26u => {
            RegisterClass.MatrixIndexGPR32_8_11
        },
        27u => {
            RegisterClass.CCR
        },
        28u => {
            RegisterClass.GPR32sponly
        },
        29u => {
            RegisterClass.WSeqPairsClass
        },
        30u => {
            RegisterClass.WSeqPairsClass_with_subo32_in_GPR32common
        },
        31u => {
            RegisterClass.WSeqPairsClass_with_sube32_in_GPR32arg
        },
        32u => {
            RegisterClass.WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_12_15
        },
        33u => {
            RegisterClass.WSeqPairsClass_with_sube32_in_MatrixIndexGPR32_8_11
        },
        34u => {
            RegisterClass.GPR64all
        },
        35u => {
            RegisterClass.FPR64
        },
        36u => {
            RegisterClass.GPR64
        },
        37u => {
            RegisterClass.GPR64sp
        },
        38u => {
            RegisterClass.GPR64common
        },
        39u => {
            RegisterClass.GPR64noip
        },
        40u => {
            RegisterClass.GPR64common_and_GPR64noip
        },
        41u => {
            RegisterClass.tcGPR64
        },
        42u => {
            RegisterClass.GPR64noip_and_tcGPR64
        },
        43u => {
            RegisterClass.FPR64_lo
        },
        44u => {
            RegisterClass.GPR64arg
        },
        45u => {
            RegisterClass.FIXED_REGS
        },
        46u => {
            RegisterClass.GPR64_with_sub_32_in_MatrixIndexGPR32_12_15
        },
        47u => {
            RegisterClass.GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        48u => {
            RegisterClass.FIXED_REGS_with_sub_32
        },
        49u => {
            RegisterClass.rtcGPR64
        },
        50u => {
            RegisterClass.FIXED_REGS_and_GPR64
        },
        51u => {
            RegisterClass.GPR64sponly
        },
        52u => {
            RegisterClass.DD
        },
        53u => {
            RegisterClass.DD_with_dsub0_in_FPR64_lo
        },
        54u => {
            RegisterClass.DD_with_dsub1_in_FPR64_lo
        },
        55u => {
            RegisterClass.XSeqPairsClass
        },
        56u => {
            RegisterClass.DD_with_dsub0_in_FPR64_lo_and_DD_with_dsub1_in_FPR64_lo
        },
        57u => {
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64common
        },
        58u => {
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64noip
        },
        59u => {
            RegisterClass.XSeqPairsClass_with_sube64_in_GPR64noip
        },
        60u => {
            RegisterClass.XSeqPairsClass_with_sube64_in_tcGPR64
        },
        61u => {
            RegisterClass.XSeqPairsClass_with_sube64_in_GPR64noip_and_tcGPR64
        },
        62u => {
            RegisterClass.XSeqPairsClass_with_subo64_in_tcGPR64
        },
        63u => {
            RegisterClass.XSeqPairsClass_with_subo64_in_GPR64noip_and_tcGPR64
        },
        64u => {
            RegisterClass.XSeqPairsClass_with_sub_32_in_GPR32arg
        },
        65u => {
            RegisterClass.XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_12_15
        },
        66u => {
            RegisterClass.XSeqPairsClass_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        67u => {
            RegisterClass.XSeqPairsClass_with_sube64_in_rtcGPR64
        },
        68u => {
            RegisterClass.XSeqPairsClass_with_subo64_in_FIXED_REGS
        },
        69u => {
            RegisterClass.FPR128
        },
        70u => {
            RegisterClass.ZPR
        },
        71u => {
            RegisterClass.FPR128_lo
        },
        72u => {
            RegisterClass.MPR128
        },
        73u => {
            RegisterClass.ZPR_4b
        },
        74u => {
            RegisterClass.ZPR_3b
        },
        75u => {
            RegisterClass.DDD
        },
        76u => {
            RegisterClass.DDD_with_dsub0_in_FPR64_lo
        },
        77u => {
            RegisterClass.DDD_with_dsub1_in_FPR64_lo
        },
        78u => {
            RegisterClass.DDD_with_dsub2_in_FPR64_lo
        },
        79u => {
            RegisterClass.DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub1_in_FPR64_lo
        },
        80u => {
            RegisterClass.DDD_with_dsub1_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo
        },
        81u => {
            RegisterClass.DDD_with_dsub0_in_FPR64_lo_and_DDD_with_dsub2_in_FPR64_lo
        },
        82u => {
            RegisterClass.DDDD
        },
        83u => {
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo
        },
        84u => {
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo
        },
        85u => {
            RegisterClass.DDDD_with_dsub2_in_FPR64_lo
        },
        86u => {
            RegisterClass.DDDD_with_dsub3_in_FPR64_lo
        },
        87u => {
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub1_in_FPR64_lo
        },
        88u => {
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo
        },
        89u => {
            RegisterClass.DDDD_with_dsub2_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo
        },
        90u => {
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub2_in_FPR64_lo
        },
        91u => {
            RegisterClass.DDDD_with_dsub1_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo
        },
        92u => {
            RegisterClass.DDDD_with_dsub0_in_FPR64_lo_and_DDDD_with_dsub3_in_FPR64_lo
        },
        93u => {
            RegisterClass.QQ
        },
        94u => {
            RegisterClass.ZPR2
        },
        95u => {
            RegisterClass.QQ_with_dsub_in_FPR64_lo
        },
        96u => {
            RegisterClass.QQ_with_qsub1_in_FPR128_lo
        },
        97u => {
            RegisterClass.ZPR2Mul2
        },
        98u => {
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo
        },
        99u => {
            RegisterClass.ZPR2_with_zsub1_in_ZPR_4b
        },
        100u => {
            RegisterClass.QQ_with_dsub_in_FPR64_lo_and_QQ_with_qsub1_in_FPR128_lo
        },
        101u => {
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_4b
        },
        102u => {
            RegisterClass.ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        103u => {
            RegisterClass.ZPR2_with_zsub0_in_ZPR_3b
        },
        104u => {
            RegisterClass.ZPR2_with_zsub1_in_ZPR_3b
        },
        105u => {
            RegisterClass.ZPR2_with_dsub_in_FPR64_lo_and_ZPR2_with_zsub1_in_ZPR_3b
        },
        106u => {
            RegisterClass.ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        107u => {
            RegisterClass.ZPR2Strided
        },
        108u => {
            RegisterClass.MPR64
        },
        109u => {
            RegisterClass.ZPR2Strided_with_dsub_in_FPR64_lo
        },
        110u => {
            RegisterClass.QQQ
        },
        111u => {
            RegisterClass.ZPR3
        },
        112u => {
            RegisterClass.QQQ_with_dsub_in_FPR64_lo
        },
        113u => {
            RegisterClass.QQQ_with_qsub1_in_FPR128_lo
        },
        114u => {
            RegisterClass.QQQ_with_qsub2_in_FPR128_lo
        },
        115u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo
        },
        116u => {
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        117u => {
            RegisterClass.ZPR3_with_zsub1_in_ZPR_4b
        },
        118u => {
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        119u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b
        },
        120u => {
            RegisterClass.QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub1_in_FPR128_lo
        },
        121u => {
            RegisterClass.QQQ_with_qsub1_in_FPR128_lo_and_QQQ_with_qsub2_in_FPR128_lo
        },
        122u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_4b
        },
        123u => {
            RegisterClass.ZPR3_with_zsub1_in_ZPR_4b_and_ZPR3_with_zsub2_in_ZPR_4b
        },
        124u => {
            RegisterClass.QQQ_with_dsub_in_FPR64_lo_and_QQQ_with_qsub2_in_FPR128_lo
        },
        125u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_4b
        },
        126u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        127u => {
            RegisterClass.ZPR3_with_zsub0_in_ZPR_3b
        },
        _ => {
            RegisterClass.Unknown
        },
    }
};
func registerclass_from_id_page1(value:USize):RegisterClass {
    match value do {
        128u => {
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        129u => {
            RegisterClass.ZPR3_with_zsub1_in_ZPR_3b
        },
        130u => {
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        131u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b
        },
        132u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        133u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_in_ZPR_3b
        },
        134u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        135u => {
            RegisterClass.ZPR3_with_zsub1_in_ZPR_3b_and_ZPR3_with_zsub2_in_ZPR_3b
        },
        136u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        137u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub2_in_ZPR_3b
        },
        138u => {
            RegisterClass.ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        139u => {
            RegisterClass.ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        140u => {
            RegisterClass.ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        141u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        142u => {
            RegisterClass.ZPR3_with_dsub_in_FPR64_lo_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        143u => {
            RegisterClass.ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        144u => {
            RegisterClass.QQQQ
        },
        145u => {
            RegisterClass.ZPR4
        },
        146u => {
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo
        },
        147u => {
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo
        },
        148u => {
            RegisterClass.QQQQ_with_qsub2_in_FPR128_lo
        },
        149u => {
            RegisterClass.QQQQ_with_qsub3_in_FPR128_lo
        },
        150u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo
        },
        151u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2
        },
        152u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        153u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b
        },
        154u => {
            RegisterClass.ZPR4_with_zsub2_in_ZPR_4b
        },
        155u => {
            RegisterClass.ZPR4_with_zsub3_in_ZPR_4b
        },
        156u => {
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub1_in_FPR128_lo
        },
        157u => {
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub2_in_FPR128_lo
        },
        158u => {
            RegisterClass.QQQQ_with_qsub2_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo
        },
        159u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_4b
        },
        160u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub2_in_ZPR_4b
        },
        161u => {
            RegisterClass.ZPR4_with_zsub2_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b
        },
        162u => {
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub2_in_FPR128_lo
        },
        163u => {
            RegisterClass.QQQQ_with_qsub1_in_FPR128_lo_and_QQQQ_with_qsub3_in_FPR128_lo
        },
        164u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_4b
        },
        165u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_and_ZPR4_with_zsub3_in_ZPR_4b
        },
        166u => {
            RegisterClass.QQQQ_with_dsub_in_FPR64_lo_and_QQQQ_with_qsub3_in_FPR128_lo
        },
        167u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_4b
        },
        168u => {
            RegisterClass.ZPR4Mul4
        },
        169u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        170u => {
            RegisterClass.ZPR4_with_zsub0_in_ZPR_3b
        },
        171u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        172u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        173u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b
        },
        174u => {
            RegisterClass.ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        175u => {
            RegisterClass.ZPR4_with_zsub2_in_ZPR_3b
        },
        176u => {
            RegisterClass.ZPR4_with_zsub3_in_ZPR_3b
        },
        177u => {
            RegisterClass.ZPR4_with_zsub3_in_ZPR_4b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        178u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        179u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_in_ZPR_3b
        },
        180u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_dsub_in_FPR64_lo
        },
        181u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub2_in_ZPR_3b
        },
        182u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_4b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        183u => {
            RegisterClass.ZPR4_with_zsub2_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b
        },
        184u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub2_in_ZPR_3b
        },
        185u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_4b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        186u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_and_ZPR4_with_zsub3_in_ZPR_3b
        },
        187u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub3_in_ZPR_3b
        },
        188u => {
            RegisterClass.ZPR4Mul4_and_ZPR4_with_dsub_in_FPR64_lo
        },
        189u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub0_in_ZPR_3b_and_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        190u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        191u => {
            RegisterClass.ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        192u => {
            RegisterClass.ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        193u => {
            RegisterClass.ZPR4_with_zsub3_in_ZPR_3b_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2
        },
        194u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub0_zsub1_zsub2_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        195u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_and_ZPR4_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub1_zsub2_in_ZPR2Mul2_and_ZPR2_with_zsub0_in_ZPR_3b
        },
        196u => {
            RegisterClass.ZPR4_with_zsub1_in_ZPR_3b_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        197u => {
            RegisterClass.ZPR4Mul4_and_ZPR4_with_zsub0_in_ZPR_3b
        },
        198u => {
            RegisterClass.ZPR4_with_dsub_in_FPR64_lo_with_zsub1_zsub2_zsub3_in_ZPR3_with_zsub2_in_ZPR_3b_and_ZPR3_with_zsub0_zsub1_in_ZPR2Mul2
        },
        199u => {
            RegisterClass.GPR64x8Class
        },
        200u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip
        },
        201u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip
        },
        202u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        203u => {
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        204u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip
        },
        205u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        206u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        207u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64
        },
        208u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        209u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        210u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        211u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_GPR64noip_and_tcGPR64
        },
        212u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_2_in_GPR64noip
        },
        213u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        214u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        215u => {
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64
        },
        216u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        217u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        218u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        219u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        220u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip
        },
        221u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        222u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        223u => {
            RegisterClass.GPR64x8Class_with_x8sub_1_in_GPR64noip_and_tcGPR64
        },
        224u => {
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        225u => {
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        226u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        227u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        228u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_tcGPR64
        },
        229u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        230u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        231u => {
            RegisterClass.ZPR4Strided
        },
        232u => {
            RegisterClass.GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        233u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        234u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        235u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_4_in_GPR64noip
        },
        236u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        237u => {
            RegisterClass.GPR64x8Class_with_x8sub_3_in_GPR64noip_and_tcGPR64
        },
        238u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        239u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        240u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        241u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_tcGPR64
        },
        242u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        243u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_0_in_tcGPR64_and_GPR64x8Class_with_x8sub_0_in_GPR64noip_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        244u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64noip_and_GPR64x8Class_with_x8sub_2_in_GPR64noip_and_GPR64x8Class_with_x8sub_1_in_tcGPR64_and_GPR64x8Class_with_x8sub_6_in_GPR64noip
        },
        245u => {
            RegisterClass.GPR64x8Class_with_x8sub_5_in_GPR64noip_and_tcGPR64
        },
        246u => {
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64noip_and_tcGPR64
        },
        247u => {
            RegisterClass.GPR64x8Class_with_x8sub_7_in_GPR64noip_and_tcGPR64
        },
        248u => {
            RegisterClass.GPR64x8Class_with_sub_32_in_GPR32arg
        },
        249u => {
            RegisterClass.MPR32
        },
        250u => {
            RegisterClass.ZPR4Strided_with_dsub_in_FPR64_lo
        },
        251u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64arg
        },
        252u => {
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_12_15
        },
        253u => {
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        254u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_12_15
        },
        255u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        _ => {
            RegisterClass.Unknown
        },
    }
};
func registerclass_from_id_page2(value:USize):RegisterClass {
    match value do {
        256u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        257u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64arg
        },
        258u => {
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        259u => {
            RegisterClass.GPR64x8Class_with_sub_32_in_GPR32arg_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        260u => {
            RegisterClass.GPR64x8Class_with_sub_32_in_MatrixIndexGPR32_8_11_and_GPR64x8Class_with_x8sub_2_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        261u => {
            RegisterClass.GPR64x8Class_with_x8sub_0_in_rtcGPR64
        },
        262u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_GPR64arg_and_GPR64x8Class_with_x8sub_4_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        263u => {
            RegisterClass.GPR64x8Class_with_x8sub_2_in_rtcGPR64
        },
        264u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_GPR64arg_and_GPR64x8Class_with_x8sub_6_in_GPR64_with_sub_32_in_MatrixIndexGPR32_8_11
        },
        265u => {
            RegisterClass.GPR64x8Class_with_x8sub_4_in_rtcGPR64
        },
        266u => {
            RegisterClass.GPR64x8Class_with_x8sub_6_in_GPR64arg
        },
        267u => {
            RegisterClass.GPR64x8Class_with_x8sub_6_in_rtcGPR64
        },
        268u => {
            RegisterClass.GPR64x8Class_with_x8sub_7_in_FIXED_REGS
        },
        269u => {
            RegisterClass.ZTR
        },
        270u => {
            RegisterClass.MPR16
        },
        271u => {
            RegisterClass.MPR
        },
        272u => {
            RegisterClass.MPR8
        },
        _ => {
            RegisterClass.Unknown
        },
    }
};
func registerclass_from_id(value:USize):RegisterClass {
    match value / 128u do {
        0u => {
            registerclass_from_id_page0(value)
        },
        1u => {
            registerclass_from_id_page1(value)
        },
        2u => {
            registerclass_from_id_page2(value)
        },
        _ => {
            RegisterClass.Unknown
        },
    }
};
func class_catalog():names.Catalog {
    names.Catalog {
        used = 273u,
        lookup = $(index) {
            registerclass_from_id(index).name()
        },
    }
};
const starts_values_chunk0:Array[USize] = [
0u, 32u, 64u, 80u, 96u, 104u, 112u, 128u, 136u, 144u, 152u, 160u,
168u, 175u, 182u, 186u, 190u, 191u, 192u, 225u, 257u, 289u, 321u, 352u,
368u, 376u, 380u, 384u, 385u, 386u, 402u, 417u, 421u, 423u, 425u, 458u,
490u, 522u, 554u, 585u, 614u, 642u, 661u, 678u, 694u, 702u, 706u, 710u,
714u, 716u, 718u, 719u, 720u, 752u, 768u, 784u, 800u, 815u, 830u, 845u,
859u, 869u, 878u, 887u, 895u, 899u, 901u, 903u, 904u, 905u, 937u, 969u,
985u, 1001u, 1017u, 1025u, 1057u, 1073u, 1089u, 1105u, 1120u, 1135u, 1149u, 1181u,
1197u, 1213u, 1229u, 1245u, 1260u, 1275u, 1290u, 1304u, 1318u, 1331u, 1363u, 1395u,
1411u, 1427u, 1443u, 1459u, 1475u, 1490u, 1505u, 1513u, 1521u, 1529u, 1536u, 1540u,
1556u, 1564u, 1572u, 1604u, 1636u, 1652u, 1668u, 1684u, 1700u, 1716u, 1732u, 1748u,
1764u, 1779u, 1794u, 1809u, 1824u, 1838u, 1852u, 1860u, 1868u, 1876u, 1884u, 1892u,
1900u, 1908u, 1915u, 1922u, 1929u, 1936u, 1942u, 1946u, 1950u, 1954u, 1958u, 1961u,
1964u, 1996u, 2028u, 2044u, 2060u, 2076u, 2092u, 2108u, 2124u, 2140u, 2156u, 2172u,
2188u, 2203u, 2218u, 2233u, 2248u, 2263u, 2278u, 2292u, 2306u, 2320u, 2334u, 2347u,
2360u, 2368u, 2376u, 2384u, 2392u, 2400u, 2408u, 2416u, 2424u, 2432u, 2440u, 2447u,
2454u, 2461u, 2468u, 2475u, 2482u, 2488u, 2494u, 2500u, 2505u, 2509u, 2513u, 2517u,
2521u, 2525u, 2529u, 2532u, 2535u, 2538u, 2540u, 2542u, 2554u, 2565u, 2576u, 2587u,
2598u, 2608u, 2618u, 2628u, 2638u, 2648u, 2658u, 2668u, 2677u, 2686u, 2695u, 2704u,
2713u, 2722u, 2731u, 2740u, 2749u, 2757u, 2765u, 2773u, 2781u, 2789u, 2797u, 2805u,
2813u, 2821u, 2829u, 2837u, 2845u, 2852u, 2859u, 2866u, 2873u, 2880u, 2887u, 2894u,
2901u, 2908u, 2915u, 2921u, 2927u, 2933u, 2939u, 2945u, 2950u, 2954u, 2958u, 2962u,
2965u, 2967u, 2969u, 2971u, 2973u, 2975u, 2977u, 2979u, 2980u, 2981u, 2982u, 2983u,
2984u, 2985u, 2986u, 2987u, 2988u, 2989u, 2990u, 2992u, 2993u, 2994u
];
func starts_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 274u do {
        data[0u + i] = starts_values_chunk0[i];
        i = i + 1u;
    };
};
func starts_values():Dsa[USize] {
    let data = Dsa[USize; 274u];
    starts_values_copy0(data);
    data
};
func starts():regs.UList {
    let data = starts_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
const members_values_chunk0:Array[USize] = [
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 32u, 33u, 34u, 35u,
36u, 37u, 38u, 39u, 40u, 41u, 42u, 43u, 76u, 77u, 78u, 79u,
80u, 81u, 82u, 83u, 84u, 85u, 86u, 87u, 88u, 89u, 90u, 91u,
92u, 93u, 94u, 95u, 96u, 97u, 98u, 99u, 100u, 101u, 102u, 103u,
104u, 105u, 106u, 107u, 76u, 77u, 78u, 79u, 80u, 81u, 82u, 83u,
84u, 85u, 86u, 87u, 88u, 89u, 90u, 91u, 108u, 109u, 110u, 111u,
112u, 113u, 114u, 115u, 116u, 117u, 118u, 119u, 120u, 121u, 122u, 123u,
108u, 109u, 110u, 111u, 112u, 113u, 114u, 115u, 116u, 117u, 118u, 119u,
120u, 121u, 122u, 123u, 440u, 441u, 442u, 443u, 444u, 445u, 446u, 447u,
448u, 449u, 450u, 451u, 452u, 453u, 454u, 455u, 440u, 442u, 444u, 446u,
448u, 450u, 452u, 454u, 440u, 441u, 442u, 443u, 444u, 445u, 446u, 447u,
448u, 449u, 450u, 451u, 452u, 453u, 454u, 455u, 440u, 441u, 442u, 443u,
444u, 445u, 446u, 455u, 447u, 448u, 449u, 450u, 451u, 452u, 453u, 454u,
440u, 441u, 442u, 443u, 444u, 445u, 446u, 448u, 449u, 450u, 451u, 452u,
453u, 454u, 440u, 442u, 444u, 446u, 448u, 450u, 452u, 454u, 447u, 455u,
188u, 189u, 190u, 191u, 192u, 193u, 194u, 195u, 196u, 197u, 198u, 199u,
200u, 201u, 202u, 203u, 204u, 205u, 206u, 207u, 208u, 209u, 210u, 211u,
212u, 213u, 214u, 215u, 216u, 217u, 218u, 9u, 8u, 156u, 157u, 158u,
159u, 160u, 161u, 162u, 163u, 164u, 165u, 166u, 167u, 168u, 169u, 170u,
171u, 172u, 173u, 174u, 175u, 176u, 177u, 178u, 179u, 180u, 181u, 182u,
183u, 184u, 185u, 186u, 187u, 188u, 189u, 190u, 191u, 192u, 193u, 194u,
195u, 196u, 197u, 198u, 199u, 200u, 201u, 202u, 203u, 204u, 205u, 206u,
207u, 208u, 209u, 210u, 211u, 212u, 213u, 214u, 215u, 216u, 217u, 218u,
9u, 188u, 189u, 190u, 191u, 192u, 193u, 194u, 195u, 196u, 197u, 198u,
199u, 200u, 201u, 202u, 203u, 204u, 205u, 206u, 207u, 208u, 209u, 210u,
211u, 212u, 213u, 214u, 215u, 216u, 217u, 218u, 8u, 188u, 189u, 190u,
191u, 192u, 193u, 194u, 195u, 196u, 197u, 198u, 199u, 200u, 201u, 202u,
203u, 204u, 205u, 206u, 207u, 208u, 209u, 210u, 211u, 212u, 213u, 214u,
215u, 216u, 217u, 218u, 156u, 157u, 158u, 159u, 160u, 161u, 162u, 163u,
164u, 165u, 166u, 167u, 168u, 169u, 170u, 171u, 188u, 189u, 190u, 191u,
192u, 193u, 194u, 195u, 200u, 201u, 202u, 203u, 196u, 197u, 198u, 199u,
5u, 8u, 565u, 566u, 567u, 568u, 569u, 570u, 571u, 572u, 573u, 574u,
575u, 576u, 577u, 578u, 579u, 564u, 565u, 566u, 567u, 568u, 569u, 570u,
571u, 572u, 573u, 574u, 575u, 576u, 577u, 578u, 579u, 565u, 566u, 567u,
568u, 571u, 572u, 569u, 570u, 219u, 220u, 221u, 222u, 223u, 224u, 225u,
226u, 227u, 228u, 229u, 230u, 231u, 232u, 233u, 234u, 235u, 236u, 237u,
238u, 239u, 240u, 241u, 242u, 243u, 244u, 245u, 246u, 247u, 2u, 4u,
10u, 6u, 44u, 45u, 46u, 47u, 48u, 49u, 50u, 51u, 52u, 53u,
54u, 55u, 56u, 57u, 58u, 59u, 60u, 61u, 62u, 63u, 64u, 65u,
66u, 67u, 68u, 69u, 70u, 71u, 72u, 73u, 74u, 75u, 219u, 220u,
221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u, 229u, 230u, 231u, 232u,
233u, 234u, 235u, 236u, 237u, 238u, 239u, 240u, 241u, 242u, 243u, 244u,
245u, 246u, 247u, 2u, 4u, 10u, 219u, 220u, 221u, 222u, 223u, 224u,
225u, 226u, 227u, 228u, 229u, 230u, 231u, 232u, 233u, 234u, 235u, 236u,
237u, 238u, 239u, 240u, 241u, 242u, 243u, 244u, 245u, 246u, 247u, 2u,
4u, 6u, 219u, 220u, 221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u,
229u, 230u, 231u, 232u, 233u, 234u, 235u, 236u, 237u, 238u, 239u, 240u,
241u, 242u, 243u, 244u, 245u, 246u, 247u, 2u, 4u, 219u, 220u, 221u,
222u, 223u, 224u, 225u, 226u, 227u, 228u, 229u, 230u, 231u, 232u, 233u,
234u, 237u, 238u, 239u, 240u, 241u, 242u, 243u, 244u, 245u, 246u, 247u,
2u, 10u, 219u, 220u, 221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u,
229u, 230u, 231u, 232u, 233u, 234u, 237u, 238u, 239u, 240u, 241u, 242u,
243u, 244u, 245u, 246u, 247u, 2u, 219u, 220u, 221u, 222u, 223u, 224u,
225u, 226u, 227u, 228u, 229u, 230u, 231u, 232u, 233u, 234u, 235u, 236u,
237u, 219u, 220u, 221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u, 229u,
230u, 231u, 232u, 233u, 234u, 237u, 44u, 45u, 46u, 47u, 48u, 49u,
50u, 51u, 52u, 53u, 54u, 55u, 56u, 57u, 58u, 59u, 219u, 220u,
221u, 222u, 223u, 224u, 225u, 226u, 2u, 6u, 7u, 1u, 231u, 232u,
233u, 234u, 227u, 228u, 229u, 230u, 2u, 6u, 235u, 236u, 2u, 6u,
344u, 345u, 346u, 347u, 348u, 349u, 350u, 351u, 352u, 353u, 354u, 355u,
356u, 357u, 358u, 359u, 360u, 361u, 362u, 363u, 364u, 365u, 366u, 367u,
368u, 369u, 370u, 371u, 372u, 373u, 374u, 375u, 344u, 345u, 346u, 347u,
348u, 349u, 350u, 351u, 352u, 353u, 354u, 355u, 356u, 357u, 358u, 359u,
344u, 345u, 346u, 347u, 348u, 349u, 350u, 351u, 352u, 353u, 354u, 355u,
356u, 357u, 358u, 375u, 582u, 583u, 584u, 585u, 586u, 587u, 588u, 589u,
590u, 591u, 592u, 593u, 594u, 595u, 581u, 580u, 344u, 345u, 346u, 347u,
348u, 349u, 350u, 351u, 352u, 353u, 354u, 355u, 356u, 357u, 358u, 582u,
583u, 584u, 585u, 586u, 587u, 588u, 589u, 590u, 591u, 592u, 593u, 594u,
595u, 581u, 582u, 583u, 584u, 585u, 586u, 587u, 588u, 589u, 591u, 592u,
593u, 594u, 595u, 581u, 580u, 582u, 583u, 584u, 585u, 586u, 587u, 588u,
589u, 591u, 592u, 593u, 594u, 595u, 581u, 582u, 583u, 584u, 585u, 586u,
587u, 588u, 589u, 590u, 591u, 582u, 583u, 584u, 585u, 586u, 587u, 588u,
589u, 591u, 582u, 583u, 584u, 585u, 586u, 587u, 588u, 589u, 590u, 582u,
583u, 584u, 585u, 586u, 587u, 588u, 589u, 582u, 583u, 584u, 585u, 588u,
589u, 586u, 587u, 590u, 581u, 124u, 125u, 126u, 127u, 128u, 129u, 130u,
131u, 132u, 133u, 134u, 135u, 136u, 137u, 138u, 139u, 140u, 141u, 142u,
143u, 144u, 145u, 146u, 147u, 148u, 149u, 150u, 151u, 152u, 153u, 154u,
155u, 248u, 249u, 250u, 251u, 252u, 253u, 254u, 255u, 256u, 257u, 258u,
259u, 260u, 261u, 262u, 263u, 264u, 265u, 266u, 267u, 268u, 269u, 270u,
271u, 272u, 273u, 274u, 275u, 276u, 277u, 278u, 279u, 124u, 125u, 126u,
127u, 128u, 129u, 130u, 131u, 132u, 133u, 134u, 135u, 136u, 137u, 138u,
139u, 291u, 292u, 293u, 294u, 295u, 296u, 297u, 298u, 299u, 300u, 301u,
302u, 303u, 304u, 305u, 306u, 248u, 249u, 250u, 251u, 252u, 253u, 254u,
255u, 256u, 257u, 258u, 259u, 260u, 261u, 262u, 263u, 248u, 249u, 250u,
251u, 252u, 253u, 254u, 255u, 408u, 409u, 410u, 411u, 412u, 413u, 414u,
415u, 416u, 417u, 418u, 419u, 420u, 421u, 422u, 423u, 424u, 425u, 426u,
427u, 428u, 429u, 430u, 431u, 432u, 433u, 434u, 435u, 436u, 437u, 438u,
439u, 408u, 409u, 410u, 411u, 412u, 413u, 414u, 415u, 416u, 417u, 418u,
419u, 420u, 421u, 422u, 423u, 408u, 409u, 410u, 411u, 412u, 413u, 414u,
415u, 416u, 417u, 418u, 419u, 420u, 421u, 422u, 439u, 408u, 409u, 410u,
411u, 412u, 413u, 414u, 415u, 416u, 417u, 418u, 419u, 420u, 421u, 438u,
439u, 408u, 409u, 410u, 411u, 412u, 413u, 414u, 415u, 416u, 417u, 418u,
419u, 420u, 421u, 422u, 408u, 409u, 410u, 411u, 412u, 413u, 414u, 415u,
416u, 417u, 418u, 419u, 420u, 421u, 439u, 408u, 409u, 410u, 411u, 412u,
413u, 414u, 415u, 416u, 417u, 418u, 419u, 420u, 421u, 376u, 377u, 378u,
379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u, 388u, 389u, 390u,
391u, 392u, 393u, 394u, 395u, 396u, 397u, 398u, 399u, 400u, 401u, 402u,
403u, 404u, 405u, 406u, 407u, 376u, 377u, 378u, 379u, 380u, 381u, 382u,
383u, 384u, 385u, 386u, 387u, 388u, 389u, 390u, 391u, 376u, 377u, 378u,
379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u, 388u, 389u, 390u,
407u, 376u, 377u, 378u, 379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u,
387u, 388u, 389u, 406u, 407u, 376u, 377u, 378u, 379u, 380u, 381u, 382u,
383u, 384u, 385u, 386u, 387u, 388u, 405u, 406u, 407u, 376u, 377u, 378u,
379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u, 388u, 389u, 390u,
376u, 377u, 378u, 379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u,
388u, 389u, 407u, 376u, 377u, 378u, 379u, 380u, 381u, 382u, 383u, 384u,
385u, 386u, 387u, 388u, 406u, 407u, 376u, 377u, 378u, 379u, 380u, 381u,
382u, 383u, 384u, 385u, 386u, 387u, 388u, 389u, 376u, 377u, 378u, 379u,
380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u, 388u, 407u, 376u, 377u,
378u, 379u, 380u, 381u, 382u, 383u, 384u, 385u, 386u, 387u, 388u, 456u,
457u, 458u, 459u, 460u, 461u, 462u, 463u, 464u, 465u, 466u, 467u, 468u,
469u, 470u, 471u, 472u, 473u, 474u, 475u, 476u, 477u, 478u, 479u, 480u,
481u, 482u, 483u, 484u, 485u, 486u, 487u, 596u, 597u, 598u, 599u, 600u,
601u, 602u, 603u, 604u, 605u, 606u, 607u, 608u, 609u, 610u, 611u, 612u,
613u, 614u, 615u, 616u, 617u, 618u, 619u, 620u, 621u, 622u, 623u, 624u,
625u, 626u, 627u, 456u, 457u, 458u, 459u, 460u, 461u, 462u, 463u, 464u,
465u, 466u, 467u, 468u, 469u, 470u, 471u, 456u, 457u, 458u, 459u, 460u,
461u, 462u, 463u, 464u, 465u, 466u, 467u, 468u, 469u, 470u, 487u, 596u,
598u, 600u, 602u, 604u, 606u, 608u, 610u, 612u, 614u, 616u, 618u, 620u,
622u, 624u, 626u, 596u, 597u, 598u, 599u, 600u, 601u, 602u, 603u, 604u,
605u, 606u, 607u, 608u, 609u, 610u, 611u, 596u, 597u, 598u, 599u, 600u,
601u, 602u, 603u, 604u, 605u, 606u, 607u, 608u, 609u, 610u, 627u, 456u,
457u, 458u, 459u, 460u, 461u, 462u, 463u, 464u, 465u, 466u, 467u, 468u,
469u, 470u, 596u, 597u, 598u, 599u, 600u, 601u, 602u, 603u, 604u, 605u,
606u, 607u, 608u, 609u, 610u, 596u, 598u, 600u, 602u, 604u, 606u, 608u,
610u, 596u, 597u, 598u, 599u, 600u, 601u, 602u, 603u, 596u, 597u, 598u,
599u, 600u, 601u, 602u, 627u, 596u, 597u, 598u, 599u, 600u, 601u, 602u,
596u, 598u, 600u, 602u, 700u, 701u, 702u, 703u, 704u, 705u, 706u, 707u,
692u, 693u, 694u, 695u, 696u, 697u, 698u, 699u, 281u, 282u, 283u, 284u,
285u, 286u, 287u, 288u, 700u, 701u, 702u, 703u, 704u, 705u, 706u, 707u,
520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u, 528u, 529u, 530u, 531u,
532u, 533u, 534u, 535u, 536u, 537u, 538u, 539u, 540u, 541u, 542u, 543u,
544u, 545u, 546u, 547u, 548u, 549u, 550u, 551u, 660u, 661u, 662u, 663u,
664u, 665u, 666u, 667u, 668u, 669u, 670u, 671u, 672u, 673u, 674u, 675u,
676u, 677u, 678u, 679u, 680u, 681u, 682u, 683u, 684u, 685u, 686u, 687u,
688u, 689u, 690u, 691u, 520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u,
528u, 529u, 530u, 531u, 532u, 533u, 534u, 535u, 520u, 521u, 522u, 523u,
524u, 525u, 526u, 527u, 528u, 529u, 530u, 531u, 532u, 533u, 534u, 551u,
520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u, 528u, 529u, 530u, 531u,
532u, 533u, 550u, 551u, 660u, 661u, 662u, 663u, 664u, 665u, 666u, 667u,
668u, 669u, 670u, 671u, 672u, 673u, 674u, 675u, 660u, 662u, 664u, 666u,
668u, 670u, 672u, 674u, 676u, 678u, 680u, 682u, 684u, 686u, 688u, 690u,
660u, 661u, 662u, 663u, 664u, 665u, 666u, 667u, 668u, 669u, 670u, 671u,
672u, 673u, 674u, 691u, 661u, 663u, 665u, 667u, 669u, 671u, 673u, 675u,
677u, 679u, 681u, 683u, 685u, 687u, 689u, 691u, 660u, 661u, 662u, 663u,
664u, 665u, 666u, 667u, 668u, 669u, 670u, 671u, 672u, 673u, 690u, 691u,
520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u, 528u, 529u, 530u, 531u,
532u, 533u, 534u, 520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u, 528u,
529u, 530u, 531u, 532u, 533u, 551u, 660u, 661u, 662u, 663u, 664u, 665u,
666u, 667u, 668u, 669u, 670u, 671u, 672u, 673u, 674u, 660u, 661u, 662u,
663u, 664u, 665u, 666u, 667u, 668u, 669u, 670u, 671u, 672u, 673u, 691u,
520u, 521u, 522u, 523u, 524u, 525u, 526u, 527u, 528u, 529u, 530u, 531u,
532u, 533u, 660u, 661u, 662u, 663u, 664u, 665u, 666u, 667u, 668u, 669u,
670u, 671u, 672u, 673u, 661u, 663u, 665u, 667u, 669u, 671u, 673u, 675u,
660u, 661u, 662u, 663u, 664u, 665u, 666u, 667u, 660u, 662u, 664u, 666u,
668u, 670u, 672u, 674u, 660u, 661u, 662u, 663u, 664u, 665u, 666u, 691u,
661u, 663u, 665u, 667u, 669u, 671u, 673u, 691u, 660u, 661u, 662u, 663u,
664u, 665u, 690u, 691u, 660u, 662u, 664u, 666u, 668u, 670u, 672u, 690u,
660u, 661u, 662u, 663u, 664u, 665u, 666u, 661u, 663u, 665u, 667u, 669u,
671u, 673u, 660u, 661u, 662u, 663u, 664u, 665u, 691u, 660u, 662u, 664u,
666u, 668u, 670u, 672u, 660u, 661u, 662u, 663u, 664u, 665u, 661u, 663u,
665u, 667u, 660u, 662u, 664u, 666u, 661u, 663u, 665u, 691u, 660u, 662u,
664u, 690u, 661u, 663u, 665u, 660u, 662u, 664u, 488u, 489u, 490u, 491u,
492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u, 500u, 501u, 502u, 503u,
504u, 505u, 506u, 507u, 508u, 509u, 510u, 511u, 512u, 513u, 514u, 515u,
516u, 517u, 518u, 519u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u,
636u, 637u, 638u, 639u, 640u, 641u, 642u, 643u, 644u, 645u, 646u, 647u,
648u, 649u, 650u, 651u, 652u, 653u, 654u, 655u, 656u, 657u, 658u, 659u,
488u, 489u, 490u, 491u, 492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u,
500u, 501u, 502u, 503u, 488u, 489u, 490u, 491u, 492u, 493u, 494u, 495u,
496u, 497u, 498u, 499u, 500u, 501u, 502u, 519u, 488u, 489u, 490u, 491u,
492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u, 500u, 501u, 518u, 519u,
488u, 489u, 490u, 491u, 492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u,
500u, 517u, 518u, 519u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u,
636u, 637u, 638u, 639u, 640u, 641u, 642u, 643u, 628u, 630u, 632u, 634u,
636u, 638u, 640u, 642u, 644u, 646u, 648u, 650u, 652u, 654u, 656u, 658u,
629u, 631u, 633u, 635u, 637u, 639u, 641u, 643u, 645u, 647u, 649u, 651u,
653u, 655u, 657u, 659u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u,
636u, 637u, 638u, 639u, 640u, 641u, 642u, 659u, 628u, 629u, 630u, 631u,
632u, 633u, 634u, 635u, 636u, 637u, 638u, 639u, 640u, 641u, 658u, 659u,
628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u, 636u, 637u, 638u, 639u,
640u, 657u, 658u, 659u, 488u, 489u, 490u, 491u, 492u, 493u, 494u, 495u,
496u, 497u, 498u, 499u, 500u, 501u, 502u, 488u, 489u, 490u, 491u, 492u,
493u, 494u, 495u, 496u, 497u, 498u, 499u, 500u, 501u, 519u, 488u, 489u,
490u, 491u, 492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u, 500u, 518u,
519u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u, 636u, 637u, 638u,
639u, 640u, 641u, 642u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u,
636u, 637u, 638u, 639u, 640u, 641u, 659u, 628u, 629u, 630u, 631u, 632u,
633u, 634u, 635u, 636u, 637u, 638u, 639u, 640u, 658u, 659u, 488u, 489u,
490u, 491u, 492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u, 500u, 501u,
488u, 489u, 490u, 491u, 492u, 493u, 494u, 495u, 496u, 497u, 498u, 499u,
500u, 519u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u, 636u, 637u,
638u, 639u, 640u, 641u, 628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u,
636u, 637u, 638u, 639u, 640u, 659u, 488u, 489u, 490u, 491u, 492u, 493u,
494u, 495u, 496u, 497u, 498u, 499u, 500u, 628u, 629u, 630u, 631u, 632u,
633u, 634u, 635u, 636u, 637u, 638u, 639u, 640u, 628u, 632u, 636u, 640u,
644u, 648u, 652u, 656u, 629u, 631u, 633u, 635u, 637u, 639u, 641u, 643u,
628u, 629u, 630u, 631u, 632u, 633u, 634u, 635u, 628u, 630u, 632u, 634u,
636u, 638u, 640u, 642u, 629u, 631u, 633u, 635u, 637u, 639u, 641u, 659u,
628u, 629u, 630u, 631u, 632u, 633u, 634u, 659u, 628u, 630u, 632u, 634u,
636u, 638u, 640u, 658u, 628u, 629u, 630u, 631u, 632u, 633u, 658u, 659u,
628u, 629u, 630u, 631u, 632u, 657u, 658u, 659u, 629u, 631u, 633u, 635u,
637u, 639u, 657u, 659u, 629u, 631u, 633u, 635u, 637u, 639u, 641u, 628u,
629u, 630u, 631u, 632u, 633u, 634u, 628u, 630u, 632u, 634u, 636u, 638u,
640u, 628u, 629u, 630u, 631u, 632u, 633u, 659u, 629u, 631u, 633u, 635u,
637u, 639u, 659u, 628u, 629u, 630u, 631u, 632u, 658u, 659u, 628u, 629u,
630u, 631u, 632u, 633u, 629u, 631u, 633u, 635u, 637u, 639u, 628u, 629u,
630u, 631u, 632u, 659u, 628u, 629u, 630u, 631u, 632u, 628u, 632u, 636u,
640u, 629u, 631u, 633u, 635u, 628u, 630u, 632u, 634u, 629u, 631u, 633u,
659u, 628u, 630u, 632u, 658u, 629u, 631u, 657u, 659u, 629u, 631u, 633u,
628u, 630u, 632u, 629u, 631u, 659u, 628u, 632u, 629u, 631u, 553u, 554u,
555u, 556u, 557u, 558u, 559u, 560u, 561u, 562u, 563u, 552u, 553u, 554u,
555u, 556u, 557u, 558u, 559u, 560u, 562u, 563u, 552u, 553u, 554u, 555u,
556u, 557u, 558u, 559u, 561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u,
557u, 558u, 560u, 561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u,
559u, 560u, 561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u, 558u,
559u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u, 558u, 560u, 562u,
563u, 552u, 553u, 554u, 555u, 556u, 557u, 559u, 560u, 562u, 563u, 552u,
553u, 554u, 555u, 556u, 557u, 558u, 559u, 560u, 561u, 562u, 553u, 554u,
555u, 556u, 557u, 558u, 561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u,
557u, 559u, 561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u, 560u,
561u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u, 558u, 559u, 560u,
562u, 553u, 554u, 555u, 556u, 557u, 558u, 559u, 561u, 562u, 553u, 554u,
555u, 556u, 557u, 558u, 560u, 561u, 562u, 553u, 554u, 555u, 556u, 557u,
559u, 560u, 561u, 562u, 553u, 554u, 555u, 556u, 557u, 558u, 559u, 560u,
561u, 553u, 554u, 555u, 556u, 557u, 558u, 562u, 563u, 552u, 553u, 554u,
555u, 556u, 557u, 559u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u,
560u, 562u, 563u, 552u, 553u, 554u, 555u, 556u, 557u, 561u, 562u, 563u,
552u, 553u, 554u, 555u, 556u, 557u, 558u, 559u, 562u, 553u, 554u, 555u,
556u, 557u, 558u, 560u, 562u, 553u, 554u, 555u, 556u, 557u, 559u, 560u,
562u, 553u, 554u, 555u, 556u, 557u, 558u, 559u, 560u, 553u, 554u, 555u,
556u, 557u, 558u, 560u, 561u, 553u, 554u, 555u, 556u, 557u, 559u, 560u,
561u, 553u, 554u, 555u, 556u, 557u, 558u, 561u, 562u, 553u, 554u, 555u,
556u, 557u, 559u, 561u, 562u, 553u, 554u, 555u, 556u, 557u, 558u, 559u,
561u, 553u, 554u, 555u, 556u, 557u, 560u, 561u, 562u, 553u, 554u, 555u,
556u, 557u, 562u, 563u, 552u, 712u, 713u, 714u, 715u, 708u, 709u, 710u,
711u, 553u, 554u, 555u, 556u, 557u, 559u, 560u, 553u, 554u, 555u, 556u,
557u, 558u, 562u, 553u, 554u, 555u, 556u, 557u, 559u, 562u, 553u, 554u,
555u, 556u, 557u, 558u, 561u, 553u, 554u, 555u, 556u, 557u, 559u, 561u,
553u, 554u, 555u, 556u, 557u, 558u, 559u, 553u, 554u, 555u, 556u, 557u,
560u, 562u, 553u, 554u, 555u, 556u, 557u, 560u, 561u, 553u, 554u, 555u,
556u, 557u, 561u, 562u, 553u, 554u, 555u, 556u, 557u, 558u, 560u, 553u,
554u, 555u, 556u, 557u, 560u, 553u, 554u, 555u, 556u, 557u, 562u, 553u,
554u, 555u, 556u, 557u, 561u, 553u, 554u, 555u, 556u, 557u, 558u, 553u,
554u, 555u, 556u, 557u, 559u, 553u, 554u, 555u, 556u, 557u, 553u, 554u,
555u, 556u, 307u, 308u, 309u, 310u, 712u, 713u, 714u, 715u, 553u, 554u,
555u, 559u, 560u, 557u, 558u, 558u, 559u, 556u, 557u, 555u, 556u, 553u,
554u, 554u, 555u, 556u, 557u, 561u, 555u, 560u, 554u, 559u, 553u, 558u,
552u, 311u, 289u, 290u, 11u, 280u
];
func members_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 2994u do {
        data[0u + i] = members_values_chunk0[i];
        i = i + 1u;
    };
};
func members_values():Dsa[USize] {
    let data = Dsa[USize; 2994u];
    members_values_copy0(data);
    data
};
func members():regs.UList {
    let data = members_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
const encodings_values_chunk0:Array[USize] = [
0u, 0u, 29u, 0u, 30u, 0u, 31u, 0u, 31u, 31u, 31u, 0u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u,
9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u,
21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 31u, 0u, 0u, 1u, 2u, 3u, 4u, 5u, 6u,
7u, 0u, 1u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u,
9u, 10u, 11u, 12u, 13u, 14u, 15u, 0u, 1u, 2u, 3u, 0u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u,
22u, 0u, 2u, 4u, 6u, 8u, 10u, 12u, 14u, 16u, 18u, 20u,
30u, 0u, 2u, 4u, 6u, 8u, 10u, 12u, 14u, 16u, 18u, 20u,
22u, 24u, 26u, 28u, 30u, 28u, 0u, 2u, 4u, 6u, 8u, 10u,
12u, 14u, 16u, 18u, 20u, 22u, 24u, 26u, 0u, 1u, 2u, 3u,
4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u,
16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u,
28u, 29u, 30u, 31u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
8u, 9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u,
0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u, 8u, 9u, 10u, 11u,
12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u, 23u,
24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 16u, 17u, 18u, 19u,
20u, 21u, 22u, 23u, 0u, 1u, 2u, 3u, 4u, 5u, 6u, 7u,
16u, 17u, 18u, 19u, 0u, 1u, 2u, 3u
];
func encodings_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 716u do {
        data[0u + i] = encodings_values_chunk0[i];
        i = i + 1u;
    };
};
func encodings_values():Dsa[USize] {
    let data = Dsa[USize; 716u];
    encodings_values_copy0(data);
    data
};
func encodings():regs.UList {
    let data = encodings_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
const sub_starts_values_chunk0:Array[USize] = [
0u, 0u, 0u, 1u, 1u, 2u, 2u, 3u, 3u, 3u, 3u, 4u,
5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u,
5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u,
5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 6u, 7u, 8u,
9u, 10u, 11u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u,
21u, 22u, 23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 32u,
33u, 34u, 35u, 36u, 37u, 38u, 39u, 40u, 41u, 42u, 43u, 44u,
45u, 46u, 47u, 48u, 49u, 50u, 51u, 52u, 53u, 54u, 55u, 56u,
57u, 58u, 59u, 60u, 61u, 62u, 63u, 64u, 65u, 66u, 67u, 68u,
69u, 69u, 69u, 69u, 69u, 69u, 69u, 69u, 69u, 69u, 69u, 69u,
69u, 69u, 69u, 69u, 69u, 70u, 71u, 72u, 73u, 74u, 75u, 76u,
77u, 78u, 79u, 80u, 81u, 82u, 83u, 84u, 85u, 86u, 87u, 88u,
89u, 90u, 91u, 92u, 93u, 94u, 95u, 96u, 97u, 98u, 99u, 100u,
101u, 102u, 103u, 104u, 105u, 106u, 107u, 108u, 109u, 110u, 111u, 112u,
113u, 114u, 115u, 116u, 117u, 118u, 119u, 120u, 121u, 122u, 123u, 124u,
125u, 126u, 127u, 128u, 129u, 130u, 131u, 132u, 133u, 133u, 133u, 133u,
133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u,
133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u, 133u,
133u, 133u, 133u, 133u, 134u, 135u, 136u, 137u, 138u, 139u, 140u, 141u,
142u, 143u, 144u, 145u, 146u, 147u, 148u, 149u, 150u, 151u, 152u, 153u,
154u, 155u, 156u, 157u, 158u, 159u, 160u, 161u, 162u, 164u, 166u, 168u,
170u, 172u, 174u, 176u, 178u, 180u, 182u, 184u, 186u, 188u, 190u, 192u,
194u, 196u, 198u, 200u, 202u, 204u, 206u, 208u, 210u, 212u, 214u, 216u,
218u, 220u, 222u, 224u, 226u, 228u, 230u, 232u, 234u, 236u, 238u, 240u,
242u, 244u, 246u, 248u, 248u, 248u, 248u, 248u, 248u, 248u, 248u, 248u,
248u, 248u, 248u, 248u, 248u, 248u, 248u, 248u, 250u, 252u, 254u, 256u,
256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u,
256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u,
256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 256u, 258u, 260u, 262u,
264u, 266u, 268u, 270u, 272u, 274u, 276u, 278u, 280u, 282u, 284u, 286u,
288u, 290u, 292u, 294u, 296u, 298u, 300u, 302u, 304u, 306u, 308u, 310u,
312u, 314u, 316u, 318u, 320u, 324u, 328u, 332u, 336u, 340u, 344u, 348u,
352u, 356u, 360u, 364u, 368u, 372u, 376u, 380u, 384u, 388u, 392u, 396u,
400u, 404u, 408u, 412u, 416u, 420u, 424u, 428u, 432u, 436u, 440u, 444u,
448u, 451u, 454u, 457u, 460u, 463u, 466u, 469u, 472u, 475u, 478u, 481u,
484u, 487u, 490u, 493u, 496u, 499u, 502u, 505u, 508u, 511u, 514u, 517u,
520u, 523u, 526u, 529u, 532u, 535u, 538u, 541u, 544u, 546u, 548u, 550u,
552u, 554u, 556u, 558u, 560u, 562u, 564u, 566u, 568u, 570u, 572u, 574u,
576u, 578u, 580u, 582u, 584u, 586u, 588u, 590u, 592u, 594u, 596u, 598u,
600u, 602u, 604u, 606u, 608u, 610u, 612u, 614u, 616u, 618u, 620u, 622u,
624u, 626u, 628u, 630u, 632u, 634u, 636u, 638u, 640u, 644u, 648u, 652u,
656u, 660u, 664u, 668u, 672u, 676u, 680u, 684u, 688u, 692u, 696u, 700u,
704u, 708u, 712u, 716u, 720u, 724u, 728u, 732u, 736u, 740u, 744u, 748u,
752u, 756u, 760u, 764u, 768u, 771u, 774u, 777u, 780u, 783u, 786u, 789u,
792u, 795u, 798u, 801u, 804u, 807u, 810u, 813u, 816u, 819u, 822u, 825u,
828u, 831u, 834u, 837u, 840u, 843u, 846u, 849u, 852u, 855u, 858u, 861u,
864u, 872u, 880u, 888u, 896u, 904u, 912u, 920u, 928u, 936u, 944u, 952u,
960u, 962u, 964u, 966u, 968u, 970u, 972u, 974u, 976u, 978u, 980u, 982u,
984u, 986u, 988u, 990u, 992u, 994u, 996u, 998u, 1000u, 1002u, 1004u, 1006u,
1008u, 1010u, 1012u, 1014u, 1016u, 1018u, 1020u, 1022u, 1024u, 1026u, 1028u, 1030u,
1032u, 1034u, 1036u, 1038u, 1040u, 1042u, 1044u, 1046u, 1048u, 1050u, 1052u, 1054u,
1056u, 1058u, 1060u, 1062u, 1064u, 1066u, 1068u, 1070u, 1072u, 1074u, 1076u, 1078u,
1080u, 1082u, 1084u, 1086u, 1088u, 1092u, 1096u, 1100u, 1104u, 1108u, 1112u, 1116u,
1120u, 1124u, 1128u, 1132u, 1136u, 1140u, 1144u, 1148u, 1152u, 1156u, 1160u, 1164u,
1168u, 1172u, 1176u, 1180u, 1184u, 1188u, 1192u, 1196u, 1200u, 1204u, 1208u, 1212u,
1216u, 1219u, 1222u, 1225u, 1228u, 1231u, 1234u, 1237u, 1240u, 1243u, 1246u, 1249u,
1252u, 1255u, 1258u, 1261u, 1264u, 1267u, 1270u, 1273u, 1276u, 1279u, 1282u, 1285u,
1288u, 1291u, 1294u, 1297u, 1300u, 1303u, 1306u, 1309u, 1312u, 1314u, 1316u, 1318u,
1320u, 1322u, 1324u, 1326u, 1328u, 1330u, 1332u, 1334u, 1336u, 1338u, 1340u, 1342u,
1344u, 1348u, 1352u, 1356u, 1360u, 1364u, 1368u, 1372u, 1376u
];
func sub_starts_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 717u do {
        data[0u + i] = sub_starts_values_chunk0[i];
        i = i + 1u;
    };
};
func sub_starts_values():Dsa[USize] {
    let data = Dsa[USize; 717u];
    sub_starts_values_copy0(data);
    data
};
func sub_starts():regs.UList {
    let data = sub_starts_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
const sub_regs_values_chunk0:Array[USize] = [
217u, 218u, 8u, 9u, 280u, 156u, 157u, 158u, 159u, 160u, 161u, 162u,
163u, 164u, 165u, 166u, 167u, 168u, 169u, 170u, 171u, 172u, 173u, 174u,
175u, 176u, 177u, 178u, 179u, 180u, 181u, 182u, 183u, 184u, 185u, 186u,
187u, 12u, 13u, 14u, 15u, 16u, 17u, 18u, 19u, 20u, 21u, 22u,
23u, 24u, 25u, 26u, 27u, 28u, 29u, 30u, 31u, 32u, 33u, 34u,
35u, 36u, 37u, 38u, 39u, 40u, 41u, 42u, 43u, 44u, 45u, 46u,
47u, 48u, 49u, 50u, 51u, 52u, 53u, 54u, 55u, 56u, 57u, 58u,
59u, 60u, 61u, 62u, 63u, 64u, 65u, 66u, 67u, 68u, 69u, 70u,
71u, 72u, 73u, 74u, 75u, 76u, 77u, 78u, 79u, 80u, 81u, 82u,
83u, 84u, 85u, 86u, 87u, 88u, 89u, 90u, 91u, 92u, 93u, 94u,
95u, 96u, 97u, 98u, 99u, 100u, 101u, 102u, 103u, 104u, 105u, 106u,
107u, 188u, 189u, 190u, 191u, 192u, 193u, 194u, 195u, 196u, 197u, 198u,
199u, 200u, 201u, 202u, 203u, 204u, 205u, 206u, 207u, 208u, 209u, 210u,
211u, 212u, 213u, 214u, 215u, 216u, 124u, 312u, 125u, 313u, 126u, 314u,
127u, 315u, 128u, 316u, 129u, 317u, 130u, 318u, 131u, 319u, 132u, 320u,
133u, 321u, 134u, 322u, 135u, 323u, 136u, 324u, 137u, 325u, 138u, 326u,
139u, 327u, 140u, 328u, 141u, 329u, 142u, 330u, 143u, 331u, 144u, 332u,
145u, 333u, 146u, 334u, 147u, 335u, 148u, 336u, 149u, 337u, 150u, 338u,
151u, 339u, 152u, 340u, 153u, 341u, 154u, 342u, 155u, 343u, 289u, 290u,
291u, 299u, 292u, 300u, 293u, 301u, 294u, 302u, 295u, 303u, 296u, 304u,
297u, 305u, 298u, 306u, 307u, 309u, 308u, 310u, 281u, 285u, 282u, 286u,
283u, 287u, 284u, 288u, 44u, 45u, 45u, 46u, 46u, 47u, 47u, 48u,
48u, 49u, 49u, 50u, 50u, 51u, 51u, 52u, 52u, 53u, 53u, 54u,
54u, 55u, 55u, 56u, 56u, 57u, 57u, 58u, 58u, 59u, 59u, 60u,
60u, 61u, 61u, 62u, 62u, 63u, 63u, 64u, 64u, 65u, 65u, 66u,
66u, 67u, 67u, 68u, 68u, 69u, 69u, 70u, 70u, 71u, 71u, 72u,
72u, 73u, 73u, 74u, 74u, 75u, 75u, 44u, 44u, 45u, 46u, 47u,
45u, 46u, 47u, 48u, 46u, 47u, 48u, 49u, 47u, 48u, 49u, 50u,
48u, 49u, 50u, 51u, 49u, 50u, 51u, 52u, 50u, 51u, 52u, 53u,
51u, 52u, 53u, 54u, 52u, 53u, 54u, 55u, 53u, 54u, 55u, 56u,
54u, 55u, 56u, 57u, 55u, 56u, 57u, 58u, 56u, 57u, 58u, 59u,
57u, 58u, 59u, 60u, 58u, 59u, 60u, 61u, 59u, 60u, 61u, 62u,
60u, 61u, 62u, 63u, 61u, 62u, 63u, 64u, 62u, 63u, 64u, 65u,
63u, 64u, 65u, 66u, 64u, 65u, 66u, 67u, 65u, 66u, 67u, 68u,
66u, 67u, 68u, 69u, 67u, 68u, 69u, 70u, 68u, 69u, 70u, 71u,
69u, 70u, 71u, 72u, 70u, 71u, 72u, 73u, 71u, 72u, 73u, 74u,
72u, 73u, 74u, 75u, 73u, 74u, 75u, 44u, 74u, 75u, 44u, 45u,
75u, 44u, 45u, 46u, 44u, 45u, 46u, 45u, 46u, 47u, 46u, 47u,
48u, 47u, 48u, 49u, 48u, 49u, 50u, 49u, 50u, 51u, 50u, 51u,
52u, 51u, 52u, 53u, 52u, 53u, 54u, 53u, 54u, 55u, 54u, 55u,
56u, 55u, 56u, 57u, 56u, 57u, 58u, 57u, 58u, 59u, 58u, 59u,
60u, 59u, 60u, 61u, 60u, 61u, 62u, 61u, 62u, 63u, 62u, 63u,
64u, 63u, 64u, 65u, 64u, 65u, 66u, 65u, 66u, 67u, 66u, 67u,
68u, 67u, 68u, 69u, 68u, 69u, 70u, 69u, 70u, 71u, 70u, 71u,
72u, 71u, 72u, 73u, 72u, 73u, 74u, 73u, 74u, 75u, 74u, 75u,
44u, 75u, 44u, 45u, 108u, 109u, 109u, 110u, 110u, 111u, 111u, 112u,
112u, 113u, 113u, 114u, 114u, 115u, 115u, 116u, 116u, 117u, 117u, 118u,
118u, 119u, 119u, 120u, 120u, 121u, 121u, 122u, 122u, 123u, 123u, 108u,
124u, 125u, 125u, 126u, 126u, 127u, 127u, 128u, 128u, 129u, 129u, 130u,
130u, 131u, 131u, 132u, 132u, 133u, 133u, 134u, 134u, 135u, 135u, 136u,
136u, 137u, 137u, 138u, 138u, 139u, 139u, 140u, 140u, 141u, 141u, 142u,
142u, 143u, 143u, 144u, 144u, 145u, 145u, 146u, 146u, 147u, 147u, 148u,
148u, 149u, 149u, 150u, 150u, 151u, 151u, 152u, 152u, 153u, 153u, 154u,
154u, 155u, 155u, 124u, 124u, 125u, 126u, 127u, 125u, 126u, 127u, 128u,
126u, 127u, 128u, 129u, 127u, 128u, 129u, 130u, 128u, 129u, 130u, 131u,
129u, 130u, 131u, 132u, 130u, 131u, 132u, 133u, 131u, 132u, 133u, 134u,
132u, 133u, 134u, 135u, 133u, 134u, 135u, 136u, 134u, 135u, 136u, 137u,
135u, 136u, 137u, 138u, 136u, 137u, 138u, 139u, 137u, 138u, 139u, 140u,
138u, 139u, 140u, 141u, 139u, 140u, 141u, 142u, 140u, 141u, 142u, 143u,
141u, 142u, 143u, 144u, 142u, 143u, 144u, 145u, 143u, 144u, 145u, 146u,
144u, 145u, 146u, 147u, 145u, 146u, 147u, 148u, 146u, 147u, 148u, 149u,
147u, 148u, 149u, 150u, 148u, 149u, 150u, 151u, 149u, 150u, 151u, 152u,
150u, 151u, 152u, 153u, 151u, 152u, 153u, 154u, 152u, 153u, 154u, 155u,
153u, 154u, 155u, 124u, 154u, 155u, 124u, 125u, 155u, 124u, 125u, 126u,
124u, 125u, 126u, 125u, 126u, 127u, 126u, 127u, 128u, 127u, 128u, 129u,
128u, 129u, 130u, 129u, 130u, 131u, 130u, 131u, 132u, 131u, 132u, 133u,
132u, 133u, 134u, 133u, 134u, 135u, 134u, 135u, 136u, 135u, 136u, 137u,
136u, 137u, 138u, 137u, 138u, 139u, 138u, 139u, 140u, 139u, 140u, 141u,
140u, 141u, 142u, 141u, 142u, 143u, 142u, 143u, 144u, 143u, 144u, 145u,
144u, 145u, 146u, 145u, 146u, 147u, 146u, 147u, 148u, 147u, 148u, 149u,
148u, 149u, 150u, 149u, 150u, 151u, 150u, 151u, 152u, 151u, 152u, 153u,
152u, 153u, 154u, 153u, 154u, 155u, 154u, 155u, 124u, 155u, 124u, 125u,
241u, 242u, 243u, 244u, 245u, 246u, 247u, 2u, 219u, 220u, 221u, 222u,
223u, 224u, 225u, 226u, 221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u,
223u, 224u, 225u, 226u, 227u, 228u, 229u, 230u, 225u, 226u, 227u, 228u,
229u, 230u, 231u, 232u, 227u, 228u, 229u, 230u, 231u, 232u, 233u, 234u,
229u, 230u, 231u, 232u, 233u, 234u, 235u, 236u, 231u, 232u, 233u, 234u,
235u, 236u, 237u, 238u, 233u, 234u, 235u, 236u, 237u, 238u, 239u, 240u,
235u, 236u, 237u, 238u, 239u, 240u, 241u, 242u, 237u, 238u, 239u, 240u,
241u, 242u, 243u, 244u, 239u, 240u, 241u, 242u, 243u, 244u, 245u, 246u,
218u, 9u, 188u, 189u, 190u, 191u, 192u, 193u, 194u, 195u, 196u, 197u,
198u, 199u, 200u, 201u, 202u, 203u, 204u, 205u, 206u, 207u, 208u, 209u,
210u, 211u, 212u, 213u, 214u, 215u, 216u, 217u, 4u, 10u, 247u, 2u,
219u, 220u, 221u, 222u, 223u, 224u, 225u, 226u, 227u, 228u, 229u, 230u,
231u, 232u, 233u, 234u, 235u, 236u, 237u, 238u, 239u, 240u, 241u, 242u,
243u, 244u, 245u, 246u, 248u, 249u, 249u, 250u, 250u, 251u, 251u, 252u,
252u, 253u, 253u, 254u, 254u, 255u, 255u, 256u, 256u, 257u, 257u, 258u,
258u, 259u, 259u, 260u, 260u, 261u, 261u, 262u, 262u, 263u, 263u, 264u,
264u, 265u, 265u, 266u, 266u, 267u, 267u, 268u, 268u, 269u, 269u, 270u,
270u, 271u, 271u, 272u, 272u, 273u, 273u, 274u, 274u, 275u, 275u, 276u,
276u, 277u, 277u, 278u, 278u, 279u, 279u, 248u, 248u, 249u, 250u, 251u,
249u, 250u, 251u, 252u, 250u, 251u, 252u, 253u, 251u, 252u, 253u, 254u,
252u, 253u, 254u, 255u, 253u, 254u, 255u, 256u, 254u, 255u, 256u, 257u,
255u, 256u, 257u, 258u, 256u, 257u, 258u, 259u, 257u, 258u, 259u, 260u,
258u, 259u, 260u, 261u, 259u, 260u, 261u, 262u, 260u, 261u, 262u, 263u,
261u, 262u, 263u, 264u, 262u, 263u, 264u, 265u, 263u, 264u, 265u, 266u,
264u, 265u, 266u, 267u, 265u, 266u, 267u, 268u, 266u, 267u, 268u, 269u,
267u, 268u, 269u, 270u, 268u, 269u, 270u, 271u, 269u, 270u, 271u, 272u,
270u, 271u, 272u, 273u, 271u, 272u, 273u, 274u, 272u, 273u, 274u, 275u,
273u, 274u, 275u, 276u, 274u, 275u, 276u, 277u, 275u, 276u, 277u, 278u,
276u, 277u, 278u, 279u, 277u, 278u, 279u, 248u, 278u, 279u, 248u, 249u,
279u, 248u, 249u, 250u, 248u, 249u, 250u, 249u, 250u, 251u, 250u, 251u,
252u, 251u, 252u, 253u, 252u, 253u, 254u, 253u, 254u, 255u, 254u, 255u,
256u, 255u, 256u, 257u, 256u, 257u, 258u, 257u, 258u, 259u, 258u, 259u,
260u, 259u, 260u, 261u, 260u, 261u, 262u, 261u, 262u, 263u, 262u, 263u,
264u, 263u, 264u, 265u, 264u, 265u, 266u, 265u, 266u, 267u, 266u, 267u,
268u, 267u, 268u, 269u, 268u, 269u, 270u, 269u, 270u, 271u, 270u, 271u,
272u, 271u, 272u, 273u, 272u, 273u, 274u, 273u, 274u, 275u, 274u, 275u,
276u, 275u, 276u, 277u, 276u, 277u, 278u, 277u, 278u, 279u, 278u, 279u,
248u, 279u, 248u, 249u, 264u, 272u, 265u, 273u, 266u, 274u, 267u, 275u,
268u, 276u, 269u, 277u, 270u, 278u, 271u, 279u, 248u, 256u, 249u, 257u,
250u, 258u, 251u, 259u, 252u, 260u, 253u, 261u, 254u, 262u, 255u, 263u,
264u, 268u, 272u, 276u, 265u, 269u, 273u, 277u, 266u, 270u, 274u, 278u,
267u, 271u, 275u, 279u, 248u, 252u, 256u, 260u, 249u, 253u, 257u, 261u,
250u, 254u, 258u, 262u, 251u, 255u, 259u, 263u
];
func sub_regs_values_copy0(data:Dsa[USize]) {
    let i = 0u;
    while i < 1376u do {
        data[0u + i] = sub_regs_values_chunk0[i];
        i = i + 1u;
    };
};
func sub_regs_values():Dsa[USize] {
    let data = Dsa[USize; 1376u];
    sub_regs_values_copy0(data);
    data
};
func sub_regs():regs.UList {
    let data = sub_regs_values();
    regs.UList {
        data = data,
        used = data.len
    }
};
func build():regs.Regs {
    regs.Regs {
        names = register_catalog(),
        class_names = class_catalog(),
        sub_starts = sub_starts(),
        sub_regs = sub_regs(),
        class_starts = starts(),
        class_regs = members(),
        enc = encodings(),
    }
};
