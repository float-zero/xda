# GENERATED LLVM 17.0.6 opcode lookup and display.
import {
    Opcode
} from "./opcode";
impl Opcode {
    func name(self):Str {
        match self do {
            Opcode.PHI => {
                Str("PHI")
            },
            Opcode.INLINEASM => {
                Str("INLINEASM")
            },
            Opcode.INLINEASM_BR => {
                Str("INLINEASM_BR")
            },
            Opcode.CFI_INSTRUCTION => {
                Str("CFI_INSTRUCTION")
            },
            Opcode.EH_LABEL => {
                Str("EH_LABEL")
            },
            Opcode.GC_LABEL => {
                Str("GC_LABEL")
            },
            Opcode.ANNOTATION_LABEL => {
                Str("ANNOTATION_LABEL")
            },
            Opcode.KILL => {
                Str("KILL")
            },
            Opcode.EXTRACT_SUBREG => {
                Str("EXTRACT_SUBREG")
            },
            Opcode.INSERT_SUBREG => {
                Str("INSERT_SUBREG")
            },
            Opcode.IMPLICIT_DEF => {
                Str("IMPLICIT_DEF")
            },
            Opcode.SUBREG_TO_REG => {
                Str("SUBREG_TO_REG")
            },
            Opcode.COPY_TO_REGCLASS => {
                Str("COPY_TO_REGCLASS")
            },
            Opcode.DBG_VALUE => {
                Str("DBG_VALUE")
            },
            Opcode.DBG_VALUE_LIST => {
                Str("DBG_VALUE_LIST")
            },
            Opcode.DBG_INSTR_REF => {
                Str("DBG_INSTR_REF")
            },
            Opcode.DBG_PHI => {
                Str("DBG_PHI")
            },
            Opcode.DBG_LABEL => {
                Str("DBG_LABEL")
            },
            Opcode.REG_SEQUENCE => {
                Str("REG_SEQUENCE")
            },
            Opcode.COPY => {
                Str("COPY")
            },
            Opcode.BUNDLE => {
                Str("BUNDLE")
            },
            Opcode.LIFETIME_START => {
                Str("LIFETIME_START")
            },
            Opcode.LIFETIME_END => {
                Str("LIFETIME_END")
            },
            Opcode.PSEUDO_PROBE => {
                Str("PSEUDO_PROBE")
            },
            Opcode.ARITH_FENCE => {
                Str("ARITH_FENCE")
            },
            Opcode.STACKMAP => {
                Str("STACKMAP")
            },
            Opcode.FENTRY_CALL => {
                Str("FENTRY_CALL")
            },
            Opcode.PATCHPOINT => {
                Str("PATCHPOINT")
            },
            Opcode.LOAD_STACK_GUARD => {
                Str("LOAD_STACK_GUARD")
            },
            Opcode.PREALLOCATED_SETUP => {
                Str("PREALLOCATED_SETUP")
            },
            Opcode.PREALLOCATED_ARG => {
                Str("PREALLOCATED_ARG")
            },
            Opcode.STATEPOINT => {
                Str("STATEPOINT")
            },
            Opcode.LOCAL_ESCAPE => {
                Str("LOCAL_ESCAPE")
            },
            Opcode.FAULTING_OP => {
                Str("FAULTING_OP")
            },
            Opcode.PATCHABLE_OP => {
                Str("PATCHABLE_OP")
            },
            Opcode.PATCHABLE_FUNCTION_ENTER => {
                Str("PATCHABLE_FUNCTION_ENTER")
            },
            Opcode.PATCHABLE_RET => {
                Str("PATCHABLE_RET")
            },
            Opcode.PATCHABLE_FUNCTION_EXIT => {
                Str("PATCHABLE_FUNCTION_EXIT")
            },
            Opcode.PATCHABLE_TAIL_CALL => {
                Str("PATCHABLE_TAIL_CALL")
            },
            Opcode.PATCHABLE_EVENT_CALL => {
                Str("PATCHABLE_EVENT_CALL")
            },
            Opcode.PATCHABLE_TYPED_EVENT_CALL => {
                Str("PATCHABLE_TYPED_EVENT_CALL")
            },
            Opcode.ICALL_BRANCH_FUNNEL => {
                Str("ICALL_BRANCH_FUNNEL")
            },
            Opcode.MEMBARRIER => {
                Str("MEMBARRIER")
            },
            Opcode.G_ASSERT_SEXT => {
                Str("G_ASSERT_SEXT")
            },
            Opcode.G_ASSERT_ZEXT => {
                Str("G_ASSERT_ZEXT")
            },
            Opcode.G_ASSERT_ALIGN => {
                Str("G_ASSERT_ALIGN")
            },
            Opcode.G_ADD => {
                Str("G_ADD")
            },
            Opcode.G_SUB => {
                Str("G_SUB")
            },
            Opcode.G_MUL => {
                Str("G_MUL")
            },
            Opcode.G_SDIV => {
                Str("G_SDIV")
            },
            Opcode.G_UDIV => {
                Str("G_UDIV")
            },
            Opcode.G_SREM => {
                Str("G_SREM")
            },
            Opcode.G_UREM => {
                Str("G_UREM")
            },
            Opcode.G_SDIVREM => {
                Str("G_SDIVREM")
            },
            Opcode.G_UDIVREM => {
                Str("G_UDIVREM")
            },
            Opcode.G_AND => {
                Str("G_AND")
            },
            Opcode.G_OR => {
                Str("G_OR")
            },
            Opcode.G_XOR => {
                Str("G_XOR")
            },
            Opcode.G_IMPLICIT_DEF => {
                Str("G_IMPLICIT_DEF")
            },
            Opcode.G_PHI => {
                Str("G_PHI")
            },
            Opcode.G_FRAME_INDEX => {
                Str("G_FRAME_INDEX")
            },
            Opcode.G_GLOBAL_VALUE => {
                Str("G_GLOBAL_VALUE")
            },
            Opcode.G_CONSTANT_POOL => {
                Str("G_CONSTANT_POOL")
            },
            Opcode.G_EXTRACT => {
                Str("G_EXTRACT")
            },
            Opcode.G_UNMERGE_VALUES => {
                Str("G_UNMERGE_VALUES")
            },
            Opcode.G_INSERT => {
                Str("G_INSERT")
            },
            Opcode.G_MERGE_VALUES => {
                Str("G_MERGE_VALUES")
            },
            Opcode.G_BUILD_VECTOR => {
                Str("G_BUILD_VECTOR")
            },
            Opcode.G_BUILD_VECTOR_TRUNC => {
                Str("G_BUILD_VECTOR_TRUNC")
            },
            Opcode.G_CONCAT_VECTORS => {
                Str("G_CONCAT_VECTORS")
            },
            Opcode.G_PTRTOINT => {
                Str("G_PTRTOINT")
            },
            Opcode.G_INTTOPTR => {
                Str("G_INTTOPTR")
            },
            Opcode.G_BITCAST => {
                Str("G_BITCAST")
            },
            Opcode.G_FREEZE => {
                Str("G_FREEZE")
            },
            Opcode.G_CONSTANT_FOLD_BARRIER => {
                Str("G_CONSTANT_FOLD_BARRIER")
            },
            Opcode.G_INTRINSIC_FPTRUNC_ROUND => {
                Str("G_INTRINSIC_FPTRUNC_ROUND")
            },
            Opcode.G_INTRINSIC_TRUNC => {
                Str("G_INTRINSIC_TRUNC")
            },
            Opcode.G_INTRINSIC_ROUND => {
                Str("G_INTRINSIC_ROUND")
            },
            Opcode.G_INTRINSIC_LRINT => {
                Str("G_INTRINSIC_LRINT")
            },
            Opcode.G_INTRINSIC_ROUNDEVEN => {
                Str("G_INTRINSIC_ROUNDEVEN")
            },
            Opcode.G_READCYCLECOUNTER => {
                Str("G_READCYCLECOUNTER")
            },
            Opcode.G_LOAD => {
                Str("G_LOAD")
            },
            Opcode.G_SEXTLOAD => {
                Str("G_SEXTLOAD")
            },
            Opcode.G_ZEXTLOAD => {
                Str("G_ZEXTLOAD")
            },
            Opcode.G_INDEXED_LOAD => {
                Str("G_INDEXED_LOAD")
            },
            Opcode.G_INDEXED_SEXTLOAD => {
                Str("G_INDEXED_SEXTLOAD")
            },
            Opcode.G_INDEXED_ZEXTLOAD => {
                Str("G_INDEXED_ZEXTLOAD")
            },
            Opcode.G_STORE => {
                Str("G_STORE")
            },
            Opcode.G_INDEXED_STORE => {
                Str("G_INDEXED_STORE")
            },
            Opcode.G_ATOMIC_CMPXCHG_WITH_SUCCESS => {
                Str("G_ATOMIC_CMPXCHG_WITH_SUCCESS")
            },
            Opcode.G_ATOMIC_CMPXCHG => {
                Str("G_ATOMIC_CMPXCHG")
            },
            Opcode.G_ATOMICRMW_XCHG => {
                Str("G_ATOMICRMW_XCHG")
            },
            Opcode.G_ATOMICRMW_ADD => {
                Str("G_ATOMICRMW_ADD")
            },
            Opcode.G_ATOMICRMW_SUB => {
                Str("G_ATOMICRMW_SUB")
            },
            Opcode.G_ATOMICRMW_AND => {
                Str("G_ATOMICRMW_AND")
            },
            Opcode.G_ATOMICRMW_NAND => {
                Str("G_ATOMICRMW_NAND")
            },
            Opcode.G_ATOMICRMW_OR => {
                Str("G_ATOMICRMW_OR")
            },
            Opcode.G_ATOMICRMW_XOR => {
                Str("G_ATOMICRMW_XOR")
            },
            Opcode.G_ATOMICRMW_MAX => {
                Str("G_ATOMICRMW_MAX")
            },
            Opcode.G_ATOMICRMW_MIN => {
                Str("G_ATOMICRMW_MIN")
            },
            Opcode.G_ATOMICRMW_UMAX => {
                Str("G_ATOMICRMW_UMAX")
            },
            Opcode.G_ATOMICRMW_UMIN => {
                Str("G_ATOMICRMW_UMIN")
            },
            Opcode.G_ATOMICRMW_FADD => {
                Str("G_ATOMICRMW_FADD")
            },
            Opcode.G_ATOMICRMW_FSUB => {
                Str("G_ATOMICRMW_FSUB")
            },
            Opcode.G_ATOMICRMW_FMAX => {
                Str("G_ATOMICRMW_FMAX")
            },
            Opcode.G_ATOMICRMW_FMIN => {
                Str("G_ATOMICRMW_FMIN")
            },
            Opcode.G_ATOMICRMW_UINC_WRAP => {
                Str("G_ATOMICRMW_UINC_WRAP")
            },
            Opcode.G_ATOMICRMW_UDEC_WRAP => {
                Str("G_ATOMICRMW_UDEC_WRAP")
            },
            Opcode.G_FENCE => {
                Str("G_FENCE")
            },
            Opcode.G_BRCOND => {
                Str("G_BRCOND")
            },
            Opcode.G_BRINDIRECT => {
                Str("G_BRINDIRECT")
            },
            Opcode.G_INVOKE_REGION_START => {
                Str("G_INVOKE_REGION_START")
            },
            Opcode.G_INTRINSIC => {
                Str("G_INTRINSIC")
            },
            Opcode.G_INTRINSIC_W_SIDE_EFFECTS => {
                Str("G_INTRINSIC_W_SIDE_EFFECTS")
            },
            Opcode.G_ANYEXT => {
                Str("G_ANYEXT")
            },
            Opcode.G_TRUNC => {
                Str("G_TRUNC")
            },
            Opcode.G_CONSTANT => {
                Str("G_CONSTANT")
            },
            Opcode.G_FCONSTANT => {
                Str("G_FCONSTANT")
            },
            Opcode.G_VASTART => {
                Str("G_VASTART")
            },
            Opcode.G_VAARG => {
                Str("G_VAARG")
            },
            Opcode.G_SEXT => {
                Str("G_SEXT")
            },
            Opcode.G_SEXT_INREG => {
                Str("G_SEXT_INREG")
            },
            Opcode.G_ZEXT => {
                Str("G_ZEXT")
            },
            Opcode.G_SHL => {
                Str("G_SHL")
            },
            Opcode.G_LSHR => {
                Str("G_LSHR")
            },
            Opcode.G_ASHR => {
                Str("G_ASHR")
            },
            Opcode.G_FSHL => {
                Str("G_FSHL")
            },
            Opcode.G_FSHR => {
                Str("G_FSHR")
            },
            _ => {
                self.name_page1()
            },
        }
    };
    func name_page1(self):Str {
        match self do {
            Opcode.G_ROTR => {
                Str("G_ROTR")
            },
            Opcode.G_ROTL => {
                Str("G_ROTL")
            },
            Opcode.G_ICMP => {
                Str("G_ICMP")
            },
            Opcode.G_FCMP => {
                Str("G_FCMP")
            },
            Opcode.G_SELECT => {
                Str("G_SELECT")
            },
            Opcode.G_UADDO => {
                Str("G_UADDO")
            },
            Opcode.G_UADDE => {
                Str("G_UADDE")
            },
            Opcode.G_USUBO => {
                Str("G_USUBO")
            },
            Opcode.G_USUBE => {
                Str("G_USUBE")
            },
            Opcode.G_SADDO => {
                Str("G_SADDO")
            },
            Opcode.G_SADDE => {
                Str("G_SADDE")
            },
            Opcode.G_SSUBO => {
                Str("G_SSUBO")
            },
            Opcode.G_SSUBE => {
                Str("G_SSUBE")
            },
            Opcode.G_UMULO => {
                Str("G_UMULO")
            },
            Opcode.G_SMULO => {
                Str("G_SMULO")
            },
            Opcode.G_UMULH => {
                Str("G_UMULH")
            },
            Opcode.G_SMULH => {
                Str("G_SMULH")
            },
            Opcode.G_UADDSAT => {
                Str("G_UADDSAT")
            },
            Opcode.G_SADDSAT => {
                Str("G_SADDSAT")
            },
            Opcode.G_USUBSAT => {
                Str("G_USUBSAT")
            },
            Opcode.G_SSUBSAT => {
                Str("G_SSUBSAT")
            },
            Opcode.G_USHLSAT => {
                Str("G_USHLSAT")
            },
            Opcode.G_SSHLSAT => {
                Str("G_SSHLSAT")
            },
            Opcode.G_SMULFIX => {
                Str("G_SMULFIX")
            },
            Opcode.G_UMULFIX => {
                Str("G_UMULFIX")
            },
            Opcode.G_SMULFIXSAT => {
                Str("G_SMULFIXSAT")
            },
            Opcode.G_UMULFIXSAT => {
                Str("G_UMULFIXSAT")
            },
            Opcode.G_SDIVFIX => {
                Str("G_SDIVFIX")
            },
            Opcode.G_UDIVFIX => {
                Str("G_UDIVFIX")
            },
            Opcode.G_SDIVFIXSAT => {
                Str("G_SDIVFIXSAT")
            },
            Opcode.G_UDIVFIXSAT => {
                Str("G_UDIVFIXSAT")
            },
            Opcode.G_FADD => {
                Str("G_FADD")
            },
            Opcode.G_FSUB => {
                Str("G_FSUB")
            },
            Opcode.G_FMUL => {
                Str("G_FMUL")
            },
            Opcode.G_FMA => {
                Str("G_FMA")
            },
            Opcode.G_FMAD => {
                Str("G_FMAD")
            },
            Opcode.G_FDIV => {
                Str("G_FDIV")
            },
            Opcode.G_FREM => {
                Str("G_FREM")
            },
            Opcode.G_FPOW => {
                Str("G_FPOW")
            },
            Opcode.G_FPOWI => {
                Str("G_FPOWI")
            },
            Opcode.G_FEXP => {
                Str("G_FEXP")
            },
            Opcode.G_FEXP2 => {
                Str("G_FEXP2")
            },
            Opcode.G_FLOG => {
                Str("G_FLOG")
            },
            Opcode.G_FLOG2 => {
                Str("G_FLOG2")
            },
            Opcode.G_FLOG10 => {
                Str("G_FLOG10")
            },
            Opcode.G_FLDEXP => {
                Str("G_FLDEXP")
            },
            Opcode.G_FFREXP => {
                Str("G_FFREXP")
            },
            Opcode.G_FNEG => {
                Str("G_FNEG")
            },
            Opcode.G_FPEXT => {
                Str("G_FPEXT")
            },
            Opcode.G_FPTRUNC => {
                Str("G_FPTRUNC")
            },
            Opcode.G_FPTOSI => {
                Str("G_FPTOSI")
            },
            Opcode.G_FPTOUI => {
                Str("G_FPTOUI")
            },
            Opcode.G_SITOFP => {
                Str("G_SITOFP")
            },
            Opcode.G_UITOFP => {
                Str("G_UITOFP")
            },
            Opcode.G_FABS => {
                Str("G_FABS")
            },
            Opcode.G_FCOPYSIGN => {
                Str("G_FCOPYSIGN")
            },
            Opcode.G_IS_FPCLASS => {
                Str("G_IS_FPCLASS")
            },
            Opcode.G_FCANONICALIZE => {
                Str("G_FCANONICALIZE")
            },
            Opcode.G_FMINNUM => {
                Str("G_FMINNUM")
            },
            Opcode.G_FMAXNUM => {
                Str("G_FMAXNUM")
            },
            Opcode.G_FMINNUM_IEEE => {
                Str("G_FMINNUM_IEEE")
            },
            Opcode.G_FMAXNUM_IEEE => {
                Str("G_FMAXNUM_IEEE")
            },
            Opcode.G_FMINIMUM => {
                Str("G_FMINIMUM")
            },
            Opcode.G_FMAXIMUM => {
                Str("G_FMAXIMUM")
            },
            Opcode.G_PTR_ADD => {
                Str("G_PTR_ADD")
            },
            Opcode.G_PTRMASK => {
                Str("G_PTRMASK")
            },
            Opcode.G_SMIN => {
                Str("G_SMIN")
            },
            Opcode.G_SMAX => {
                Str("G_SMAX")
            },
            Opcode.G_UMIN => {
                Str("G_UMIN")
            },
            Opcode.G_UMAX => {
                Str("G_UMAX")
            },
            Opcode.G_ABS => {
                Str("G_ABS")
            },
            Opcode.G_LROUND => {
                Str("G_LROUND")
            },
            Opcode.G_LLROUND => {
                Str("G_LLROUND")
            },
            Opcode.G_BR => {
                Str("G_BR")
            },
            Opcode.G_BRJT => {
                Str("G_BRJT")
            },
            Opcode.G_INSERT_VECTOR_ELT => {
                Str("G_INSERT_VECTOR_ELT")
            },
            Opcode.G_EXTRACT_VECTOR_ELT => {
                Str("G_EXTRACT_VECTOR_ELT")
            },
            Opcode.G_SHUFFLE_VECTOR => {
                Str("G_SHUFFLE_VECTOR")
            },
            Opcode.G_CTTZ => {
                Str("G_CTTZ")
            },
            Opcode.G_CTTZ_ZERO_UNDEF => {
                Str("G_CTTZ_ZERO_UNDEF")
            },
            Opcode.G_CTLZ => {
                Str("G_CTLZ")
            },
            Opcode.G_CTLZ_ZERO_UNDEF => {
                Str("G_CTLZ_ZERO_UNDEF")
            },
            Opcode.G_CTPOP => {
                Str("G_CTPOP")
            },
            Opcode.G_BSWAP => {
                Str("G_BSWAP")
            },
            Opcode.G_BITREVERSE => {
                Str("G_BITREVERSE")
            },
            Opcode.G_FCEIL => {
                Str("G_FCEIL")
            },
            Opcode.G_FCOS => {
                Str("G_FCOS")
            },
            Opcode.G_FSIN => {
                Str("G_FSIN")
            },
            Opcode.G_FSQRT => {
                Str("G_FSQRT")
            },
            Opcode.G_FFLOOR => {
                Str("G_FFLOOR")
            },
            Opcode.G_FRINT => {
                Str("G_FRINT")
            },
            Opcode.G_FNEARBYINT => {
                Str("G_FNEARBYINT")
            },
            Opcode.G_ADDRSPACE_CAST => {
                Str("G_ADDRSPACE_CAST")
            },
            Opcode.G_BLOCK_ADDR => {
                Str("G_BLOCK_ADDR")
            },
            Opcode.G_JUMP_TABLE => {
                Str("G_JUMP_TABLE")
            },
            Opcode.G_DYN_STACKALLOC => {
                Str("G_DYN_STACKALLOC")
            },
            Opcode.G_STRICT_FADD => {
                Str("G_STRICT_FADD")
            },
            Opcode.G_STRICT_FSUB => {
                Str("G_STRICT_FSUB")
            },
            Opcode.G_STRICT_FMUL => {
                Str("G_STRICT_FMUL")
            },
            Opcode.G_STRICT_FDIV => {
                Str("G_STRICT_FDIV")
            },
            Opcode.G_STRICT_FREM => {
                Str("G_STRICT_FREM")
            },
            Opcode.G_STRICT_FMA => {
                Str("G_STRICT_FMA")
            },
            Opcode.G_STRICT_FSQRT => {
                Str("G_STRICT_FSQRT")
            },
            Opcode.G_STRICT_FLDEXP => {
                Str("G_STRICT_FLDEXP")
            },
            Opcode.G_READ_REGISTER => {
                Str("G_READ_REGISTER")
            },
            Opcode.G_WRITE_REGISTER => {
                Str("G_WRITE_REGISTER")
            },
            Opcode.G_MEMCPY => {
                Str("G_MEMCPY")
            },
            Opcode.G_MEMCPY_INLINE => {
                Str("G_MEMCPY_INLINE")
            },
            Opcode.G_MEMMOVE => {
                Str("G_MEMMOVE")
            },
            Opcode.G_MEMSET => {
                Str("G_MEMSET")
            },
            Opcode.G_BZERO => {
                Str("G_BZERO")
            },
            Opcode.G_VECREDUCE_SEQ_FADD => {
                Str("G_VECREDUCE_SEQ_FADD")
            },
            Opcode.G_VECREDUCE_SEQ_FMUL => {
                Str("G_VECREDUCE_SEQ_FMUL")
            },
            Opcode.G_VECREDUCE_FADD => {
                Str("G_VECREDUCE_FADD")
            },
            Opcode.G_VECREDUCE_FMUL => {
                Str("G_VECREDUCE_FMUL")
            },
            Opcode.G_VECREDUCE_FMAX => {
                Str("G_VECREDUCE_FMAX")
            },
            Opcode.G_VECREDUCE_FMIN => {
                Str("G_VECREDUCE_FMIN")
            },
            Opcode.G_VECREDUCE_ADD => {
                Str("G_VECREDUCE_ADD")
            },
            Opcode.G_VECREDUCE_MUL => {
                Str("G_VECREDUCE_MUL")
            },
            Opcode.G_VECREDUCE_AND => {
                Str("G_VECREDUCE_AND")
            },
            Opcode.G_VECREDUCE_OR => {
                Str("G_VECREDUCE_OR")
            },
            Opcode.G_VECREDUCE_XOR => {
                Str("G_VECREDUCE_XOR")
            },
            Opcode.G_VECREDUCE_SMAX => {
                Str("G_VECREDUCE_SMAX")
            },
            Opcode.G_VECREDUCE_SMIN => {
                Str("G_VECREDUCE_SMIN")
            },
            Opcode.G_VECREDUCE_UMAX => {
                Str("G_VECREDUCE_UMAX")
            },
            Opcode.G_VECREDUCE_UMIN => {
                Str("G_VECREDUCE_UMIN")
            },
            Opcode.G_SBFX => {
                Str("G_SBFX")
            },
            Opcode.G_UBFX => {
                Str("G_UBFX")
            },
            _ => {
                self.name_page2()
            },
        }
    };
    func name_page2(self):Str {
        match self do {
            Opcode.ABS => {
                Str("ABS")
            },
            Opcode.ADDSri => {
                Str("ADDSri")
            },
            Opcode.ADDSrr => {
                Str("ADDSrr")
            },
            Opcode.ADDSrsi => {
                Str("ADDSrsi")
            },
            Opcode.ADDSrsr => {
                Str("ADDSrsr")
            },
            Opcode.ADJCALLSTACKDOWN => {
                Str("ADJCALLSTACKDOWN")
            },
            Opcode.ADJCALLSTACKUP => {
                Str("ADJCALLSTACKUP")
            },
            Opcode.ASRi => {
                Str("ASRi")
            },
            Opcode.ASRr => {
                Str("ASRr")
            },
            Opcode.B => {
                Str("B")
            },
            Opcode.BCCZi64 => {
                Str("BCCZi64")
            },
            Opcode.BCCi64 => {
                Str("BCCi64")
            },
            Opcode.BLX_noip => {
                Str("BLX_noip")
            },
            Opcode.BLX_pred_noip => {
                Str("BLX_pred_noip")
            },
            Opcode.BL_PUSHLR => {
                Str("BL_PUSHLR")
            },
            Opcode.BMOVPCB_CALL => {
                Str("BMOVPCB_CALL")
            },
            Opcode.BMOVPCRX_CALL => {
                Str("BMOVPCRX_CALL")
            },
            Opcode.BR_JTadd => {
                Str("BR_JTadd")
            },
            Opcode.BR_JTm_i12 => {
                Str("BR_JTm_i12")
            },
            Opcode.BR_JTm_rs => {
                Str("BR_JTm_rs")
            },
            Opcode.BR_JTr => {
                Str("BR_JTr")
            },
            Opcode.BX_CALL => {
                Str("BX_CALL")
            },
            Opcode.CMP_SWAP_16 => {
                Str("CMP_SWAP_16")
            },
            Opcode.CMP_SWAP_32 => {
                Str("CMP_SWAP_32")
            },
            Opcode.CMP_SWAP_64 => {
                Str("CMP_SWAP_64")
            },
            Opcode.CMP_SWAP_8 => {
                Str("CMP_SWAP_8")
            },
            Opcode.CONSTPOOL_ENTRY => {
                Str("CONSTPOOL_ENTRY")
            },
            Opcode.COPY_STRUCT_BYVAL_I32 => {
                Str("COPY_STRUCT_BYVAL_I32")
            },
            Opcode.ITasm => {
                Str("ITasm")
            },
            Opcode.Int_eh_sjlj_dispatchsetup => {
                Str("Int_eh_sjlj_dispatchsetup")
            },
            Opcode.Int_eh_sjlj_longjmp => {
                Str("Int_eh_sjlj_longjmp")
            },
            Opcode.Int_eh_sjlj_setjmp => {
                Str("Int_eh_sjlj_setjmp")
            },
            Opcode.Int_eh_sjlj_setjmp_nofp => {
                Str("Int_eh_sjlj_setjmp_nofp")
            },
            Opcode.Int_eh_sjlj_setup_dispatch => {
                Str("Int_eh_sjlj_setup_dispatch")
            },
            Opcode.JUMPTABLE_ADDRS => {
                Str("JUMPTABLE_ADDRS")
            },
            Opcode.JUMPTABLE_INSTS => {
                Str("JUMPTABLE_INSTS")
            },
            Opcode.JUMPTABLE_TBB => {
                Str("JUMPTABLE_TBB")
            },
            Opcode.JUMPTABLE_TBH => {
                Str("JUMPTABLE_TBH")
            },
            Opcode.LDMIA_RET => {
                Str("LDMIA_RET")
            },
            Opcode.LDRBT_POST => {
                Str("LDRBT_POST")
            },
            Opcode.LDRConstPool => {
                Str("LDRConstPool")
            },
            Opcode.LDRHTii => {
                Str("LDRHTii")
            },
            Opcode.LDRLIT_ga_abs => {
                Str("LDRLIT_ga_abs")
            },
            Opcode.LDRLIT_ga_pcrel => {
                Str("LDRLIT_ga_pcrel")
            },
            Opcode.LDRLIT_ga_pcrel_ldr => {
                Str("LDRLIT_ga_pcrel_ldr")
            },
            Opcode.LDRSBTii => {
                Str("LDRSBTii")
            },
            Opcode.LDRSHTii => {
                Str("LDRSHTii")
            },
            Opcode.LDRT_POST => {
                Str("LDRT_POST")
            },
            Opcode.LEApcrel => {
                Str("LEApcrel")
            },
            Opcode.LEApcrelJT => {
                Str("LEApcrelJT")
            },
            Opcode.LOADDUAL => {
                Str("LOADDUAL")
            },
            Opcode.LSLi => {
                Str("LSLi")
            },
            Opcode.LSLr => {
                Str("LSLr")
            },
            Opcode.LSRi => {
                Str("LSRi")
            },
            Opcode.LSRr => {
                Str("LSRr")
            },
            Opcode.MEMCPY => {
                Str("MEMCPY")
            },
            Opcode.MLAv5 => {
                Str("MLAv5")
            },
            Opcode.MOVCCi => {
                Str("MOVCCi")
            },
            Opcode.MOVCCi16 => {
                Str("MOVCCi16")
            },
            Opcode.MOVCCi32imm => {
                Str("MOVCCi32imm")
            },
            Opcode.MOVCCr => {
                Str("MOVCCr")
            },
            Opcode.MOVCCsi => {
                Str("MOVCCsi")
            },
            Opcode.MOVCCsr => {
                Str("MOVCCsr")
            },
            Opcode.MOVPCRX => {
                Str("MOVPCRX")
            },
            Opcode.MOVTi16_ga_pcrel => {
                Str("MOVTi16_ga_pcrel")
            },
            Opcode.MOV_ga_pcrel => {
                Str("MOV_ga_pcrel")
            },
            Opcode.MOV_ga_pcrel_ldr => {
                Str("MOV_ga_pcrel_ldr")
            },
            Opcode.MOVi16_ga_pcrel => {
                Str("MOVi16_ga_pcrel")
            },
            Opcode.MOVi32imm => {
                Str("MOVi32imm")
            },
            Opcode.MOVsra_glue => {
                Str("MOVsra_glue")
            },
            Opcode.MOVsrl_glue => {
                Str("MOVsrl_glue")
            },
            Opcode.MQPRCopy => {
                Str("MQPRCopy")
            },
            Opcode.MQQPRLoad => {
                Str("MQQPRLoad")
            },
            Opcode.MQQPRStore => {
                Str("MQQPRStore")
            },
            Opcode.MQQQQPRLoad => {
                Str("MQQQQPRLoad")
            },
            Opcode.MQQQQPRStore => {
                Str("MQQQQPRStore")
            },
            Opcode.MULv5 => {
                Str("MULv5")
            },
            Opcode.MVE_MEMCPYLOOPINST => {
                Str("MVE_MEMCPYLOOPINST")
            },
            Opcode.MVE_MEMSETLOOPINST => {
                Str("MVE_MEMSETLOOPINST")
            },
            Opcode.MVNCCi => {
                Str("MVNCCi")
            },
            Opcode.PICADD => {
                Str("PICADD")
            },
            Opcode.PICLDR => {
                Str("PICLDR")
            },
            Opcode.PICLDRB => {
                Str("PICLDRB")
            },
            Opcode.PICLDRH => {
                Str("PICLDRH")
            },
            Opcode.PICLDRSB => {
                Str("PICLDRSB")
            },
            Opcode.PICLDRSH => {
                Str("PICLDRSH")
            },
            Opcode.PICSTR => {
                Str("PICSTR")
            },
            Opcode.PICSTRB => {
                Str("PICSTRB")
            },
            Opcode.PICSTRH => {
                Str("PICSTRH")
            },
            Opcode.RORi => {
                Str("RORi")
            },
            Opcode.RORr => {
                Str("RORr")
            },
            Opcode.RRX => {
                Str("RRX")
            },
            Opcode.RRXi => {
                Str("RRXi")
            },
            Opcode.RSBSri => {
                Str("RSBSri")
            },
            Opcode.RSBSrsi => {
                Str("RSBSrsi")
            },
            Opcode.RSBSrsr => {
                Str("RSBSrsr")
            },
            Opcode.SEH_EpilogEnd => {
                Str("SEH_EpilogEnd")
            },
            Opcode.SEH_EpilogStart => {
                Str("SEH_EpilogStart")
            },
            Opcode.SEH_Nop => {
                Str("SEH_Nop")
            },
            Opcode.SEH_Nop_Ret => {
                Str("SEH_Nop_Ret")
            },
            Opcode.SEH_PrologEnd => {
                Str("SEH_PrologEnd")
            },
            Opcode.SEH_SaveFRegs => {
                Str("SEH_SaveFRegs")
            },
            Opcode.SEH_SaveLR => {
                Str("SEH_SaveLR")
            },
            Opcode.SEH_SaveRegs => {
                Str("SEH_SaveRegs")
            },
            Opcode.SEH_SaveRegs_Ret => {
                Str("SEH_SaveRegs_Ret")
            },
            Opcode.SEH_SaveSP => {
                Str("SEH_SaveSP")
            },
            Opcode.SEH_StackAlloc => {
                Str("SEH_StackAlloc")
            },
            Opcode.SMLALv5 => {
                Str("SMLALv5")
            },
            Opcode.SMULLv5 => {
                Str("SMULLv5")
            },
            Opcode.SPACE => {
                Str("SPACE")
            },
            Opcode.STOREDUAL => {
                Str("STOREDUAL")
            },
            Opcode.STRBT_POST => {
                Str("STRBT_POST")
            },
            Opcode.STRBi_preidx => {
                Str("STRBi_preidx")
            },
            Opcode.STRBr_preidx => {
                Str("STRBr_preidx")
            },
            Opcode.STRH_preidx => {
                Str("STRH_preidx")
            },
            Opcode.STRT_POST => {
                Str("STRT_POST")
            },
            Opcode.STRi_preidx => {
                Str("STRi_preidx")
            },
            Opcode.STRr_preidx => {
                Str("STRr_preidx")
            },
            Opcode.SUBS_PC_LR => {
                Str("SUBS_PC_LR")
            },
            Opcode.SUBSri => {
                Str("SUBSri")
            },
            Opcode.SUBSrr => {
                Str("SUBSrr")
            },
            Opcode.SUBSrsi => {
                Str("SUBSrsi")
            },
            Opcode.SUBSrsr => {
                Str("SUBSrsr")
            },
            Opcode.SpeculationBarrierISBDSBEndBB => {
                Str("SpeculationBarrierISBDSBEndBB")
            },
            Opcode.SpeculationBarrierSBEndBB => {
                Str("SpeculationBarrierSBEndBB")
            },
            Opcode.TAILJMPd => {
                Str("TAILJMPd")
            },
            Opcode.TAILJMPr => {
                Str("TAILJMPr")
            },
            Opcode.TAILJMPr4 => {
                Str("TAILJMPr4")
            },
            _ => {
                self.name_page3()
            },
        }
    };
    func name_page3(self):Str {
        match self do {
            Opcode.TCRETURNdi => {
                Str("TCRETURNdi")
            },
            Opcode.TCRETURNri => {
                Str("TCRETURNri")
            },
            Opcode.TPsoft => {
                Str("TPsoft")
            },
            Opcode.UMLALv5 => {
                Str("UMLALv5")
            },
            Opcode.UMULLv5 => {
                Str("UMULLv5")
            },
            Opcode.VLD1LNdAsm_16 => {
                Str("VLD1LNdAsm_16")
            },
            Opcode.VLD1LNdAsm_32 => {
                Str("VLD1LNdAsm_32")
            },
            Opcode.VLD1LNdAsm_8 => {
                Str("VLD1LNdAsm_8")
            },
            Opcode.VLD1LNdWB_fixed_Asm_16 => {
                Str("VLD1LNdWB_fixed_Asm_16")
            },
            Opcode.VLD1LNdWB_fixed_Asm_32 => {
                Str("VLD1LNdWB_fixed_Asm_32")
            },
            Opcode.VLD1LNdWB_fixed_Asm_8 => {
                Str("VLD1LNdWB_fixed_Asm_8")
            },
            Opcode.VLD1LNdWB_register_Asm_16 => {
                Str("VLD1LNdWB_register_Asm_16")
            },
            Opcode.VLD1LNdWB_register_Asm_32 => {
                Str("VLD1LNdWB_register_Asm_32")
            },
            Opcode.VLD1LNdWB_register_Asm_8 => {
                Str("VLD1LNdWB_register_Asm_8")
            },
            Opcode.VLD2LNdAsm_16 => {
                Str("VLD2LNdAsm_16")
            },
            Opcode.VLD2LNdAsm_32 => {
                Str("VLD2LNdAsm_32")
            },
            Opcode.VLD2LNdAsm_8 => {
                Str("VLD2LNdAsm_8")
            },
            Opcode.VLD2LNdWB_fixed_Asm_16 => {
                Str("VLD2LNdWB_fixed_Asm_16")
            },
            Opcode.VLD2LNdWB_fixed_Asm_32 => {
                Str("VLD2LNdWB_fixed_Asm_32")
            },
            Opcode.VLD2LNdWB_fixed_Asm_8 => {
                Str("VLD2LNdWB_fixed_Asm_8")
            },
            Opcode.VLD2LNdWB_register_Asm_16 => {
                Str("VLD2LNdWB_register_Asm_16")
            },
            Opcode.VLD2LNdWB_register_Asm_32 => {
                Str("VLD2LNdWB_register_Asm_32")
            },
            Opcode.VLD2LNdWB_register_Asm_8 => {
                Str("VLD2LNdWB_register_Asm_8")
            },
            Opcode.VLD2LNqAsm_16 => {
                Str("VLD2LNqAsm_16")
            },
            Opcode.VLD2LNqAsm_32 => {
                Str("VLD2LNqAsm_32")
            },
            Opcode.VLD2LNqWB_fixed_Asm_16 => {
                Str("VLD2LNqWB_fixed_Asm_16")
            },
            Opcode.VLD2LNqWB_fixed_Asm_32 => {
                Str("VLD2LNqWB_fixed_Asm_32")
            },
            Opcode.VLD2LNqWB_register_Asm_16 => {
                Str("VLD2LNqWB_register_Asm_16")
            },
            Opcode.VLD2LNqWB_register_Asm_32 => {
                Str("VLD2LNqWB_register_Asm_32")
            },
            Opcode.VLD3DUPdAsm_16 => {
                Str("VLD3DUPdAsm_16")
            },
            Opcode.VLD3DUPdAsm_32 => {
                Str("VLD3DUPdAsm_32")
            },
            Opcode.VLD3DUPdAsm_8 => {
                Str("VLD3DUPdAsm_8")
            },
            Opcode.VLD3DUPdWB_fixed_Asm_16 => {
                Str("VLD3DUPdWB_fixed_Asm_16")
            },
            Opcode.VLD3DUPdWB_fixed_Asm_32 => {
                Str("VLD3DUPdWB_fixed_Asm_32")
            },
            Opcode.VLD3DUPdWB_fixed_Asm_8 => {
                Str("VLD3DUPdWB_fixed_Asm_8")
            },
            Opcode.VLD3DUPdWB_register_Asm_16 => {
                Str("VLD3DUPdWB_register_Asm_16")
            },
            Opcode.VLD3DUPdWB_register_Asm_32 => {
                Str("VLD3DUPdWB_register_Asm_32")
            },
            Opcode.VLD3DUPdWB_register_Asm_8 => {
                Str("VLD3DUPdWB_register_Asm_8")
            },
            Opcode.VLD3DUPqAsm_16 => {
                Str("VLD3DUPqAsm_16")
            },
            Opcode.VLD3DUPqAsm_32 => {
                Str("VLD3DUPqAsm_32")
            },
            Opcode.VLD3DUPqAsm_8 => {
                Str("VLD3DUPqAsm_8")
            },
            Opcode.VLD3DUPqWB_fixed_Asm_16 => {
                Str("VLD3DUPqWB_fixed_Asm_16")
            },
            Opcode.VLD3DUPqWB_fixed_Asm_32 => {
                Str("VLD3DUPqWB_fixed_Asm_32")
            },
            Opcode.VLD3DUPqWB_fixed_Asm_8 => {
                Str("VLD3DUPqWB_fixed_Asm_8")
            },
            Opcode.VLD3DUPqWB_register_Asm_16 => {
                Str("VLD3DUPqWB_register_Asm_16")
            },
            Opcode.VLD3DUPqWB_register_Asm_32 => {
                Str("VLD3DUPqWB_register_Asm_32")
            },
            Opcode.VLD3DUPqWB_register_Asm_8 => {
                Str("VLD3DUPqWB_register_Asm_8")
            },
            Opcode.VLD3LNdAsm_16 => {
                Str("VLD3LNdAsm_16")
            },
            Opcode.VLD3LNdAsm_32 => {
                Str("VLD3LNdAsm_32")
            },
            Opcode.VLD3LNdAsm_8 => {
                Str("VLD3LNdAsm_8")
            },
            Opcode.VLD3LNdWB_fixed_Asm_16 => {
                Str("VLD3LNdWB_fixed_Asm_16")
            },
            Opcode.VLD3LNdWB_fixed_Asm_32 => {
                Str("VLD3LNdWB_fixed_Asm_32")
            },
            Opcode.VLD3LNdWB_fixed_Asm_8 => {
                Str("VLD3LNdWB_fixed_Asm_8")
            },
            Opcode.VLD3LNdWB_register_Asm_16 => {
                Str("VLD3LNdWB_register_Asm_16")
            },
            Opcode.VLD3LNdWB_register_Asm_32 => {
                Str("VLD3LNdWB_register_Asm_32")
            },
            Opcode.VLD3LNdWB_register_Asm_8 => {
                Str("VLD3LNdWB_register_Asm_8")
            },
            Opcode.VLD3LNqAsm_16 => {
                Str("VLD3LNqAsm_16")
            },
            Opcode.VLD3LNqAsm_32 => {
                Str("VLD3LNqAsm_32")
            },
            Opcode.VLD3LNqWB_fixed_Asm_16 => {
                Str("VLD3LNqWB_fixed_Asm_16")
            },
            Opcode.VLD3LNqWB_fixed_Asm_32 => {
                Str("VLD3LNqWB_fixed_Asm_32")
            },
            Opcode.VLD3LNqWB_register_Asm_16 => {
                Str("VLD3LNqWB_register_Asm_16")
            },
            Opcode.VLD3LNqWB_register_Asm_32 => {
                Str("VLD3LNqWB_register_Asm_32")
            },
            Opcode.VLD3dAsm_16 => {
                Str("VLD3dAsm_16")
            },
            Opcode.VLD3dAsm_32 => {
                Str("VLD3dAsm_32")
            },
            Opcode.VLD3dAsm_8 => {
                Str("VLD3dAsm_8")
            },
            Opcode.VLD3dWB_fixed_Asm_16 => {
                Str("VLD3dWB_fixed_Asm_16")
            },
            Opcode.VLD3dWB_fixed_Asm_32 => {
                Str("VLD3dWB_fixed_Asm_32")
            },
            Opcode.VLD3dWB_fixed_Asm_8 => {
                Str("VLD3dWB_fixed_Asm_8")
            },
            Opcode.VLD3dWB_register_Asm_16 => {
                Str("VLD3dWB_register_Asm_16")
            },
            Opcode.VLD3dWB_register_Asm_32 => {
                Str("VLD3dWB_register_Asm_32")
            },
            Opcode.VLD3dWB_register_Asm_8 => {
                Str("VLD3dWB_register_Asm_8")
            },
            Opcode.VLD3qAsm_16 => {
                Str("VLD3qAsm_16")
            },
            Opcode.VLD3qAsm_32 => {
                Str("VLD3qAsm_32")
            },
            Opcode.VLD3qAsm_8 => {
                Str("VLD3qAsm_8")
            },
            Opcode.VLD3qWB_fixed_Asm_16 => {
                Str("VLD3qWB_fixed_Asm_16")
            },
            Opcode.VLD3qWB_fixed_Asm_32 => {
                Str("VLD3qWB_fixed_Asm_32")
            },
            Opcode.VLD3qWB_fixed_Asm_8 => {
                Str("VLD3qWB_fixed_Asm_8")
            },
            Opcode.VLD3qWB_register_Asm_16 => {
                Str("VLD3qWB_register_Asm_16")
            },
            Opcode.VLD3qWB_register_Asm_32 => {
                Str("VLD3qWB_register_Asm_32")
            },
            Opcode.VLD3qWB_register_Asm_8 => {
                Str("VLD3qWB_register_Asm_8")
            },
            Opcode.VLD4DUPdAsm_16 => {
                Str("VLD4DUPdAsm_16")
            },
            Opcode.VLD4DUPdAsm_32 => {
                Str("VLD4DUPdAsm_32")
            },
            Opcode.VLD4DUPdAsm_8 => {
                Str("VLD4DUPdAsm_8")
            },
            Opcode.VLD4DUPdWB_fixed_Asm_16 => {
                Str("VLD4DUPdWB_fixed_Asm_16")
            },
            Opcode.VLD4DUPdWB_fixed_Asm_32 => {
                Str("VLD4DUPdWB_fixed_Asm_32")
            },
            Opcode.VLD4DUPdWB_fixed_Asm_8 => {
                Str("VLD4DUPdWB_fixed_Asm_8")
            },
            Opcode.VLD4DUPdWB_register_Asm_16 => {
                Str("VLD4DUPdWB_register_Asm_16")
            },
            Opcode.VLD4DUPdWB_register_Asm_32 => {
                Str("VLD4DUPdWB_register_Asm_32")
            },
            Opcode.VLD4DUPdWB_register_Asm_8 => {
                Str("VLD4DUPdWB_register_Asm_8")
            },
            Opcode.VLD4DUPqAsm_16 => {
                Str("VLD4DUPqAsm_16")
            },
            Opcode.VLD4DUPqAsm_32 => {
                Str("VLD4DUPqAsm_32")
            },
            Opcode.VLD4DUPqAsm_8 => {
                Str("VLD4DUPqAsm_8")
            },
            Opcode.VLD4DUPqWB_fixed_Asm_16 => {
                Str("VLD4DUPqWB_fixed_Asm_16")
            },
            Opcode.VLD4DUPqWB_fixed_Asm_32 => {
                Str("VLD4DUPqWB_fixed_Asm_32")
            },
            Opcode.VLD4DUPqWB_fixed_Asm_8 => {
                Str("VLD4DUPqWB_fixed_Asm_8")
            },
            Opcode.VLD4DUPqWB_register_Asm_16 => {
                Str("VLD4DUPqWB_register_Asm_16")
            },
            Opcode.VLD4DUPqWB_register_Asm_32 => {
                Str("VLD4DUPqWB_register_Asm_32")
            },
            Opcode.VLD4DUPqWB_register_Asm_8 => {
                Str("VLD4DUPqWB_register_Asm_8")
            },
            Opcode.VLD4LNdAsm_16 => {
                Str("VLD4LNdAsm_16")
            },
            Opcode.VLD4LNdAsm_32 => {
                Str("VLD4LNdAsm_32")
            },
            Opcode.VLD4LNdAsm_8 => {
                Str("VLD4LNdAsm_8")
            },
            Opcode.VLD4LNdWB_fixed_Asm_16 => {
                Str("VLD4LNdWB_fixed_Asm_16")
            },
            Opcode.VLD4LNdWB_fixed_Asm_32 => {
                Str("VLD4LNdWB_fixed_Asm_32")
            },
            Opcode.VLD4LNdWB_fixed_Asm_8 => {
                Str("VLD4LNdWB_fixed_Asm_8")
            },
            Opcode.VLD4LNdWB_register_Asm_16 => {
                Str("VLD4LNdWB_register_Asm_16")
            },
            Opcode.VLD4LNdWB_register_Asm_32 => {
                Str("VLD4LNdWB_register_Asm_32")
            },
            Opcode.VLD4LNdWB_register_Asm_8 => {
                Str("VLD4LNdWB_register_Asm_8")
            },
            Opcode.VLD4LNqAsm_16 => {
                Str("VLD4LNqAsm_16")
            },
            Opcode.VLD4LNqAsm_32 => {
                Str("VLD4LNqAsm_32")
            },
            Opcode.VLD4LNqWB_fixed_Asm_16 => {
                Str("VLD4LNqWB_fixed_Asm_16")
            },
            Opcode.VLD4LNqWB_fixed_Asm_32 => {
                Str("VLD4LNqWB_fixed_Asm_32")
            },
            Opcode.VLD4LNqWB_register_Asm_16 => {
                Str("VLD4LNqWB_register_Asm_16")
            },
            Opcode.VLD4LNqWB_register_Asm_32 => {
                Str("VLD4LNqWB_register_Asm_32")
            },
            Opcode.VLD4dAsm_16 => {
                Str("VLD4dAsm_16")
            },
            Opcode.VLD4dAsm_32 => {
                Str("VLD4dAsm_32")
            },
            Opcode.VLD4dAsm_8 => {
                Str("VLD4dAsm_8")
            },
            Opcode.VLD4dWB_fixed_Asm_16 => {
                Str("VLD4dWB_fixed_Asm_16")
            },
            Opcode.VLD4dWB_fixed_Asm_32 => {
                Str("VLD4dWB_fixed_Asm_32")
            },
            Opcode.VLD4dWB_fixed_Asm_8 => {
                Str("VLD4dWB_fixed_Asm_8")
            },
            Opcode.VLD4dWB_register_Asm_16 => {
                Str("VLD4dWB_register_Asm_16")
            },
            Opcode.VLD4dWB_register_Asm_32 => {
                Str("VLD4dWB_register_Asm_32")
            },
            Opcode.VLD4dWB_register_Asm_8 => {
                Str("VLD4dWB_register_Asm_8")
            },
            Opcode.VLD4qAsm_16 => {
                Str("VLD4qAsm_16")
            },
            Opcode.VLD4qAsm_32 => {
                Str("VLD4qAsm_32")
            },
            Opcode.VLD4qAsm_8 => {
                Str("VLD4qAsm_8")
            },
            Opcode.VLD4qWB_fixed_Asm_16 => {
                Str("VLD4qWB_fixed_Asm_16")
            },
            Opcode.VLD4qWB_fixed_Asm_32 => {
                Str("VLD4qWB_fixed_Asm_32")
            },
            Opcode.VLD4qWB_fixed_Asm_8 => {
                Str("VLD4qWB_fixed_Asm_8")
            },
            _ => {
                self.name_page4()
            },
        }
    };
    func name_page4(self):Str {
        match self do {
            Opcode.VLD4qWB_register_Asm_16 => {
                Str("VLD4qWB_register_Asm_16")
            },
            Opcode.VLD4qWB_register_Asm_32 => {
                Str("VLD4qWB_register_Asm_32")
            },
            Opcode.VLD4qWB_register_Asm_8 => {
                Str("VLD4qWB_register_Asm_8")
            },
            Opcode.VMOVD0 => {
                Str("VMOVD0")
            },
            Opcode.VMOVDcc => {
                Str("VMOVDcc")
            },
            Opcode.VMOVHcc => {
                Str("VMOVHcc")
            },
            Opcode.VMOVQ0 => {
                Str("VMOVQ0")
            },
            Opcode.VMOVScc => {
                Str("VMOVScc")
            },
            Opcode.VST1LNdAsm_16 => {
                Str("VST1LNdAsm_16")
            },
            Opcode.VST1LNdAsm_32 => {
                Str("VST1LNdAsm_32")
            },
            Opcode.VST1LNdAsm_8 => {
                Str("VST1LNdAsm_8")
            },
            Opcode.VST1LNdWB_fixed_Asm_16 => {
                Str("VST1LNdWB_fixed_Asm_16")
            },
            Opcode.VST1LNdWB_fixed_Asm_32 => {
                Str("VST1LNdWB_fixed_Asm_32")
            },
            Opcode.VST1LNdWB_fixed_Asm_8 => {
                Str("VST1LNdWB_fixed_Asm_8")
            },
            Opcode.VST1LNdWB_register_Asm_16 => {
                Str("VST1LNdWB_register_Asm_16")
            },
            Opcode.VST1LNdWB_register_Asm_32 => {
                Str("VST1LNdWB_register_Asm_32")
            },
            Opcode.VST1LNdWB_register_Asm_8 => {
                Str("VST1LNdWB_register_Asm_8")
            },
            Opcode.VST2LNdAsm_16 => {
                Str("VST2LNdAsm_16")
            },
            Opcode.VST2LNdAsm_32 => {
                Str("VST2LNdAsm_32")
            },
            Opcode.VST2LNdAsm_8 => {
                Str("VST2LNdAsm_8")
            },
            Opcode.VST2LNdWB_fixed_Asm_16 => {
                Str("VST2LNdWB_fixed_Asm_16")
            },
            Opcode.VST2LNdWB_fixed_Asm_32 => {
                Str("VST2LNdWB_fixed_Asm_32")
            },
            Opcode.VST2LNdWB_fixed_Asm_8 => {
                Str("VST2LNdWB_fixed_Asm_8")
            },
            Opcode.VST2LNdWB_register_Asm_16 => {
                Str("VST2LNdWB_register_Asm_16")
            },
            Opcode.VST2LNdWB_register_Asm_32 => {
                Str("VST2LNdWB_register_Asm_32")
            },
            Opcode.VST2LNdWB_register_Asm_8 => {
                Str("VST2LNdWB_register_Asm_8")
            },
            Opcode.VST2LNqAsm_16 => {
                Str("VST2LNqAsm_16")
            },
            Opcode.VST2LNqAsm_32 => {
                Str("VST2LNqAsm_32")
            },
            Opcode.VST2LNqWB_fixed_Asm_16 => {
                Str("VST2LNqWB_fixed_Asm_16")
            },
            Opcode.VST2LNqWB_fixed_Asm_32 => {
                Str("VST2LNqWB_fixed_Asm_32")
            },
            Opcode.VST2LNqWB_register_Asm_16 => {
                Str("VST2LNqWB_register_Asm_16")
            },
            Opcode.VST2LNqWB_register_Asm_32 => {
                Str("VST2LNqWB_register_Asm_32")
            },
            Opcode.VST3LNdAsm_16 => {
                Str("VST3LNdAsm_16")
            },
            Opcode.VST3LNdAsm_32 => {
                Str("VST3LNdAsm_32")
            },
            Opcode.VST3LNdAsm_8 => {
                Str("VST3LNdAsm_8")
            },
            Opcode.VST3LNdWB_fixed_Asm_16 => {
                Str("VST3LNdWB_fixed_Asm_16")
            },
            Opcode.VST3LNdWB_fixed_Asm_32 => {
                Str("VST3LNdWB_fixed_Asm_32")
            },
            Opcode.VST3LNdWB_fixed_Asm_8 => {
                Str("VST3LNdWB_fixed_Asm_8")
            },
            Opcode.VST3LNdWB_register_Asm_16 => {
                Str("VST3LNdWB_register_Asm_16")
            },
            Opcode.VST3LNdWB_register_Asm_32 => {
                Str("VST3LNdWB_register_Asm_32")
            },
            Opcode.VST3LNdWB_register_Asm_8 => {
                Str("VST3LNdWB_register_Asm_8")
            },
            Opcode.VST3LNqAsm_16 => {
                Str("VST3LNqAsm_16")
            },
            Opcode.VST3LNqAsm_32 => {
                Str("VST3LNqAsm_32")
            },
            Opcode.VST3LNqWB_fixed_Asm_16 => {
                Str("VST3LNqWB_fixed_Asm_16")
            },
            Opcode.VST3LNqWB_fixed_Asm_32 => {
                Str("VST3LNqWB_fixed_Asm_32")
            },
            Opcode.VST3LNqWB_register_Asm_16 => {
                Str("VST3LNqWB_register_Asm_16")
            },
            Opcode.VST3LNqWB_register_Asm_32 => {
                Str("VST3LNqWB_register_Asm_32")
            },
            Opcode.VST3dAsm_16 => {
                Str("VST3dAsm_16")
            },
            Opcode.VST3dAsm_32 => {
                Str("VST3dAsm_32")
            },
            Opcode.VST3dAsm_8 => {
                Str("VST3dAsm_8")
            },
            Opcode.VST3dWB_fixed_Asm_16 => {
                Str("VST3dWB_fixed_Asm_16")
            },
            Opcode.VST3dWB_fixed_Asm_32 => {
                Str("VST3dWB_fixed_Asm_32")
            },
            Opcode.VST3dWB_fixed_Asm_8 => {
                Str("VST3dWB_fixed_Asm_8")
            },
            Opcode.VST3dWB_register_Asm_16 => {
                Str("VST3dWB_register_Asm_16")
            },
            Opcode.VST3dWB_register_Asm_32 => {
                Str("VST3dWB_register_Asm_32")
            },
            Opcode.VST3dWB_register_Asm_8 => {
                Str("VST3dWB_register_Asm_8")
            },
            Opcode.VST3qAsm_16 => {
                Str("VST3qAsm_16")
            },
            Opcode.VST3qAsm_32 => {
                Str("VST3qAsm_32")
            },
            Opcode.VST3qAsm_8 => {
                Str("VST3qAsm_8")
            },
            Opcode.VST3qWB_fixed_Asm_16 => {
                Str("VST3qWB_fixed_Asm_16")
            },
            Opcode.VST3qWB_fixed_Asm_32 => {
                Str("VST3qWB_fixed_Asm_32")
            },
            Opcode.VST3qWB_fixed_Asm_8 => {
                Str("VST3qWB_fixed_Asm_8")
            },
            Opcode.VST3qWB_register_Asm_16 => {
                Str("VST3qWB_register_Asm_16")
            },
            Opcode.VST3qWB_register_Asm_32 => {
                Str("VST3qWB_register_Asm_32")
            },
            Opcode.VST3qWB_register_Asm_8 => {
                Str("VST3qWB_register_Asm_8")
            },
            Opcode.VST4LNdAsm_16 => {
                Str("VST4LNdAsm_16")
            },
            Opcode.VST4LNdAsm_32 => {
                Str("VST4LNdAsm_32")
            },
            Opcode.VST4LNdAsm_8 => {
                Str("VST4LNdAsm_8")
            },
            Opcode.VST4LNdWB_fixed_Asm_16 => {
                Str("VST4LNdWB_fixed_Asm_16")
            },
            Opcode.VST4LNdWB_fixed_Asm_32 => {
                Str("VST4LNdWB_fixed_Asm_32")
            },
            Opcode.VST4LNdWB_fixed_Asm_8 => {
                Str("VST4LNdWB_fixed_Asm_8")
            },
            Opcode.VST4LNdWB_register_Asm_16 => {
                Str("VST4LNdWB_register_Asm_16")
            },
            Opcode.VST4LNdWB_register_Asm_32 => {
                Str("VST4LNdWB_register_Asm_32")
            },
            Opcode.VST4LNdWB_register_Asm_8 => {
                Str("VST4LNdWB_register_Asm_8")
            },
            Opcode.VST4LNqAsm_16 => {
                Str("VST4LNqAsm_16")
            },
            Opcode.VST4LNqAsm_32 => {
                Str("VST4LNqAsm_32")
            },
            Opcode.VST4LNqWB_fixed_Asm_16 => {
                Str("VST4LNqWB_fixed_Asm_16")
            },
            Opcode.VST4LNqWB_fixed_Asm_32 => {
                Str("VST4LNqWB_fixed_Asm_32")
            },
            Opcode.VST4LNqWB_register_Asm_16 => {
                Str("VST4LNqWB_register_Asm_16")
            },
            Opcode.VST4LNqWB_register_Asm_32 => {
                Str("VST4LNqWB_register_Asm_32")
            },
            Opcode.VST4dAsm_16 => {
                Str("VST4dAsm_16")
            },
            Opcode.VST4dAsm_32 => {
                Str("VST4dAsm_32")
            },
            Opcode.VST4dAsm_8 => {
                Str("VST4dAsm_8")
            },
            Opcode.VST4dWB_fixed_Asm_16 => {
                Str("VST4dWB_fixed_Asm_16")
            },
            Opcode.VST4dWB_fixed_Asm_32 => {
                Str("VST4dWB_fixed_Asm_32")
            },
            Opcode.VST4dWB_fixed_Asm_8 => {
                Str("VST4dWB_fixed_Asm_8")
            },
            Opcode.VST4dWB_register_Asm_16 => {
                Str("VST4dWB_register_Asm_16")
            },
            Opcode.VST4dWB_register_Asm_32 => {
                Str("VST4dWB_register_Asm_32")
            },
            Opcode.VST4dWB_register_Asm_8 => {
                Str("VST4dWB_register_Asm_8")
            },
            Opcode.VST4qAsm_16 => {
                Str("VST4qAsm_16")
            },
            Opcode.VST4qAsm_32 => {
                Str("VST4qAsm_32")
            },
            Opcode.VST4qAsm_8 => {
                Str("VST4qAsm_8")
            },
            Opcode.VST4qWB_fixed_Asm_16 => {
                Str("VST4qWB_fixed_Asm_16")
            },
            Opcode.VST4qWB_fixed_Asm_32 => {
                Str("VST4qWB_fixed_Asm_32")
            },
            Opcode.VST4qWB_fixed_Asm_8 => {
                Str("VST4qWB_fixed_Asm_8")
            },
            Opcode.VST4qWB_register_Asm_16 => {
                Str("VST4qWB_register_Asm_16")
            },
            Opcode.VST4qWB_register_Asm_32 => {
                Str("VST4qWB_register_Asm_32")
            },
            Opcode.VST4qWB_register_Asm_8 => {
                Str("VST4qWB_register_Asm_8")
            },
            Opcode.WIN__CHKSTK => {
                Str("WIN__CHKSTK")
            },
            Opcode.WIN__DBZCHK => {
                Str("WIN__DBZCHK")
            },
            Opcode.t2ABS => {
                Str("t2ABS")
            },
            Opcode.t2ADDSri => {
                Str("t2ADDSri")
            },
            Opcode.t2ADDSrr => {
                Str("t2ADDSrr")
            },
            Opcode.t2ADDSrs => {
                Str("t2ADDSrs")
            },
            Opcode.t2BF_LabelPseudo => {
                Str("t2BF_LabelPseudo")
            },
            Opcode.t2BR_JT => {
                Str("t2BR_JT")
            },
            Opcode.t2CALL_BTI => {
                Str("t2CALL_BTI")
            },
            Opcode.t2DoLoopStart => {
                Str("t2DoLoopStart")
            },
            Opcode.t2DoLoopStartTP => {
                Str("t2DoLoopStartTP")
            },
            Opcode.t2LDMIA_RET => {
                Str("t2LDMIA_RET")
            },
            Opcode.t2LDRB_OFFSET_imm => {
                Str("t2LDRB_OFFSET_imm")
            },
            Opcode.t2LDRB_POST_imm => {
                Str("t2LDRB_POST_imm")
            },
            Opcode.t2LDRB_PRE_imm => {
                Str("t2LDRB_PRE_imm")
            },
            Opcode.t2LDRBpcrel => {
                Str("t2LDRBpcrel")
            },
            Opcode.t2LDRConstPool => {
                Str("t2LDRConstPool")
            },
            Opcode.t2LDRH_OFFSET_imm => {
                Str("t2LDRH_OFFSET_imm")
            },
            Opcode.t2LDRH_POST_imm => {
                Str("t2LDRH_POST_imm")
            },
            Opcode.t2LDRH_PRE_imm => {
                Str("t2LDRH_PRE_imm")
            },
            Opcode.t2LDRHpcrel => {
                Str("t2LDRHpcrel")
            },
            Opcode.t2LDRLIT_ga_pcrel => {
                Str("t2LDRLIT_ga_pcrel")
            },
            Opcode.t2LDRSB_OFFSET_imm => {
                Str("t2LDRSB_OFFSET_imm")
            },
            Opcode.t2LDRSB_POST_imm => {
                Str("t2LDRSB_POST_imm")
            },
            Opcode.t2LDRSB_PRE_imm => {
                Str("t2LDRSB_PRE_imm")
            },
            Opcode.t2LDRSBpcrel => {
                Str("t2LDRSBpcrel")
            },
            Opcode.t2LDRSH_OFFSET_imm => {
                Str("t2LDRSH_OFFSET_imm")
            },
            Opcode.t2LDRSH_POST_imm => {
                Str("t2LDRSH_POST_imm")
            },
            Opcode.t2LDRSH_PRE_imm => {
                Str("t2LDRSH_PRE_imm")
            },
            Opcode.t2LDRSHpcrel => {
                Str("t2LDRSHpcrel")
            },
            _ => {
                self.name_page5()
            },
        }
    };
    func name_page5(self):Str {
        match self do {
            Opcode.t2LDR_POST_imm => {
                Str("t2LDR_POST_imm")
            },
            Opcode.t2LDR_PRE_imm => {
                Str("t2LDR_PRE_imm")
            },
            Opcode.t2LDRpci_pic => {
                Str("t2LDRpci_pic")
            },
            Opcode.t2LDRpcrel => {
                Str("t2LDRpcrel")
            },
            Opcode.t2LEApcrel => {
                Str("t2LEApcrel")
            },
            Opcode.t2LEApcrelJT => {
                Str("t2LEApcrelJT")
            },
            Opcode.t2LoopDec => {
                Str("t2LoopDec")
            },
            Opcode.t2LoopEnd => {
                Str("t2LoopEnd")
            },
            Opcode.t2LoopEndDec => {
                Str("t2LoopEndDec")
            },
            Opcode.t2MOVCCasr => {
                Str("t2MOVCCasr")
            },
            Opcode.t2MOVCCi => {
                Str("t2MOVCCi")
            },
            Opcode.t2MOVCCi16 => {
                Str("t2MOVCCi16")
            },
            Opcode.t2MOVCCi32imm => {
                Str("t2MOVCCi32imm")
            },
            Opcode.t2MOVCClsl => {
                Str("t2MOVCClsl")
            },
            Opcode.t2MOVCClsr => {
                Str("t2MOVCClsr")
            },
            Opcode.t2MOVCCr => {
                Str("t2MOVCCr")
            },
            Opcode.t2MOVCCror => {
                Str("t2MOVCCror")
            },
            Opcode.t2MOVSsi => {
                Str("t2MOVSsi")
            },
            Opcode.t2MOVSsr => {
                Str("t2MOVSsr")
            },
            Opcode.t2MOVTi16_ga_pcrel => {
                Str("t2MOVTi16_ga_pcrel")
            },
            Opcode.t2MOV_ga_pcrel => {
                Str("t2MOV_ga_pcrel")
            },
            Opcode.t2MOVi16_ga_pcrel => {
                Str("t2MOVi16_ga_pcrel")
            },
            Opcode.t2MOVi32imm => {
                Str("t2MOVi32imm")
            },
            Opcode.t2MOVsi => {
                Str("t2MOVsi")
            },
            Opcode.t2MOVsr => {
                Str("t2MOVsr")
            },
            Opcode.t2MVNCCi => {
                Str("t2MVNCCi")
            },
            Opcode.t2RSBSri => {
                Str("t2RSBSri")
            },
            Opcode.t2RSBSrs => {
                Str("t2RSBSrs")
            },
            Opcode.t2STRB_OFFSET_imm => {
                Str("t2STRB_OFFSET_imm")
            },
            Opcode.t2STRB_POST_imm => {
                Str("t2STRB_POST_imm")
            },
            Opcode.t2STRB_PRE_imm => {
                Str("t2STRB_PRE_imm")
            },
            Opcode.t2STRB_preidx => {
                Str("t2STRB_preidx")
            },
            Opcode.t2STRH_OFFSET_imm => {
                Str("t2STRH_OFFSET_imm")
            },
            Opcode.t2STRH_POST_imm => {
                Str("t2STRH_POST_imm")
            },
            Opcode.t2STRH_PRE_imm => {
                Str("t2STRH_PRE_imm")
            },
            Opcode.t2STRH_preidx => {
                Str("t2STRH_preidx")
            },
            Opcode.t2STR_POST_imm => {
                Str("t2STR_POST_imm")
            },
            Opcode.t2STR_PRE_imm => {
                Str("t2STR_PRE_imm")
            },
            Opcode.t2STR_preidx => {
                Str("t2STR_preidx")
            },
            Opcode.t2SUBSri => {
                Str("t2SUBSri")
            },
            Opcode.t2SUBSrr => {
                Str("t2SUBSrr")
            },
            Opcode.t2SUBSrs => {
                Str("t2SUBSrs")
            },
            Opcode.t2SpeculationBarrierISBDSBEndBB => {
                Str("t2SpeculationBarrierISBDSBEndBB")
            },
            Opcode.t2SpeculationBarrierSBEndBB => {
                Str("t2SpeculationBarrierSBEndBB")
            },
            Opcode.t2TBB_JT => {
                Str("t2TBB_JT")
            },
            Opcode.t2TBH_JT => {
                Str("t2TBH_JT")
            },
            Opcode.t2WhileLoopSetup => {
                Str("t2WhileLoopSetup")
            },
            Opcode.t2WhileLoopStart => {
                Str("t2WhileLoopStart")
            },
            Opcode.t2WhileLoopStartLR => {
                Str("t2WhileLoopStartLR")
            },
            Opcode.t2WhileLoopStartTP => {
                Str("t2WhileLoopStartTP")
            },
            Opcode.tADCS => {
                Str("tADCS")
            },
            Opcode.tADDSi3 => {
                Str("tADDSi3")
            },
            Opcode.tADDSi8 => {
                Str("tADDSi8")
            },
            Opcode.tADDSrr => {
                Str("tADDSrr")
            },
            Opcode.tADDframe => {
                Str("tADDframe")
            },
            Opcode.tADJCALLSTACKDOWN => {
                Str("tADJCALLSTACKDOWN")
            },
            Opcode.tADJCALLSTACKUP => {
                Str("tADJCALLSTACKUP")
            },
            Opcode.tBLXNS_CALL => {
                Str("tBLXNS_CALL")
            },
            Opcode.tBLXr_noip => {
                Str("tBLXr_noip")
            },
            Opcode.tBL_PUSHLR => {
                Str("tBL_PUSHLR")
            },
            Opcode.tBRIND => {
                Str("tBRIND")
            },
            Opcode.tBR_JTr => {
                Str("tBR_JTr")
            },
            Opcode.tBXNS_RET => {
                Str("tBXNS_RET")
            },
            Opcode.tBX_CALL => {
                Str("tBX_CALL")
            },
            Opcode.tBX_RET => {
                Str("tBX_RET")
            },
            Opcode.tBX_RET_vararg => {
                Str("tBX_RET_vararg")
            },
            Opcode.tBfar => {
                Str("tBfar")
            },
            Opcode.tCMP_SWAP_16 => {
                Str("tCMP_SWAP_16")
            },
            Opcode.tCMP_SWAP_32 => {
                Str("tCMP_SWAP_32")
            },
            Opcode.tCMP_SWAP_8 => {
                Str("tCMP_SWAP_8")
            },
            Opcode.tLDMIA_UPD => {
                Str("tLDMIA_UPD")
            },
            Opcode.tLDRConstPool => {
                Str("tLDRConstPool")
            },
            Opcode.tLDRLIT_ga_abs => {
                Str("tLDRLIT_ga_abs")
            },
            Opcode.tLDRLIT_ga_pcrel => {
                Str("tLDRLIT_ga_pcrel")
            },
            Opcode.tLDR_postidx => {
                Str("tLDR_postidx")
            },
            Opcode.tLDRpci_pic => {
                Str("tLDRpci_pic")
            },
            Opcode.tLEApcrel => {
                Str("tLEApcrel")
            },
            Opcode.tLEApcrelJT => {
                Str("tLEApcrelJT")
            },
            Opcode.tLSLSri => {
                Str("tLSLSri")
            },
            Opcode.tMOVCCr_pseudo => {
                Str("tMOVCCr_pseudo")
            },
            Opcode.tMOVi32imm => {
                Str("tMOVi32imm")
            },
            Opcode.tPOP_RET => {
                Str("tPOP_RET")
            },
            Opcode.tRSBS => {
                Str("tRSBS")
            },
            Opcode.tSBCS => {
                Str("tSBCS")
            },
            Opcode.tSUBSi3 => {
                Str("tSUBSi3")
            },
            Opcode.tSUBSi8 => {
                Str("tSUBSi8")
            },
            Opcode.tSUBSrr => {
                Str("tSUBSrr")
            },
            Opcode.tTAILJMPd => {
                Str("tTAILJMPd")
            },
            Opcode.tTAILJMPdND => {
                Str("tTAILJMPdND")
            },
            Opcode.tTAILJMPr => {
                Str("tTAILJMPr")
            },
            Opcode.tTBB_JT => {
                Str("tTBB_JT")
            },
            Opcode.tTBH_JT => {
                Str("tTBH_JT")
            },
            Opcode.tTPsoft => {
                Str("tTPsoft")
            },
            Opcode.ADCri => {
                Str("ADCri")
            },
            Opcode.ADCrr => {
                Str("ADCrr")
            },
            Opcode.ADCrsi => {
                Str("ADCrsi")
            },
            Opcode.ADCrsr => {
                Str("ADCrsr")
            },
            Opcode.ADDri => {
                Str("ADDri")
            },
            Opcode.ADDrr => {
                Str("ADDrr")
            },
            Opcode.ADDrsi => {
                Str("ADDrsi")
            },
            Opcode.ADDrsr => {
                Str("ADDrsr")
            },
            Opcode.ADR => {
                Str("ADR")
            },
            Opcode.AESD => {
                Str("AESD")
            },
            Opcode.AESE => {
                Str("AESE")
            },
            Opcode.AESIMC => {
                Str("AESIMC")
            },
            Opcode.AESMC => {
                Str("AESMC")
            },
            Opcode.ANDri => {
                Str("ANDri")
            },
            Opcode.ANDrr => {
                Str("ANDrr")
            },
            Opcode.ANDrsi => {
                Str("ANDrsi")
            },
            Opcode.ANDrsr => {
                Str("ANDrsr")
            },
            Opcode.BF16VDOTI_VDOTD => {
                Str("BF16VDOTI_VDOTD")
            },
            Opcode.BF16VDOTI_VDOTQ => {
                Str("BF16VDOTI_VDOTQ")
            },
            Opcode.BF16VDOTS_VDOTD => {
                Str("BF16VDOTS_VDOTD")
            },
            Opcode.BF16VDOTS_VDOTQ => {
                Str("BF16VDOTS_VDOTQ")
            },
            Opcode.BF16_VCVT => {
                Str("BF16_VCVT")
            },
            Opcode.BF16_VCVTB => {
                Str("BF16_VCVTB")
            },
            Opcode.BF16_VCVTT => {
                Str("BF16_VCVTT")
            },
            Opcode.BFC => {
                Str("BFC")
            },
            Opcode.BFI => {
                Str("BFI")
            },
            Opcode.BICri => {
                Str("BICri")
            },
            Opcode.BICrr => {
                Str("BICrr")
            },
            Opcode.BICrsi => {
                Str("BICrsi")
            },
            Opcode.BICrsr => {
                Str("BICrsr")
            },
            Opcode.BKPT => {
                Str("BKPT")
            },
            Opcode.BL => {
                Str("BL")
            },
            Opcode.BLX => {
                Str("BLX")
            },
            Opcode.BLX_pred => {
                Str("BLX_pred")
            },
            Opcode.BLXi => {
                Str("BLXi")
            },
            _ => {
                self.name_page6()
            },
        }
    };
    func name_page6(self):Str {
        match self do {
            Opcode.BL_pred => {
                Str("BL_pred")
            },
            Opcode.BX => {
                Str("BX")
            },
            Opcode.BXJ => {
                Str("BXJ")
            },
            Opcode.BX_RET => {
                Str("BX_RET")
            },
            Opcode.BX_pred => {
                Str("BX_pred")
            },
            Opcode.Bcc => {
                Str("Bcc")
            },
            Opcode.CDE_CX1 => {
                Str("CDE_CX1")
            },
            Opcode.CDE_CX1A => {
                Str("CDE_CX1A")
            },
            Opcode.CDE_CX1D => {
                Str("CDE_CX1D")
            },
            Opcode.CDE_CX1DA => {
                Str("CDE_CX1DA")
            },
            Opcode.CDE_CX2 => {
                Str("CDE_CX2")
            },
            Opcode.CDE_CX2A => {
                Str("CDE_CX2A")
            },
            Opcode.CDE_CX2D => {
                Str("CDE_CX2D")
            },
            Opcode.CDE_CX2DA => {
                Str("CDE_CX2DA")
            },
            Opcode.CDE_CX3 => {
                Str("CDE_CX3")
            },
            Opcode.CDE_CX3A => {
                Str("CDE_CX3A")
            },
            Opcode.CDE_CX3D => {
                Str("CDE_CX3D")
            },
            Opcode.CDE_CX3DA => {
                Str("CDE_CX3DA")
            },
            Opcode.CDE_VCX1A_fpdp => {
                Str("CDE_VCX1A_fpdp")
            },
            Opcode.CDE_VCX1A_fpsp => {
                Str("CDE_VCX1A_fpsp")
            },
            Opcode.CDE_VCX1A_vec => {
                Str("CDE_VCX1A_vec")
            },
            Opcode.CDE_VCX1_fpdp => {
                Str("CDE_VCX1_fpdp")
            },
            Opcode.CDE_VCX1_fpsp => {
                Str("CDE_VCX1_fpsp")
            },
            Opcode.CDE_VCX1_vec => {
                Str("CDE_VCX1_vec")
            },
            Opcode.CDE_VCX2A_fpdp => {
                Str("CDE_VCX2A_fpdp")
            },
            Opcode.CDE_VCX2A_fpsp => {
                Str("CDE_VCX2A_fpsp")
            },
            Opcode.CDE_VCX2A_vec => {
                Str("CDE_VCX2A_vec")
            },
            Opcode.CDE_VCX2_fpdp => {
                Str("CDE_VCX2_fpdp")
            },
            Opcode.CDE_VCX2_fpsp => {
                Str("CDE_VCX2_fpsp")
            },
            Opcode.CDE_VCX2_vec => {
                Str("CDE_VCX2_vec")
            },
            Opcode.CDE_VCX3A_fpdp => {
                Str("CDE_VCX3A_fpdp")
            },
            Opcode.CDE_VCX3A_fpsp => {
                Str("CDE_VCX3A_fpsp")
            },
            Opcode.CDE_VCX3A_vec => {
                Str("CDE_VCX3A_vec")
            },
            Opcode.CDE_VCX3_fpdp => {
                Str("CDE_VCX3_fpdp")
            },
            Opcode.CDE_VCX3_fpsp => {
                Str("CDE_VCX3_fpsp")
            },
            Opcode.CDE_VCX3_vec => {
                Str("CDE_VCX3_vec")
            },
            Opcode.CDP => {
                Str("CDP")
            },
            Opcode.CDP2 => {
                Str("CDP2")
            },
            Opcode.CLREX => {
                Str("CLREX")
            },
            Opcode.CLZ => {
                Str("CLZ")
            },
            Opcode.CMNri => {
                Str("CMNri")
            },
            Opcode.CMNzrr => {
                Str("CMNzrr")
            },
            Opcode.CMNzrsi => {
                Str("CMNzrsi")
            },
            Opcode.CMNzrsr => {
                Str("CMNzrsr")
            },
            Opcode.CMPri => {
                Str("CMPri")
            },
            Opcode.CMPrr => {
                Str("CMPrr")
            },
            Opcode.CMPrsi => {
                Str("CMPrsi")
            },
            Opcode.CMPrsr => {
                Str("CMPrsr")
            },
            Opcode.CPS1p => {
                Str("CPS1p")
            },
            Opcode.CPS2p => {
                Str("CPS2p")
            },
            Opcode.CPS3p => {
                Str("CPS3p")
            },
            Opcode.CRC32B => {
                Str("CRC32B")
            },
            Opcode.CRC32CB => {
                Str("CRC32CB")
            },
            Opcode.CRC32CH => {
                Str("CRC32CH")
            },
            Opcode.CRC32CW => {
                Str("CRC32CW")
            },
            Opcode.CRC32H => {
                Str("CRC32H")
            },
            Opcode.CRC32W => {
                Str("CRC32W")
            },
            Opcode.DBG => {
                Str("DBG")
            },
            Opcode.DMB => {
                Str("DMB")
            },
            Opcode.DSB => {
                Str("DSB")
            },
            Opcode.EORri => {
                Str("EORri")
            },
            Opcode.EORrr => {
                Str("EORrr")
            },
            Opcode.EORrsi => {
                Str("EORrsi")
            },
            Opcode.EORrsr => {
                Str("EORrsr")
            },
            Opcode.ERET => {
                Str("ERET")
            },
            Opcode.FCONSTD => {
                Str("FCONSTD")
            },
            Opcode.FCONSTH => {
                Str("FCONSTH")
            },
            Opcode.FCONSTS => {
                Str("FCONSTS")
            },
            Opcode.FLDMXDB_UPD => {
                Str("FLDMXDB_UPD")
            },
            Opcode.FLDMXIA => {
                Str("FLDMXIA")
            },
            Opcode.FLDMXIA_UPD => {
                Str("FLDMXIA_UPD")
            },
            Opcode.FMSTAT => {
                Str("FMSTAT")
            },
            Opcode.FSTMXDB_UPD => {
                Str("FSTMXDB_UPD")
            },
            Opcode.FSTMXIA => {
                Str("FSTMXIA")
            },
            Opcode.FSTMXIA_UPD => {
                Str("FSTMXIA_UPD")
            },
            Opcode.HINT => {
                Str("HINT")
            },
            Opcode.HLT => {
                Str("HLT")
            },
            Opcode.HVC => {
                Str("HVC")
            },
            Opcode.ISB => {
                Str("ISB")
            },
            Opcode.LDA => {
                Str("LDA")
            },
            Opcode.LDAB => {
                Str("LDAB")
            },
            Opcode.LDAEX => {
                Str("LDAEX")
            },
            Opcode.LDAEXB => {
                Str("LDAEXB")
            },
            Opcode.LDAEXD => {
                Str("LDAEXD")
            },
            Opcode.LDAEXH => {
                Str("LDAEXH")
            },
            Opcode.LDAH => {
                Str("LDAH")
            },
            Opcode.LDC2L_OFFSET => {
                Str("LDC2L_OFFSET")
            },
            Opcode.LDC2L_OPTION => {
                Str("LDC2L_OPTION")
            },
            Opcode.LDC2L_POST => {
                Str("LDC2L_POST")
            },
            Opcode.LDC2L_PRE => {
                Str("LDC2L_PRE")
            },
            Opcode.LDC2_OFFSET => {
                Str("LDC2_OFFSET")
            },
            Opcode.LDC2_OPTION => {
                Str("LDC2_OPTION")
            },
            Opcode.LDC2_POST => {
                Str("LDC2_POST")
            },
            Opcode.LDC2_PRE => {
                Str("LDC2_PRE")
            },
            Opcode.LDCL_OFFSET => {
                Str("LDCL_OFFSET")
            },
            Opcode.LDCL_OPTION => {
                Str("LDCL_OPTION")
            },
            Opcode.LDCL_POST => {
                Str("LDCL_POST")
            },
            Opcode.LDCL_PRE => {
                Str("LDCL_PRE")
            },
            Opcode.LDC_OFFSET => {
                Str("LDC_OFFSET")
            },
            Opcode.LDC_OPTION => {
                Str("LDC_OPTION")
            },
            Opcode.LDC_POST => {
                Str("LDC_POST")
            },
            Opcode.LDC_PRE => {
                Str("LDC_PRE")
            },
            Opcode.LDMDA => {
                Str("LDMDA")
            },
            Opcode.LDMDA_UPD => {
                Str("LDMDA_UPD")
            },
            Opcode.LDMDB => {
                Str("LDMDB")
            },
            Opcode.LDMDB_UPD => {
                Str("LDMDB_UPD")
            },
            Opcode.LDMIA => {
                Str("LDMIA")
            },
            Opcode.LDMIA_UPD => {
                Str("LDMIA_UPD")
            },
            Opcode.LDMIB => {
                Str("LDMIB")
            },
            Opcode.LDMIB_UPD => {
                Str("LDMIB_UPD")
            },
            Opcode.LDRBT_POST_IMM => {
                Str("LDRBT_POST_IMM")
            },
            Opcode.LDRBT_POST_REG => {
                Str("LDRBT_POST_REG")
            },
            Opcode.LDRB_POST_IMM => {
                Str("LDRB_POST_IMM")
            },
            Opcode.LDRB_POST_REG => {
                Str("LDRB_POST_REG")
            },
            Opcode.LDRB_PRE_IMM => {
                Str("LDRB_PRE_IMM")
            },
            Opcode.LDRB_PRE_REG => {
                Str("LDRB_PRE_REG")
            },
            Opcode.LDRBi12 => {
                Str("LDRBi12")
            },
            Opcode.LDRBrs => {
                Str("LDRBrs")
            },
            Opcode.LDRD => {
                Str("LDRD")
            },
            Opcode.LDRD_POST => {
                Str("LDRD_POST")
            },
            Opcode.LDRD_PRE => {
                Str("LDRD_PRE")
            },
            Opcode.LDREX => {
                Str("LDREX")
            },
            Opcode.LDREXB => {
                Str("LDREXB")
            },
            Opcode.LDREXD => {
                Str("LDREXD")
            },
            Opcode.LDREXH => {
                Str("LDREXH")
            },
            Opcode.LDRH => {
                Str("LDRH")
            },
            Opcode.LDRHTi => {
                Str("LDRHTi")
            },
            Opcode.LDRHTr => {
                Str("LDRHTr")
            },
            _ => {
                self.name_page7()
            },
        }
    };
    func name_page7(self):Str {
        match self do {
            Opcode.LDRH_POST => {
                Str("LDRH_POST")
            },
            Opcode.LDRH_PRE => {
                Str("LDRH_PRE")
            },
            Opcode.LDRSB => {
                Str("LDRSB")
            },
            Opcode.LDRSBTi => {
                Str("LDRSBTi")
            },
            Opcode.LDRSBTr => {
                Str("LDRSBTr")
            },
            Opcode.LDRSB_POST => {
                Str("LDRSB_POST")
            },
            Opcode.LDRSB_PRE => {
                Str("LDRSB_PRE")
            },
            Opcode.LDRSH => {
                Str("LDRSH")
            },
            Opcode.LDRSHTi => {
                Str("LDRSHTi")
            },
            Opcode.LDRSHTr => {
                Str("LDRSHTr")
            },
            Opcode.LDRSH_POST => {
                Str("LDRSH_POST")
            },
            Opcode.LDRSH_PRE => {
                Str("LDRSH_PRE")
            },
            Opcode.LDRT_POST_IMM => {
                Str("LDRT_POST_IMM")
            },
            Opcode.LDRT_POST_REG => {
                Str("LDRT_POST_REG")
            },
            Opcode.LDR_POST_IMM => {
                Str("LDR_POST_IMM")
            },
            Opcode.LDR_POST_REG => {
                Str("LDR_POST_REG")
            },
            Opcode.LDR_PRE_IMM => {
                Str("LDR_PRE_IMM")
            },
            Opcode.LDR_PRE_REG => {
                Str("LDR_PRE_REG")
            },
            Opcode.LDRcp => {
                Str("LDRcp")
            },
            Opcode.LDRi12 => {
                Str("LDRi12")
            },
            Opcode.LDRrs => {
                Str("LDRrs")
            },
            Opcode.MCR => {
                Str("MCR")
            },
            Opcode.MCR2 => {
                Str("MCR2")
            },
            Opcode.MCRR => {
                Str("MCRR")
            },
            Opcode.MCRR2 => {
                Str("MCRR2")
            },
            Opcode.MLA => {
                Str("MLA")
            },
            Opcode.MLS => {
                Str("MLS")
            },
            Opcode.MOVPCLR => {
                Str("MOVPCLR")
            },
            Opcode.MOVTi16 => {
                Str("MOVTi16")
            },
            Opcode.MOVi => {
                Str("MOVi")
            },
            Opcode.MOVi16 => {
                Str("MOVi16")
            },
            Opcode.MOVr => {
                Str("MOVr")
            },
            Opcode.MOVr_TC => {
                Str("MOVr_TC")
            },
            Opcode.MOVsi => {
                Str("MOVsi")
            },
            Opcode.MOVsr => {
                Str("MOVsr")
            },
            Opcode.MRC => {
                Str("MRC")
            },
            Opcode.MRC2 => {
                Str("MRC2")
            },
            Opcode.MRRC => {
                Str("MRRC")
            },
            Opcode.MRRC2 => {
                Str("MRRC2")
            },
            Opcode.MRS => {
                Str("MRS")
            },
            Opcode.MRSbanked => {
                Str("MRSbanked")
            },
            Opcode.MRSsys => {
                Str("MRSsys")
            },
            Opcode.MSR => {
                Str("MSR")
            },
            Opcode.MSRbanked => {
                Str("MSRbanked")
            },
            Opcode.MSRi => {
                Str("MSRi")
            },
            Opcode.MUL => {
                Str("MUL")
            },
            Opcode.MVE_ASRLi => {
                Str("MVE_ASRLi")
            },
            Opcode.MVE_ASRLr => {
                Str("MVE_ASRLr")
            },
            Opcode.MVE_DLSTP_16 => {
                Str("MVE_DLSTP_16")
            },
            Opcode.MVE_DLSTP_32 => {
                Str("MVE_DLSTP_32")
            },
            Opcode.MVE_DLSTP_64 => {
                Str("MVE_DLSTP_64")
            },
            Opcode.MVE_DLSTP_8 => {
                Str("MVE_DLSTP_8")
            },
            Opcode.MVE_LCTP => {
                Str("MVE_LCTP")
            },
            Opcode.MVE_LETP => {
                Str("MVE_LETP")
            },
            Opcode.MVE_LSLLi => {
                Str("MVE_LSLLi")
            },
            Opcode.MVE_LSLLr => {
                Str("MVE_LSLLr")
            },
            Opcode.MVE_LSRL => {
                Str("MVE_LSRL")
            },
            Opcode.MVE_SQRSHR => {
                Str("MVE_SQRSHR")
            },
            Opcode.MVE_SQRSHRL => {
                Str("MVE_SQRSHRL")
            },
            Opcode.MVE_SQSHL => {
                Str("MVE_SQSHL")
            },
            Opcode.MVE_SQSHLL => {
                Str("MVE_SQSHLL")
            },
            Opcode.MVE_SRSHR => {
                Str("MVE_SRSHR")
            },
            Opcode.MVE_SRSHRL => {
                Str("MVE_SRSHRL")
            },
            Opcode.MVE_UQRSHL => {
                Str("MVE_UQRSHL")
            },
            Opcode.MVE_UQRSHLL => {
                Str("MVE_UQRSHLL")
            },
            Opcode.MVE_UQSHL => {
                Str("MVE_UQSHL")
            },
            Opcode.MVE_UQSHLL => {
                Str("MVE_UQSHLL")
            },
            Opcode.MVE_URSHR => {
                Str("MVE_URSHR")
            },
            Opcode.MVE_URSHRL => {
                Str("MVE_URSHRL")
            },
            Opcode.MVE_VABAVs16 => {
                Str("MVE_VABAVs16")
            },
            Opcode.MVE_VABAVs32 => {
                Str("MVE_VABAVs32")
            },
            Opcode.MVE_VABAVs8 => {
                Str("MVE_VABAVs8")
            },
            Opcode.MVE_VABAVu16 => {
                Str("MVE_VABAVu16")
            },
            Opcode.MVE_VABAVu32 => {
                Str("MVE_VABAVu32")
            },
            Opcode.MVE_VABAVu8 => {
                Str("MVE_VABAVu8")
            },
            Opcode.MVE_VABDf16 => {
                Str("MVE_VABDf16")
            },
            Opcode.MVE_VABDf32 => {
                Str("MVE_VABDf32")
            },
            Opcode.MVE_VABDs16 => {
                Str("MVE_VABDs16")
            },
            Opcode.MVE_VABDs32 => {
                Str("MVE_VABDs32")
            },
            Opcode.MVE_VABDs8 => {
                Str("MVE_VABDs8")
            },
            Opcode.MVE_VABDu16 => {
                Str("MVE_VABDu16")
            },
            Opcode.MVE_VABDu32 => {
                Str("MVE_VABDu32")
            },
            Opcode.MVE_VABDu8 => {
                Str("MVE_VABDu8")
            },
            Opcode.MVE_VABSf16 => {
                Str("MVE_VABSf16")
            },
            Opcode.MVE_VABSf32 => {
                Str("MVE_VABSf32")
            },
            Opcode.MVE_VABSs16 => {
                Str("MVE_VABSs16")
            },
            Opcode.MVE_VABSs32 => {
                Str("MVE_VABSs32")
            },
            Opcode.MVE_VABSs8 => {
                Str("MVE_VABSs8")
            },
            Opcode.MVE_VADC => {
                Str("MVE_VADC")
            },
            Opcode.MVE_VADCI => {
                Str("MVE_VADCI")
            },
            Opcode.MVE_VADDLVs32acc => {
                Str("MVE_VADDLVs32acc")
            },
            Opcode.MVE_VADDLVs32no_acc => {
                Str("MVE_VADDLVs32no_acc")
            },
            Opcode.MVE_VADDLVu32acc => {
                Str("MVE_VADDLVu32acc")
            },
            Opcode.MVE_VADDLVu32no_acc => {
                Str("MVE_VADDLVu32no_acc")
            },
            Opcode.MVE_VADDVs16acc => {
                Str("MVE_VADDVs16acc")
            },
            Opcode.MVE_VADDVs16no_acc => {
                Str("MVE_VADDVs16no_acc")
            },
            Opcode.MVE_VADDVs32acc => {
                Str("MVE_VADDVs32acc")
            },
            Opcode.MVE_VADDVs32no_acc => {
                Str("MVE_VADDVs32no_acc")
            },
            Opcode.MVE_VADDVs8acc => {
                Str("MVE_VADDVs8acc")
            },
            Opcode.MVE_VADDVs8no_acc => {
                Str("MVE_VADDVs8no_acc")
            },
            Opcode.MVE_VADDVu16acc => {
                Str("MVE_VADDVu16acc")
            },
            Opcode.MVE_VADDVu16no_acc => {
                Str("MVE_VADDVu16no_acc")
            },
            Opcode.MVE_VADDVu32acc => {
                Str("MVE_VADDVu32acc")
            },
            Opcode.MVE_VADDVu32no_acc => {
                Str("MVE_VADDVu32no_acc")
            },
            Opcode.MVE_VADDVu8acc => {
                Str("MVE_VADDVu8acc")
            },
            Opcode.MVE_VADDVu8no_acc => {
                Str("MVE_VADDVu8no_acc")
            },
            Opcode.MVE_VADD_qr_f16 => {
                Str("MVE_VADD_qr_f16")
            },
            Opcode.MVE_VADD_qr_f32 => {
                Str("MVE_VADD_qr_f32")
            },
            Opcode.MVE_VADD_qr_i16 => {
                Str("MVE_VADD_qr_i16")
            },
            Opcode.MVE_VADD_qr_i32 => {
                Str("MVE_VADD_qr_i32")
            },
            Opcode.MVE_VADD_qr_i8 => {
                Str("MVE_VADD_qr_i8")
            },
            Opcode.MVE_VADDf16 => {
                Str("MVE_VADDf16")
            },
            Opcode.MVE_VADDf32 => {
                Str("MVE_VADDf32")
            },
            Opcode.MVE_VADDi16 => {
                Str("MVE_VADDi16")
            },
            Opcode.MVE_VADDi32 => {
                Str("MVE_VADDi32")
            },
            Opcode.MVE_VADDi8 => {
                Str("MVE_VADDi8")
            },
            Opcode.MVE_VAND => {
                Str("MVE_VAND")
            },
            Opcode.MVE_VBIC => {
                Str("MVE_VBIC")
            },
            Opcode.MVE_VBICimmi16 => {
                Str("MVE_VBICimmi16")
            },
            Opcode.MVE_VBICimmi32 => {
                Str("MVE_VBICimmi32")
            },
            Opcode.MVE_VBRSR16 => {
                Str("MVE_VBRSR16")
            },
            Opcode.MVE_VBRSR32 => {
                Str("MVE_VBRSR32")
            },
            Opcode.MVE_VBRSR8 => {
                Str("MVE_VBRSR8")
            },
            Opcode.MVE_VCADDf16 => {
                Str("MVE_VCADDf16")
            },
            Opcode.MVE_VCADDf32 => {
                Str("MVE_VCADDf32")
            },
            Opcode.MVE_VCADDi16 => {
                Str("MVE_VCADDi16")
            },
            Opcode.MVE_VCADDi32 => {
                Str("MVE_VCADDi32")
            },
            Opcode.MVE_VCADDi8 => {
                Str("MVE_VCADDi8")
            },
            _ => {
                self.name_page8()
            },
        }
    };
    func name_page8(self):Str {
        match self do {
            Opcode.MVE_VCLSs16 => {
                Str("MVE_VCLSs16")
            },
            Opcode.MVE_VCLSs32 => {
                Str("MVE_VCLSs32")
            },
            Opcode.MVE_VCLSs8 => {
                Str("MVE_VCLSs8")
            },
            Opcode.MVE_VCLZs16 => {
                Str("MVE_VCLZs16")
            },
            Opcode.MVE_VCLZs32 => {
                Str("MVE_VCLZs32")
            },
            Opcode.MVE_VCLZs8 => {
                Str("MVE_VCLZs8")
            },
            Opcode.MVE_VCMLAf16 => {
                Str("MVE_VCMLAf16")
            },
            Opcode.MVE_VCMLAf32 => {
                Str("MVE_VCMLAf32")
            },
            Opcode.MVE_VCMPf16 => {
                Str("MVE_VCMPf16")
            },
            Opcode.MVE_VCMPf16r => {
                Str("MVE_VCMPf16r")
            },
            Opcode.MVE_VCMPf32 => {
                Str("MVE_VCMPf32")
            },
            Opcode.MVE_VCMPf32r => {
                Str("MVE_VCMPf32r")
            },
            Opcode.MVE_VCMPi16 => {
                Str("MVE_VCMPi16")
            },
            Opcode.MVE_VCMPi16r => {
                Str("MVE_VCMPi16r")
            },
            Opcode.MVE_VCMPi32 => {
                Str("MVE_VCMPi32")
            },
            Opcode.MVE_VCMPi32r => {
                Str("MVE_VCMPi32r")
            },
            Opcode.MVE_VCMPi8 => {
                Str("MVE_VCMPi8")
            },
            Opcode.MVE_VCMPi8r => {
                Str("MVE_VCMPi8r")
            },
            Opcode.MVE_VCMPs16 => {
                Str("MVE_VCMPs16")
            },
            Opcode.MVE_VCMPs16r => {
                Str("MVE_VCMPs16r")
            },
            Opcode.MVE_VCMPs32 => {
                Str("MVE_VCMPs32")
            },
            Opcode.MVE_VCMPs32r => {
                Str("MVE_VCMPs32r")
            },
            Opcode.MVE_VCMPs8 => {
                Str("MVE_VCMPs8")
            },
            Opcode.MVE_VCMPs8r => {
                Str("MVE_VCMPs8r")
            },
            Opcode.MVE_VCMPu16 => {
                Str("MVE_VCMPu16")
            },
            Opcode.MVE_VCMPu16r => {
                Str("MVE_VCMPu16r")
            },
            Opcode.MVE_VCMPu32 => {
                Str("MVE_VCMPu32")
            },
            Opcode.MVE_VCMPu32r => {
                Str("MVE_VCMPu32r")
            },
            Opcode.MVE_VCMPu8 => {
                Str("MVE_VCMPu8")
            },
            Opcode.MVE_VCMPu8r => {
                Str("MVE_VCMPu8r")
            },
            Opcode.MVE_VCMULf16 => {
                Str("MVE_VCMULf16")
            },
            Opcode.MVE_VCMULf32 => {
                Str("MVE_VCMULf32")
            },
            Opcode.MVE_VCTP16 => {
                Str("MVE_VCTP16")
            },
            Opcode.MVE_VCTP32 => {
                Str("MVE_VCTP32")
            },
            Opcode.MVE_VCTP64 => {
                Str("MVE_VCTP64")
            },
            Opcode.MVE_VCTP8 => {
                Str("MVE_VCTP8")
            },
            Opcode.MVE_VCVTf16f32bh => {
                Str("MVE_VCVTf16f32bh")
            },
            Opcode.MVE_VCVTf16f32th => {
                Str("MVE_VCVTf16f32th")
            },
            Opcode.MVE_VCVTf16s16_fix => {
                Str("MVE_VCVTf16s16_fix")
            },
            Opcode.MVE_VCVTf16s16n => {
                Str("MVE_VCVTf16s16n")
            },
            Opcode.MVE_VCVTf16u16_fix => {
                Str("MVE_VCVTf16u16_fix")
            },
            Opcode.MVE_VCVTf16u16n => {
                Str("MVE_VCVTf16u16n")
            },
            Opcode.MVE_VCVTf32f16bh => {
                Str("MVE_VCVTf32f16bh")
            },
            Opcode.MVE_VCVTf32f16th => {
                Str("MVE_VCVTf32f16th")
            },
            Opcode.MVE_VCVTf32s32_fix => {
                Str("MVE_VCVTf32s32_fix")
            },
            Opcode.MVE_VCVTf32s32n => {
                Str("MVE_VCVTf32s32n")
            },
            Opcode.MVE_VCVTf32u32_fix => {
                Str("MVE_VCVTf32u32_fix")
            },
            Opcode.MVE_VCVTf32u32n => {
                Str("MVE_VCVTf32u32n")
            },
            Opcode.MVE_VCVTs16f16_fix => {
                Str("MVE_VCVTs16f16_fix")
            },
            Opcode.MVE_VCVTs16f16a => {
                Str("MVE_VCVTs16f16a")
            },
            Opcode.MVE_VCVTs16f16m => {
                Str("MVE_VCVTs16f16m")
            },
            Opcode.MVE_VCVTs16f16n => {
                Str("MVE_VCVTs16f16n")
            },
            Opcode.MVE_VCVTs16f16p => {
                Str("MVE_VCVTs16f16p")
            },
            Opcode.MVE_VCVTs16f16z => {
                Str("MVE_VCVTs16f16z")
            },
            Opcode.MVE_VCVTs32f32_fix => {
                Str("MVE_VCVTs32f32_fix")
            },
            Opcode.MVE_VCVTs32f32a => {
                Str("MVE_VCVTs32f32a")
            },
            Opcode.MVE_VCVTs32f32m => {
                Str("MVE_VCVTs32f32m")
            },
            Opcode.MVE_VCVTs32f32n => {
                Str("MVE_VCVTs32f32n")
            },
            Opcode.MVE_VCVTs32f32p => {
                Str("MVE_VCVTs32f32p")
            },
            Opcode.MVE_VCVTs32f32z => {
                Str("MVE_VCVTs32f32z")
            },
            Opcode.MVE_VCVTu16f16_fix => {
                Str("MVE_VCVTu16f16_fix")
            },
            Opcode.MVE_VCVTu16f16a => {
                Str("MVE_VCVTu16f16a")
            },
            Opcode.MVE_VCVTu16f16m => {
                Str("MVE_VCVTu16f16m")
            },
            Opcode.MVE_VCVTu16f16n => {
                Str("MVE_VCVTu16f16n")
            },
            Opcode.MVE_VCVTu16f16p => {
                Str("MVE_VCVTu16f16p")
            },
            Opcode.MVE_VCVTu16f16z => {
                Str("MVE_VCVTu16f16z")
            },
            Opcode.MVE_VCVTu32f32_fix => {
                Str("MVE_VCVTu32f32_fix")
            },
            Opcode.MVE_VCVTu32f32a => {
                Str("MVE_VCVTu32f32a")
            },
            Opcode.MVE_VCVTu32f32m => {
                Str("MVE_VCVTu32f32m")
            },
            Opcode.MVE_VCVTu32f32n => {
                Str("MVE_VCVTu32f32n")
            },
            Opcode.MVE_VCVTu32f32p => {
                Str("MVE_VCVTu32f32p")
            },
            Opcode.MVE_VCVTu32f32z => {
                Str("MVE_VCVTu32f32z")
            },
            Opcode.MVE_VDDUPu16 => {
                Str("MVE_VDDUPu16")
            },
            Opcode.MVE_VDDUPu32 => {
                Str("MVE_VDDUPu32")
            },
            Opcode.MVE_VDDUPu8 => {
                Str("MVE_VDDUPu8")
            },
            Opcode.MVE_VDUP16 => {
                Str("MVE_VDUP16")
            },
            Opcode.MVE_VDUP32 => {
                Str("MVE_VDUP32")
            },
            Opcode.MVE_VDUP8 => {
                Str("MVE_VDUP8")
            },
            Opcode.MVE_VDWDUPu16 => {
                Str("MVE_VDWDUPu16")
            },
            Opcode.MVE_VDWDUPu32 => {
                Str("MVE_VDWDUPu32")
            },
            Opcode.MVE_VDWDUPu8 => {
                Str("MVE_VDWDUPu8")
            },
            Opcode.MVE_VEOR => {
                Str("MVE_VEOR")
            },
            Opcode.MVE_VFMA_qr_Sf16 => {
                Str("MVE_VFMA_qr_Sf16")
            },
            Opcode.MVE_VFMA_qr_Sf32 => {
                Str("MVE_VFMA_qr_Sf32")
            },
            Opcode.MVE_VFMA_qr_f16 => {
                Str("MVE_VFMA_qr_f16")
            },
            Opcode.MVE_VFMA_qr_f32 => {
                Str("MVE_VFMA_qr_f32")
            },
            Opcode.MVE_VFMAf16 => {
                Str("MVE_VFMAf16")
            },
            Opcode.MVE_VFMAf32 => {
                Str("MVE_VFMAf32")
            },
            Opcode.MVE_VFMSf16 => {
                Str("MVE_VFMSf16")
            },
            Opcode.MVE_VFMSf32 => {
                Str("MVE_VFMSf32")
            },
            Opcode.MVE_VHADD_qr_s16 => {
                Str("MVE_VHADD_qr_s16")
            },
            Opcode.MVE_VHADD_qr_s32 => {
                Str("MVE_VHADD_qr_s32")
            },
            Opcode.MVE_VHADD_qr_s8 => {
                Str("MVE_VHADD_qr_s8")
            },
            Opcode.MVE_VHADD_qr_u16 => {
                Str("MVE_VHADD_qr_u16")
            },
            Opcode.MVE_VHADD_qr_u32 => {
                Str("MVE_VHADD_qr_u32")
            },
            Opcode.MVE_VHADD_qr_u8 => {
                Str("MVE_VHADD_qr_u8")
            },
            Opcode.MVE_VHADDs16 => {
                Str("MVE_VHADDs16")
            },
            Opcode.MVE_VHADDs32 => {
                Str("MVE_VHADDs32")
            },
            Opcode.MVE_VHADDs8 => {
                Str("MVE_VHADDs8")
            },
            Opcode.MVE_VHADDu16 => {
                Str("MVE_VHADDu16")
            },
            Opcode.MVE_VHADDu32 => {
                Str("MVE_VHADDu32")
            },
            Opcode.MVE_VHADDu8 => {
                Str("MVE_VHADDu8")
            },
            Opcode.MVE_VHCADDs16 => {
                Str("MVE_VHCADDs16")
            },
            Opcode.MVE_VHCADDs32 => {
                Str("MVE_VHCADDs32")
            },
            Opcode.MVE_VHCADDs8 => {
                Str("MVE_VHCADDs8")
            },
            Opcode.MVE_VHSUB_qr_s16 => {
                Str("MVE_VHSUB_qr_s16")
            },
            Opcode.MVE_VHSUB_qr_s32 => {
                Str("MVE_VHSUB_qr_s32")
            },
            Opcode.MVE_VHSUB_qr_s8 => {
                Str("MVE_VHSUB_qr_s8")
            },
            Opcode.MVE_VHSUB_qr_u16 => {
                Str("MVE_VHSUB_qr_u16")
            },
            Opcode.MVE_VHSUB_qr_u32 => {
                Str("MVE_VHSUB_qr_u32")
            },
            Opcode.MVE_VHSUB_qr_u8 => {
                Str("MVE_VHSUB_qr_u8")
            },
            Opcode.MVE_VHSUBs16 => {
                Str("MVE_VHSUBs16")
            },
            Opcode.MVE_VHSUBs32 => {
                Str("MVE_VHSUBs32")
            },
            Opcode.MVE_VHSUBs8 => {
                Str("MVE_VHSUBs8")
            },
            Opcode.MVE_VHSUBu16 => {
                Str("MVE_VHSUBu16")
            },
            Opcode.MVE_VHSUBu32 => {
                Str("MVE_VHSUBu32")
            },
            Opcode.MVE_VHSUBu8 => {
                Str("MVE_VHSUBu8")
            },
            Opcode.MVE_VIDUPu16 => {
                Str("MVE_VIDUPu16")
            },
            Opcode.MVE_VIDUPu32 => {
                Str("MVE_VIDUPu32")
            },
            Opcode.MVE_VIDUPu8 => {
                Str("MVE_VIDUPu8")
            },
            Opcode.MVE_VIWDUPu16 => {
                Str("MVE_VIWDUPu16")
            },
            Opcode.MVE_VIWDUPu32 => {
                Str("MVE_VIWDUPu32")
            },
            Opcode.MVE_VIWDUPu8 => {
                Str("MVE_VIWDUPu8")
            },
            Opcode.MVE_VLD20_16 => {
                Str("MVE_VLD20_16")
            },
            Opcode.MVE_VLD20_16_wb => {
                Str("MVE_VLD20_16_wb")
            },
            Opcode.MVE_VLD20_32 => {
                Str("MVE_VLD20_32")
            },
            Opcode.MVE_VLD20_32_wb => {
                Str("MVE_VLD20_32_wb")
            },
            Opcode.MVE_VLD20_8 => {
                Str("MVE_VLD20_8")
            },
            _ => {
                self.name_page9()
            },
        }
    };
    func name_page9(self):Str {
        match self do {
            Opcode.MVE_VLD20_8_wb => {
                Str("MVE_VLD20_8_wb")
            },
            Opcode.MVE_VLD21_16 => {
                Str("MVE_VLD21_16")
            },
            Opcode.MVE_VLD21_16_wb => {
                Str("MVE_VLD21_16_wb")
            },
            Opcode.MVE_VLD21_32 => {
                Str("MVE_VLD21_32")
            },
            Opcode.MVE_VLD21_32_wb => {
                Str("MVE_VLD21_32_wb")
            },
            Opcode.MVE_VLD21_8 => {
                Str("MVE_VLD21_8")
            },
            Opcode.MVE_VLD21_8_wb => {
                Str("MVE_VLD21_8_wb")
            },
            Opcode.MVE_VLD40_16 => {
                Str("MVE_VLD40_16")
            },
            Opcode.MVE_VLD40_16_wb => {
                Str("MVE_VLD40_16_wb")
            },
            Opcode.MVE_VLD40_32 => {
                Str("MVE_VLD40_32")
            },
            Opcode.MVE_VLD40_32_wb => {
                Str("MVE_VLD40_32_wb")
            },
            Opcode.MVE_VLD40_8 => {
                Str("MVE_VLD40_8")
            },
            Opcode.MVE_VLD40_8_wb => {
                Str("MVE_VLD40_8_wb")
            },
            Opcode.MVE_VLD41_16 => {
                Str("MVE_VLD41_16")
            },
            Opcode.MVE_VLD41_16_wb => {
                Str("MVE_VLD41_16_wb")
            },
            Opcode.MVE_VLD41_32 => {
                Str("MVE_VLD41_32")
            },
            Opcode.MVE_VLD41_32_wb => {
                Str("MVE_VLD41_32_wb")
            },
            Opcode.MVE_VLD41_8 => {
                Str("MVE_VLD41_8")
            },
            Opcode.MVE_VLD41_8_wb => {
                Str("MVE_VLD41_8_wb")
            },
            Opcode.MVE_VLD42_16 => {
                Str("MVE_VLD42_16")
            },
            Opcode.MVE_VLD42_16_wb => {
                Str("MVE_VLD42_16_wb")
            },
            Opcode.MVE_VLD42_32 => {
                Str("MVE_VLD42_32")
            },
            Opcode.MVE_VLD42_32_wb => {
                Str("MVE_VLD42_32_wb")
            },
            Opcode.MVE_VLD42_8 => {
                Str("MVE_VLD42_8")
            },
            Opcode.MVE_VLD42_8_wb => {
                Str("MVE_VLD42_8_wb")
            },
            Opcode.MVE_VLD43_16 => {
                Str("MVE_VLD43_16")
            },
            Opcode.MVE_VLD43_16_wb => {
                Str("MVE_VLD43_16_wb")
            },
            Opcode.MVE_VLD43_32 => {
                Str("MVE_VLD43_32")
            },
            Opcode.MVE_VLD43_32_wb => {
                Str("MVE_VLD43_32_wb")
            },
            Opcode.MVE_VLD43_8 => {
                Str("MVE_VLD43_8")
            },
            Opcode.MVE_VLD43_8_wb => {
                Str("MVE_VLD43_8_wb")
            },
            Opcode.MVE_VLDRBS16 => {
                Str("MVE_VLDRBS16")
            },
            Opcode.MVE_VLDRBS16_post => {
                Str("MVE_VLDRBS16_post")
            },
            Opcode.MVE_VLDRBS16_pre => {
                Str("MVE_VLDRBS16_pre")
            },
            Opcode.MVE_VLDRBS16_rq => {
                Str("MVE_VLDRBS16_rq")
            },
            Opcode.MVE_VLDRBS32 => {
                Str("MVE_VLDRBS32")
            },
            Opcode.MVE_VLDRBS32_post => {
                Str("MVE_VLDRBS32_post")
            },
            Opcode.MVE_VLDRBS32_pre => {
                Str("MVE_VLDRBS32_pre")
            },
            Opcode.MVE_VLDRBS32_rq => {
                Str("MVE_VLDRBS32_rq")
            },
            Opcode.MVE_VLDRBU16 => {
                Str("MVE_VLDRBU16")
            },
            Opcode.MVE_VLDRBU16_post => {
                Str("MVE_VLDRBU16_post")
            },
            Opcode.MVE_VLDRBU16_pre => {
                Str("MVE_VLDRBU16_pre")
            },
            Opcode.MVE_VLDRBU16_rq => {
                Str("MVE_VLDRBU16_rq")
            },
            Opcode.MVE_VLDRBU32 => {
                Str("MVE_VLDRBU32")
            },
            Opcode.MVE_VLDRBU32_post => {
                Str("MVE_VLDRBU32_post")
            },
            Opcode.MVE_VLDRBU32_pre => {
                Str("MVE_VLDRBU32_pre")
            },
            Opcode.MVE_VLDRBU32_rq => {
                Str("MVE_VLDRBU32_rq")
            },
            Opcode.MVE_VLDRBU8 => {
                Str("MVE_VLDRBU8")
            },
            Opcode.MVE_VLDRBU8_post => {
                Str("MVE_VLDRBU8_post")
            },
            Opcode.MVE_VLDRBU8_pre => {
                Str("MVE_VLDRBU8_pre")
            },
            Opcode.MVE_VLDRBU8_rq => {
                Str("MVE_VLDRBU8_rq")
            },
            Opcode.MVE_VLDRDU64_qi => {
                Str("MVE_VLDRDU64_qi")
            },
            Opcode.MVE_VLDRDU64_qi_pre => {
                Str("MVE_VLDRDU64_qi_pre")
            },
            Opcode.MVE_VLDRDU64_rq => {
                Str("MVE_VLDRDU64_rq")
            },
            Opcode.MVE_VLDRDU64_rq_u => {
                Str("MVE_VLDRDU64_rq_u")
            },
            Opcode.MVE_VLDRHS32 => {
                Str("MVE_VLDRHS32")
            },
            Opcode.MVE_VLDRHS32_post => {
                Str("MVE_VLDRHS32_post")
            },
            Opcode.MVE_VLDRHS32_pre => {
                Str("MVE_VLDRHS32_pre")
            },
            Opcode.MVE_VLDRHS32_rq => {
                Str("MVE_VLDRHS32_rq")
            },
            Opcode.MVE_VLDRHS32_rq_u => {
                Str("MVE_VLDRHS32_rq_u")
            },
            Opcode.MVE_VLDRHU16 => {
                Str("MVE_VLDRHU16")
            },
            Opcode.MVE_VLDRHU16_post => {
                Str("MVE_VLDRHU16_post")
            },
            Opcode.MVE_VLDRHU16_pre => {
                Str("MVE_VLDRHU16_pre")
            },
            Opcode.MVE_VLDRHU16_rq => {
                Str("MVE_VLDRHU16_rq")
            },
            Opcode.MVE_VLDRHU16_rq_u => {
                Str("MVE_VLDRHU16_rq_u")
            },
            Opcode.MVE_VLDRHU32 => {
                Str("MVE_VLDRHU32")
            },
            Opcode.MVE_VLDRHU32_post => {
                Str("MVE_VLDRHU32_post")
            },
            Opcode.MVE_VLDRHU32_pre => {
                Str("MVE_VLDRHU32_pre")
            },
            Opcode.MVE_VLDRHU32_rq => {
                Str("MVE_VLDRHU32_rq")
            },
            Opcode.MVE_VLDRHU32_rq_u => {
                Str("MVE_VLDRHU32_rq_u")
            },
            Opcode.MVE_VLDRWU32 => {
                Str("MVE_VLDRWU32")
            },
            Opcode.MVE_VLDRWU32_post => {
                Str("MVE_VLDRWU32_post")
            },
            Opcode.MVE_VLDRWU32_pre => {
                Str("MVE_VLDRWU32_pre")
            },
            Opcode.MVE_VLDRWU32_qi => {
                Str("MVE_VLDRWU32_qi")
            },
            Opcode.MVE_VLDRWU32_qi_pre => {
                Str("MVE_VLDRWU32_qi_pre")
            },
            Opcode.MVE_VLDRWU32_rq => {
                Str("MVE_VLDRWU32_rq")
            },
            Opcode.MVE_VLDRWU32_rq_u => {
                Str("MVE_VLDRWU32_rq_u")
            },
            Opcode.MVE_VMAXAVs16 => {
                Str("MVE_VMAXAVs16")
            },
            Opcode.MVE_VMAXAVs32 => {
                Str("MVE_VMAXAVs32")
            },
            Opcode.MVE_VMAXAVs8 => {
                Str("MVE_VMAXAVs8")
            },
            Opcode.MVE_VMAXAs16 => {
                Str("MVE_VMAXAs16")
            },
            Opcode.MVE_VMAXAs32 => {
                Str("MVE_VMAXAs32")
            },
            Opcode.MVE_VMAXAs8 => {
                Str("MVE_VMAXAs8")
            },
            Opcode.MVE_VMAXNMAVf16 => {
                Str("MVE_VMAXNMAVf16")
            },
            Opcode.MVE_VMAXNMAVf32 => {
                Str("MVE_VMAXNMAVf32")
            },
            Opcode.MVE_VMAXNMAf16 => {
                Str("MVE_VMAXNMAf16")
            },
            Opcode.MVE_VMAXNMAf32 => {
                Str("MVE_VMAXNMAf32")
            },
            Opcode.MVE_VMAXNMVf16 => {
                Str("MVE_VMAXNMVf16")
            },
            Opcode.MVE_VMAXNMVf32 => {
                Str("MVE_VMAXNMVf32")
            },
            Opcode.MVE_VMAXNMf16 => {
                Str("MVE_VMAXNMf16")
            },
            Opcode.MVE_VMAXNMf32 => {
                Str("MVE_VMAXNMf32")
            },
            Opcode.MVE_VMAXVs16 => {
                Str("MVE_VMAXVs16")
            },
            Opcode.MVE_VMAXVs32 => {
                Str("MVE_VMAXVs32")
            },
            Opcode.MVE_VMAXVs8 => {
                Str("MVE_VMAXVs8")
            },
            Opcode.MVE_VMAXVu16 => {
                Str("MVE_VMAXVu16")
            },
            Opcode.MVE_VMAXVu32 => {
                Str("MVE_VMAXVu32")
            },
            Opcode.MVE_VMAXVu8 => {
                Str("MVE_VMAXVu8")
            },
            Opcode.MVE_VMAXs16 => {
                Str("MVE_VMAXs16")
            },
            Opcode.MVE_VMAXs32 => {
                Str("MVE_VMAXs32")
            },
            Opcode.MVE_VMAXs8 => {
                Str("MVE_VMAXs8")
            },
            Opcode.MVE_VMAXu16 => {
                Str("MVE_VMAXu16")
            },
            Opcode.MVE_VMAXu32 => {
                Str("MVE_VMAXu32")
            },
            Opcode.MVE_VMAXu8 => {
                Str("MVE_VMAXu8")
            },
            Opcode.MVE_VMINAVs16 => {
                Str("MVE_VMINAVs16")
            },
            Opcode.MVE_VMINAVs32 => {
                Str("MVE_VMINAVs32")
            },
            Opcode.MVE_VMINAVs8 => {
                Str("MVE_VMINAVs8")
            },
            Opcode.MVE_VMINAs16 => {
                Str("MVE_VMINAs16")
            },
            Opcode.MVE_VMINAs32 => {
                Str("MVE_VMINAs32")
            },
            Opcode.MVE_VMINAs8 => {
                Str("MVE_VMINAs8")
            },
            Opcode.MVE_VMINNMAVf16 => {
                Str("MVE_VMINNMAVf16")
            },
            Opcode.MVE_VMINNMAVf32 => {
                Str("MVE_VMINNMAVf32")
            },
            Opcode.MVE_VMINNMAf16 => {
                Str("MVE_VMINNMAf16")
            },
            Opcode.MVE_VMINNMAf32 => {
                Str("MVE_VMINNMAf32")
            },
            Opcode.MVE_VMINNMVf16 => {
                Str("MVE_VMINNMVf16")
            },
            Opcode.MVE_VMINNMVf32 => {
                Str("MVE_VMINNMVf32")
            },
            Opcode.MVE_VMINNMf16 => {
                Str("MVE_VMINNMf16")
            },
            Opcode.MVE_VMINNMf32 => {
                Str("MVE_VMINNMf32")
            },
            Opcode.MVE_VMINVs16 => {
                Str("MVE_VMINVs16")
            },
            Opcode.MVE_VMINVs32 => {
                Str("MVE_VMINVs32")
            },
            Opcode.MVE_VMINVs8 => {
                Str("MVE_VMINVs8")
            },
            Opcode.MVE_VMINVu16 => {
                Str("MVE_VMINVu16")
            },
            Opcode.MVE_VMINVu32 => {
                Str("MVE_VMINVu32")
            },
            Opcode.MVE_VMINVu8 => {
                Str("MVE_VMINVu8")
            },
            Opcode.MVE_VMINs16 => {
                Str("MVE_VMINs16")
            },
            Opcode.MVE_VMINs32 => {
                Str("MVE_VMINs32")
            },
            Opcode.MVE_VMINs8 => {
                Str("MVE_VMINs8")
            },
            Opcode.MVE_VMINu16 => {
                Str("MVE_VMINu16")
            },
            Opcode.MVE_VMINu32 => {
                Str("MVE_VMINu32")
            },
            _ => {
                self.name_page10()
            },
        }
    };
    func name_page10(self):Str {
        match self do {
            Opcode.MVE_VMINu8 => {
                Str("MVE_VMINu8")
            },
            Opcode.MVE_VMLADAVas16 => {
                Str("MVE_VMLADAVas16")
            },
            Opcode.MVE_VMLADAVas32 => {
                Str("MVE_VMLADAVas32")
            },
            Opcode.MVE_VMLADAVas8 => {
                Str("MVE_VMLADAVas8")
            },
            Opcode.MVE_VMLADAVau16 => {
                Str("MVE_VMLADAVau16")
            },
            Opcode.MVE_VMLADAVau32 => {
                Str("MVE_VMLADAVau32")
            },
            Opcode.MVE_VMLADAVau8 => {
                Str("MVE_VMLADAVau8")
            },
            Opcode.MVE_VMLADAVaxs16 => {
                Str("MVE_VMLADAVaxs16")
            },
            Opcode.MVE_VMLADAVaxs32 => {
                Str("MVE_VMLADAVaxs32")
            },
            Opcode.MVE_VMLADAVaxs8 => {
                Str("MVE_VMLADAVaxs8")
            },
            Opcode.MVE_VMLADAVs16 => {
                Str("MVE_VMLADAVs16")
            },
            Opcode.MVE_VMLADAVs32 => {
                Str("MVE_VMLADAVs32")
            },
            Opcode.MVE_VMLADAVs8 => {
                Str("MVE_VMLADAVs8")
            },
            Opcode.MVE_VMLADAVu16 => {
                Str("MVE_VMLADAVu16")
            },
            Opcode.MVE_VMLADAVu32 => {
                Str("MVE_VMLADAVu32")
            },
            Opcode.MVE_VMLADAVu8 => {
                Str("MVE_VMLADAVu8")
            },
            Opcode.MVE_VMLADAVxs16 => {
                Str("MVE_VMLADAVxs16")
            },
            Opcode.MVE_VMLADAVxs32 => {
                Str("MVE_VMLADAVxs32")
            },
            Opcode.MVE_VMLADAVxs8 => {
                Str("MVE_VMLADAVxs8")
            },
            Opcode.MVE_VMLALDAVas16 => {
                Str("MVE_VMLALDAVas16")
            },
            Opcode.MVE_VMLALDAVas32 => {
                Str("MVE_VMLALDAVas32")
            },
            Opcode.MVE_VMLALDAVau16 => {
                Str("MVE_VMLALDAVau16")
            },
            Opcode.MVE_VMLALDAVau32 => {
                Str("MVE_VMLALDAVau32")
            },
            Opcode.MVE_VMLALDAVaxs16 => {
                Str("MVE_VMLALDAVaxs16")
            },
            Opcode.MVE_VMLALDAVaxs32 => {
                Str("MVE_VMLALDAVaxs32")
            },
            Opcode.MVE_VMLALDAVs16 => {
                Str("MVE_VMLALDAVs16")
            },
            Opcode.MVE_VMLALDAVs32 => {
                Str("MVE_VMLALDAVs32")
            },
            Opcode.MVE_VMLALDAVu16 => {
                Str("MVE_VMLALDAVu16")
            },
            Opcode.MVE_VMLALDAVu32 => {
                Str("MVE_VMLALDAVu32")
            },
            Opcode.MVE_VMLALDAVxs16 => {
                Str("MVE_VMLALDAVxs16")
            },
            Opcode.MVE_VMLALDAVxs32 => {
                Str("MVE_VMLALDAVxs32")
            },
            Opcode.MVE_VMLAS_qr_i16 => {
                Str("MVE_VMLAS_qr_i16")
            },
            Opcode.MVE_VMLAS_qr_i32 => {
                Str("MVE_VMLAS_qr_i32")
            },
            Opcode.MVE_VMLAS_qr_i8 => {
                Str("MVE_VMLAS_qr_i8")
            },
            Opcode.MVE_VMLA_qr_i16 => {
                Str("MVE_VMLA_qr_i16")
            },
            Opcode.MVE_VMLA_qr_i32 => {
                Str("MVE_VMLA_qr_i32")
            },
            Opcode.MVE_VMLA_qr_i8 => {
                Str("MVE_VMLA_qr_i8")
            },
            Opcode.MVE_VMLSDAVas16 => {
                Str("MVE_VMLSDAVas16")
            },
            Opcode.MVE_VMLSDAVas32 => {
                Str("MVE_VMLSDAVas32")
            },
            Opcode.MVE_VMLSDAVas8 => {
                Str("MVE_VMLSDAVas8")
            },
            Opcode.MVE_VMLSDAVaxs16 => {
                Str("MVE_VMLSDAVaxs16")
            },
            Opcode.MVE_VMLSDAVaxs32 => {
                Str("MVE_VMLSDAVaxs32")
            },
            Opcode.MVE_VMLSDAVaxs8 => {
                Str("MVE_VMLSDAVaxs8")
            },
            Opcode.MVE_VMLSDAVs16 => {
                Str("MVE_VMLSDAVs16")
            },
            Opcode.MVE_VMLSDAVs32 => {
                Str("MVE_VMLSDAVs32")
            },
            Opcode.MVE_VMLSDAVs8 => {
                Str("MVE_VMLSDAVs8")
            },
            Opcode.MVE_VMLSDAVxs16 => {
                Str("MVE_VMLSDAVxs16")
            },
            Opcode.MVE_VMLSDAVxs32 => {
                Str("MVE_VMLSDAVxs32")
            },
            Opcode.MVE_VMLSDAVxs8 => {
                Str("MVE_VMLSDAVxs8")
            },
            Opcode.MVE_VMLSLDAVas16 => {
                Str("MVE_VMLSLDAVas16")
            },
            Opcode.MVE_VMLSLDAVas32 => {
                Str("MVE_VMLSLDAVas32")
            },
            Opcode.MVE_VMLSLDAVaxs16 => {
                Str("MVE_VMLSLDAVaxs16")
            },
            Opcode.MVE_VMLSLDAVaxs32 => {
                Str("MVE_VMLSLDAVaxs32")
            },
            Opcode.MVE_VMLSLDAVs16 => {
                Str("MVE_VMLSLDAVs16")
            },
            Opcode.MVE_VMLSLDAVs32 => {
                Str("MVE_VMLSLDAVs32")
            },
            Opcode.MVE_VMLSLDAVxs16 => {
                Str("MVE_VMLSLDAVxs16")
            },
            Opcode.MVE_VMLSLDAVxs32 => {
                Str("MVE_VMLSLDAVxs32")
            },
            Opcode.MVE_VMOVLs16bh => {
                Str("MVE_VMOVLs16bh")
            },
            Opcode.MVE_VMOVLs16th => {
                Str("MVE_VMOVLs16th")
            },
            Opcode.MVE_VMOVLs8bh => {
                Str("MVE_VMOVLs8bh")
            },
            Opcode.MVE_VMOVLs8th => {
                Str("MVE_VMOVLs8th")
            },
            Opcode.MVE_VMOVLu16bh => {
                Str("MVE_VMOVLu16bh")
            },
            Opcode.MVE_VMOVLu16th => {
                Str("MVE_VMOVLu16th")
            },
            Opcode.MVE_VMOVLu8bh => {
                Str("MVE_VMOVLu8bh")
            },
            Opcode.MVE_VMOVLu8th => {
                Str("MVE_VMOVLu8th")
            },
            Opcode.MVE_VMOVNi16bh => {
                Str("MVE_VMOVNi16bh")
            },
            Opcode.MVE_VMOVNi16th => {
                Str("MVE_VMOVNi16th")
            },
            Opcode.MVE_VMOVNi32bh => {
                Str("MVE_VMOVNi32bh")
            },
            Opcode.MVE_VMOVNi32th => {
                Str("MVE_VMOVNi32th")
            },
            Opcode.MVE_VMOV_from_lane_32 => {
                Str("MVE_VMOV_from_lane_32")
            },
            Opcode.MVE_VMOV_from_lane_s16 => {
                Str("MVE_VMOV_from_lane_s16")
            },
            Opcode.MVE_VMOV_from_lane_s8 => {
                Str("MVE_VMOV_from_lane_s8")
            },
            Opcode.MVE_VMOV_from_lane_u16 => {
                Str("MVE_VMOV_from_lane_u16")
            },
            Opcode.MVE_VMOV_from_lane_u8 => {
                Str("MVE_VMOV_from_lane_u8")
            },
            Opcode.MVE_VMOV_q_rr => {
                Str("MVE_VMOV_q_rr")
            },
            Opcode.MVE_VMOV_rr_q => {
                Str("MVE_VMOV_rr_q")
            },
            Opcode.MVE_VMOV_to_lane_16 => {
                Str("MVE_VMOV_to_lane_16")
            },
            Opcode.MVE_VMOV_to_lane_32 => {
                Str("MVE_VMOV_to_lane_32")
            },
            Opcode.MVE_VMOV_to_lane_8 => {
                Str("MVE_VMOV_to_lane_8")
            },
            Opcode.MVE_VMOVimmf32 => {
                Str("MVE_VMOVimmf32")
            },
            Opcode.MVE_VMOVimmi16 => {
                Str("MVE_VMOVimmi16")
            },
            Opcode.MVE_VMOVimmi32 => {
                Str("MVE_VMOVimmi32")
            },
            Opcode.MVE_VMOVimmi64 => {
                Str("MVE_VMOVimmi64")
            },
            Opcode.MVE_VMOVimmi8 => {
                Str("MVE_VMOVimmi8")
            },
            Opcode.MVE_VMULHs16 => {
                Str("MVE_VMULHs16")
            },
            Opcode.MVE_VMULHs32 => {
                Str("MVE_VMULHs32")
            },
            Opcode.MVE_VMULHs8 => {
                Str("MVE_VMULHs8")
            },
            Opcode.MVE_VMULHu16 => {
                Str("MVE_VMULHu16")
            },
            Opcode.MVE_VMULHu32 => {
                Str("MVE_VMULHu32")
            },
            Opcode.MVE_VMULHu8 => {
                Str("MVE_VMULHu8")
            },
            Opcode.MVE_VMULLBp16 => {
                Str("MVE_VMULLBp16")
            },
            Opcode.MVE_VMULLBp8 => {
                Str("MVE_VMULLBp8")
            },
            Opcode.MVE_VMULLBs16 => {
                Str("MVE_VMULLBs16")
            },
            Opcode.MVE_VMULLBs32 => {
                Str("MVE_VMULLBs32")
            },
            Opcode.MVE_VMULLBs8 => {
                Str("MVE_VMULLBs8")
            },
            Opcode.MVE_VMULLBu16 => {
                Str("MVE_VMULLBu16")
            },
            Opcode.MVE_VMULLBu32 => {
                Str("MVE_VMULLBu32")
            },
            Opcode.MVE_VMULLBu8 => {
                Str("MVE_VMULLBu8")
            },
            Opcode.MVE_VMULLTp16 => {
                Str("MVE_VMULLTp16")
            },
            Opcode.MVE_VMULLTp8 => {
                Str("MVE_VMULLTp8")
            },
            Opcode.MVE_VMULLTs16 => {
                Str("MVE_VMULLTs16")
            },
            Opcode.MVE_VMULLTs32 => {
                Str("MVE_VMULLTs32")
            },
            Opcode.MVE_VMULLTs8 => {
                Str("MVE_VMULLTs8")
            },
            Opcode.MVE_VMULLTu16 => {
                Str("MVE_VMULLTu16")
            },
            Opcode.MVE_VMULLTu32 => {
                Str("MVE_VMULLTu32")
            },
            Opcode.MVE_VMULLTu8 => {
                Str("MVE_VMULLTu8")
            },
            Opcode.MVE_VMUL_qr_f16 => {
                Str("MVE_VMUL_qr_f16")
            },
            Opcode.MVE_VMUL_qr_f32 => {
                Str("MVE_VMUL_qr_f32")
            },
            Opcode.MVE_VMUL_qr_i16 => {
                Str("MVE_VMUL_qr_i16")
            },
            Opcode.MVE_VMUL_qr_i32 => {
                Str("MVE_VMUL_qr_i32")
            },
            Opcode.MVE_VMUL_qr_i8 => {
                Str("MVE_VMUL_qr_i8")
            },
            Opcode.MVE_VMULf16 => {
                Str("MVE_VMULf16")
            },
            Opcode.MVE_VMULf32 => {
                Str("MVE_VMULf32")
            },
            Opcode.MVE_VMULi16 => {
                Str("MVE_VMULi16")
            },
            Opcode.MVE_VMULi32 => {
                Str("MVE_VMULi32")
            },
            Opcode.MVE_VMULi8 => {
                Str("MVE_VMULi8")
            },
            Opcode.MVE_VMVN => {
                Str("MVE_VMVN")
            },
            Opcode.MVE_VMVNimmi16 => {
                Str("MVE_VMVNimmi16")
            },
            Opcode.MVE_VMVNimmi32 => {
                Str("MVE_VMVNimmi32")
            },
            Opcode.MVE_VNEGf16 => {
                Str("MVE_VNEGf16")
            },
            Opcode.MVE_VNEGf32 => {
                Str("MVE_VNEGf32")
            },
            Opcode.MVE_VNEGs16 => {
                Str("MVE_VNEGs16")
            },
            Opcode.MVE_VNEGs32 => {
                Str("MVE_VNEGs32")
            },
            Opcode.MVE_VNEGs8 => {
                Str("MVE_VNEGs8")
            },
            Opcode.MVE_VORN => {
                Str("MVE_VORN")
            },
            Opcode.MVE_VORR => {
                Str("MVE_VORR")
            },
            Opcode.MVE_VORRimmi16 => {
                Str("MVE_VORRimmi16")
            },
            Opcode.MVE_VORRimmi32 => {
                Str("MVE_VORRimmi32")
            },
            _ => {
                self.name_page11()
            },
        }
    };
    func name_page11(self):Str {
        match self do {
            Opcode.MVE_VPNOT => {
                Str("MVE_VPNOT")
            },
            Opcode.MVE_VPSEL => {
                Str("MVE_VPSEL")
            },
            Opcode.MVE_VPST => {
                Str("MVE_VPST")
            },
            Opcode.MVE_VPTv16i8 => {
                Str("MVE_VPTv16i8")
            },
            Opcode.MVE_VPTv16i8r => {
                Str("MVE_VPTv16i8r")
            },
            Opcode.MVE_VPTv16s8 => {
                Str("MVE_VPTv16s8")
            },
            Opcode.MVE_VPTv16s8r => {
                Str("MVE_VPTv16s8r")
            },
            Opcode.MVE_VPTv16u8 => {
                Str("MVE_VPTv16u8")
            },
            Opcode.MVE_VPTv16u8r => {
                Str("MVE_VPTv16u8r")
            },
            Opcode.MVE_VPTv4f32 => {
                Str("MVE_VPTv4f32")
            },
            Opcode.MVE_VPTv4f32r => {
                Str("MVE_VPTv4f32r")
            },
            Opcode.MVE_VPTv4i32 => {
                Str("MVE_VPTv4i32")
            },
            Opcode.MVE_VPTv4i32r => {
                Str("MVE_VPTv4i32r")
            },
            Opcode.MVE_VPTv4s32 => {
                Str("MVE_VPTv4s32")
            },
            Opcode.MVE_VPTv4s32r => {
                Str("MVE_VPTv4s32r")
            },
            Opcode.MVE_VPTv4u32 => {
                Str("MVE_VPTv4u32")
            },
            Opcode.MVE_VPTv4u32r => {
                Str("MVE_VPTv4u32r")
            },
            Opcode.MVE_VPTv8f16 => {
                Str("MVE_VPTv8f16")
            },
            Opcode.MVE_VPTv8f16r => {
                Str("MVE_VPTv8f16r")
            },
            Opcode.MVE_VPTv8i16 => {
                Str("MVE_VPTv8i16")
            },
            Opcode.MVE_VPTv8i16r => {
                Str("MVE_VPTv8i16r")
            },
            Opcode.MVE_VPTv8s16 => {
                Str("MVE_VPTv8s16")
            },
            Opcode.MVE_VPTv8s16r => {
                Str("MVE_VPTv8s16r")
            },
            Opcode.MVE_VPTv8u16 => {
                Str("MVE_VPTv8u16")
            },
            Opcode.MVE_VPTv8u16r => {
                Str("MVE_VPTv8u16r")
            },
            Opcode.MVE_VQABSs16 => {
                Str("MVE_VQABSs16")
            },
            Opcode.MVE_VQABSs32 => {
                Str("MVE_VQABSs32")
            },
            Opcode.MVE_VQABSs8 => {
                Str("MVE_VQABSs8")
            },
            Opcode.MVE_VQADD_qr_s16 => {
                Str("MVE_VQADD_qr_s16")
            },
            Opcode.MVE_VQADD_qr_s32 => {
                Str("MVE_VQADD_qr_s32")
            },
            Opcode.MVE_VQADD_qr_s8 => {
                Str("MVE_VQADD_qr_s8")
            },
            Opcode.MVE_VQADD_qr_u16 => {
                Str("MVE_VQADD_qr_u16")
            },
            Opcode.MVE_VQADD_qr_u32 => {
                Str("MVE_VQADD_qr_u32")
            },
            Opcode.MVE_VQADD_qr_u8 => {
                Str("MVE_VQADD_qr_u8")
            },
            Opcode.MVE_VQADDs16 => {
                Str("MVE_VQADDs16")
            },
            Opcode.MVE_VQADDs32 => {
                Str("MVE_VQADDs32")
            },
            Opcode.MVE_VQADDs8 => {
                Str("MVE_VQADDs8")
            },
            Opcode.MVE_VQADDu16 => {
                Str("MVE_VQADDu16")
            },
            Opcode.MVE_VQADDu32 => {
                Str("MVE_VQADDu32")
            },
            Opcode.MVE_VQADDu8 => {
                Str("MVE_VQADDu8")
            },
            Opcode.MVE_VQDMLADHXs16 => {
                Str("MVE_VQDMLADHXs16")
            },
            Opcode.MVE_VQDMLADHXs32 => {
                Str("MVE_VQDMLADHXs32")
            },
            Opcode.MVE_VQDMLADHXs8 => {
                Str("MVE_VQDMLADHXs8")
            },
            Opcode.MVE_VQDMLADHs16 => {
                Str("MVE_VQDMLADHs16")
            },
            Opcode.MVE_VQDMLADHs32 => {
                Str("MVE_VQDMLADHs32")
            },
            Opcode.MVE_VQDMLADHs8 => {
                Str("MVE_VQDMLADHs8")
            },
            Opcode.MVE_VQDMLAH_qrs16 => {
                Str("MVE_VQDMLAH_qrs16")
            },
            Opcode.MVE_VQDMLAH_qrs32 => {
                Str("MVE_VQDMLAH_qrs32")
            },
            Opcode.MVE_VQDMLAH_qrs8 => {
                Str("MVE_VQDMLAH_qrs8")
            },
            Opcode.MVE_VQDMLASH_qrs16 => {
                Str("MVE_VQDMLASH_qrs16")
            },
            Opcode.MVE_VQDMLASH_qrs32 => {
                Str("MVE_VQDMLASH_qrs32")
            },
            Opcode.MVE_VQDMLASH_qrs8 => {
                Str("MVE_VQDMLASH_qrs8")
            },
            Opcode.MVE_VQDMLSDHXs16 => {
                Str("MVE_VQDMLSDHXs16")
            },
            Opcode.MVE_VQDMLSDHXs32 => {
                Str("MVE_VQDMLSDHXs32")
            },
            Opcode.MVE_VQDMLSDHXs8 => {
                Str("MVE_VQDMLSDHXs8")
            },
            Opcode.MVE_VQDMLSDHs16 => {
                Str("MVE_VQDMLSDHs16")
            },
            Opcode.MVE_VQDMLSDHs32 => {
                Str("MVE_VQDMLSDHs32")
            },
            Opcode.MVE_VQDMLSDHs8 => {
                Str("MVE_VQDMLSDHs8")
            },
            Opcode.MVE_VQDMULH_qr_s16 => {
                Str("MVE_VQDMULH_qr_s16")
            },
            Opcode.MVE_VQDMULH_qr_s32 => {
                Str("MVE_VQDMULH_qr_s32")
            },
            Opcode.MVE_VQDMULH_qr_s8 => {
                Str("MVE_VQDMULH_qr_s8")
            },
            Opcode.MVE_VQDMULHi16 => {
                Str("MVE_VQDMULHi16")
            },
            Opcode.MVE_VQDMULHi32 => {
                Str("MVE_VQDMULHi32")
            },
            Opcode.MVE_VQDMULHi8 => {
                Str("MVE_VQDMULHi8")
            },
            Opcode.MVE_VQDMULL_qr_s16bh => {
                Str("MVE_VQDMULL_qr_s16bh")
            },
            Opcode.MVE_VQDMULL_qr_s16th => {
                Str("MVE_VQDMULL_qr_s16th")
            },
            Opcode.MVE_VQDMULL_qr_s32bh => {
                Str("MVE_VQDMULL_qr_s32bh")
            },
            Opcode.MVE_VQDMULL_qr_s32th => {
                Str("MVE_VQDMULL_qr_s32th")
            },
            Opcode.MVE_VQDMULLs16bh => {
                Str("MVE_VQDMULLs16bh")
            },
            Opcode.MVE_VQDMULLs16th => {
                Str("MVE_VQDMULLs16th")
            },
            Opcode.MVE_VQDMULLs32bh => {
                Str("MVE_VQDMULLs32bh")
            },
            Opcode.MVE_VQDMULLs32th => {
                Str("MVE_VQDMULLs32th")
            },
            Opcode.MVE_VQMOVNs16bh => {
                Str("MVE_VQMOVNs16bh")
            },
            Opcode.MVE_VQMOVNs16th => {
                Str("MVE_VQMOVNs16th")
            },
            Opcode.MVE_VQMOVNs32bh => {
                Str("MVE_VQMOVNs32bh")
            },
            Opcode.MVE_VQMOVNs32th => {
                Str("MVE_VQMOVNs32th")
            },
            Opcode.MVE_VQMOVNu16bh => {
                Str("MVE_VQMOVNu16bh")
            },
            Opcode.MVE_VQMOVNu16th => {
                Str("MVE_VQMOVNu16th")
            },
            Opcode.MVE_VQMOVNu32bh => {
                Str("MVE_VQMOVNu32bh")
            },
            Opcode.MVE_VQMOVNu32th => {
                Str("MVE_VQMOVNu32th")
            },
            Opcode.MVE_VQMOVUNs16bh => {
                Str("MVE_VQMOVUNs16bh")
            },
            Opcode.MVE_VQMOVUNs16th => {
                Str("MVE_VQMOVUNs16th")
            },
            Opcode.MVE_VQMOVUNs32bh => {
                Str("MVE_VQMOVUNs32bh")
            },
            Opcode.MVE_VQMOVUNs32th => {
                Str("MVE_VQMOVUNs32th")
            },
            Opcode.MVE_VQNEGs16 => {
                Str("MVE_VQNEGs16")
            },
            Opcode.MVE_VQNEGs32 => {
                Str("MVE_VQNEGs32")
            },
            Opcode.MVE_VQNEGs8 => {
                Str("MVE_VQNEGs8")
            },
            Opcode.MVE_VQRDMLADHXs16 => {
                Str("MVE_VQRDMLADHXs16")
            },
            Opcode.MVE_VQRDMLADHXs32 => {
                Str("MVE_VQRDMLADHXs32")
            },
            Opcode.MVE_VQRDMLADHXs8 => {
                Str("MVE_VQRDMLADHXs8")
            },
            Opcode.MVE_VQRDMLADHs16 => {
                Str("MVE_VQRDMLADHs16")
            },
            Opcode.MVE_VQRDMLADHs32 => {
                Str("MVE_VQRDMLADHs32")
            },
            Opcode.MVE_VQRDMLADHs8 => {
                Str("MVE_VQRDMLADHs8")
            },
            Opcode.MVE_VQRDMLAH_qrs16 => {
                Str("MVE_VQRDMLAH_qrs16")
            },
            Opcode.MVE_VQRDMLAH_qrs32 => {
                Str("MVE_VQRDMLAH_qrs32")
            },
            Opcode.MVE_VQRDMLAH_qrs8 => {
                Str("MVE_VQRDMLAH_qrs8")
            },
            Opcode.MVE_VQRDMLASH_qrs16 => {
                Str("MVE_VQRDMLASH_qrs16")
            },
            Opcode.MVE_VQRDMLASH_qrs32 => {
                Str("MVE_VQRDMLASH_qrs32")
            },
            Opcode.MVE_VQRDMLASH_qrs8 => {
                Str("MVE_VQRDMLASH_qrs8")
            },
            Opcode.MVE_VQRDMLSDHXs16 => {
                Str("MVE_VQRDMLSDHXs16")
            },
            Opcode.MVE_VQRDMLSDHXs32 => {
                Str("MVE_VQRDMLSDHXs32")
            },
            Opcode.MVE_VQRDMLSDHXs8 => {
                Str("MVE_VQRDMLSDHXs8")
            },
            Opcode.MVE_VQRDMLSDHs16 => {
                Str("MVE_VQRDMLSDHs16")
            },
            Opcode.MVE_VQRDMLSDHs32 => {
                Str("MVE_VQRDMLSDHs32")
            },
            Opcode.MVE_VQRDMLSDHs8 => {
                Str("MVE_VQRDMLSDHs8")
            },
            Opcode.MVE_VQRDMULH_qr_s16 => {
                Str("MVE_VQRDMULH_qr_s16")
            },
            Opcode.MVE_VQRDMULH_qr_s32 => {
                Str("MVE_VQRDMULH_qr_s32")
            },
            Opcode.MVE_VQRDMULH_qr_s8 => {
                Str("MVE_VQRDMULH_qr_s8")
            },
            Opcode.MVE_VQRDMULHi16 => {
                Str("MVE_VQRDMULHi16")
            },
            Opcode.MVE_VQRDMULHi32 => {
                Str("MVE_VQRDMULHi32")
            },
            Opcode.MVE_VQRDMULHi8 => {
                Str("MVE_VQRDMULHi8")
            },
            Opcode.MVE_VQRSHL_by_vecs16 => {
                Str("MVE_VQRSHL_by_vecs16")
            },
            Opcode.MVE_VQRSHL_by_vecs32 => {
                Str("MVE_VQRSHL_by_vecs32")
            },
            Opcode.MVE_VQRSHL_by_vecs8 => {
                Str("MVE_VQRSHL_by_vecs8")
            },
            Opcode.MVE_VQRSHL_by_vecu16 => {
                Str("MVE_VQRSHL_by_vecu16")
            },
            Opcode.MVE_VQRSHL_by_vecu32 => {
                Str("MVE_VQRSHL_by_vecu32")
            },
            Opcode.MVE_VQRSHL_by_vecu8 => {
                Str("MVE_VQRSHL_by_vecu8")
            },
            Opcode.MVE_VQRSHL_qrs16 => {
                Str("MVE_VQRSHL_qrs16")
            },
            Opcode.MVE_VQRSHL_qrs32 => {
                Str("MVE_VQRSHL_qrs32")
            },
            Opcode.MVE_VQRSHL_qrs8 => {
                Str("MVE_VQRSHL_qrs8")
            },
            Opcode.MVE_VQRSHL_qru16 => {
                Str("MVE_VQRSHL_qru16")
            },
            Opcode.MVE_VQRSHL_qru32 => {
                Str("MVE_VQRSHL_qru32")
            },
            Opcode.MVE_VQRSHL_qru8 => {
                Str("MVE_VQRSHL_qru8")
            },
            Opcode.MVE_VQRSHRNbhs16 => {
                Str("MVE_VQRSHRNbhs16")
            },
            Opcode.MVE_VQRSHRNbhs32 => {
                Str("MVE_VQRSHRNbhs32")
            },
            Opcode.MVE_VQRSHRNbhu16 => {
                Str("MVE_VQRSHRNbhu16")
            },
            Opcode.MVE_VQRSHRNbhu32 => {
                Str("MVE_VQRSHRNbhu32")
            },
            Opcode.MVE_VQRSHRNths16 => {
                Str("MVE_VQRSHRNths16")
            },
            _ => {
                self.name_page12()
            },
        }
    };
    func name_page12(self):Str {
        match self do {
            Opcode.MVE_VQRSHRNths32 => {
                Str("MVE_VQRSHRNths32")
            },
            Opcode.MVE_VQRSHRNthu16 => {
                Str("MVE_VQRSHRNthu16")
            },
            Opcode.MVE_VQRSHRNthu32 => {
                Str("MVE_VQRSHRNthu32")
            },
            Opcode.MVE_VQRSHRUNs16bh => {
                Str("MVE_VQRSHRUNs16bh")
            },
            Opcode.MVE_VQRSHRUNs16th => {
                Str("MVE_VQRSHRUNs16th")
            },
            Opcode.MVE_VQRSHRUNs32bh => {
                Str("MVE_VQRSHRUNs32bh")
            },
            Opcode.MVE_VQRSHRUNs32th => {
                Str("MVE_VQRSHRUNs32th")
            },
            Opcode.MVE_VQSHLU_imms16 => {
                Str("MVE_VQSHLU_imms16")
            },
            Opcode.MVE_VQSHLU_imms32 => {
                Str("MVE_VQSHLU_imms32")
            },
            Opcode.MVE_VQSHLU_imms8 => {
                Str("MVE_VQSHLU_imms8")
            },
            Opcode.MVE_VQSHL_by_vecs16 => {
                Str("MVE_VQSHL_by_vecs16")
            },
            Opcode.MVE_VQSHL_by_vecs32 => {
                Str("MVE_VQSHL_by_vecs32")
            },
            Opcode.MVE_VQSHL_by_vecs8 => {
                Str("MVE_VQSHL_by_vecs8")
            },
            Opcode.MVE_VQSHL_by_vecu16 => {
                Str("MVE_VQSHL_by_vecu16")
            },
            Opcode.MVE_VQSHL_by_vecu32 => {
                Str("MVE_VQSHL_by_vecu32")
            },
            Opcode.MVE_VQSHL_by_vecu8 => {
                Str("MVE_VQSHL_by_vecu8")
            },
            Opcode.MVE_VQSHL_qrs16 => {
                Str("MVE_VQSHL_qrs16")
            },
            Opcode.MVE_VQSHL_qrs32 => {
                Str("MVE_VQSHL_qrs32")
            },
            Opcode.MVE_VQSHL_qrs8 => {
                Str("MVE_VQSHL_qrs8")
            },
            Opcode.MVE_VQSHL_qru16 => {
                Str("MVE_VQSHL_qru16")
            },
            Opcode.MVE_VQSHL_qru32 => {
                Str("MVE_VQSHL_qru32")
            },
            Opcode.MVE_VQSHL_qru8 => {
                Str("MVE_VQSHL_qru8")
            },
            Opcode.MVE_VQSHLimms16 => {
                Str("MVE_VQSHLimms16")
            },
            Opcode.MVE_VQSHLimms32 => {
                Str("MVE_VQSHLimms32")
            },
            Opcode.MVE_VQSHLimms8 => {
                Str("MVE_VQSHLimms8")
            },
            Opcode.MVE_VQSHLimmu16 => {
                Str("MVE_VQSHLimmu16")
            },
            Opcode.MVE_VQSHLimmu32 => {
                Str("MVE_VQSHLimmu32")
            },
            Opcode.MVE_VQSHLimmu8 => {
                Str("MVE_VQSHLimmu8")
            },
            Opcode.MVE_VQSHRNbhs16 => {
                Str("MVE_VQSHRNbhs16")
            },
            Opcode.MVE_VQSHRNbhs32 => {
                Str("MVE_VQSHRNbhs32")
            },
            Opcode.MVE_VQSHRNbhu16 => {
                Str("MVE_VQSHRNbhu16")
            },
            Opcode.MVE_VQSHRNbhu32 => {
                Str("MVE_VQSHRNbhu32")
            },
            Opcode.MVE_VQSHRNths16 => {
                Str("MVE_VQSHRNths16")
            },
            Opcode.MVE_VQSHRNths32 => {
                Str("MVE_VQSHRNths32")
            },
            Opcode.MVE_VQSHRNthu16 => {
                Str("MVE_VQSHRNthu16")
            },
            Opcode.MVE_VQSHRNthu32 => {
                Str("MVE_VQSHRNthu32")
            },
            Opcode.MVE_VQSHRUNs16bh => {
                Str("MVE_VQSHRUNs16bh")
            },
            Opcode.MVE_VQSHRUNs16th => {
                Str("MVE_VQSHRUNs16th")
            },
            Opcode.MVE_VQSHRUNs32bh => {
                Str("MVE_VQSHRUNs32bh")
            },
            Opcode.MVE_VQSHRUNs32th => {
                Str("MVE_VQSHRUNs32th")
            },
            Opcode.MVE_VQSUB_qr_s16 => {
                Str("MVE_VQSUB_qr_s16")
            },
            Opcode.MVE_VQSUB_qr_s32 => {
                Str("MVE_VQSUB_qr_s32")
            },
            Opcode.MVE_VQSUB_qr_s8 => {
                Str("MVE_VQSUB_qr_s8")
            },
            Opcode.MVE_VQSUB_qr_u16 => {
                Str("MVE_VQSUB_qr_u16")
            },
            Opcode.MVE_VQSUB_qr_u32 => {
                Str("MVE_VQSUB_qr_u32")
            },
            Opcode.MVE_VQSUB_qr_u8 => {
                Str("MVE_VQSUB_qr_u8")
            },
            Opcode.MVE_VQSUBs16 => {
                Str("MVE_VQSUBs16")
            },
            Opcode.MVE_VQSUBs32 => {
                Str("MVE_VQSUBs32")
            },
            Opcode.MVE_VQSUBs8 => {
                Str("MVE_VQSUBs8")
            },
            Opcode.MVE_VQSUBu16 => {
                Str("MVE_VQSUBu16")
            },
            Opcode.MVE_VQSUBu32 => {
                Str("MVE_VQSUBu32")
            },
            Opcode.MVE_VQSUBu8 => {
                Str("MVE_VQSUBu8")
            },
            Opcode.MVE_VREV16_8 => {
                Str("MVE_VREV16_8")
            },
            Opcode.MVE_VREV32_16 => {
                Str("MVE_VREV32_16")
            },
            Opcode.MVE_VREV32_8 => {
                Str("MVE_VREV32_8")
            },
            Opcode.MVE_VREV64_16 => {
                Str("MVE_VREV64_16")
            },
            Opcode.MVE_VREV64_32 => {
                Str("MVE_VREV64_32")
            },
            Opcode.MVE_VREV64_8 => {
                Str("MVE_VREV64_8")
            },
            Opcode.MVE_VRHADDs16 => {
                Str("MVE_VRHADDs16")
            },
            Opcode.MVE_VRHADDs32 => {
                Str("MVE_VRHADDs32")
            },
            Opcode.MVE_VRHADDs8 => {
                Str("MVE_VRHADDs8")
            },
            Opcode.MVE_VRHADDu16 => {
                Str("MVE_VRHADDu16")
            },
            Opcode.MVE_VRHADDu32 => {
                Str("MVE_VRHADDu32")
            },
            Opcode.MVE_VRHADDu8 => {
                Str("MVE_VRHADDu8")
            },
            Opcode.MVE_VRINTf16A => {
                Str("MVE_VRINTf16A")
            },
            Opcode.MVE_VRINTf16M => {
                Str("MVE_VRINTf16M")
            },
            Opcode.MVE_VRINTf16N => {
                Str("MVE_VRINTf16N")
            },
            Opcode.MVE_VRINTf16P => {
                Str("MVE_VRINTf16P")
            },
            Opcode.MVE_VRINTf16X => {
                Str("MVE_VRINTf16X")
            },
            Opcode.MVE_VRINTf16Z => {
                Str("MVE_VRINTf16Z")
            },
            Opcode.MVE_VRINTf32A => {
                Str("MVE_VRINTf32A")
            },
            Opcode.MVE_VRINTf32M => {
                Str("MVE_VRINTf32M")
            },
            Opcode.MVE_VRINTf32N => {
                Str("MVE_VRINTf32N")
            },
            Opcode.MVE_VRINTf32P => {
                Str("MVE_VRINTf32P")
            },
            Opcode.MVE_VRINTf32X => {
                Str("MVE_VRINTf32X")
            },
            Opcode.MVE_VRINTf32Z => {
                Str("MVE_VRINTf32Z")
            },
            Opcode.MVE_VRMLALDAVHas32 => {
                Str("MVE_VRMLALDAVHas32")
            },
            Opcode.MVE_VRMLALDAVHau32 => {
                Str("MVE_VRMLALDAVHau32")
            },
            Opcode.MVE_VRMLALDAVHaxs32 => {
                Str("MVE_VRMLALDAVHaxs32")
            },
            Opcode.MVE_VRMLALDAVHs32 => {
                Str("MVE_VRMLALDAVHs32")
            },
            Opcode.MVE_VRMLALDAVHu32 => {
                Str("MVE_VRMLALDAVHu32")
            },
            Opcode.MVE_VRMLALDAVHxs32 => {
                Str("MVE_VRMLALDAVHxs32")
            },
            Opcode.MVE_VRMLSLDAVHas32 => {
                Str("MVE_VRMLSLDAVHas32")
            },
            Opcode.MVE_VRMLSLDAVHaxs32 => {
                Str("MVE_VRMLSLDAVHaxs32")
            },
            Opcode.MVE_VRMLSLDAVHs32 => {
                Str("MVE_VRMLSLDAVHs32")
            },
            Opcode.MVE_VRMLSLDAVHxs32 => {
                Str("MVE_VRMLSLDAVHxs32")
            },
            Opcode.MVE_VRMULHs16 => {
                Str("MVE_VRMULHs16")
            },
            Opcode.MVE_VRMULHs32 => {
                Str("MVE_VRMULHs32")
            },
            Opcode.MVE_VRMULHs8 => {
                Str("MVE_VRMULHs8")
            },
            Opcode.MVE_VRMULHu16 => {
                Str("MVE_VRMULHu16")
            },
            Opcode.MVE_VRMULHu32 => {
                Str("MVE_VRMULHu32")
            },
            Opcode.MVE_VRMULHu8 => {
                Str("MVE_VRMULHu8")
            },
            Opcode.MVE_VRSHL_by_vecs16 => {
                Str("MVE_VRSHL_by_vecs16")
            },
            Opcode.MVE_VRSHL_by_vecs32 => {
                Str("MVE_VRSHL_by_vecs32")
            },
            Opcode.MVE_VRSHL_by_vecs8 => {
                Str("MVE_VRSHL_by_vecs8")
            },
            Opcode.MVE_VRSHL_by_vecu16 => {
                Str("MVE_VRSHL_by_vecu16")
            },
            Opcode.MVE_VRSHL_by_vecu32 => {
                Str("MVE_VRSHL_by_vecu32")
            },
            Opcode.MVE_VRSHL_by_vecu8 => {
                Str("MVE_VRSHL_by_vecu8")
            },
            Opcode.MVE_VRSHL_qrs16 => {
                Str("MVE_VRSHL_qrs16")
            },
            Opcode.MVE_VRSHL_qrs32 => {
                Str("MVE_VRSHL_qrs32")
            },
            Opcode.MVE_VRSHL_qrs8 => {
                Str("MVE_VRSHL_qrs8")
            },
            Opcode.MVE_VRSHL_qru16 => {
                Str("MVE_VRSHL_qru16")
            },
            Opcode.MVE_VRSHL_qru32 => {
                Str("MVE_VRSHL_qru32")
            },
            Opcode.MVE_VRSHL_qru8 => {
                Str("MVE_VRSHL_qru8")
            },
            Opcode.MVE_VRSHRNi16bh => {
                Str("MVE_VRSHRNi16bh")
            },
            Opcode.MVE_VRSHRNi16th => {
                Str("MVE_VRSHRNi16th")
            },
            Opcode.MVE_VRSHRNi32bh => {
                Str("MVE_VRSHRNi32bh")
            },
            Opcode.MVE_VRSHRNi32th => {
                Str("MVE_VRSHRNi32th")
            },
            Opcode.MVE_VRSHR_imms16 => {
                Str("MVE_VRSHR_imms16")
            },
            Opcode.MVE_VRSHR_imms32 => {
                Str("MVE_VRSHR_imms32")
            },
            Opcode.MVE_VRSHR_imms8 => {
                Str("MVE_VRSHR_imms8")
            },
            Opcode.MVE_VRSHR_immu16 => {
                Str("MVE_VRSHR_immu16")
            },
            Opcode.MVE_VRSHR_immu32 => {
                Str("MVE_VRSHR_immu32")
            },
            Opcode.MVE_VRSHR_immu8 => {
                Str("MVE_VRSHR_immu8")
            },
            Opcode.MVE_VSBC => {
                Str("MVE_VSBC")
            },
            Opcode.MVE_VSBCI => {
                Str("MVE_VSBCI")
            },
            Opcode.MVE_VSHLC => {
                Str("MVE_VSHLC")
            },
            Opcode.MVE_VSHLL_imms16bh => {
                Str("MVE_VSHLL_imms16bh")
            },
            Opcode.MVE_VSHLL_imms16th => {
                Str("MVE_VSHLL_imms16th")
            },
            Opcode.MVE_VSHLL_imms8bh => {
                Str("MVE_VSHLL_imms8bh")
            },
            Opcode.MVE_VSHLL_imms8th => {
                Str("MVE_VSHLL_imms8th")
            },
            Opcode.MVE_VSHLL_immu16bh => {
                Str("MVE_VSHLL_immu16bh")
            },
            Opcode.MVE_VSHLL_immu16th => {
                Str("MVE_VSHLL_immu16th")
            },
            Opcode.MVE_VSHLL_immu8bh => {
                Str("MVE_VSHLL_immu8bh")
            },
            Opcode.MVE_VSHLL_immu8th => {
                Str("MVE_VSHLL_immu8th")
            },
            Opcode.MVE_VSHLL_lws16bh => {
                Str("MVE_VSHLL_lws16bh")
            },
            Opcode.MVE_VSHLL_lws16th => {
                Str("MVE_VSHLL_lws16th")
            },
            Opcode.MVE_VSHLL_lws8bh => {
                Str("MVE_VSHLL_lws8bh")
            },
            _ => {
                self.name_page13()
            },
        }
    };
    func name_page13(self):Str {
        match self do {
            Opcode.MVE_VSHLL_lws8th => {
                Str("MVE_VSHLL_lws8th")
            },
            Opcode.MVE_VSHLL_lwu16bh => {
                Str("MVE_VSHLL_lwu16bh")
            },
            Opcode.MVE_VSHLL_lwu16th => {
                Str("MVE_VSHLL_lwu16th")
            },
            Opcode.MVE_VSHLL_lwu8bh => {
                Str("MVE_VSHLL_lwu8bh")
            },
            Opcode.MVE_VSHLL_lwu8th => {
                Str("MVE_VSHLL_lwu8th")
            },
            Opcode.MVE_VSHL_by_vecs16 => {
                Str("MVE_VSHL_by_vecs16")
            },
            Opcode.MVE_VSHL_by_vecs32 => {
                Str("MVE_VSHL_by_vecs32")
            },
            Opcode.MVE_VSHL_by_vecs8 => {
                Str("MVE_VSHL_by_vecs8")
            },
            Opcode.MVE_VSHL_by_vecu16 => {
                Str("MVE_VSHL_by_vecu16")
            },
            Opcode.MVE_VSHL_by_vecu32 => {
                Str("MVE_VSHL_by_vecu32")
            },
            Opcode.MVE_VSHL_by_vecu8 => {
                Str("MVE_VSHL_by_vecu8")
            },
            Opcode.MVE_VSHL_immi16 => {
                Str("MVE_VSHL_immi16")
            },
            Opcode.MVE_VSHL_immi32 => {
                Str("MVE_VSHL_immi32")
            },
            Opcode.MVE_VSHL_immi8 => {
                Str("MVE_VSHL_immi8")
            },
            Opcode.MVE_VSHL_qrs16 => {
                Str("MVE_VSHL_qrs16")
            },
            Opcode.MVE_VSHL_qrs32 => {
                Str("MVE_VSHL_qrs32")
            },
            Opcode.MVE_VSHL_qrs8 => {
                Str("MVE_VSHL_qrs8")
            },
            Opcode.MVE_VSHL_qru16 => {
                Str("MVE_VSHL_qru16")
            },
            Opcode.MVE_VSHL_qru32 => {
                Str("MVE_VSHL_qru32")
            },
            Opcode.MVE_VSHL_qru8 => {
                Str("MVE_VSHL_qru8")
            },
            Opcode.MVE_VSHRNi16bh => {
                Str("MVE_VSHRNi16bh")
            },
            Opcode.MVE_VSHRNi16th => {
                Str("MVE_VSHRNi16th")
            },
            Opcode.MVE_VSHRNi32bh => {
                Str("MVE_VSHRNi32bh")
            },
            Opcode.MVE_VSHRNi32th => {
                Str("MVE_VSHRNi32th")
            },
            Opcode.MVE_VSHR_imms16 => {
                Str("MVE_VSHR_imms16")
            },
            Opcode.MVE_VSHR_imms32 => {
                Str("MVE_VSHR_imms32")
            },
            Opcode.MVE_VSHR_imms8 => {
                Str("MVE_VSHR_imms8")
            },
            Opcode.MVE_VSHR_immu16 => {
                Str("MVE_VSHR_immu16")
            },
            Opcode.MVE_VSHR_immu32 => {
                Str("MVE_VSHR_immu32")
            },
            Opcode.MVE_VSHR_immu8 => {
                Str("MVE_VSHR_immu8")
            },
            Opcode.MVE_VSLIimm16 => {
                Str("MVE_VSLIimm16")
            },
            Opcode.MVE_VSLIimm32 => {
                Str("MVE_VSLIimm32")
            },
            Opcode.MVE_VSLIimm8 => {
                Str("MVE_VSLIimm8")
            },
            Opcode.MVE_VSRIimm16 => {
                Str("MVE_VSRIimm16")
            },
            Opcode.MVE_VSRIimm32 => {
                Str("MVE_VSRIimm32")
            },
            Opcode.MVE_VSRIimm8 => {
                Str("MVE_VSRIimm8")
            },
            Opcode.MVE_VST20_16 => {
                Str("MVE_VST20_16")
            },
            Opcode.MVE_VST20_16_wb => {
                Str("MVE_VST20_16_wb")
            },
            Opcode.MVE_VST20_32 => {
                Str("MVE_VST20_32")
            },
            Opcode.MVE_VST20_32_wb => {
                Str("MVE_VST20_32_wb")
            },
            Opcode.MVE_VST20_8 => {
                Str("MVE_VST20_8")
            },
            Opcode.MVE_VST20_8_wb => {
                Str("MVE_VST20_8_wb")
            },
            Opcode.MVE_VST21_16 => {
                Str("MVE_VST21_16")
            },
            Opcode.MVE_VST21_16_wb => {
                Str("MVE_VST21_16_wb")
            },
            Opcode.MVE_VST21_32 => {
                Str("MVE_VST21_32")
            },
            Opcode.MVE_VST21_32_wb => {
                Str("MVE_VST21_32_wb")
            },
            Opcode.MVE_VST21_8 => {
                Str("MVE_VST21_8")
            },
            Opcode.MVE_VST21_8_wb => {
                Str("MVE_VST21_8_wb")
            },
            Opcode.MVE_VST40_16 => {
                Str("MVE_VST40_16")
            },
            Opcode.MVE_VST40_16_wb => {
                Str("MVE_VST40_16_wb")
            },
            Opcode.MVE_VST40_32 => {
                Str("MVE_VST40_32")
            },
            Opcode.MVE_VST40_32_wb => {
                Str("MVE_VST40_32_wb")
            },
            Opcode.MVE_VST40_8 => {
                Str("MVE_VST40_8")
            },
            Opcode.MVE_VST40_8_wb => {
                Str("MVE_VST40_8_wb")
            },
            Opcode.MVE_VST41_16 => {
                Str("MVE_VST41_16")
            },
            Opcode.MVE_VST41_16_wb => {
                Str("MVE_VST41_16_wb")
            },
            Opcode.MVE_VST41_32 => {
                Str("MVE_VST41_32")
            },
            Opcode.MVE_VST41_32_wb => {
                Str("MVE_VST41_32_wb")
            },
            Opcode.MVE_VST41_8 => {
                Str("MVE_VST41_8")
            },
            Opcode.MVE_VST41_8_wb => {
                Str("MVE_VST41_8_wb")
            },
            Opcode.MVE_VST42_16 => {
                Str("MVE_VST42_16")
            },
            Opcode.MVE_VST42_16_wb => {
                Str("MVE_VST42_16_wb")
            },
            Opcode.MVE_VST42_32 => {
                Str("MVE_VST42_32")
            },
            Opcode.MVE_VST42_32_wb => {
                Str("MVE_VST42_32_wb")
            },
            Opcode.MVE_VST42_8 => {
                Str("MVE_VST42_8")
            },
            Opcode.MVE_VST42_8_wb => {
                Str("MVE_VST42_8_wb")
            },
            Opcode.MVE_VST43_16 => {
                Str("MVE_VST43_16")
            },
            Opcode.MVE_VST43_16_wb => {
                Str("MVE_VST43_16_wb")
            },
            Opcode.MVE_VST43_32 => {
                Str("MVE_VST43_32")
            },
            Opcode.MVE_VST43_32_wb => {
                Str("MVE_VST43_32_wb")
            },
            Opcode.MVE_VST43_8 => {
                Str("MVE_VST43_8")
            },
            Opcode.MVE_VST43_8_wb => {
                Str("MVE_VST43_8_wb")
            },
            Opcode.MVE_VSTRB16 => {
                Str("MVE_VSTRB16")
            },
            Opcode.MVE_VSTRB16_post => {
                Str("MVE_VSTRB16_post")
            },
            Opcode.MVE_VSTRB16_pre => {
                Str("MVE_VSTRB16_pre")
            },
            Opcode.MVE_VSTRB16_rq => {
                Str("MVE_VSTRB16_rq")
            },
            Opcode.MVE_VSTRB32 => {
                Str("MVE_VSTRB32")
            },
            Opcode.MVE_VSTRB32_post => {
                Str("MVE_VSTRB32_post")
            },
            Opcode.MVE_VSTRB32_pre => {
                Str("MVE_VSTRB32_pre")
            },
            Opcode.MVE_VSTRB32_rq => {
                Str("MVE_VSTRB32_rq")
            },
            Opcode.MVE_VSTRB8_rq => {
                Str("MVE_VSTRB8_rq")
            },
            Opcode.MVE_VSTRBU8 => {
                Str("MVE_VSTRBU8")
            },
            Opcode.MVE_VSTRBU8_post => {
                Str("MVE_VSTRBU8_post")
            },
            Opcode.MVE_VSTRBU8_pre => {
                Str("MVE_VSTRBU8_pre")
            },
            Opcode.MVE_VSTRD64_qi => {
                Str("MVE_VSTRD64_qi")
            },
            Opcode.MVE_VSTRD64_qi_pre => {
                Str("MVE_VSTRD64_qi_pre")
            },
            Opcode.MVE_VSTRD64_rq => {
                Str("MVE_VSTRD64_rq")
            },
            Opcode.MVE_VSTRD64_rq_u => {
                Str("MVE_VSTRD64_rq_u")
            },
            Opcode.MVE_VSTRH16_rq => {
                Str("MVE_VSTRH16_rq")
            },
            Opcode.MVE_VSTRH16_rq_u => {
                Str("MVE_VSTRH16_rq_u")
            },
            Opcode.MVE_VSTRH32 => {
                Str("MVE_VSTRH32")
            },
            Opcode.MVE_VSTRH32_post => {
                Str("MVE_VSTRH32_post")
            },
            Opcode.MVE_VSTRH32_pre => {
                Str("MVE_VSTRH32_pre")
            },
            Opcode.MVE_VSTRH32_rq => {
                Str("MVE_VSTRH32_rq")
            },
            Opcode.MVE_VSTRH32_rq_u => {
                Str("MVE_VSTRH32_rq_u")
            },
            Opcode.MVE_VSTRHU16 => {
                Str("MVE_VSTRHU16")
            },
            Opcode.MVE_VSTRHU16_post => {
                Str("MVE_VSTRHU16_post")
            },
            Opcode.MVE_VSTRHU16_pre => {
                Str("MVE_VSTRHU16_pre")
            },
            Opcode.MVE_VSTRW32_qi => {
                Str("MVE_VSTRW32_qi")
            },
            Opcode.MVE_VSTRW32_qi_pre => {
                Str("MVE_VSTRW32_qi_pre")
            },
            Opcode.MVE_VSTRW32_rq => {
                Str("MVE_VSTRW32_rq")
            },
            Opcode.MVE_VSTRW32_rq_u => {
                Str("MVE_VSTRW32_rq_u")
            },
            Opcode.MVE_VSTRWU32 => {
                Str("MVE_VSTRWU32")
            },
            Opcode.MVE_VSTRWU32_post => {
                Str("MVE_VSTRWU32_post")
            },
            Opcode.MVE_VSTRWU32_pre => {
                Str("MVE_VSTRWU32_pre")
            },
            Opcode.MVE_VSUB_qr_f16 => {
                Str("MVE_VSUB_qr_f16")
            },
            Opcode.MVE_VSUB_qr_f32 => {
                Str("MVE_VSUB_qr_f32")
            },
            Opcode.MVE_VSUB_qr_i16 => {
                Str("MVE_VSUB_qr_i16")
            },
            Opcode.MVE_VSUB_qr_i32 => {
                Str("MVE_VSUB_qr_i32")
            },
            Opcode.MVE_VSUB_qr_i8 => {
                Str("MVE_VSUB_qr_i8")
            },
            Opcode.MVE_VSUBf16 => {
                Str("MVE_VSUBf16")
            },
            Opcode.MVE_VSUBf32 => {
                Str("MVE_VSUBf32")
            },
            Opcode.MVE_VSUBi16 => {
                Str("MVE_VSUBi16")
            },
            Opcode.MVE_VSUBi32 => {
                Str("MVE_VSUBi32")
            },
            Opcode.MVE_VSUBi8 => {
                Str("MVE_VSUBi8")
            },
            Opcode.MVE_WLSTP_16 => {
                Str("MVE_WLSTP_16")
            },
            Opcode.MVE_WLSTP_32 => {
                Str("MVE_WLSTP_32")
            },
            Opcode.MVE_WLSTP_64 => {
                Str("MVE_WLSTP_64")
            },
            Opcode.MVE_WLSTP_8 => {
                Str("MVE_WLSTP_8")
            },
            Opcode.MVNi => {
                Str("MVNi")
            },
            Opcode.MVNr => {
                Str("MVNr")
            },
            Opcode.MVNsi => {
                Str("MVNsi")
            },
            Opcode.MVNsr => {
                Str("MVNsr")
            },
            Opcode.NEON_VMAXNMNDf => {
                Str("NEON_VMAXNMNDf")
            },
            Opcode.NEON_VMAXNMNDh => {
                Str("NEON_VMAXNMNDh")
            },
            Opcode.NEON_VMAXNMNQf => {
                Str("NEON_VMAXNMNQf")
            },
            Opcode.NEON_VMAXNMNQh => {
                Str("NEON_VMAXNMNQh")
            },
            Opcode.NEON_VMINNMNDf => {
                Str("NEON_VMINNMNDf")
            },
            _ => {
                self.name_page14()
            },
        }
    };
    func name_page14(self):Str {
        match self do {
            Opcode.NEON_VMINNMNDh => {
                Str("NEON_VMINNMNDh")
            },
            Opcode.NEON_VMINNMNQf => {
                Str("NEON_VMINNMNQf")
            },
            Opcode.NEON_VMINNMNQh => {
                Str("NEON_VMINNMNQh")
            },
            Opcode.ORRri => {
                Str("ORRri")
            },
            Opcode.ORRrr => {
                Str("ORRrr")
            },
            Opcode.ORRrsi => {
                Str("ORRrsi")
            },
            Opcode.ORRrsr => {
                Str("ORRrsr")
            },
            Opcode.PKHBT => {
                Str("PKHBT")
            },
            Opcode.PKHTB => {
                Str("PKHTB")
            },
            Opcode.PLDWi12 => {
                Str("PLDWi12")
            },
            Opcode.PLDWrs => {
                Str("PLDWrs")
            },
            Opcode.PLDi12 => {
                Str("PLDi12")
            },
            Opcode.PLDrs => {
                Str("PLDrs")
            },
            Opcode.PLIi12 => {
                Str("PLIi12")
            },
            Opcode.PLIrs => {
                Str("PLIrs")
            },
            Opcode.QADD => {
                Str("QADD")
            },
            Opcode.QADD16 => {
                Str("QADD16")
            },
            Opcode.QADD8 => {
                Str("QADD8")
            },
            Opcode.QASX => {
                Str("QASX")
            },
            Opcode.QDADD => {
                Str("QDADD")
            },
            Opcode.QDSUB => {
                Str("QDSUB")
            },
            Opcode.QSAX => {
                Str("QSAX")
            },
            Opcode.QSUB => {
                Str("QSUB")
            },
            Opcode.QSUB16 => {
                Str("QSUB16")
            },
            Opcode.QSUB8 => {
                Str("QSUB8")
            },
            Opcode.RBIT => {
                Str("RBIT")
            },
            Opcode.REV => {
                Str("REV")
            },
            Opcode.REV16 => {
                Str("REV16")
            },
            Opcode.REVSH => {
                Str("REVSH")
            },
            Opcode.RFEDA => {
                Str("RFEDA")
            },
            Opcode.RFEDA_UPD => {
                Str("RFEDA_UPD")
            },
            Opcode.RFEDB => {
                Str("RFEDB")
            },
            Opcode.RFEDB_UPD => {
                Str("RFEDB_UPD")
            },
            Opcode.RFEIA => {
                Str("RFEIA")
            },
            Opcode.RFEIA_UPD => {
                Str("RFEIA_UPD")
            },
            Opcode.RFEIB => {
                Str("RFEIB")
            },
            Opcode.RFEIB_UPD => {
                Str("RFEIB_UPD")
            },
            Opcode.RSBri => {
                Str("RSBri")
            },
            Opcode.RSBrr => {
                Str("RSBrr")
            },
            Opcode.RSBrsi => {
                Str("RSBrsi")
            },
            Opcode.RSBrsr => {
                Str("RSBrsr")
            },
            Opcode.RSCri => {
                Str("RSCri")
            },
            Opcode.RSCrr => {
                Str("RSCrr")
            },
            Opcode.RSCrsi => {
                Str("RSCrsi")
            },
            Opcode.RSCrsr => {
                Str("RSCrsr")
            },
            Opcode.SADD16 => {
                Str("SADD16")
            },
            Opcode.SADD8 => {
                Str("SADD8")
            },
            Opcode.SASX => {
                Str("SASX")
            },
            Opcode.SB => {
                Str("SB")
            },
            Opcode.SBCri => {
                Str("SBCri")
            },
            Opcode.SBCrr => {
                Str("SBCrr")
            },
            Opcode.SBCrsi => {
                Str("SBCrsi")
            },
            Opcode.SBCrsr => {
                Str("SBCrsr")
            },
            Opcode.SBFX => {
                Str("SBFX")
            },
            Opcode.SDIV => {
                Str("SDIV")
            },
            Opcode.SEL => {
                Str("SEL")
            },
            Opcode.SETEND => {
                Str("SETEND")
            },
            Opcode.SETPAN => {
                Str("SETPAN")
            },
            Opcode.SHA1C => {
                Str("SHA1C")
            },
            Opcode.SHA1H => {
                Str("SHA1H")
            },
            Opcode.SHA1M => {
                Str("SHA1M")
            },
            Opcode.SHA1P => {
                Str("SHA1P")
            },
            Opcode.SHA1SU0 => {
                Str("SHA1SU0")
            },
            Opcode.SHA1SU1 => {
                Str("SHA1SU1")
            },
            Opcode.SHA256H => {
                Str("SHA256H")
            },
            Opcode.SHA256H2 => {
                Str("SHA256H2")
            },
            Opcode.SHA256SU0 => {
                Str("SHA256SU0")
            },
            Opcode.SHA256SU1 => {
                Str("SHA256SU1")
            },
            Opcode.SHADD16 => {
                Str("SHADD16")
            },
            Opcode.SHADD8 => {
                Str("SHADD8")
            },
            Opcode.SHASX => {
                Str("SHASX")
            },
            Opcode.SHSAX => {
                Str("SHSAX")
            },
            Opcode.SHSUB16 => {
                Str("SHSUB16")
            },
            Opcode.SHSUB8 => {
                Str("SHSUB8")
            },
            Opcode.SMC => {
                Str("SMC")
            },
            Opcode.SMLABB => {
                Str("SMLABB")
            },
            Opcode.SMLABT => {
                Str("SMLABT")
            },
            Opcode.SMLAD => {
                Str("SMLAD")
            },
            Opcode.SMLADX => {
                Str("SMLADX")
            },
            Opcode.SMLAL => {
                Str("SMLAL")
            },
            Opcode.SMLALBB => {
                Str("SMLALBB")
            },
            Opcode.SMLALBT => {
                Str("SMLALBT")
            },
            Opcode.SMLALD => {
                Str("SMLALD")
            },
            Opcode.SMLALDX => {
                Str("SMLALDX")
            },
            Opcode.SMLALTB => {
                Str("SMLALTB")
            },
            Opcode.SMLALTT => {
                Str("SMLALTT")
            },
            Opcode.SMLATB => {
                Str("SMLATB")
            },
            Opcode.SMLATT => {
                Str("SMLATT")
            },
            Opcode.SMLAWB => {
                Str("SMLAWB")
            },
            Opcode.SMLAWT => {
                Str("SMLAWT")
            },
            Opcode.SMLSD => {
                Str("SMLSD")
            },
            Opcode.SMLSDX => {
                Str("SMLSDX")
            },
            Opcode.SMLSLD => {
                Str("SMLSLD")
            },
            Opcode.SMLSLDX => {
                Str("SMLSLDX")
            },
            Opcode.SMMLA => {
                Str("SMMLA")
            },
            Opcode.SMMLAR => {
                Str("SMMLAR")
            },
            Opcode.SMMLS => {
                Str("SMMLS")
            },
            Opcode.SMMLSR => {
                Str("SMMLSR")
            },
            Opcode.SMMUL => {
                Str("SMMUL")
            },
            Opcode.SMMULR => {
                Str("SMMULR")
            },
            Opcode.SMUAD => {
                Str("SMUAD")
            },
            Opcode.SMUADX => {
                Str("SMUADX")
            },
            Opcode.SMULBB => {
                Str("SMULBB")
            },
            Opcode.SMULBT => {
                Str("SMULBT")
            },
            Opcode.SMULL => {
                Str("SMULL")
            },
            Opcode.SMULTB => {
                Str("SMULTB")
            },
            Opcode.SMULTT => {
                Str("SMULTT")
            },
            Opcode.SMULWB => {
                Str("SMULWB")
            },
            Opcode.SMULWT => {
                Str("SMULWT")
            },
            Opcode.SMUSD => {
                Str("SMUSD")
            },
            Opcode.SMUSDX => {
                Str("SMUSDX")
            },
            Opcode.SRSDA => {
                Str("SRSDA")
            },
            Opcode.SRSDA_UPD => {
                Str("SRSDA_UPD")
            },
            Opcode.SRSDB => {
                Str("SRSDB")
            },
            Opcode.SRSDB_UPD => {
                Str("SRSDB_UPD")
            },
            Opcode.SRSIA => {
                Str("SRSIA")
            },
            Opcode.SRSIA_UPD => {
                Str("SRSIA_UPD")
            },
            Opcode.SRSIB => {
                Str("SRSIB")
            },
            Opcode.SRSIB_UPD => {
                Str("SRSIB_UPD")
            },
            Opcode.SSAT => {
                Str("SSAT")
            },
            Opcode.SSAT16 => {
                Str("SSAT16")
            },
            Opcode.SSAX => {
                Str("SSAX")
            },
            Opcode.SSUB16 => {
                Str("SSUB16")
            },
            Opcode.SSUB8 => {
                Str("SSUB8")
            },
            Opcode.STC2L_OFFSET => {
                Str("STC2L_OFFSET")
            },
            Opcode.STC2L_OPTION => {
                Str("STC2L_OPTION")
            },
            Opcode.STC2L_POST => {
                Str("STC2L_POST")
            },
            Opcode.STC2L_PRE => {
                Str("STC2L_PRE")
            },
            _ => {
                self.name_page15()
            },
        }
    };
    func name_page15(self):Str {
        match self do {
            Opcode.STC2_OFFSET => {
                Str("STC2_OFFSET")
            },
            Opcode.STC2_OPTION => {
                Str("STC2_OPTION")
            },
            Opcode.STC2_POST => {
                Str("STC2_POST")
            },
            Opcode.STC2_PRE => {
                Str("STC2_PRE")
            },
            Opcode.STCL_OFFSET => {
                Str("STCL_OFFSET")
            },
            Opcode.STCL_OPTION => {
                Str("STCL_OPTION")
            },
            Opcode.STCL_POST => {
                Str("STCL_POST")
            },
            Opcode.STCL_PRE => {
                Str("STCL_PRE")
            },
            Opcode.STC_OFFSET => {
                Str("STC_OFFSET")
            },
            Opcode.STC_OPTION => {
                Str("STC_OPTION")
            },
            Opcode.STC_POST => {
                Str("STC_POST")
            },
            Opcode.STC_PRE => {
                Str("STC_PRE")
            },
            Opcode.STL => {
                Str("STL")
            },
            Opcode.STLB => {
                Str("STLB")
            },
            Opcode.STLEX => {
                Str("STLEX")
            },
            Opcode.STLEXB => {
                Str("STLEXB")
            },
            Opcode.STLEXD => {
                Str("STLEXD")
            },
            Opcode.STLEXH => {
                Str("STLEXH")
            },
            Opcode.STLH => {
                Str("STLH")
            },
            Opcode.STMDA => {
                Str("STMDA")
            },
            Opcode.STMDA_UPD => {
                Str("STMDA_UPD")
            },
            Opcode.STMDB => {
                Str("STMDB")
            },
            Opcode.STMDB_UPD => {
                Str("STMDB_UPD")
            },
            Opcode.STMIA => {
                Str("STMIA")
            },
            Opcode.STMIA_UPD => {
                Str("STMIA_UPD")
            },
            Opcode.STMIB => {
                Str("STMIB")
            },
            Opcode.STMIB_UPD => {
                Str("STMIB_UPD")
            },
            Opcode.STRBT_POST_IMM => {
                Str("STRBT_POST_IMM")
            },
            Opcode.STRBT_POST_REG => {
                Str("STRBT_POST_REG")
            },
            Opcode.STRB_POST_IMM => {
                Str("STRB_POST_IMM")
            },
            Opcode.STRB_POST_REG => {
                Str("STRB_POST_REG")
            },
            Opcode.STRB_PRE_IMM => {
                Str("STRB_PRE_IMM")
            },
            Opcode.STRB_PRE_REG => {
                Str("STRB_PRE_REG")
            },
            Opcode.STRBi12 => {
                Str("STRBi12")
            },
            Opcode.STRBrs => {
                Str("STRBrs")
            },
            Opcode.STRD => {
                Str("STRD")
            },
            Opcode.STRD_POST => {
                Str("STRD_POST")
            },
            Opcode.STRD_PRE => {
                Str("STRD_PRE")
            },
            Opcode.STREX => {
                Str("STREX")
            },
            Opcode.STREXB => {
                Str("STREXB")
            },
            Opcode.STREXD => {
                Str("STREXD")
            },
            Opcode.STREXH => {
                Str("STREXH")
            },
            Opcode.STRH => {
                Str("STRH")
            },
            Opcode.STRHTi => {
                Str("STRHTi")
            },
            Opcode.STRHTr => {
                Str("STRHTr")
            },
            Opcode.STRH_POST => {
                Str("STRH_POST")
            },
            Opcode.STRH_PRE => {
                Str("STRH_PRE")
            },
            Opcode.STRT_POST_IMM => {
                Str("STRT_POST_IMM")
            },
            Opcode.STRT_POST_REG => {
                Str("STRT_POST_REG")
            },
            Opcode.STR_POST_IMM => {
                Str("STR_POST_IMM")
            },
            Opcode.STR_POST_REG => {
                Str("STR_POST_REG")
            },
            Opcode.STR_PRE_IMM => {
                Str("STR_PRE_IMM")
            },
            Opcode.STR_PRE_REG => {
                Str("STR_PRE_REG")
            },
            Opcode.STRi12 => {
                Str("STRi12")
            },
            Opcode.STRrs => {
                Str("STRrs")
            },
            Opcode.SUBri => {
                Str("SUBri")
            },
            Opcode.SUBrr => {
                Str("SUBrr")
            },
            Opcode.SUBrsi => {
                Str("SUBrsi")
            },
            Opcode.SUBrsr => {
                Str("SUBrsr")
            },
            Opcode.SVC => {
                Str("SVC")
            },
            Opcode.SWP => {
                Str("SWP")
            },
            Opcode.SWPB => {
                Str("SWPB")
            },
            Opcode.SXTAB => {
                Str("SXTAB")
            },
            Opcode.SXTAB16 => {
                Str("SXTAB16")
            },
            Opcode.SXTAH => {
                Str("SXTAH")
            },
            Opcode.SXTB => {
                Str("SXTB")
            },
            Opcode.SXTB16 => {
                Str("SXTB16")
            },
            Opcode.SXTH => {
                Str("SXTH")
            },
            Opcode.TEQri => {
                Str("TEQri")
            },
            Opcode.TEQrr => {
                Str("TEQrr")
            },
            Opcode.TEQrsi => {
                Str("TEQrsi")
            },
            Opcode.TEQrsr => {
                Str("TEQrsr")
            },
            Opcode.TRAP => {
                Str("TRAP")
            },
            Opcode.TRAPNaCl => {
                Str("TRAPNaCl")
            },
            Opcode.TSB => {
                Str("TSB")
            },
            Opcode.TSTri => {
                Str("TSTri")
            },
            Opcode.TSTrr => {
                Str("TSTrr")
            },
            Opcode.TSTrsi => {
                Str("TSTrsi")
            },
            Opcode.TSTrsr => {
                Str("TSTrsr")
            },
            Opcode.UADD16 => {
                Str("UADD16")
            },
            Opcode.UADD8 => {
                Str("UADD8")
            },
            Opcode.UASX => {
                Str("UASX")
            },
            Opcode.UBFX => {
                Str("UBFX")
            },
            Opcode.UDF => {
                Str("UDF")
            },
            Opcode.UDIV => {
                Str("UDIV")
            },
            Opcode.UHADD16 => {
                Str("UHADD16")
            },
            Opcode.UHADD8 => {
                Str("UHADD8")
            },
            Opcode.UHASX => {
                Str("UHASX")
            },
            Opcode.UHSAX => {
                Str("UHSAX")
            },
            Opcode.UHSUB16 => {
                Str("UHSUB16")
            },
            Opcode.UHSUB8 => {
                Str("UHSUB8")
            },
            Opcode.UMAAL => {
                Str("UMAAL")
            },
            Opcode.UMLAL => {
                Str("UMLAL")
            },
            Opcode.UMULL => {
                Str("UMULL")
            },
            Opcode.UQADD16 => {
                Str("UQADD16")
            },
            Opcode.UQADD8 => {
                Str("UQADD8")
            },
            Opcode.UQASX => {
                Str("UQASX")
            },
            Opcode.UQSAX => {
                Str("UQSAX")
            },
            Opcode.UQSUB16 => {
                Str("UQSUB16")
            },
            Opcode.UQSUB8 => {
                Str("UQSUB8")
            },
            Opcode.USAD8 => {
                Str("USAD8")
            },
            Opcode.USADA8 => {
                Str("USADA8")
            },
            Opcode.USAT => {
                Str("USAT")
            },
            Opcode.USAT16 => {
                Str("USAT16")
            },
            Opcode.USAX => {
                Str("USAX")
            },
            Opcode.USUB16 => {
                Str("USUB16")
            },
            Opcode.USUB8 => {
                Str("USUB8")
            },
            Opcode.UXTAB => {
                Str("UXTAB")
            },
            Opcode.UXTAB16 => {
                Str("UXTAB16")
            },
            Opcode.UXTAH => {
                Str("UXTAH")
            },
            Opcode.UXTB => {
                Str("UXTB")
            },
            Opcode.UXTB16 => {
                Str("UXTB16")
            },
            Opcode.UXTH => {
                Str("UXTH")
            },
            Opcode.VABALsv2i64 => {
                Str("VABALsv2i64")
            },
            Opcode.VABALsv4i32 => {
                Str("VABALsv4i32")
            },
            Opcode.VABALsv8i16 => {
                Str("VABALsv8i16")
            },
            Opcode.VABALuv2i64 => {
                Str("VABALuv2i64")
            },
            Opcode.VABALuv4i32 => {
                Str("VABALuv4i32")
            },
            Opcode.VABALuv8i16 => {
                Str("VABALuv8i16")
            },
            Opcode.VABAsv16i8 => {
                Str("VABAsv16i8")
            },
            Opcode.VABAsv2i32 => {
                Str("VABAsv2i32")
            },
            Opcode.VABAsv4i16 => {
                Str("VABAsv4i16")
            },
            Opcode.VABAsv4i32 => {
                Str("VABAsv4i32")
            },
            Opcode.VABAsv8i16 => {
                Str("VABAsv8i16")
            },
            Opcode.VABAsv8i8 => {
                Str("VABAsv8i8")
            },
            Opcode.VABAuv16i8 => {
                Str("VABAuv16i8")
            },
            Opcode.VABAuv2i32 => {
                Str("VABAuv2i32")
            },
            Opcode.VABAuv4i16 => {
                Str("VABAuv4i16")
            },
            _ => {
                self.name_page16()
            },
        }
    };
    func name_page16(self):Str {
        match self do {
            Opcode.VABAuv4i32 => {
                Str("VABAuv4i32")
            },
            Opcode.VABAuv8i16 => {
                Str("VABAuv8i16")
            },
            Opcode.VABAuv8i8 => {
                Str("VABAuv8i8")
            },
            Opcode.VABDLsv2i64 => {
                Str("VABDLsv2i64")
            },
            Opcode.VABDLsv4i32 => {
                Str("VABDLsv4i32")
            },
            Opcode.VABDLsv8i16 => {
                Str("VABDLsv8i16")
            },
            Opcode.VABDLuv2i64 => {
                Str("VABDLuv2i64")
            },
            Opcode.VABDLuv4i32 => {
                Str("VABDLuv4i32")
            },
            Opcode.VABDLuv8i16 => {
                Str("VABDLuv8i16")
            },
            Opcode.VABDfd => {
                Str("VABDfd")
            },
            Opcode.VABDfq => {
                Str("VABDfq")
            },
            Opcode.VABDhd => {
                Str("VABDhd")
            },
            Opcode.VABDhq => {
                Str("VABDhq")
            },
            Opcode.VABDsv16i8 => {
                Str("VABDsv16i8")
            },
            Opcode.VABDsv2i32 => {
                Str("VABDsv2i32")
            },
            Opcode.VABDsv4i16 => {
                Str("VABDsv4i16")
            },
            Opcode.VABDsv4i32 => {
                Str("VABDsv4i32")
            },
            Opcode.VABDsv8i16 => {
                Str("VABDsv8i16")
            },
            Opcode.VABDsv8i8 => {
                Str("VABDsv8i8")
            },
            Opcode.VABDuv16i8 => {
                Str("VABDuv16i8")
            },
            Opcode.VABDuv2i32 => {
                Str("VABDuv2i32")
            },
            Opcode.VABDuv4i16 => {
                Str("VABDuv4i16")
            },
            Opcode.VABDuv4i32 => {
                Str("VABDuv4i32")
            },
            Opcode.VABDuv8i16 => {
                Str("VABDuv8i16")
            },
            Opcode.VABDuv8i8 => {
                Str("VABDuv8i8")
            },
            Opcode.VABSD => {
                Str("VABSD")
            },
            Opcode.VABSH => {
                Str("VABSH")
            },
            Opcode.VABSS => {
                Str("VABSS")
            },
            Opcode.VABSfd => {
                Str("VABSfd")
            },
            Opcode.VABSfq => {
                Str("VABSfq")
            },
            Opcode.VABShd => {
                Str("VABShd")
            },
            Opcode.VABShq => {
                Str("VABShq")
            },
            Opcode.VABSv16i8 => {
                Str("VABSv16i8")
            },
            Opcode.VABSv2i32 => {
                Str("VABSv2i32")
            },
            Opcode.VABSv4i16 => {
                Str("VABSv4i16")
            },
            Opcode.VABSv4i32 => {
                Str("VABSv4i32")
            },
            Opcode.VABSv8i16 => {
                Str("VABSv8i16")
            },
            Opcode.VABSv8i8 => {
                Str("VABSv8i8")
            },
            Opcode.VACGEfd => {
                Str("VACGEfd")
            },
            Opcode.VACGEfq => {
                Str("VACGEfq")
            },
            Opcode.VACGEhd => {
                Str("VACGEhd")
            },
            Opcode.VACGEhq => {
                Str("VACGEhq")
            },
            Opcode.VACGTfd => {
                Str("VACGTfd")
            },
            Opcode.VACGTfq => {
                Str("VACGTfq")
            },
            Opcode.VACGThd => {
                Str("VACGThd")
            },
            Opcode.VACGThq => {
                Str("VACGThq")
            },
            Opcode.VADDD => {
                Str("VADDD")
            },
            Opcode.VADDH => {
                Str("VADDH")
            },
            Opcode.VADDHNv2i32 => {
                Str("VADDHNv2i32")
            },
            Opcode.VADDHNv4i16 => {
                Str("VADDHNv4i16")
            },
            Opcode.VADDHNv8i8 => {
                Str("VADDHNv8i8")
            },
            Opcode.VADDLsv2i64 => {
                Str("VADDLsv2i64")
            },
            Opcode.VADDLsv4i32 => {
                Str("VADDLsv4i32")
            },
            Opcode.VADDLsv8i16 => {
                Str("VADDLsv8i16")
            },
            Opcode.VADDLuv2i64 => {
                Str("VADDLuv2i64")
            },
            Opcode.VADDLuv4i32 => {
                Str("VADDLuv4i32")
            },
            Opcode.VADDLuv8i16 => {
                Str("VADDLuv8i16")
            },
            Opcode.VADDS => {
                Str("VADDS")
            },
            Opcode.VADDWsv2i64 => {
                Str("VADDWsv2i64")
            },
            Opcode.VADDWsv4i32 => {
                Str("VADDWsv4i32")
            },
            Opcode.VADDWsv8i16 => {
                Str("VADDWsv8i16")
            },
            Opcode.VADDWuv2i64 => {
                Str("VADDWuv2i64")
            },
            Opcode.VADDWuv4i32 => {
                Str("VADDWuv4i32")
            },
            Opcode.VADDWuv8i16 => {
                Str("VADDWuv8i16")
            },
            Opcode.VADDfd => {
                Str("VADDfd")
            },
            Opcode.VADDfq => {
                Str("VADDfq")
            },
            Opcode.VADDhd => {
                Str("VADDhd")
            },
            Opcode.VADDhq => {
                Str("VADDhq")
            },
            Opcode.VADDv16i8 => {
                Str("VADDv16i8")
            },
            Opcode.VADDv1i64 => {
                Str("VADDv1i64")
            },
            Opcode.VADDv2i32 => {
                Str("VADDv2i32")
            },
            Opcode.VADDv2i64 => {
                Str("VADDv2i64")
            },
            Opcode.VADDv4i16 => {
                Str("VADDv4i16")
            },
            Opcode.VADDv4i32 => {
                Str("VADDv4i32")
            },
            Opcode.VADDv8i16 => {
                Str("VADDv8i16")
            },
            Opcode.VADDv8i8 => {
                Str("VADDv8i8")
            },
            Opcode.VANDd => {
                Str("VANDd")
            },
            Opcode.VANDq => {
                Str("VANDq")
            },
            Opcode.VBF16MALBQ => {
                Str("VBF16MALBQ")
            },
            Opcode.VBF16MALBQI => {
                Str("VBF16MALBQI")
            },
            Opcode.VBF16MALTQ => {
                Str("VBF16MALTQ")
            },
            Opcode.VBF16MALTQI => {
                Str("VBF16MALTQI")
            },
            Opcode.VBICd => {
                Str("VBICd")
            },
            Opcode.VBICiv2i32 => {
                Str("VBICiv2i32")
            },
            Opcode.VBICiv4i16 => {
                Str("VBICiv4i16")
            },
            Opcode.VBICiv4i32 => {
                Str("VBICiv4i32")
            },
            Opcode.VBICiv8i16 => {
                Str("VBICiv8i16")
            },
            Opcode.VBICq => {
                Str("VBICq")
            },
            Opcode.VBIFd => {
                Str("VBIFd")
            },
            Opcode.VBIFq => {
                Str("VBIFq")
            },
            Opcode.VBITd => {
                Str("VBITd")
            },
            Opcode.VBITq => {
                Str("VBITq")
            },
            Opcode.VBSLd => {
                Str("VBSLd")
            },
            Opcode.VBSLq => {
                Str("VBSLq")
            },
            Opcode.VBSPd => {
                Str("VBSPd")
            },
            Opcode.VBSPq => {
                Str("VBSPq")
            },
            Opcode.VCADDv2f32 => {
                Str("VCADDv2f32")
            },
            Opcode.VCADDv4f16 => {
                Str("VCADDv4f16")
            },
            Opcode.VCADDv4f32 => {
                Str("VCADDv4f32")
            },
            Opcode.VCADDv8f16 => {
                Str("VCADDv8f16")
            },
            Opcode.VCEQfd => {
                Str("VCEQfd")
            },
            Opcode.VCEQfq => {
                Str("VCEQfq")
            },
            Opcode.VCEQhd => {
                Str("VCEQhd")
            },
            Opcode.VCEQhq => {
                Str("VCEQhq")
            },
            Opcode.VCEQv16i8 => {
                Str("VCEQv16i8")
            },
            Opcode.VCEQv2i32 => {
                Str("VCEQv2i32")
            },
            Opcode.VCEQv4i16 => {
                Str("VCEQv4i16")
            },
            Opcode.VCEQv4i32 => {
                Str("VCEQv4i32")
            },
            Opcode.VCEQv8i16 => {
                Str("VCEQv8i16")
            },
            Opcode.VCEQv8i8 => {
                Str("VCEQv8i8")
            },
            Opcode.VCEQzv16i8 => {
                Str("VCEQzv16i8")
            },
            Opcode.VCEQzv2f32 => {
                Str("VCEQzv2f32")
            },
            Opcode.VCEQzv2i32 => {
                Str("VCEQzv2i32")
            },
            Opcode.VCEQzv4f16 => {
                Str("VCEQzv4f16")
            },
            Opcode.VCEQzv4f32 => {
                Str("VCEQzv4f32")
            },
            Opcode.VCEQzv4i16 => {
                Str("VCEQzv4i16")
            },
            Opcode.VCEQzv4i32 => {
                Str("VCEQzv4i32")
            },
            Opcode.VCEQzv8f16 => {
                Str("VCEQzv8f16")
            },
            Opcode.VCEQzv8i16 => {
                Str("VCEQzv8i16")
            },
            Opcode.VCEQzv8i8 => {
                Str("VCEQzv8i8")
            },
            Opcode.VCGEfd => {
                Str("VCGEfd")
            },
            Opcode.VCGEfq => {
                Str("VCGEfq")
            },
            Opcode.VCGEhd => {
                Str("VCGEhd")
            },
            Opcode.VCGEhq => {
                Str("VCGEhq")
            },
            Opcode.VCGEsv16i8 => {
                Str("VCGEsv16i8")
            },
            Opcode.VCGEsv2i32 => {
                Str("VCGEsv2i32")
            },
            Opcode.VCGEsv4i16 => {
                Str("VCGEsv4i16")
            },
            Opcode.VCGEsv4i32 => {
                Str("VCGEsv4i32")
            },
            _ => {
                self.name_page17()
            },
        }
    };
    func name_page17(self):Str {
        match self do {
            Opcode.VCGEsv8i16 => {
                Str("VCGEsv8i16")
            },
            Opcode.VCGEsv8i8 => {
                Str("VCGEsv8i8")
            },
            Opcode.VCGEuv16i8 => {
                Str("VCGEuv16i8")
            },
            Opcode.VCGEuv2i32 => {
                Str("VCGEuv2i32")
            },
            Opcode.VCGEuv4i16 => {
                Str("VCGEuv4i16")
            },
            Opcode.VCGEuv4i32 => {
                Str("VCGEuv4i32")
            },
            Opcode.VCGEuv8i16 => {
                Str("VCGEuv8i16")
            },
            Opcode.VCGEuv8i8 => {
                Str("VCGEuv8i8")
            },
            Opcode.VCGEzv16i8 => {
                Str("VCGEzv16i8")
            },
            Opcode.VCGEzv2f32 => {
                Str("VCGEzv2f32")
            },
            Opcode.VCGEzv2i32 => {
                Str("VCGEzv2i32")
            },
            Opcode.VCGEzv4f16 => {
                Str("VCGEzv4f16")
            },
            Opcode.VCGEzv4f32 => {
                Str("VCGEzv4f32")
            },
            Opcode.VCGEzv4i16 => {
                Str("VCGEzv4i16")
            },
            Opcode.VCGEzv4i32 => {
                Str("VCGEzv4i32")
            },
            Opcode.VCGEzv8f16 => {
                Str("VCGEzv8f16")
            },
            Opcode.VCGEzv8i16 => {
                Str("VCGEzv8i16")
            },
            Opcode.VCGEzv8i8 => {
                Str("VCGEzv8i8")
            },
            Opcode.VCGTfd => {
                Str("VCGTfd")
            },
            Opcode.VCGTfq => {
                Str("VCGTfq")
            },
            Opcode.VCGThd => {
                Str("VCGThd")
            },
            Opcode.VCGThq => {
                Str("VCGThq")
            },
            Opcode.VCGTsv16i8 => {
                Str("VCGTsv16i8")
            },
            Opcode.VCGTsv2i32 => {
                Str("VCGTsv2i32")
            },
            Opcode.VCGTsv4i16 => {
                Str("VCGTsv4i16")
            },
            Opcode.VCGTsv4i32 => {
                Str("VCGTsv4i32")
            },
            Opcode.VCGTsv8i16 => {
                Str("VCGTsv8i16")
            },
            Opcode.VCGTsv8i8 => {
                Str("VCGTsv8i8")
            },
            Opcode.VCGTuv16i8 => {
                Str("VCGTuv16i8")
            },
            Opcode.VCGTuv2i32 => {
                Str("VCGTuv2i32")
            },
            Opcode.VCGTuv4i16 => {
                Str("VCGTuv4i16")
            },
            Opcode.VCGTuv4i32 => {
                Str("VCGTuv4i32")
            },
            Opcode.VCGTuv8i16 => {
                Str("VCGTuv8i16")
            },
            Opcode.VCGTuv8i8 => {
                Str("VCGTuv8i8")
            },
            Opcode.VCGTzv16i8 => {
                Str("VCGTzv16i8")
            },
            Opcode.VCGTzv2f32 => {
                Str("VCGTzv2f32")
            },
            Opcode.VCGTzv2i32 => {
                Str("VCGTzv2i32")
            },
            Opcode.VCGTzv4f16 => {
                Str("VCGTzv4f16")
            },
            Opcode.VCGTzv4f32 => {
                Str("VCGTzv4f32")
            },
            Opcode.VCGTzv4i16 => {
                Str("VCGTzv4i16")
            },
            Opcode.VCGTzv4i32 => {
                Str("VCGTzv4i32")
            },
            Opcode.VCGTzv8f16 => {
                Str("VCGTzv8f16")
            },
            Opcode.VCGTzv8i16 => {
                Str("VCGTzv8i16")
            },
            Opcode.VCGTzv8i8 => {
                Str("VCGTzv8i8")
            },
            Opcode.VCLEzv16i8 => {
                Str("VCLEzv16i8")
            },
            Opcode.VCLEzv2f32 => {
                Str("VCLEzv2f32")
            },
            Opcode.VCLEzv2i32 => {
                Str("VCLEzv2i32")
            },
            Opcode.VCLEzv4f16 => {
                Str("VCLEzv4f16")
            },
            Opcode.VCLEzv4f32 => {
                Str("VCLEzv4f32")
            },
            Opcode.VCLEzv4i16 => {
                Str("VCLEzv4i16")
            },
            Opcode.VCLEzv4i32 => {
                Str("VCLEzv4i32")
            },
            Opcode.VCLEzv8f16 => {
                Str("VCLEzv8f16")
            },
            Opcode.VCLEzv8i16 => {
                Str("VCLEzv8i16")
            },
            Opcode.VCLEzv8i8 => {
                Str("VCLEzv8i8")
            },
            Opcode.VCLSv16i8 => {
                Str("VCLSv16i8")
            },
            Opcode.VCLSv2i32 => {
                Str("VCLSv2i32")
            },
            Opcode.VCLSv4i16 => {
                Str("VCLSv4i16")
            },
            Opcode.VCLSv4i32 => {
                Str("VCLSv4i32")
            },
            Opcode.VCLSv8i16 => {
                Str("VCLSv8i16")
            },
            Opcode.VCLSv8i8 => {
                Str("VCLSv8i8")
            },
            Opcode.VCLTzv16i8 => {
                Str("VCLTzv16i8")
            },
            Opcode.VCLTzv2f32 => {
                Str("VCLTzv2f32")
            },
            Opcode.VCLTzv2i32 => {
                Str("VCLTzv2i32")
            },
            Opcode.VCLTzv4f16 => {
                Str("VCLTzv4f16")
            },
            Opcode.VCLTzv4f32 => {
                Str("VCLTzv4f32")
            },
            Opcode.VCLTzv4i16 => {
                Str("VCLTzv4i16")
            },
            Opcode.VCLTzv4i32 => {
                Str("VCLTzv4i32")
            },
            Opcode.VCLTzv8f16 => {
                Str("VCLTzv8f16")
            },
            Opcode.VCLTzv8i16 => {
                Str("VCLTzv8i16")
            },
            Opcode.VCLTzv8i8 => {
                Str("VCLTzv8i8")
            },
            Opcode.VCLZv16i8 => {
                Str("VCLZv16i8")
            },
            Opcode.VCLZv2i32 => {
                Str("VCLZv2i32")
            },
            Opcode.VCLZv4i16 => {
                Str("VCLZv4i16")
            },
            Opcode.VCLZv4i32 => {
                Str("VCLZv4i32")
            },
            Opcode.VCLZv8i16 => {
                Str("VCLZv8i16")
            },
            Opcode.VCLZv8i8 => {
                Str("VCLZv8i8")
            },
            Opcode.VCMLAv2f32 => {
                Str("VCMLAv2f32")
            },
            Opcode.VCMLAv2f32_indexed => {
                Str("VCMLAv2f32_indexed")
            },
            Opcode.VCMLAv4f16 => {
                Str("VCMLAv4f16")
            },
            Opcode.VCMLAv4f16_indexed => {
                Str("VCMLAv4f16_indexed")
            },
            Opcode.VCMLAv4f32 => {
                Str("VCMLAv4f32")
            },
            Opcode.VCMLAv4f32_indexed => {
                Str("VCMLAv4f32_indexed")
            },
            Opcode.VCMLAv8f16 => {
                Str("VCMLAv8f16")
            },
            Opcode.VCMLAv8f16_indexed => {
                Str("VCMLAv8f16_indexed")
            },
            Opcode.VCMPD => {
                Str("VCMPD")
            },
            Opcode.VCMPED => {
                Str("VCMPED")
            },
            Opcode.VCMPEH => {
                Str("VCMPEH")
            },
            Opcode.VCMPES => {
                Str("VCMPES")
            },
            Opcode.VCMPEZD => {
                Str("VCMPEZD")
            },
            Opcode.VCMPEZH => {
                Str("VCMPEZH")
            },
            Opcode.VCMPEZS => {
                Str("VCMPEZS")
            },
            Opcode.VCMPH => {
                Str("VCMPH")
            },
            Opcode.VCMPS => {
                Str("VCMPS")
            },
            Opcode.VCMPZD => {
                Str("VCMPZD")
            },
            Opcode.VCMPZH => {
                Str("VCMPZH")
            },
            Opcode.VCMPZS => {
                Str("VCMPZS")
            },
            Opcode.VCNTd => {
                Str("VCNTd")
            },
            Opcode.VCNTq => {
                Str("VCNTq")
            },
            Opcode.VCVTANSDf => {
                Str("VCVTANSDf")
            },
            Opcode.VCVTANSDh => {
                Str("VCVTANSDh")
            },
            Opcode.VCVTANSQf => {
                Str("VCVTANSQf")
            },
            Opcode.VCVTANSQh => {
                Str("VCVTANSQh")
            },
            Opcode.VCVTANUDf => {
                Str("VCVTANUDf")
            },
            Opcode.VCVTANUDh => {
                Str("VCVTANUDh")
            },
            Opcode.VCVTANUQf => {
                Str("VCVTANUQf")
            },
            Opcode.VCVTANUQh => {
                Str("VCVTANUQh")
            },
            Opcode.VCVTASD => {
                Str("VCVTASD")
            },
            Opcode.VCVTASH => {
                Str("VCVTASH")
            },
            Opcode.VCVTASS => {
                Str("VCVTASS")
            },
            Opcode.VCVTAUD => {
                Str("VCVTAUD")
            },
            Opcode.VCVTAUH => {
                Str("VCVTAUH")
            },
            Opcode.VCVTAUS => {
                Str("VCVTAUS")
            },
            Opcode.VCVTBDH => {
                Str("VCVTBDH")
            },
            Opcode.VCVTBHD => {
                Str("VCVTBHD")
            },
            Opcode.VCVTBHS => {
                Str("VCVTBHS")
            },
            Opcode.VCVTBSH => {
                Str("VCVTBSH")
            },
            Opcode.VCVTDS => {
                Str("VCVTDS")
            },
            Opcode.VCVTMNSDf => {
                Str("VCVTMNSDf")
            },
            Opcode.VCVTMNSDh => {
                Str("VCVTMNSDh")
            },
            Opcode.VCVTMNSQf => {
                Str("VCVTMNSQf")
            },
            Opcode.VCVTMNSQh => {
                Str("VCVTMNSQh")
            },
            Opcode.VCVTMNUDf => {
                Str("VCVTMNUDf")
            },
            Opcode.VCVTMNUDh => {
                Str("VCVTMNUDh")
            },
            Opcode.VCVTMNUQf => {
                Str("VCVTMNUQf")
            },
            Opcode.VCVTMNUQh => {
                Str("VCVTMNUQh")
            },
            Opcode.VCVTMSD => {
                Str("VCVTMSD")
            },
            Opcode.VCVTMSH => {
                Str("VCVTMSH")
            },
            Opcode.VCVTMSS => {
                Str("VCVTMSS")
            },
            _ => {
                self.name_page18()
            },
        }
    };
    func name_page18(self):Str {
        match self do {
            Opcode.VCVTMUD => {
                Str("VCVTMUD")
            },
            Opcode.VCVTMUH => {
                Str("VCVTMUH")
            },
            Opcode.VCVTMUS => {
                Str("VCVTMUS")
            },
            Opcode.VCVTNNSDf => {
                Str("VCVTNNSDf")
            },
            Opcode.VCVTNNSDh => {
                Str("VCVTNNSDh")
            },
            Opcode.VCVTNNSQf => {
                Str("VCVTNNSQf")
            },
            Opcode.VCVTNNSQh => {
                Str("VCVTNNSQh")
            },
            Opcode.VCVTNNUDf => {
                Str("VCVTNNUDf")
            },
            Opcode.VCVTNNUDh => {
                Str("VCVTNNUDh")
            },
            Opcode.VCVTNNUQf => {
                Str("VCVTNNUQf")
            },
            Opcode.VCVTNNUQh => {
                Str("VCVTNNUQh")
            },
            Opcode.VCVTNSD => {
                Str("VCVTNSD")
            },
            Opcode.VCVTNSH => {
                Str("VCVTNSH")
            },
            Opcode.VCVTNSS => {
                Str("VCVTNSS")
            },
            Opcode.VCVTNUD => {
                Str("VCVTNUD")
            },
            Opcode.VCVTNUH => {
                Str("VCVTNUH")
            },
            Opcode.VCVTNUS => {
                Str("VCVTNUS")
            },
            Opcode.VCVTPNSDf => {
                Str("VCVTPNSDf")
            },
            Opcode.VCVTPNSDh => {
                Str("VCVTPNSDh")
            },
            Opcode.VCVTPNSQf => {
                Str("VCVTPNSQf")
            },
            Opcode.VCVTPNSQh => {
                Str("VCVTPNSQh")
            },
            Opcode.VCVTPNUDf => {
                Str("VCVTPNUDf")
            },
            Opcode.VCVTPNUDh => {
                Str("VCVTPNUDh")
            },
            Opcode.VCVTPNUQf => {
                Str("VCVTPNUQf")
            },
            Opcode.VCVTPNUQh => {
                Str("VCVTPNUQh")
            },
            Opcode.VCVTPSD => {
                Str("VCVTPSD")
            },
            Opcode.VCVTPSH => {
                Str("VCVTPSH")
            },
            Opcode.VCVTPSS => {
                Str("VCVTPSS")
            },
            Opcode.VCVTPUD => {
                Str("VCVTPUD")
            },
            Opcode.VCVTPUH => {
                Str("VCVTPUH")
            },
            Opcode.VCVTPUS => {
                Str("VCVTPUS")
            },
            Opcode.VCVTSD => {
                Str("VCVTSD")
            },
            Opcode.VCVTTDH => {
                Str("VCVTTDH")
            },
            Opcode.VCVTTHD => {
                Str("VCVTTHD")
            },
            Opcode.VCVTTHS => {
                Str("VCVTTHS")
            },
            Opcode.VCVTTSH => {
                Str("VCVTTSH")
            },
            Opcode.VCVTf2h => {
                Str("VCVTf2h")
            },
            Opcode.VCVTf2sd => {
                Str("VCVTf2sd")
            },
            Opcode.VCVTf2sq => {
                Str("VCVTf2sq")
            },
            Opcode.VCVTf2ud => {
                Str("VCVTf2ud")
            },
            Opcode.VCVTf2uq => {
                Str("VCVTf2uq")
            },
            Opcode.VCVTf2xsd => {
                Str("VCVTf2xsd")
            },
            Opcode.VCVTf2xsq => {
                Str("VCVTf2xsq")
            },
            Opcode.VCVTf2xud => {
                Str("VCVTf2xud")
            },
            Opcode.VCVTf2xuq => {
                Str("VCVTf2xuq")
            },
            Opcode.VCVTh2f => {
                Str("VCVTh2f")
            },
            Opcode.VCVTh2sd => {
                Str("VCVTh2sd")
            },
            Opcode.VCVTh2sq => {
                Str("VCVTh2sq")
            },
            Opcode.VCVTh2ud => {
                Str("VCVTh2ud")
            },
            Opcode.VCVTh2uq => {
                Str("VCVTh2uq")
            },
            Opcode.VCVTh2xsd => {
                Str("VCVTh2xsd")
            },
            Opcode.VCVTh2xsq => {
                Str("VCVTh2xsq")
            },
            Opcode.VCVTh2xud => {
                Str("VCVTh2xud")
            },
            Opcode.VCVTh2xuq => {
                Str("VCVTh2xuq")
            },
            Opcode.VCVTs2fd => {
                Str("VCVTs2fd")
            },
            Opcode.VCVTs2fq => {
                Str("VCVTs2fq")
            },
            Opcode.VCVTs2hd => {
                Str("VCVTs2hd")
            },
            Opcode.VCVTs2hq => {
                Str("VCVTs2hq")
            },
            Opcode.VCVTu2fd => {
                Str("VCVTu2fd")
            },
            Opcode.VCVTu2fq => {
                Str("VCVTu2fq")
            },
            Opcode.VCVTu2hd => {
                Str("VCVTu2hd")
            },
            Opcode.VCVTu2hq => {
                Str("VCVTu2hq")
            },
            Opcode.VCVTxs2fd => {
                Str("VCVTxs2fd")
            },
            Opcode.VCVTxs2fq => {
                Str("VCVTxs2fq")
            },
            Opcode.VCVTxs2hd => {
                Str("VCVTxs2hd")
            },
            Opcode.VCVTxs2hq => {
                Str("VCVTxs2hq")
            },
            Opcode.VCVTxu2fd => {
                Str("VCVTxu2fd")
            },
            Opcode.VCVTxu2fq => {
                Str("VCVTxu2fq")
            },
            Opcode.VCVTxu2hd => {
                Str("VCVTxu2hd")
            },
            Opcode.VCVTxu2hq => {
                Str("VCVTxu2hq")
            },
            Opcode.VDIVD => {
                Str("VDIVD")
            },
            Opcode.VDIVH => {
                Str("VDIVH")
            },
            Opcode.VDIVS => {
                Str("VDIVS")
            },
            Opcode.VDUP16d => {
                Str("VDUP16d")
            },
            Opcode.VDUP16q => {
                Str("VDUP16q")
            },
            Opcode.VDUP32d => {
                Str("VDUP32d")
            },
            Opcode.VDUP32q => {
                Str("VDUP32q")
            },
            Opcode.VDUP8d => {
                Str("VDUP8d")
            },
            Opcode.VDUP8q => {
                Str("VDUP8q")
            },
            Opcode.VDUPLN16d => {
                Str("VDUPLN16d")
            },
            Opcode.VDUPLN16q => {
                Str("VDUPLN16q")
            },
            Opcode.VDUPLN32d => {
                Str("VDUPLN32d")
            },
            Opcode.VDUPLN32q => {
                Str("VDUPLN32q")
            },
            Opcode.VDUPLN8d => {
                Str("VDUPLN8d")
            },
            Opcode.VDUPLN8q => {
                Str("VDUPLN8q")
            },
            Opcode.VEORd => {
                Str("VEORd")
            },
            Opcode.VEORq => {
                Str("VEORq")
            },
            Opcode.VEXTd16 => {
                Str("VEXTd16")
            },
            Opcode.VEXTd32 => {
                Str("VEXTd32")
            },
            Opcode.VEXTd8 => {
                Str("VEXTd8")
            },
            Opcode.VEXTq16 => {
                Str("VEXTq16")
            },
            Opcode.VEXTq32 => {
                Str("VEXTq32")
            },
            Opcode.VEXTq64 => {
                Str("VEXTq64")
            },
            Opcode.VEXTq8 => {
                Str("VEXTq8")
            },
            Opcode.VFMAD => {
                Str("VFMAD")
            },
            Opcode.VFMAH => {
                Str("VFMAH")
            },
            Opcode.VFMALD => {
                Str("VFMALD")
            },
            Opcode.VFMALDI => {
                Str("VFMALDI")
            },
            Opcode.VFMALQ => {
                Str("VFMALQ")
            },
            Opcode.VFMALQI => {
                Str("VFMALQI")
            },
            Opcode.VFMAS => {
                Str("VFMAS")
            },
            Opcode.VFMAfd => {
                Str("VFMAfd")
            },
            Opcode.VFMAfq => {
                Str("VFMAfq")
            },
            Opcode.VFMAhd => {
                Str("VFMAhd")
            },
            Opcode.VFMAhq => {
                Str("VFMAhq")
            },
            Opcode.VFMSD => {
                Str("VFMSD")
            },
            Opcode.VFMSH => {
                Str("VFMSH")
            },
            Opcode.VFMSLD => {
                Str("VFMSLD")
            },
            Opcode.VFMSLDI => {
                Str("VFMSLDI")
            },
            Opcode.VFMSLQ => {
                Str("VFMSLQ")
            },
            Opcode.VFMSLQI => {
                Str("VFMSLQI")
            },
            Opcode.VFMSS => {
                Str("VFMSS")
            },
            Opcode.VFMSfd => {
                Str("VFMSfd")
            },
            Opcode.VFMSfq => {
                Str("VFMSfq")
            },
            Opcode.VFMShd => {
                Str("VFMShd")
            },
            Opcode.VFMShq => {
                Str("VFMShq")
            },
            Opcode.VFNMAD => {
                Str("VFNMAD")
            },
            Opcode.VFNMAH => {
                Str("VFNMAH")
            },
            Opcode.VFNMAS => {
                Str("VFNMAS")
            },
            Opcode.VFNMSD => {
                Str("VFNMSD")
            },
            Opcode.VFNMSH => {
                Str("VFNMSH")
            },
            Opcode.VFNMSS => {
                Str("VFNMSS")
            },
            Opcode.VFP_VMAXNMD => {
                Str("VFP_VMAXNMD")
            },
            Opcode.VFP_VMAXNMH => {
                Str("VFP_VMAXNMH")
            },
            Opcode.VFP_VMAXNMS => {
                Str("VFP_VMAXNMS")
            },
            Opcode.VFP_VMINNMD => {
                Str("VFP_VMINNMD")
            },
            Opcode.VFP_VMINNMH => {
                Str("VFP_VMINNMH")
            },
            Opcode.VFP_VMINNMS => {
                Str("VFP_VMINNMS")
            },
            _ => {
                self.name_page19()
            },
        }
    };
    func name_page19(self):Str {
        match self do {
            Opcode.VGETLNi32 => {
                Str("VGETLNi32")
            },
            Opcode.VGETLNs16 => {
                Str("VGETLNs16")
            },
            Opcode.VGETLNs8 => {
                Str("VGETLNs8")
            },
            Opcode.VGETLNu16 => {
                Str("VGETLNu16")
            },
            Opcode.VGETLNu8 => {
                Str("VGETLNu8")
            },
            Opcode.VHADDsv16i8 => {
                Str("VHADDsv16i8")
            },
            Opcode.VHADDsv2i32 => {
                Str("VHADDsv2i32")
            },
            Opcode.VHADDsv4i16 => {
                Str("VHADDsv4i16")
            },
            Opcode.VHADDsv4i32 => {
                Str("VHADDsv4i32")
            },
            Opcode.VHADDsv8i16 => {
                Str("VHADDsv8i16")
            },
            Opcode.VHADDsv8i8 => {
                Str("VHADDsv8i8")
            },
            Opcode.VHADDuv16i8 => {
                Str("VHADDuv16i8")
            },
            Opcode.VHADDuv2i32 => {
                Str("VHADDuv2i32")
            },
            Opcode.VHADDuv4i16 => {
                Str("VHADDuv4i16")
            },
            Opcode.VHADDuv4i32 => {
                Str("VHADDuv4i32")
            },
            Opcode.VHADDuv8i16 => {
                Str("VHADDuv8i16")
            },
            Opcode.VHADDuv8i8 => {
                Str("VHADDuv8i8")
            },
            Opcode.VHSUBsv16i8 => {
                Str("VHSUBsv16i8")
            },
            Opcode.VHSUBsv2i32 => {
                Str("VHSUBsv2i32")
            },
            Opcode.VHSUBsv4i16 => {
                Str("VHSUBsv4i16")
            },
            Opcode.VHSUBsv4i32 => {
                Str("VHSUBsv4i32")
            },
            Opcode.VHSUBsv8i16 => {
                Str("VHSUBsv8i16")
            },
            Opcode.VHSUBsv8i8 => {
                Str("VHSUBsv8i8")
            },
            Opcode.VHSUBuv16i8 => {
                Str("VHSUBuv16i8")
            },
            Opcode.VHSUBuv2i32 => {
                Str("VHSUBuv2i32")
            },
            Opcode.VHSUBuv4i16 => {
                Str("VHSUBuv4i16")
            },
            Opcode.VHSUBuv4i32 => {
                Str("VHSUBuv4i32")
            },
            Opcode.VHSUBuv8i16 => {
                Str("VHSUBuv8i16")
            },
            Opcode.VHSUBuv8i8 => {
                Str("VHSUBuv8i8")
            },
            Opcode.VINSH => {
                Str("VINSH")
            },
            Opcode.VJCVT => {
                Str("VJCVT")
            },
            Opcode.VLD1DUPd16 => {
                Str("VLD1DUPd16")
            },
            Opcode.VLD1DUPd16wb_fixed => {
                Str("VLD1DUPd16wb_fixed")
            },
            Opcode.VLD1DUPd16wb_register => {
                Str("VLD1DUPd16wb_register")
            },
            Opcode.VLD1DUPd32 => {
                Str("VLD1DUPd32")
            },
            Opcode.VLD1DUPd32wb_fixed => {
                Str("VLD1DUPd32wb_fixed")
            },
            Opcode.VLD1DUPd32wb_register => {
                Str("VLD1DUPd32wb_register")
            },
            Opcode.VLD1DUPd8 => {
                Str("VLD1DUPd8")
            },
            Opcode.VLD1DUPd8wb_fixed => {
                Str("VLD1DUPd8wb_fixed")
            },
            Opcode.VLD1DUPd8wb_register => {
                Str("VLD1DUPd8wb_register")
            },
            Opcode.VLD1DUPq16 => {
                Str("VLD1DUPq16")
            },
            Opcode.VLD1DUPq16wb_fixed => {
                Str("VLD1DUPq16wb_fixed")
            },
            Opcode.VLD1DUPq16wb_register => {
                Str("VLD1DUPq16wb_register")
            },
            Opcode.VLD1DUPq32 => {
                Str("VLD1DUPq32")
            },
            Opcode.VLD1DUPq32wb_fixed => {
                Str("VLD1DUPq32wb_fixed")
            },
            Opcode.VLD1DUPq32wb_register => {
                Str("VLD1DUPq32wb_register")
            },
            Opcode.VLD1DUPq8 => {
                Str("VLD1DUPq8")
            },
            Opcode.VLD1DUPq8wb_fixed => {
                Str("VLD1DUPq8wb_fixed")
            },
            Opcode.VLD1DUPq8wb_register => {
                Str("VLD1DUPq8wb_register")
            },
            Opcode.VLD1LNd16 => {
                Str("VLD1LNd16")
            },
            Opcode.VLD1LNd16_UPD => {
                Str("VLD1LNd16_UPD")
            },
            Opcode.VLD1LNd32 => {
                Str("VLD1LNd32")
            },
            Opcode.VLD1LNd32_UPD => {
                Str("VLD1LNd32_UPD")
            },
            Opcode.VLD1LNd8 => {
                Str("VLD1LNd8")
            },
            Opcode.VLD1LNd8_UPD => {
                Str("VLD1LNd8_UPD")
            },
            Opcode.VLD1LNq16Pseudo => {
                Str("VLD1LNq16Pseudo")
            },
            Opcode.VLD1LNq16Pseudo_UPD => {
                Str("VLD1LNq16Pseudo_UPD")
            },
            Opcode.VLD1LNq32Pseudo => {
                Str("VLD1LNq32Pseudo")
            },
            Opcode.VLD1LNq32Pseudo_UPD => {
                Str("VLD1LNq32Pseudo_UPD")
            },
            Opcode.VLD1LNq8Pseudo => {
                Str("VLD1LNq8Pseudo")
            },
            Opcode.VLD1LNq8Pseudo_UPD => {
                Str("VLD1LNq8Pseudo_UPD")
            },
            Opcode.VLD1d16 => {
                Str("VLD1d16")
            },
            Opcode.VLD1d16Q => {
                Str("VLD1d16Q")
            },
            Opcode.VLD1d16QPseudo => {
                Str("VLD1d16QPseudo")
            },
            Opcode.VLD1d16QPseudoWB_fixed => {
                Str("VLD1d16QPseudoWB_fixed")
            },
            Opcode.VLD1d16QPseudoWB_register => {
                Str("VLD1d16QPseudoWB_register")
            },
            Opcode.VLD1d16Qwb_fixed => {
                Str("VLD1d16Qwb_fixed")
            },
            Opcode.VLD1d16Qwb_register => {
                Str("VLD1d16Qwb_register")
            },
            Opcode.VLD1d16T => {
                Str("VLD1d16T")
            },
            Opcode.VLD1d16TPseudo => {
                Str("VLD1d16TPseudo")
            },
            Opcode.VLD1d16TPseudoWB_fixed => {
                Str("VLD1d16TPseudoWB_fixed")
            },
            Opcode.VLD1d16TPseudoWB_register => {
                Str("VLD1d16TPseudoWB_register")
            },
            Opcode.VLD1d16Twb_fixed => {
                Str("VLD1d16Twb_fixed")
            },
            Opcode.VLD1d16Twb_register => {
                Str("VLD1d16Twb_register")
            },
            Opcode.VLD1d16wb_fixed => {
                Str("VLD1d16wb_fixed")
            },
            Opcode.VLD1d16wb_register => {
                Str("VLD1d16wb_register")
            },
            Opcode.VLD1d32 => {
                Str("VLD1d32")
            },
            Opcode.VLD1d32Q => {
                Str("VLD1d32Q")
            },
            Opcode.VLD1d32QPseudo => {
                Str("VLD1d32QPseudo")
            },
            Opcode.VLD1d32QPseudoWB_fixed => {
                Str("VLD1d32QPseudoWB_fixed")
            },
            Opcode.VLD1d32QPseudoWB_register => {
                Str("VLD1d32QPseudoWB_register")
            },
            Opcode.VLD1d32Qwb_fixed => {
                Str("VLD1d32Qwb_fixed")
            },
            Opcode.VLD1d32Qwb_register => {
                Str("VLD1d32Qwb_register")
            },
            Opcode.VLD1d32T => {
                Str("VLD1d32T")
            },
            Opcode.VLD1d32TPseudo => {
                Str("VLD1d32TPseudo")
            },
            Opcode.VLD1d32TPseudoWB_fixed => {
                Str("VLD1d32TPseudoWB_fixed")
            },
            Opcode.VLD1d32TPseudoWB_register => {
                Str("VLD1d32TPseudoWB_register")
            },
            Opcode.VLD1d32Twb_fixed => {
                Str("VLD1d32Twb_fixed")
            },
            Opcode.VLD1d32Twb_register => {
                Str("VLD1d32Twb_register")
            },
            Opcode.VLD1d32wb_fixed => {
                Str("VLD1d32wb_fixed")
            },
            Opcode.VLD1d32wb_register => {
                Str("VLD1d32wb_register")
            },
            Opcode.VLD1d64 => {
                Str("VLD1d64")
            },
            Opcode.VLD1d64Q => {
                Str("VLD1d64Q")
            },
            Opcode.VLD1d64QPseudo => {
                Str("VLD1d64QPseudo")
            },
            Opcode.VLD1d64QPseudoWB_fixed => {
                Str("VLD1d64QPseudoWB_fixed")
            },
            Opcode.VLD1d64QPseudoWB_register => {
                Str("VLD1d64QPseudoWB_register")
            },
            Opcode.VLD1d64Qwb_fixed => {
                Str("VLD1d64Qwb_fixed")
            },
            Opcode.VLD1d64Qwb_register => {
                Str("VLD1d64Qwb_register")
            },
            Opcode.VLD1d64T => {
                Str("VLD1d64T")
            },
            Opcode.VLD1d64TPseudo => {
                Str("VLD1d64TPseudo")
            },
            Opcode.VLD1d64TPseudoWB_fixed => {
                Str("VLD1d64TPseudoWB_fixed")
            },
            Opcode.VLD1d64TPseudoWB_register => {
                Str("VLD1d64TPseudoWB_register")
            },
            Opcode.VLD1d64Twb_fixed => {
                Str("VLD1d64Twb_fixed")
            },
            Opcode.VLD1d64Twb_register => {
                Str("VLD1d64Twb_register")
            },
            Opcode.VLD1d64wb_fixed => {
                Str("VLD1d64wb_fixed")
            },
            Opcode.VLD1d64wb_register => {
                Str("VLD1d64wb_register")
            },
            Opcode.VLD1d8 => {
                Str("VLD1d8")
            },
            Opcode.VLD1d8Q => {
                Str("VLD1d8Q")
            },
            Opcode.VLD1d8QPseudo => {
                Str("VLD1d8QPseudo")
            },
            Opcode.VLD1d8QPseudoWB_fixed => {
                Str("VLD1d8QPseudoWB_fixed")
            },
            Opcode.VLD1d8QPseudoWB_register => {
                Str("VLD1d8QPseudoWB_register")
            },
            Opcode.VLD1d8Qwb_fixed => {
                Str("VLD1d8Qwb_fixed")
            },
            Opcode.VLD1d8Qwb_register => {
                Str("VLD1d8Qwb_register")
            },
            Opcode.VLD1d8T => {
                Str("VLD1d8T")
            },
            Opcode.VLD1d8TPseudo => {
                Str("VLD1d8TPseudo")
            },
            Opcode.VLD1d8TPseudoWB_fixed => {
                Str("VLD1d8TPseudoWB_fixed")
            },
            Opcode.VLD1d8TPseudoWB_register => {
                Str("VLD1d8TPseudoWB_register")
            },
            Opcode.VLD1d8Twb_fixed => {
                Str("VLD1d8Twb_fixed")
            },
            Opcode.VLD1d8Twb_register => {
                Str("VLD1d8Twb_register")
            },
            Opcode.VLD1d8wb_fixed => {
                Str("VLD1d8wb_fixed")
            },
            Opcode.VLD1d8wb_register => {
                Str("VLD1d8wb_register")
            },
            Opcode.VLD1q16 => {
                Str("VLD1q16")
            },
            Opcode.VLD1q16HighQPseudo => {
                Str("VLD1q16HighQPseudo")
            },
            Opcode.VLD1q16HighQPseudo_UPD => {
                Str("VLD1q16HighQPseudo_UPD")
            },
            Opcode.VLD1q16HighTPseudo => {
                Str("VLD1q16HighTPseudo")
            },
            Opcode.VLD1q16HighTPseudo_UPD => {
                Str("VLD1q16HighTPseudo_UPD")
            },
            Opcode.VLD1q16LowQPseudo_UPD => {
                Str("VLD1q16LowQPseudo_UPD")
            },
            Opcode.VLD1q16LowTPseudo_UPD => {
                Str("VLD1q16LowTPseudo_UPD")
            },
            _ => {
                self.name_page20()
            },
        }
    };
    func name_page20(self):Str {
        match self do {
            Opcode.VLD1q16wb_fixed => {
                Str("VLD1q16wb_fixed")
            },
            Opcode.VLD1q16wb_register => {
                Str("VLD1q16wb_register")
            },
            Opcode.VLD1q32 => {
                Str("VLD1q32")
            },
            Opcode.VLD1q32HighQPseudo => {
                Str("VLD1q32HighQPseudo")
            },
            Opcode.VLD1q32HighQPseudo_UPD => {
                Str("VLD1q32HighQPseudo_UPD")
            },
            Opcode.VLD1q32HighTPseudo => {
                Str("VLD1q32HighTPseudo")
            },
            Opcode.VLD1q32HighTPseudo_UPD => {
                Str("VLD1q32HighTPseudo_UPD")
            },
            Opcode.VLD1q32LowQPseudo_UPD => {
                Str("VLD1q32LowQPseudo_UPD")
            },
            Opcode.VLD1q32LowTPseudo_UPD => {
                Str("VLD1q32LowTPseudo_UPD")
            },
            Opcode.VLD1q32wb_fixed => {
                Str("VLD1q32wb_fixed")
            },
            Opcode.VLD1q32wb_register => {
                Str("VLD1q32wb_register")
            },
            Opcode.VLD1q64 => {
                Str("VLD1q64")
            },
            Opcode.VLD1q64HighQPseudo => {
                Str("VLD1q64HighQPseudo")
            },
            Opcode.VLD1q64HighQPseudo_UPD => {
                Str("VLD1q64HighQPseudo_UPD")
            },
            Opcode.VLD1q64HighTPseudo => {
                Str("VLD1q64HighTPseudo")
            },
            Opcode.VLD1q64HighTPseudo_UPD => {
                Str("VLD1q64HighTPseudo_UPD")
            },
            Opcode.VLD1q64LowQPseudo_UPD => {
                Str("VLD1q64LowQPseudo_UPD")
            },
            Opcode.VLD1q64LowTPseudo_UPD => {
                Str("VLD1q64LowTPseudo_UPD")
            },
            Opcode.VLD1q64wb_fixed => {
                Str("VLD1q64wb_fixed")
            },
            Opcode.VLD1q64wb_register => {
                Str("VLD1q64wb_register")
            },
            Opcode.VLD1q8 => {
                Str("VLD1q8")
            },
            Opcode.VLD1q8HighQPseudo => {
                Str("VLD1q8HighQPseudo")
            },
            Opcode.VLD1q8HighQPseudo_UPD => {
                Str("VLD1q8HighQPseudo_UPD")
            },
            Opcode.VLD1q8HighTPseudo => {
                Str("VLD1q8HighTPseudo")
            },
            Opcode.VLD1q8HighTPseudo_UPD => {
                Str("VLD1q8HighTPseudo_UPD")
            },
            Opcode.VLD1q8LowQPseudo_UPD => {
                Str("VLD1q8LowQPseudo_UPD")
            },
            Opcode.VLD1q8LowTPseudo_UPD => {
                Str("VLD1q8LowTPseudo_UPD")
            },
            Opcode.VLD1q8wb_fixed => {
                Str("VLD1q8wb_fixed")
            },
            Opcode.VLD1q8wb_register => {
                Str("VLD1q8wb_register")
            },
            Opcode.VLD2DUPd16 => {
                Str("VLD2DUPd16")
            },
            Opcode.VLD2DUPd16wb_fixed => {
                Str("VLD2DUPd16wb_fixed")
            },
            Opcode.VLD2DUPd16wb_register => {
                Str("VLD2DUPd16wb_register")
            },
            Opcode.VLD2DUPd16x2 => {
                Str("VLD2DUPd16x2")
            },
            Opcode.VLD2DUPd16x2wb_fixed => {
                Str("VLD2DUPd16x2wb_fixed")
            },
            Opcode.VLD2DUPd16x2wb_register => {
                Str("VLD2DUPd16x2wb_register")
            },
            Opcode.VLD2DUPd32 => {
                Str("VLD2DUPd32")
            },
            Opcode.VLD2DUPd32wb_fixed => {
                Str("VLD2DUPd32wb_fixed")
            },
            Opcode.VLD2DUPd32wb_register => {
                Str("VLD2DUPd32wb_register")
            },
            Opcode.VLD2DUPd32x2 => {
                Str("VLD2DUPd32x2")
            },
            Opcode.VLD2DUPd32x2wb_fixed => {
                Str("VLD2DUPd32x2wb_fixed")
            },
            Opcode.VLD2DUPd32x2wb_register => {
                Str("VLD2DUPd32x2wb_register")
            },
            Opcode.VLD2DUPd8 => {
                Str("VLD2DUPd8")
            },
            Opcode.VLD2DUPd8wb_fixed => {
                Str("VLD2DUPd8wb_fixed")
            },
            Opcode.VLD2DUPd8wb_register => {
                Str("VLD2DUPd8wb_register")
            },
            Opcode.VLD2DUPd8x2 => {
                Str("VLD2DUPd8x2")
            },
            Opcode.VLD2DUPd8x2wb_fixed => {
                Str("VLD2DUPd8x2wb_fixed")
            },
            Opcode.VLD2DUPd8x2wb_register => {
                Str("VLD2DUPd8x2wb_register")
            },
            Opcode.VLD2DUPq16EvenPseudo => {
                Str("VLD2DUPq16EvenPseudo")
            },
            Opcode.VLD2DUPq16OddPseudo => {
                Str("VLD2DUPq16OddPseudo")
            },
            Opcode.VLD2DUPq16OddPseudoWB_fixed => {
                Str("VLD2DUPq16OddPseudoWB_fixed")
            },
            Opcode.VLD2DUPq16OddPseudoWB_register => {
                Str("VLD2DUPq16OddPseudoWB_register")
            },
            Opcode.VLD2DUPq32EvenPseudo => {
                Str("VLD2DUPq32EvenPseudo")
            },
            Opcode.VLD2DUPq32OddPseudo => {
                Str("VLD2DUPq32OddPseudo")
            },
            Opcode.VLD2DUPq32OddPseudoWB_fixed => {
                Str("VLD2DUPq32OddPseudoWB_fixed")
            },
            Opcode.VLD2DUPq32OddPseudoWB_register => {
                Str("VLD2DUPq32OddPseudoWB_register")
            },
            Opcode.VLD2DUPq8EvenPseudo => {
                Str("VLD2DUPq8EvenPseudo")
            },
            Opcode.VLD2DUPq8OddPseudo => {
                Str("VLD2DUPq8OddPseudo")
            },
            Opcode.VLD2DUPq8OddPseudoWB_fixed => {
                Str("VLD2DUPq8OddPseudoWB_fixed")
            },
            Opcode.VLD2DUPq8OddPseudoWB_register => {
                Str("VLD2DUPq8OddPseudoWB_register")
            },
            Opcode.VLD2LNd16 => {
                Str("VLD2LNd16")
            },
            Opcode.VLD2LNd16Pseudo => {
                Str("VLD2LNd16Pseudo")
            },
            Opcode.VLD2LNd16Pseudo_UPD => {
                Str("VLD2LNd16Pseudo_UPD")
            },
            Opcode.VLD2LNd16_UPD => {
                Str("VLD2LNd16_UPD")
            },
            Opcode.VLD2LNd32 => {
                Str("VLD2LNd32")
            },
            Opcode.VLD2LNd32Pseudo => {
                Str("VLD2LNd32Pseudo")
            },
            Opcode.VLD2LNd32Pseudo_UPD => {
                Str("VLD2LNd32Pseudo_UPD")
            },
            Opcode.VLD2LNd32_UPD => {
                Str("VLD2LNd32_UPD")
            },
            Opcode.VLD2LNd8 => {
                Str("VLD2LNd8")
            },
            Opcode.VLD2LNd8Pseudo => {
                Str("VLD2LNd8Pseudo")
            },
            Opcode.VLD2LNd8Pseudo_UPD => {
                Str("VLD2LNd8Pseudo_UPD")
            },
            Opcode.VLD2LNd8_UPD => {
                Str("VLD2LNd8_UPD")
            },
            Opcode.VLD2LNq16 => {
                Str("VLD2LNq16")
            },
            Opcode.VLD2LNq16Pseudo => {
                Str("VLD2LNq16Pseudo")
            },
            Opcode.VLD2LNq16Pseudo_UPD => {
                Str("VLD2LNq16Pseudo_UPD")
            },
            Opcode.VLD2LNq16_UPD => {
                Str("VLD2LNq16_UPD")
            },
            Opcode.VLD2LNq32 => {
                Str("VLD2LNq32")
            },
            Opcode.VLD2LNq32Pseudo => {
                Str("VLD2LNq32Pseudo")
            },
            Opcode.VLD2LNq32Pseudo_UPD => {
                Str("VLD2LNq32Pseudo_UPD")
            },
            Opcode.VLD2LNq32_UPD => {
                Str("VLD2LNq32_UPD")
            },
            Opcode.VLD2b16 => {
                Str("VLD2b16")
            },
            Opcode.VLD2b16wb_fixed => {
                Str("VLD2b16wb_fixed")
            },
            Opcode.VLD2b16wb_register => {
                Str("VLD2b16wb_register")
            },
            Opcode.VLD2b32 => {
                Str("VLD2b32")
            },
            Opcode.VLD2b32wb_fixed => {
                Str("VLD2b32wb_fixed")
            },
            Opcode.VLD2b32wb_register => {
                Str("VLD2b32wb_register")
            },
            Opcode.VLD2b8 => {
                Str("VLD2b8")
            },
            Opcode.VLD2b8wb_fixed => {
                Str("VLD2b8wb_fixed")
            },
            Opcode.VLD2b8wb_register => {
                Str("VLD2b8wb_register")
            },
            Opcode.VLD2d16 => {
                Str("VLD2d16")
            },
            Opcode.VLD2d16wb_fixed => {
                Str("VLD2d16wb_fixed")
            },
            Opcode.VLD2d16wb_register => {
                Str("VLD2d16wb_register")
            },
            Opcode.VLD2d32 => {
                Str("VLD2d32")
            },
            Opcode.VLD2d32wb_fixed => {
                Str("VLD2d32wb_fixed")
            },
            Opcode.VLD2d32wb_register => {
                Str("VLD2d32wb_register")
            },
            Opcode.VLD2d8 => {
                Str("VLD2d8")
            },
            Opcode.VLD2d8wb_fixed => {
                Str("VLD2d8wb_fixed")
            },
            Opcode.VLD2d8wb_register => {
                Str("VLD2d8wb_register")
            },
            Opcode.VLD2q16 => {
                Str("VLD2q16")
            },
            Opcode.VLD2q16Pseudo => {
                Str("VLD2q16Pseudo")
            },
            Opcode.VLD2q16PseudoWB_fixed => {
                Str("VLD2q16PseudoWB_fixed")
            },
            Opcode.VLD2q16PseudoWB_register => {
                Str("VLD2q16PseudoWB_register")
            },
            Opcode.VLD2q16wb_fixed => {
                Str("VLD2q16wb_fixed")
            },
            Opcode.VLD2q16wb_register => {
                Str("VLD2q16wb_register")
            },
            Opcode.VLD2q32 => {
                Str("VLD2q32")
            },
            Opcode.VLD2q32Pseudo => {
                Str("VLD2q32Pseudo")
            },
            Opcode.VLD2q32PseudoWB_fixed => {
                Str("VLD2q32PseudoWB_fixed")
            },
            Opcode.VLD2q32PseudoWB_register => {
                Str("VLD2q32PseudoWB_register")
            },
            Opcode.VLD2q32wb_fixed => {
                Str("VLD2q32wb_fixed")
            },
            Opcode.VLD2q32wb_register => {
                Str("VLD2q32wb_register")
            },
            Opcode.VLD2q8 => {
                Str("VLD2q8")
            },
            Opcode.VLD2q8Pseudo => {
                Str("VLD2q8Pseudo")
            },
            Opcode.VLD2q8PseudoWB_fixed => {
                Str("VLD2q8PseudoWB_fixed")
            },
            Opcode.VLD2q8PseudoWB_register => {
                Str("VLD2q8PseudoWB_register")
            },
            Opcode.VLD2q8wb_fixed => {
                Str("VLD2q8wb_fixed")
            },
            Opcode.VLD2q8wb_register => {
                Str("VLD2q8wb_register")
            },
            Opcode.VLD3DUPd16 => {
                Str("VLD3DUPd16")
            },
            Opcode.VLD3DUPd16Pseudo => {
                Str("VLD3DUPd16Pseudo")
            },
            Opcode.VLD3DUPd16Pseudo_UPD => {
                Str("VLD3DUPd16Pseudo_UPD")
            },
            Opcode.VLD3DUPd16_UPD => {
                Str("VLD3DUPd16_UPD")
            },
            Opcode.VLD3DUPd32 => {
                Str("VLD3DUPd32")
            },
            Opcode.VLD3DUPd32Pseudo => {
                Str("VLD3DUPd32Pseudo")
            },
            Opcode.VLD3DUPd32Pseudo_UPD => {
                Str("VLD3DUPd32Pseudo_UPD")
            },
            Opcode.VLD3DUPd32_UPD => {
                Str("VLD3DUPd32_UPD")
            },
            Opcode.VLD3DUPd8 => {
                Str("VLD3DUPd8")
            },
            Opcode.VLD3DUPd8Pseudo => {
                Str("VLD3DUPd8Pseudo")
            },
            Opcode.VLD3DUPd8Pseudo_UPD => {
                Str("VLD3DUPd8Pseudo_UPD")
            },
            Opcode.VLD3DUPd8_UPD => {
                Str("VLD3DUPd8_UPD")
            },
            Opcode.VLD3DUPq16 => {
                Str("VLD3DUPq16")
            },
            _ => {
                self.name_page21()
            },
        }
    };
    func name_page21(self):Str {
        match self do {
            Opcode.VLD3DUPq16EvenPseudo => {
                Str("VLD3DUPq16EvenPseudo")
            },
            Opcode.VLD3DUPq16OddPseudo => {
                Str("VLD3DUPq16OddPseudo")
            },
            Opcode.VLD3DUPq16OddPseudo_UPD => {
                Str("VLD3DUPq16OddPseudo_UPD")
            },
            Opcode.VLD3DUPq16_UPD => {
                Str("VLD3DUPq16_UPD")
            },
            Opcode.VLD3DUPq32 => {
                Str("VLD3DUPq32")
            },
            Opcode.VLD3DUPq32EvenPseudo => {
                Str("VLD3DUPq32EvenPseudo")
            },
            Opcode.VLD3DUPq32OddPseudo => {
                Str("VLD3DUPq32OddPseudo")
            },
            Opcode.VLD3DUPq32OddPseudo_UPD => {
                Str("VLD3DUPq32OddPseudo_UPD")
            },
            Opcode.VLD3DUPq32_UPD => {
                Str("VLD3DUPq32_UPD")
            },
            Opcode.VLD3DUPq8 => {
                Str("VLD3DUPq8")
            },
            Opcode.VLD3DUPq8EvenPseudo => {
                Str("VLD3DUPq8EvenPseudo")
            },
            Opcode.VLD3DUPq8OddPseudo => {
                Str("VLD3DUPq8OddPseudo")
            },
            Opcode.VLD3DUPq8OddPseudo_UPD => {
                Str("VLD3DUPq8OddPseudo_UPD")
            },
            Opcode.VLD3DUPq8_UPD => {
                Str("VLD3DUPq8_UPD")
            },
            Opcode.VLD3LNd16 => {
                Str("VLD3LNd16")
            },
            Opcode.VLD3LNd16Pseudo => {
                Str("VLD3LNd16Pseudo")
            },
            Opcode.VLD3LNd16Pseudo_UPD => {
                Str("VLD3LNd16Pseudo_UPD")
            },
            Opcode.VLD3LNd16_UPD => {
                Str("VLD3LNd16_UPD")
            },
            Opcode.VLD3LNd32 => {
                Str("VLD3LNd32")
            },
            Opcode.VLD3LNd32Pseudo => {
                Str("VLD3LNd32Pseudo")
            },
            Opcode.VLD3LNd32Pseudo_UPD => {
                Str("VLD3LNd32Pseudo_UPD")
            },
            Opcode.VLD3LNd32_UPD => {
                Str("VLD3LNd32_UPD")
            },
            Opcode.VLD3LNd8 => {
                Str("VLD3LNd8")
            },
            Opcode.VLD3LNd8Pseudo => {
                Str("VLD3LNd8Pseudo")
            },
            Opcode.VLD3LNd8Pseudo_UPD => {
                Str("VLD3LNd8Pseudo_UPD")
            },
            Opcode.VLD3LNd8_UPD => {
                Str("VLD3LNd8_UPD")
            },
            Opcode.VLD3LNq16 => {
                Str("VLD3LNq16")
            },
            Opcode.VLD3LNq16Pseudo => {
                Str("VLD3LNq16Pseudo")
            },
            Opcode.VLD3LNq16Pseudo_UPD => {
                Str("VLD3LNq16Pseudo_UPD")
            },
            Opcode.VLD3LNq16_UPD => {
                Str("VLD3LNq16_UPD")
            },
            Opcode.VLD3LNq32 => {
                Str("VLD3LNq32")
            },
            Opcode.VLD3LNq32Pseudo => {
                Str("VLD3LNq32Pseudo")
            },
            Opcode.VLD3LNq32Pseudo_UPD => {
                Str("VLD3LNq32Pseudo_UPD")
            },
            Opcode.VLD3LNq32_UPD => {
                Str("VLD3LNq32_UPD")
            },
            Opcode.VLD3d16 => {
                Str("VLD3d16")
            },
            Opcode.VLD3d16Pseudo => {
                Str("VLD3d16Pseudo")
            },
            Opcode.VLD3d16Pseudo_UPD => {
                Str("VLD3d16Pseudo_UPD")
            },
            Opcode.VLD3d16_UPD => {
                Str("VLD3d16_UPD")
            },
            Opcode.VLD3d32 => {
                Str("VLD3d32")
            },
            Opcode.VLD3d32Pseudo => {
                Str("VLD3d32Pseudo")
            },
            Opcode.VLD3d32Pseudo_UPD => {
                Str("VLD3d32Pseudo_UPD")
            },
            Opcode.VLD3d32_UPD => {
                Str("VLD3d32_UPD")
            },
            Opcode.VLD3d8 => {
                Str("VLD3d8")
            },
            Opcode.VLD3d8Pseudo => {
                Str("VLD3d8Pseudo")
            },
            Opcode.VLD3d8Pseudo_UPD => {
                Str("VLD3d8Pseudo_UPD")
            },
            Opcode.VLD3d8_UPD => {
                Str("VLD3d8_UPD")
            },
            Opcode.VLD3q16 => {
                Str("VLD3q16")
            },
            Opcode.VLD3q16Pseudo_UPD => {
                Str("VLD3q16Pseudo_UPD")
            },
            Opcode.VLD3q16_UPD => {
                Str("VLD3q16_UPD")
            },
            Opcode.VLD3q16oddPseudo => {
                Str("VLD3q16oddPseudo")
            },
            Opcode.VLD3q16oddPseudo_UPD => {
                Str("VLD3q16oddPseudo_UPD")
            },
            Opcode.VLD3q32 => {
                Str("VLD3q32")
            },
            Opcode.VLD3q32Pseudo_UPD => {
                Str("VLD3q32Pseudo_UPD")
            },
            Opcode.VLD3q32_UPD => {
                Str("VLD3q32_UPD")
            },
            Opcode.VLD3q32oddPseudo => {
                Str("VLD3q32oddPseudo")
            },
            Opcode.VLD3q32oddPseudo_UPD => {
                Str("VLD3q32oddPseudo_UPD")
            },
            Opcode.VLD3q8 => {
                Str("VLD3q8")
            },
            Opcode.VLD3q8Pseudo_UPD => {
                Str("VLD3q8Pseudo_UPD")
            },
            Opcode.VLD3q8_UPD => {
                Str("VLD3q8_UPD")
            },
            Opcode.VLD3q8oddPseudo => {
                Str("VLD3q8oddPseudo")
            },
            Opcode.VLD3q8oddPseudo_UPD => {
                Str("VLD3q8oddPseudo_UPD")
            },
            Opcode.VLD4DUPd16 => {
                Str("VLD4DUPd16")
            },
            Opcode.VLD4DUPd16Pseudo => {
                Str("VLD4DUPd16Pseudo")
            },
            Opcode.VLD4DUPd16Pseudo_UPD => {
                Str("VLD4DUPd16Pseudo_UPD")
            },
            Opcode.VLD4DUPd16_UPD => {
                Str("VLD4DUPd16_UPD")
            },
            Opcode.VLD4DUPd32 => {
                Str("VLD4DUPd32")
            },
            Opcode.VLD4DUPd32Pseudo => {
                Str("VLD4DUPd32Pseudo")
            },
            Opcode.VLD4DUPd32Pseudo_UPD => {
                Str("VLD4DUPd32Pseudo_UPD")
            },
            Opcode.VLD4DUPd32_UPD => {
                Str("VLD4DUPd32_UPD")
            },
            Opcode.VLD4DUPd8 => {
                Str("VLD4DUPd8")
            },
            Opcode.VLD4DUPd8Pseudo => {
                Str("VLD4DUPd8Pseudo")
            },
            Opcode.VLD4DUPd8Pseudo_UPD => {
                Str("VLD4DUPd8Pseudo_UPD")
            },
            Opcode.VLD4DUPd8_UPD => {
                Str("VLD4DUPd8_UPD")
            },
            Opcode.VLD4DUPq16 => {
                Str("VLD4DUPq16")
            },
            Opcode.VLD4DUPq16EvenPseudo => {
                Str("VLD4DUPq16EvenPseudo")
            },
            Opcode.VLD4DUPq16OddPseudo => {
                Str("VLD4DUPq16OddPseudo")
            },
            Opcode.VLD4DUPq16OddPseudo_UPD => {
                Str("VLD4DUPq16OddPseudo_UPD")
            },
            Opcode.VLD4DUPq16_UPD => {
                Str("VLD4DUPq16_UPD")
            },
            Opcode.VLD4DUPq32 => {
                Str("VLD4DUPq32")
            },
            Opcode.VLD4DUPq32EvenPseudo => {
                Str("VLD4DUPq32EvenPseudo")
            },
            Opcode.VLD4DUPq32OddPseudo => {
                Str("VLD4DUPq32OddPseudo")
            },
            Opcode.VLD4DUPq32OddPseudo_UPD => {
                Str("VLD4DUPq32OddPseudo_UPD")
            },
            Opcode.VLD4DUPq32_UPD => {
                Str("VLD4DUPq32_UPD")
            },
            Opcode.VLD4DUPq8 => {
                Str("VLD4DUPq8")
            },
            Opcode.VLD4DUPq8EvenPseudo => {
                Str("VLD4DUPq8EvenPseudo")
            },
            Opcode.VLD4DUPq8OddPseudo => {
                Str("VLD4DUPq8OddPseudo")
            },
            Opcode.VLD4DUPq8OddPseudo_UPD => {
                Str("VLD4DUPq8OddPseudo_UPD")
            },
            Opcode.VLD4DUPq8_UPD => {
                Str("VLD4DUPq8_UPD")
            },
            Opcode.VLD4LNd16 => {
                Str("VLD4LNd16")
            },
            Opcode.VLD4LNd16Pseudo => {
                Str("VLD4LNd16Pseudo")
            },
            Opcode.VLD4LNd16Pseudo_UPD => {
                Str("VLD4LNd16Pseudo_UPD")
            },
            Opcode.VLD4LNd16_UPD => {
                Str("VLD4LNd16_UPD")
            },
            Opcode.VLD4LNd32 => {
                Str("VLD4LNd32")
            },
            Opcode.VLD4LNd32Pseudo => {
                Str("VLD4LNd32Pseudo")
            },
            Opcode.VLD4LNd32Pseudo_UPD => {
                Str("VLD4LNd32Pseudo_UPD")
            },
            Opcode.VLD4LNd32_UPD => {
                Str("VLD4LNd32_UPD")
            },
            Opcode.VLD4LNd8 => {
                Str("VLD4LNd8")
            },
            Opcode.VLD4LNd8Pseudo => {
                Str("VLD4LNd8Pseudo")
            },
            Opcode.VLD4LNd8Pseudo_UPD => {
                Str("VLD4LNd8Pseudo_UPD")
            },
            Opcode.VLD4LNd8_UPD => {
                Str("VLD4LNd8_UPD")
            },
            Opcode.VLD4LNq16 => {
                Str("VLD4LNq16")
            },
            Opcode.VLD4LNq16Pseudo => {
                Str("VLD4LNq16Pseudo")
            },
            Opcode.VLD4LNq16Pseudo_UPD => {
                Str("VLD4LNq16Pseudo_UPD")
            },
            Opcode.VLD4LNq16_UPD => {
                Str("VLD4LNq16_UPD")
            },
            Opcode.VLD4LNq32 => {
                Str("VLD4LNq32")
            },
            Opcode.VLD4LNq32Pseudo => {
                Str("VLD4LNq32Pseudo")
            },
            Opcode.VLD4LNq32Pseudo_UPD => {
                Str("VLD4LNq32Pseudo_UPD")
            },
            Opcode.VLD4LNq32_UPD => {
                Str("VLD4LNq32_UPD")
            },
            Opcode.VLD4d16 => {
                Str("VLD4d16")
            },
            Opcode.VLD4d16Pseudo => {
                Str("VLD4d16Pseudo")
            },
            Opcode.VLD4d16Pseudo_UPD => {
                Str("VLD4d16Pseudo_UPD")
            },
            Opcode.VLD4d16_UPD => {
                Str("VLD4d16_UPD")
            },
            Opcode.VLD4d32 => {
                Str("VLD4d32")
            },
            Opcode.VLD4d32Pseudo => {
                Str("VLD4d32Pseudo")
            },
            Opcode.VLD4d32Pseudo_UPD => {
                Str("VLD4d32Pseudo_UPD")
            },
            Opcode.VLD4d32_UPD => {
                Str("VLD4d32_UPD")
            },
            Opcode.VLD4d8 => {
                Str("VLD4d8")
            },
            Opcode.VLD4d8Pseudo => {
                Str("VLD4d8Pseudo")
            },
            Opcode.VLD4d8Pseudo_UPD => {
                Str("VLD4d8Pseudo_UPD")
            },
            Opcode.VLD4d8_UPD => {
                Str("VLD4d8_UPD")
            },
            Opcode.VLD4q16 => {
                Str("VLD4q16")
            },
            Opcode.VLD4q16Pseudo_UPD => {
                Str("VLD4q16Pseudo_UPD")
            },
            Opcode.VLD4q16_UPD => {
                Str("VLD4q16_UPD")
            },
            Opcode.VLD4q16oddPseudo => {
                Str("VLD4q16oddPseudo")
            },
            Opcode.VLD4q16oddPseudo_UPD => {
                Str("VLD4q16oddPseudo_UPD")
            },
            Opcode.VLD4q32 => {
                Str("VLD4q32")
            },
            Opcode.VLD4q32Pseudo_UPD => {
                Str("VLD4q32Pseudo_UPD")
            },
            Opcode.VLD4q32_UPD => {
                Str("VLD4q32_UPD")
            },
            _ => {
                self.name_page22()
            },
        }
    };
    func name_page22(self):Str {
        match self do {
            Opcode.VLD4q32oddPseudo => {
                Str("VLD4q32oddPseudo")
            },
            Opcode.VLD4q32oddPseudo_UPD => {
                Str("VLD4q32oddPseudo_UPD")
            },
            Opcode.VLD4q8 => {
                Str("VLD4q8")
            },
            Opcode.VLD4q8Pseudo_UPD => {
                Str("VLD4q8Pseudo_UPD")
            },
            Opcode.VLD4q8_UPD => {
                Str("VLD4q8_UPD")
            },
            Opcode.VLD4q8oddPseudo => {
                Str("VLD4q8oddPseudo")
            },
            Opcode.VLD4q8oddPseudo_UPD => {
                Str("VLD4q8oddPseudo_UPD")
            },
            Opcode.VLDMDDB_UPD => {
                Str("VLDMDDB_UPD")
            },
            Opcode.VLDMDIA => {
                Str("VLDMDIA")
            },
            Opcode.VLDMDIA_UPD => {
                Str("VLDMDIA_UPD")
            },
            Opcode.VLDMQIA => {
                Str("VLDMQIA")
            },
            Opcode.VLDMSDB_UPD => {
                Str("VLDMSDB_UPD")
            },
            Opcode.VLDMSIA => {
                Str("VLDMSIA")
            },
            Opcode.VLDMSIA_UPD => {
                Str("VLDMSIA_UPD")
            },
            Opcode.VLDRD => {
                Str("VLDRD")
            },
            Opcode.VLDRH => {
                Str("VLDRH")
            },
            Opcode.VLDRS => {
                Str("VLDRS")
            },
            Opcode.VLDR_FPCXTNS_off => {
                Str("VLDR_FPCXTNS_off")
            },
            Opcode.VLDR_FPCXTNS_post => {
                Str("VLDR_FPCXTNS_post")
            },
            Opcode.VLDR_FPCXTNS_pre => {
                Str("VLDR_FPCXTNS_pre")
            },
            Opcode.VLDR_FPCXTS_off => {
                Str("VLDR_FPCXTS_off")
            },
            Opcode.VLDR_FPCXTS_post => {
                Str("VLDR_FPCXTS_post")
            },
            Opcode.VLDR_FPCXTS_pre => {
                Str("VLDR_FPCXTS_pre")
            },
            Opcode.VLDR_FPSCR_NZCVQC_off => {
                Str("VLDR_FPSCR_NZCVQC_off")
            },
            Opcode.VLDR_FPSCR_NZCVQC_post => {
                Str("VLDR_FPSCR_NZCVQC_post")
            },
            Opcode.VLDR_FPSCR_NZCVQC_pre => {
                Str("VLDR_FPSCR_NZCVQC_pre")
            },
            Opcode.VLDR_FPSCR_off => {
                Str("VLDR_FPSCR_off")
            },
            Opcode.VLDR_FPSCR_post => {
                Str("VLDR_FPSCR_post")
            },
            Opcode.VLDR_FPSCR_pre => {
                Str("VLDR_FPSCR_pre")
            },
            Opcode.VLDR_P0_off => {
                Str("VLDR_P0_off")
            },
            Opcode.VLDR_P0_post => {
                Str("VLDR_P0_post")
            },
            Opcode.VLDR_P0_pre => {
                Str("VLDR_P0_pre")
            },
            Opcode.VLDR_VPR_off => {
                Str("VLDR_VPR_off")
            },
            Opcode.VLDR_VPR_post => {
                Str("VLDR_VPR_post")
            },
            Opcode.VLDR_VPR_pre => {
                Str("VLDR_VPR_pre")
            },
            Opcode.VLLDM => {
                Str("VLLDM")
            },
            Opcode.VLSTM => {
                Str("VLSTM")
            },
            Opcode.VMAXfd => {
                Str("VMAXfd")
            },
            Opcode.VMAXfq => {
                Str("VMAXfq")
            },
            Opcode.VMAXhd => {
                Str("VMAXhd")
            },
            Opcode.VMAXhq => {
                Str("VMAXhq")
            },
            Opcode.VMAXsv16i8 => {
                Str("VMAXsv16i8")
            },
            Opcode.VMAXsv2i32 => {
                Str("VMAXsv2i32")
            },
            Opcode.VMAXsv4i16 => {
                Str("VMAXsv4i16")
            },
            Opcode.VMAXsv4i32 => {
                Str("VMAXsv4i32")
            },
            Opcode.VMAXsv8i16 => {
                Str("VMAXsv8i16")
            },
            Opcode.VMAXsv8i8 => {
                Str("VMAXsv8i8")
            },
            Opcode.VMAXuv16i8 => {
                Str("VMAXuv16i8")
            },
            Opcode.VMAXuv2i32 => {
                Str("VMAXuv2i32")
            },
            Opcode.VMAXuv4i16 => {
                Str("VMAXuv4i16")
            },
            Opcode.VMAXuv4i32 => {
                Str("VMAXuv4i32")
            },
            Opcode.VMAXuv8i16 => {
                Str("VMAXuv8i16")
            },
            Opcode.VMAXuv8i8 => {
                Str("VMAXuv8i8")
            },
            Opcode.VMINfd => {
                Str("VMINfd")
            },
            Opcode.VMINfq => {
                Str("VMINfq")
            },
            Opcode.VMINhd => {
                Str("VMINhd")
            },
            Opcode.VMINhq => {
                Str("VMINhq")
            },
            Opcode.VMINsv16i8 => {
                Str("VMINsv16i8")
            },
            Opcode.VMINsv2i32 => {
                Str("VMINsv2i32")
            },
            Opcode.VMINsv4i16 => {
                Str("VMINsv4i16")
            },
            Opcode.VMINsv4i32 => {
                Str("VMINsv4i32")
            },
            Opcode.VMINsv8i16 => {
                Str("VMINsv8i16")
            },
            Opcode.VMINsv8i8 => {
                Str("VMINsv8i8")
            },
            Opcode.VMINuv16i8 => {
                Str("VMINuv16i8")
            },
            Opcode.VMINuv2i32 => {
                Str("VMINuv2i32")
            },
            Opcode.VMINuv4i16 => {
                Str("VMINuv4i16")
            },
            Opcode.VMINuv4i32 => {
                Str("VMINuv4i32")
            },
            Opcode.VMINuv8i16 => {
                Str("VMINuv8i16")
            },
            Opcode.VMINuv8i8 => {
                Str("VMINuv8i8")
            },
            Opcode.VMLAD => {
                Str("VMLAD")
            },
            Opcode.VMLAH => {
                Str("VMLAH")
            },
            Opcode.VMLALslsv2i32 => {
                Str("VMLALslsv2i32")
            },
            Opcode.VMLALslsv4i16 => {
                Str("VMLALslsv4i16")
            },
            Opcode.VMLALsluv2i32 => {
                Str("VMLALsluv2i32")
            },
            Opcode.VMLALsluv4i16 => {
                Str("VMLALsluv4i16")
            },
            Opcode.VMLALsv2i64 => {
                Str("VMLALsv2i64")
            },
            Opcode.VMLALsv4i32 => {
                Str("VMLALsv4i32")
            },
            Opcode.VMLALsv8i16 => {
                Str("VMLALsv8i16")
            },
            Opcode.VMLALuv2i64 => {
                Str("VMLALuv2i64")
            },
            Opcode.VMLALuv4i32 => {
                Str("VMLALuv4i32")
            },
            Opcode.VMLALuv8i16 => {
                Str("VMLALuv8i16")
            },
            Opcode.VMLAS => {
                Str("VMLAS")
            },
            Opcode.VMLAfd => {
                Str("VMLAfd")
            },
            Opcode.VMLAfq => {
                Str("VMLAfq")
            },
            Opcode.VMLAhd => {
                Str("VMLAhd")
            },
            Opcode.VMLAhq => {
                Str("VMLAhq")
            },
            Opcode.VMLAslfd => {
                Str("VMLAslfd")
            },
            Opcode.VMLAslfq => {
                Str("VMLAslfq")
            },
            Opcode.VMLAslhd => {
                Str("VMLAslhd")
            },
            Opcode.VMLAslhq => {
                Str("VMLAslhq")
            },
            Opcode.VMLAslv2i32 => {
                Str("VMLAslv2i32")
            },
            Opcode.VMLAslv4i16 => {
                Str("VMLAslv4i16")
            },
            Opcode.VMLAslv4i32 => {
                Str("VMLAslv4i32")
            },
            Opcode.VMLAslv8i16 => {
                Str("VMLAslv8i16")
            },
            Opcode.VMLAv16i8 => {
                Str("VMLAv16i8")
            },
            Opcode.VMLAv2i32 => {
                Str("VMLAv2i32")
            },
            Opcode.VMLAv4i16 => {
                Str("VMLAv4i16")
            },
            Opcode.VMLAv4i32 => {
                Str("VMLAv4i32")
            },
            Opcode.VMLAv8i16 => {
                Str("VMLAv8i16")
            },
            Opcode.VMLAv8i8 => {
                Str("VMLAv8i8")
            },
            Opcode.VMLSD => {
                Str("VMLSD")
            },
            Opcode.VMLSH => {
                Str("VMLSH")
            },
            Opcode.VMLSLslsv2i32 => {
                Str("VMLSLslsv2i32")
            },
            Opcode.VMLSLslsv4i16 => {
                Str("VMLSLslsv4i16")
            },
            Opcode.VMLSLsluv2i32 => {
                Str("VMLSLsluv2i32")
            },
            Opcode.VMLSLsluv4i16 => {
                Str("VMLSLsluv4i16")
            },
            Opcode.VMLSLsv2i64 => {
                Str("VMLSLsv2i64")
            },
            Opcode.VMLSLsv4i32 => {
                Str("VMLSLsv4i32")
            },
            Opcode.VMLSLsv8i16 => {
                Str("VMLSLsv8i16")
            },
            Opcode.VMLSLuv2i64 => {
                Str("VMLSLuv2i64")
            },
            Opcode.VMLSLuv4i32 => {
                Str("VMLSLuv4i32")
            },
            Opcode.VMLSLuv8i16 => {
                Str("VMLSLuv8i16")
            },
            Opcode.VMLSS => {
                Str("VMLSS")
            },
            Opcode.VMLSfd => {
                Str("VMLSfd")
            },
            Opcode.VMLSfq => {
                Str("VMLSfq")
            },
            Opcode.VMLShd => {
                Str("VMLShd")
            },
            Opcode.VMLShq => {
                Str("VMLShq")
            },
            Opcode.VMLSslfd => {
                Str("VMLSslfd")
            },
            Opcode.VMLSslfq => {
                Str("VMLSslfq")
            },
            Opcode.VMLSslhd => {
                Str("VMLSslhd")
            },
            Opcode.VMLSslhq => {
                Str("VMLSslhq")
            },
            Opcode.VMLSslv2i32 => {
                Str("VMLSslv2i32")
            },
            Opcode.VMLSslv4i16 => {
                Str("VMLSslv4i16")
            },
            Opcode.VMLSslv4i32 => {
                Str("VMLSslv4i32")
            },
            Opcode.VMLSslv8i16 => {
                Str("VMLSslv8i16")
            },
            Opcode.VMLSv16i8 => {
                Str("VMLSv16i8")
            },
            Opcode.VMLSv2i32 => {
                Str("VMLSv2i32")
            },
            Opcode.VMLSv4i16 => {
                Str("VMLSv4i16")
            },
            _ => {
                self.name_page23()
            },
        }
    };
    func name_page23(self):Str {
        match self do {
            Opcode.VMLSv4i32 => {
                Str("VMLSv4i32")
            },
            Opcode.VMLSv8i16 => {
                Str("VMLSv8i16")
            },
            Opcode.VMLSv8i8 => {
                Str("VMLSv8i8")
            },
            Opcode.VMMLA => {
                Str("VMMLA")
            },
            Opcode.VMOVD => {
                Str("VMOVD")
            },
            Opcode.VMOVDRR => {
                Str("VMOVDRR")
            },
            Opcode.VMOVH => {
                Str("VMOVH")
            },
            Opcode.VMOVHR => {
                Str("VMOVHR")
            },
            Opcode.VMOVLsv2i64 => {
                Str("VMOVLsv2i64")
            },
            Opcode.VMOVLsv4i32 => {
                Str("VMOVLsv4i32")
            },
            Opcode.VMOVLsv8i16 => {
                Str("VMOVLsv8i16")
            },
            Opcode.VMOVLuv2i64 => {
                Str("VMOVLuv2i64")
            },
            Opcode.VMOVLuv4i32 => {
                Str("VMOVLuv4i32")
            },
            Opcode.VMOVLuv8i16 => {
                Str("VMOVLuv8i16")
            },
            Opcode.VMOVNv2i32 => {
                Str("VMOVNv2i32")
            },
            Opcode.VMOVNv4i16 => {
                Str("VMOVNv4i16")
            },
            Opcode.VMOVNv8i8 => {
                Str("VMOVNv8i8")
            },
            Opcode.VMOVRH => {
                Str("VMOVRH")
            },
            Opcode.VMOVRRD => {
                Str("VMOVRRD")
            },
            Opcode.VMOVRRS => {
                Str("VMOVRRS")
            },
            Opcode.VMOVRS => {
                Str("VMOVRS")
            },
            Opcode.VMOVS => {
                Str("VMOVS")
            },
            Opcode.VMOVSR => {
                Str("VMOVSR")
            },
            Opcode.VMOVSRR => {
                Str("VMOVSRR")
            },
            Opcode.VMOVv16i8 => {
                Str("VMOVv16i8")
            },
            Opcode.VMOVv1i64 => {
                Str("VMOVv1i64")
            },
            Opcode.VMOVv2f32 => {
                Str("VMOVv2f32")
            },
            Opcode.VMOVv2i32 => {
                Str("VMOVv2i32")
            },
            Opcode.VMOVv2i64 => {
                Str("VMOVv2i64")
            },
            Opcode.VMOVv4f32 => {
                Str("VMOVv4f32")
            },
            Opcode.VMOVv4i16 => {
                Str("VMOVv4i16")
            },
            Opcode.VMOVv4i32 => {
                Str("VMOVv4i32")
            },
            Opcode.VMOVv8i16 => {
                Str("VMOVv8i16")
            },
            Opcode.VMOVv8i8 => {
                Str("VMOVv8i8")
            },
            Opcode.VMRS => {
                Str("VMRS")
            },
            Opcode.VMRS_FPCXTNS => {
                Str("VMRS_FPCXTNS")
            },
            Opcode.VMRS_FPCXTS => {
                Str("VMRS_FPCXTS")
            },
            Opcode.VMRS_FPEXC => {
                Str("VMRS_FPEXC")
            },
            Opcode.VMRS_FPINST => {
                Str("VMRS_FPINST")
            },
            Opcode.VMRS_FPINST2 => {
                Str("VMRS_FPINST2")
            },
            Opcode.VMRS_FPSCR_NZCVQC => {
                Str("VMRS_FPSCR_NZCVQC")
            },
            Opcode.VMRS_FPSID => {
                Str("VMRS_FPSID")
            },
            Opcode.VMRS_MVFR0 => {
                Str("VMRS_MVFR0")
            },
            Opcode.VMRS_MVFR1 => {
                Str("VMRS_MVFR1")
            },
            Opcode.VMRS_MVFR2 => {
                Str("VMRS_MVFR2")
            },
            Opcode.VMRS_P0 => {
                Str("VMRS_P0")
            },
            Opcode.VMRS_VPR => {
                Str("VMRS_VPR")
            },
            Opcode.VMSR => {
                Str("VMSR")
            },
            Opcode.VMSR_FPCXTNS => {
                Str("VMSR_FPCXTNS")
            },
            Opcode.VMSR_FPCXTS => {
                Str("VMSR_FPCXTS")
            },
            Opcode.VMSR_FPEXC => {
                Str("VMSR_FPEXC")
            },
            Opcode.VMSR_FPINST => {
                Str("VMSR_FPINST")
            },
            Opcode.VMSR_FPINST2 => {
                Str("VMSR_FPINST2")
            },
            Opcode.VMSR_FPSCR_NZCVQC => {
                Str("VMSR_FPSCR_NZCVQC")
            },
            Opcode.VMSR_FPSID => {
                Str("VMSR_FPSID")
            },
            Opcode.VMSR_P0 => {
                Str("VMSR_P0")
            },
            Opcode.VMSR_VPR => {
                Str("VMSR_VPR")
            },
            Opcode.VMULD => {
                Str("VMULD")
            },
            Opcode.VMULH => {
                Str("VMULH")
            },
            Opcode.VMULLp64 => {
                Str("VMULLp64")
            },
            Opcode.VMULLp8 => {
                Str("VMULLp8")
            },
            Opcode.VMULLslsv2i32 => {
                Str("VMULLslsv2i32")
            },
            Opcode.VMULLslsv4i16 => {
                Str("VMULLslsv4i16")
            },
            Opcode.VMULLsluv2i32 => {
                Str("VMULLsluv2i32")
            },
            Opcode.VMULLsluv4i16 => {
                Str("VMULLsluv4i16")
            },
            Opcode.VMULLsv2i64 => {
                Str("VMULLsv2i64")
            },
            Opcode.VMULLsv4i32 => {
                Str("VMULLsv4i32")
            },
            Opcode.VMULLsv8i16 => {
                Str("VMULLsv8i16")
            },
            Opcode.VMULLuv2i64 => {
                Str("VMULLuv2i64")
            },
            Opcode.VMULLuv4i32 => {
                Str("VMULLuv4i32")
            },
            Opcode.VMULLuv8i16 => {
                Str("VMULLuv8i16")
            },
            Opcode.VMULS => {
                Str("VMULS")
            },
            Opcode.VMULfd => {
                Str("VMULfd")
            },
            Opcode.VMULfq => {
                Str("VMULfq")
            },
            Opcode.VMULhd => {
                Str("VMULhd")
            },
            Opcode.VMULhq => {
                Str("VMULhq")
            },
            Opcode.VMULpd => {
                Str("VMULpd")
            },
            Opcode.VMULpq => {
                Str("VMULpq")
            },
            Opcode.VMULslfd => {
                Str("VMULslfd")
            },
            Opcode.VMULslfq => {
                Str("VMULslfq")
            },
            Opcode.VMULslhd => {
                Str("VMULslhd")
            },
            Opcode.VMULslhq => {
                Str("VMULslhq")
            },
            Opcode.VMULslv2i32 => {
                Str("VMULslv2i32")
            },
            Opcode.VMULslv4i16 => {
                Str("VMULslv4i16")
            },
            Opcode.VMULslv4i32 => {
                Str("VMULslv4i32")
            },
            Opcode.VMULslv8i16 => {
                Str("VMULslv8i16")
            },
            Opcode.VMULv16i8 => {
                Str("VMULv16i8")
            },
            Opcode.VMULv2i32 => {
                Str("VMULv2i32")
            },
            Opcode.VMULv4i16 => {
                Str("VMULv4i16")
            },
            Opcode.VMULv4i32 => {
                Str("VMULv4i32")
            },
            Opcode.VMULv8i16 => {
                Str("VMULv8i16")
            },
            Opcode.VMULv8i8 => {
                Str("VMULv8i8")
            },
            Opcode.VMVNd => {
                Str("VMVNd")
            },
            Opcode.VMVNq => {
                Str("VMVNq")
            },
            Opcode.VMVNv2i32 => {
                Str("VMVNv2i32")
            },
            Opcode.VMVNv4i16 => {
                Str("VMVNv4i16")
            },
            Opcode.VMVNv4i32 => {
                Str("VMVNv4i32")
            },
            Opcode.VMVNv8i16 => {
                Str("VMVNv8i16")
            },
            Opcode.VNEGD => {
                Str("VNEGD")
            },
            Opcode.VNEGH => {
                Str("VNEGH")
            },
            Opcode.VNEGS => {
                Str("VNEGS")
            },
            Opcode.VNEGf32q => {
                Str("VNEGf32q")
            },
            Opcode.VNEGfd => {
                Str("VNEGfd")
            },
            Opcode.VNEGhd => {
                Str("VNEGhd")
            },
            Opcode.VNEGhq => {
                Str("VNEGhq")
            },
            Opcode.VNEGs16d => {
                Str("VNEGs16d")
            },
            Opcode.VNEGs16q => {
                Str("VNEGs16q")
            },
            Opcode.VNEGs32d => {
                Str("VNEGs32d")
            },
            Opcode.VNEGs32q => {
                Str("VNEGs32q")
            },
            Opcode.VNEGs8d => {
                Str("VNEGs8d")
            },
            Opcode.VNEGs8q => {
                Str("VNEGs8q")
            },
            Opcode.VNMLAD => {
                Str("VNMLAD")
            },
            Opcode.VNMLAH => {
                Str("VNMLAH")
            },
            Opcode.VNMLAS => {
                Str("VNMLAS")
            },
            Opcode.VNMLSD => {
                Str("VNMLSD")
            },
            Opcode.VNMLSH => {
                Str("VNMLSH")
            },
            Opcode.VNMLSS => {
                Str("VNMLSS")
            },
            Opcode.VNMULD => {
                Str("VNMULD")
            },
            Opcode.VNMULH => {
                Str("VNMULH")
            },
            Opcode.VNMULS => {
                Str("VNMULS")
            },
            Opcode.VORNd => {
                Str("VORNd")
            },
            Opcode.VORNq => {
                Str("VORNq")
            },
            Opcode.VORRd => {
                Str("VORRd")
            },
            Opcode.VORRiv2i32 => {
                Str("VORRiv2i32")
            },
            Opcode.VORRiv4i16 => {
                Str("VORRiv4i16")
            },
            Opcode.VORRiv4i32 => {
                Str("VORRiv4i32")
            },
            Opcode.VORRiv8i16 => {
                Str("VORRiv8i16")
            },
            Opcode.VORRq => {
                Str("VORRq")
            },
            _ => {
                self.name_page24()
            },
        }
    };
    func name_page24(self):Str {
        match self do {
            Opcode.VPADALsv16i8 => {
                Str("VPADALsv16i8")
            },
            Opcode.VPADALsv2i32 => {
                Str("VPADALsv2i32")
            },
            Opcode.VPADALsv4i16 => {
                Str("VPADALsv4i16")
            },
            Opcode.VPADALsv4i32 => {
                Str("VPADALsv4i32")
            },
            Opcode.VPADALsv8i16 => {
                Str("VPADALsv8i16")
            },
            Opcode.VPADALsv8i8 => {
                Str("VPADALsv8i8")
            },
            Opcode.VPADALuv16i8 => {
                Str("VPADALuv16i8")
            },
            Opcode.VPADALuv2i32 => {
                Str("VPADALuv2i32")
            },
            Opcode.VPADALuv4i16 => {
                Str("VPADALuv4i16")
            },
            Opcode.VPADALuv4i32 => {
                Str("VPADALuv4i32")
            },
            Opcode.VPADALuv8i16 => {
                Str("VPADALuv8i16")
            },
            Opcode.VPADALuv8i8 => {
                Str("VPADALuv8i8")
            },
            Opcode.VPADDLsv16i8 => {
                Str("VPADDLsv16i8")
            },
            Opcode.VPADDLsv2i32 => {
                Str("VPADDLsv2i32")
            },
            Opcode.VPADDLsv4i16 => {
                Str("VPADDLsv4i16")
            },
            Opcode.VPADDLsv4i32 => {
                Str("VPADDLsv4i32")
            },
            Opcode.VPADDLsv8i16 => {
                Str("VPADDLsv8i16")
            },
            Opcode.VPADDLsv8i8 => {
                Str("VPADDLsv8i8")
            },
            Opcode.VPADDLuv16i8 => {
                Str("VPADDLuv16i8")
            },
            Opcode.VPADDLuv2i32 => {
                Str("VPADDLuv2i32")
            },
            Opcode.VPADDLuv4i16 => {
                Str("VPADDLuv4i16")
            },
            Opcode.VPADDLuv4i32 => {
                Str("VPADDLuv4i32")
            },
            Opcode.VPADDLuv8i16 => {
                Str("VPADDLuv8i16")
            },
            Opcode.VPADDLuv8i8 => {
                Str("VPADDLuv8i8")
            },
            Opcode.VPADDf => {
                Str("VPADDf")
            },
            Opcode.VPADDh => {
                Str("VPADDh")
            },
            Opcode.VPADDi16 => {
                Str("VPADDi16")
            },
            Opcode.VPADDi32 => {
                Str("VPADDi32")
            },
            Opcode.VPADDi8 => {
                Str("VPADDi8")
            },
            Opcode.VPMAXf => {
                Str("VPMAXf")
            },
            Opcode.VPMAXh => {
                Str("VPMAXh")
            },
            Opcode.VPMAXs16 => {
                Str("VPMAXs16")
            },
            Opcode.VPMAXs32 => {
                Str("VPMAXs32")
            },
            Opcode.VPMAXs8 => {
                Str("VPMAXs8")
            },
            Opcode.VPMAXu16 => {
                Str("VPMAXu16")
            },
            Opcode.VPMAXu32 => {
                Str("VPMAXu32")
            },
            Opcode.VPMAXu8 => {
                Str("VPMAXu8")
            },
            Opcode.VPMINf => {
                Str("VPMINf")
            },
            Opcode.VPMINh => {
                Str("VPMINh")
            },
            Opcode.VPMINs16 => {
                Str("VPMINs16")
            },
            Opcode.VPMINs32 => {
                Str("VPMINs32")
            },
            Opcode.VPMINs8 => {
                Str("VPMINs8")
            },
            Opcode.VPMINu16 => {
                Str("VPMINu16")
            },
            Opcode.VPMINu32 => {
                Str("VPMINu32")
            },
            Opcode.VPMINu8 => {
                Str("VPMINu8")
            },
            Opcode.VQABSv16i8 => {
                Str("VQABSv16i8")
            },
            Opcode.VQABSv2i32 => {
                Str("VQABSv2i32")
            },
            Opcode.VQABSv4i16 => {
                Str("VQABSv4i16")
            },
            Opcode.VQABSv4i32 => {
                Str("VQABSv4i32")
            },
            Opcode.VQABSv8i16 => {
                Str("VQABSv8i16")
            },
            Opcode.VQABSv8i8 => {
                Str("VQABSv8i8")
            },
            Opcode.VQADDsv16i8 => {
                Str("VQADDsv16i8")
            },
            Opcode.VQADDsv1i64 => {
                Str("VQADDsv1i64")
            },
            Opcode.VQADDsv2i32 => {
                Str("VQADDsv2i32")
            },
            Opcode.VQADDsv2i64 => {
                Str("VQADDsv2i64")
            },
            Opcode.VQADDsv4i16 => {
                Str("VQADDsv4i16")
            },
            Opcode.VQADDsv4i32 => {
                Str("VQADDsv4i32")
            },
            Opcode.VQADDsv8i16 => {
                Str("VQADDsv8i16")
            },
            Opcode.VQADDsv8i8 => {
                Str("VQADDsv8i8")
            },
            Opcode.VQADDuv16i8 => {
                Str("VQADDuv16i8")
            },
            Opcode.VQADDuv1i64 => {
                Str("VQADDuv1i64")
            },
            Opcode.VQADDuv2i32 => {
                Str("VQADDuv2i32")
            },
            Opcode.VQADDuv2i64 => {
                Str("VQADDuv2i64")
            },
            Opcode.VQADDuv4i16 => {
                Str("VQADDuv4i16")
            },
            Opcode.VQADDuv4i32 => {
                Str("VQADDuv4i32")
            },
            Opcode.VQADDuv8i16 => {
                Str("VQADDuv8i16")
            },
            Opcode.VQADDuv8i8 => {
                Str("VQADDuv8i8")
            },
            Opcode.VQDMLALslv2i32 => {
                Str("VQDMLALslv2i32")
            },
            Opcode.VQDMLALslv4i16 => {
                Str("VQDMLALslv4i16")
            },
            Opcode.VQDMLALv2i64 => {
                Str("VQDMLALv2i64")
            },
            Opcode.VQDMLALv4i32 => {
                Str("VQDMLALv4i32")
            },
            Opcode.VQDMLSLslv2i32 => {
                Str("VQDMLSLslv2i32")
            },
            Opcode.VQDMLSLslv4i16 => {
                Str("VQDMLSLslv4i16")
            },
            Opcode.VQDMLSLv2i64 => {
                Str("VQDMLSLv2i64")
            },
            Opcode.VQDMLSLv4i32 => {
                Str("VQDMLSLv4i32")
            },
            Opcode.VQDMULHslv2i32 => {
                Str("VQDMULHslv2i32")
            },
            Opcode.VQDMULHslv4i16 => {
                Str("VQDMULHslv4i16")
            },
            Opcode.VQDMULHslv4i32 => {
                Str("VQDMULHslv4i32")
            },
            Opcode.VQDMULHslv8i16 => {
                Str("VQDMULHslv8i16")
            },
            Opcode.VQDMULHv2i32 => {
                Str("VQDMULHv2i32")
            },
            Opcode.VQDMULHv4i16 => {
                Str("VQDMULHv4i16")
            },
            Opcode.VQDMULHv4i32 => {
                Str("VQDMULHv4i32")
            },
            Opcode.VQDMULHv8i16 => {
                Str("VQDMULHv8i16")
            },
            Opcode.VQDMULLslv2i32 => {
                Str("VQDMULLslv2i32")
            },
            Opcode.VQDMULLslv4i16 => {
                Str("VQDMULLslv4i16")
            },
            Opcode.VQDMULLv2i64 => {
                Str("VQDMULLv2i64")
            },
            Opcode.VQDMULLv4i32 => {
                Str("VQDMULLv4i32")
            },
            Opcode.VQMOVNsuv2i32 => {
                Str("VQMOVNsuv2i32")
            },
            Opcode.VQMOVNsuv4i16 => {
                Str("VQMOVNsuv4i16")
            },
            Opcode.VQMOVNsuv8i8 => {
                Str("VQMOVNsuv8i8")
            },
            Opcode.VQMOVNsv2i32 => {
                Str("VQMOVNsv2i32")
            },
            Opcode.VQMOVNsv4i16 => {
                Str("VQMOVNsv4i16")
            },
            Opcode.VQMOVNsv8i8 => {
                Str("VQMOVNsv8i8")
            },
            Opcode.VQMOVNuv2i32 => {
                Str("VQMOVNuv2i32")
            },
            Opcode.VQMOVNuv4i16 => {
                Str("VQMOVNuv4i16")
            },
            Opcode.VQMOVNuv8i8 => {
                Str("VQMOVNuv8i8")
            },
            Opcode.VQNEGv16i8 => {
                Str("VQNEGv16i8")
            },
            Opcode.VQNEGv2i32 => {
                Str("VQNEGv2i32")
            },
            Opcode.VQNEGv4i16 => {
                Str("VQNEGv4i16")
            },
            Opcode.VQNEGv4i32 => {
                Str("VQNEGv4i32")
            },
            Opcode.VQNEGv8i16 => {
                Str("VQNEGv8i16")
            },
            Opcode.VQNEGv8i8 => {
                Str("VQNEGv8i8")
            },
            Opcode.VQRDMLAHslv2i32 => {
                Str("VQRDMLAHslv2i32")
            },
            Opcode.VQRDMLAHslv4i16 => {
                Str("VQRDMLAHslv4i16")
            },
            Opcode.VQRDMLAHslv4i32 => {
                Str("VQRDMLAHslv4i32")
            },
            Opcode.VQRDMLAHslv8i16 => {
                Str("VQRDMLAHslv8i16")
            },
            Opcode.VQRDMLAHv2i32 => {
                Str("VQRDMLAHv2i32")
            },
            Opcode.VQRDMLAHv4i16 => {
                Str("VQRDMLAHv4i16")
            },
            Opcode.VQRDMLAHv4i32 => {
                Str("VQRDMLAHv4i32")
            },
            Opcode.VQRDMLAHv8i16 => {
                Str("VQRDMLAHv8i16")
            },
            Opcode.VQRDMLSHslv2i32 => {
                Str("VQRDMLSHslv2i32")
            },
            Opcode.VQRDMLSHslv4i16 => {
                Str("VQRDMLSHslv4i16")
            },
            Opcode.VQRDMLSHslv4i32 => {
                Str("VQRDMLSHslv4i32")
            },
            Opcode.VQRDMLSHslv8i16 => {
                Str("VQRDMLSHslv8i16")
            },
            Opcode.VQRDMLSHv2i32 => {
                Str("VQRDMLSHv2i32")
            },
            Opcode.VQRDMLSHv4i16 => {
                Str("VQRDMLSHv4i16")
            },
            Opcode.VQRDMLSHv4i32 => {
                Str("VQRDMLSHv4i32")
            },
            Opcode.VQRDMLSHv8i16 => {
                Str("VQRDMLSHv8i16")
            },
            Opcode.VQRDMULHslv2i32 => {
                Str("VQRDMULHslv2i32")
            },
            Opcode.VQRDMULHslv4i16 => {
                Str("VQRDMULHslv4i16")
            },
            Opcode.VQRDMULHslv4i32 => {
                Str("VQRDMULHslv4i32")
            },
            Opcode.VQRDMULHslv8i16 => {
                Str("VQRDMULHslv8i16")
            },
            Opcode.VQRDMULHv2i32 => {
                Str("VQRDMULHv2i32")
            },
            Opcode.VQRDMULHv4i16 => {
                Str("VQRDMULHv4i16")
            },
            Opcode.VQRDMULHv4i32 => {
                Str("VQRDMULHv4i32")
            },
            Opcode.VQRDMULHv8i16 => {
                Str("VQRDMULHv8i16")
            },
            Opcode.VQRSHLsv16i8 => {
                Str("VQRSHLsv16i8")
            },
            Opcode.VQRSHLsv1i64 => {
                Str("VQRSHLsv1i64")
            },
            _ => {
                self.name_page25()
            },
        }
    };
    func name_page25(self):Str {
        match self do {
            Opcode.VQRSHLsv2i32 => {
                Str("VQRSHLsv2i32")
            },
            Opcode.VQRSHLsv2i64 => {
                Str("VQRSHLsv2i64")
            },
            Opcode.VQRSHLsv4i16 => {
                Str("VQRSHLsv4i16")
            },
            Opcode.VQRSHLsv4i32 => {
                Str("VQRSHLsv4i32")
            },
            Opcode.VQRSHLsv8i16 => {
                Str("VQRSHLsv8i16")
            },
            Opcode.VQRSHLsv8i8 => {
                Str("VQRSHLsv8i8")
            },
            Opcode.VQRSHLuv16i8 => {
                Str("VQRSHLuv16i8")
            },
            Opcode.VQRSHLuv1i64 => {
                Str("VQRSHLuv1i64")
            },
            Opcode.VQRSHLuv2i32 => {
                Str("VQRSHLuv2i32")
            },
            Opcode.VQRSHLuv2i64 => {
                Str("VQRSHLuv2i64")
            },
            Opcode.VQRSHLuv4i16 => {
                Str("VQRSHLuv4i16")
            },
            Opcode.VQRSHLuv4i32 => {
                Str("VQRSHLuv4i32")
            },
            Opcode.VQRSHLuv8i16 => {
                Str("VQRSHLuv8i16")
            },
            Opcode.VQRSHLuv8i8 => {
                Str("VQRSHLuv8i8")
            },
            Opcode.VQRSHRNsv2i32 => {
                Str("VQRSHRNsv2i32")
            },
            Opcode.VQRSHRNsv4i16 => {
                Str("VQRSHRNsv4i16")
            },
            Opcode.VQRSHRNsv8i8 => {
                Str("VQRSHRNsv8i8")
            },
            Opcode.VQRSHRNuv2i32 => {
                Str("VQRSHRNuv2i32")
            },
            Opcode.VQRSHRNuv4i16 => {
                Str("VQRSHRNuv4i16")
            },
            Opcode.VQRSHRNuv8i8 => {
                Str("VQRSHRNuv8i8")
            },
            Opcode.VQRSHRUNv2i32 => {
                Str("VQRSHRUNv2i32")
            },
            Opcode.VQRSHRUNv4i16 => {
                Str("VQRSHRUNv4i16")
            },
            Opcode.VQRSHRUNv8i8 => {
                Str("VQRSHRUNv8i8")
            },
            Opcode.VQSHLsiv16i8 => {
                Str("VQSHLsiv16i8")
            },
            Opcode.VQSHLsiv1i64 => {
                Str("VQSHLsiv1i64")
            },
            Opcode.VQSHLsiv2i32 => {
                Str("VQSHLsiv2i32")
            },
            Opcode.VQSHLsiv2i64 => {
                Str("VQSHLsiv2i64")
            },
            Opcode.VQSHLsiv4i16 => {
                Str("VQSHLsiv4i16")
            },
            Opcode.VQSHLsiv4i32 => {
                Str("VQSHLsiv4i32")
            },
            Opcode.VQSHLsiv8i16 => {
                Str("VQSHLsiv8i16")
            },
            Opcode.VQSHLsiv8i8 => {
                Str("VQSHLsiv8i8")
            },
            Opcode.VQSHLsuv16i8 => {
                Str("VQSHLsuv16i8")
            },
            Opcode.VQSHLsuv1i64 => {
                Str("VQSHLsuv1i64")
            },
            Opcode.VQSHLsuv2i32 => {
                Str("VQSHLsuv2i32")
            },
            Opcode.VQSHLsuv2i64 => {
                Str("VQSHLsuv2i64")
            },
            Opcode.VQSHLsuv4i16 => {
                Str("VQSHLsuv4i16")
            },
            Opcode.VQSHLsuv4i32 => {
                Str("VQSHLsuv4i32")
            },
            Opcode.VQSHLsuv8i16 => {
                Str("VQSHLsuv8i16")
            },
            Opcode.VQSHLsuv8i8 => {
                Str("VQSHLsuv8i8")
            },
            Opcode.VQSHLsv16i8 => {
                Str("VQSHLsv16i8")
            },
            Opcode.VQSHLsv1i64 => {
                Str("VQSHLsv1i64")
            },
            Opcode.VQSHLsv2i32 => {
                Str("VQSHLsv2i32")
            },
            Opcode.VQSHLsv2i64 => {
                Str("VQSHLsv2i64")
            },
            Opcode.VQSHLsv4i16 => {
                Str("VQSHLsv4i16")
            },
            Opcode.VQSHLsv4i32 => {
                Str("VQSHLsv4i32")
            },
            Opcode.VQSHLsv8i16 => {
                Str("VQSHLsv8i16")
            },
            Opcode.VQSHLsv8i8 => {
                Str("VQSHLsv8i8")
            },
            Opcode.VQSHLuiv16i8 => {
                Str("VQSHLuiv16i8")
            },
            Opcode.VQSHLuiv1i64 => {
                Str("VQSHLuiv1i64")
            },
            Opcode.VQSHLuiv2i32 => {
                Str("VQSHLuiv2i32")
            },
            Opcode.VQSHLuiv2i64 => {
                Str("VQSHLuiv2i64")
            },
            Opcode.VQSHLuiv4i16 => {
                Str("VQSHLuiv4i16")
            },
            Opcode.VQSHLuiv4i32 => {
                Str("VQSHLuiv4i32")
            },
            Opcode.VQSHLuiv8i16 => {
                Str("VQSHLuiv8i16")
            },
            Opcode.VQSHLuiv8i8 => {
                Str("VQSHLuiv8i8")
            },
            Opcode.VQSHLuv16i8 => {
                Str("VQSHLuv16i8")
            },
            Opcode.VQSHLuv1i64 => {
                Str("VQSHLuv1i64")
            },
            Opcode.VQSHLuv2i32 => {
                Str("VQSHLuv2i32")
            },
            Opcode.VQSHLuv2i64 => {
                Str("VQSHLuv2i64")
            },
            Opcode.VQSHLuv4i16 => {
                Str("VQSHLuv4i16")
            },
            Opcode.VQSHLuv4i32 => {
                Str("VQSHLuv4i32")
            },
            Opcode.VQSHLuv8i16 => {
                Str("VQSHLuv8i16")
            },
            Opcode.VQSHLuv8i8 => {
                Str("VQSHLuv8i8")
            },
            Opcode.VQSHRNsv2i32 => {
                Str("VQSHRNsv2i32")
            },
            Opcode.VQSHRNsv4i16 => {
                Str("VQSHRNsv4i16")
            },
            Opcode.VQSHRNsv8i8 => {
                Str("VQSHRNsv8i8")
            },
            Opcode.VQSHRNuv2i32 => {
                Str("VQSHRNuv2i32")
            },
            Opcode.VQSHRNuv4i16 => {
                Str("VQSHRNuv4i16")
            },
            Opcode.VQSHRNuv8i8 => {
                Str("VQSHRNuv8i8")
            },
            Opcode.VQSHRUNv2i32 => {
                Str("VQSHRUNv2i32")
            },
            Opcode.VQSHRUNv4i16 => {
                Str("VQSHRUNv4i16")
            },
            Opcode.VQSHRUNv8i8 => {
                Str("VQSHRUNv8i8")
            },
            Opcode.VQSUBsv16i8 => {
                Str("VQSUBsv16i8")
            },
            Opcode.VQSUBsv1i64 => {
                Str("VQSUBsv1i64")
            },
            Opcode.VQSUBsv2i32 => {
                Str("VQSUBsv2i32")
            },
            Opcode.VQSUBsv2i64 => {
                Str("VQSUBsv2i64")
            },
            Opcode.VQSUBsv4i16 => {
                Str("VQSUBsv4i16")
            },
            Opcode.VQSUBsv4i32 => {
                Str("VQSUBsv4i32")
            },
            Opcode.VQSUBsv8i16 => {
                Str("VQSUBsv8i16")
            },
            Opcode.VQSUBsv8i8 => {
                Str("VQSUBsv8i8")
            },
            Opcode.VQSUBuv16i8 => {
                Str("VQSUBuv16i8")
            },
            Opcode.VQSUBuv1i64 => {
                Str("VQSUBuv1i64")
            },
            Opcode.VQSUBuv2i32 => {
                Str("VQSUBuv2i32")
            },
            Opcode.VQSUBuv2i64 => {
                Str("VQSUBuv2i64")
            },
            Opcode.VQSUBuv4i16 => {
                Str("VQSUBuv4i16")
            },
            Opcode.VQSUBuv4i32 => {
                Str("VQSUBuv4i32")
            },
            Opcode.VQSUBuv8i16 => {
                Str("VQSUBuv8i16")
            },
            Opcode.VQSUBuv8i8 => {
                Str("VQSUBuv8i8")
            },
            Opcode.VRADDHNv2i32 => {
                Str("VRADDHNv2i32")
            },
            Opcode.VRADDHNv4i16 => {
                Str("VRADDHNv4i16")
            },
            Opcode.VRADDHNv8i8 => {
                Str("VRADDHNv8i8")
            },
            Opcode.VRECPEd => {
                Str("VRECPEd")
            },
            Opcode.VRECPEfd => {
                Str("VRECPEfd")
            },
            Opcode.VRECPEfq => {
                Str("VRECPEfq")
            },
            Opcode.VRECPEhd => {
                Str("VRECPEhd")
            },
            Opcode.VRECPEhq => {
                Str("VRECPEhq")
            },
            Opcode.VRECPEq => {
                Str("VRECPEq")
            },
            Opcode.VRECPSfd => {
                Str("VRECPSfd")
            },
            Opcode.VRECPSfq => {
                Str("VRECPSfq")
            },
            Opcode.VRECPShd => {
                Str("VRECPShd")
            },
            Opcode.VRECPShq => {
                Str("VRECPShq")
            },
            Opcode.VREV16d8 => {
                Str("VREV16d8")
            },
            Opcode.VREV16q8 => {
                Str("VREV16q8")
            },
            Opcode.VREV32d16 => {
                Str("VREV32d16")
            },
            Opcode.VREV32d8 => {
                Str("VREV32d8")
            },
            Opcode.VREV32q16 => {
                Str("VREV32q16")
            },
            Opcode.VREV32q8 => {
                Str("VREV32q8")
            },
            Opcode.VREV64d16 => {
                Str("VREV64d16")
            },
            Opcode.VREV64d32 => {
                Str("VREV64d32")
            },
            Opcode.VREV64d8 => {
                Str("VREV64d8")
            },
            Opcode.VREV64q16 => {
                Str("VREV64q16")
            },
            Opcode.VREV64q32 => {
                Str("VREV64q32")
            },
            Opcode.VREV64q8 => {
                Str("VREV64q8")
            },
            Opcode.VRHADDsv16i8 => {
                Str("VRHADDsv16i8")
            },
            Opcode.VRHADDsv2i32 => {
                Str("VRHADDsv2i32")
            },
            Opcode.VRHADDsv4i16 => {
                Str("VRHADDsv4i16")
            },
            Opcode.VRHADDsv4i32 => {
                Str("VRHADDsv4i32")
            },
            Opcode.VRHADDsv8i16 => {
                Str("VRHADDsv8i16")
            },
            Opcode.VRHADDsv8i8 => {
                Str("VRHADDsv8i8")
            },
            Opcode.VRHADDuv16i8 => {
                Str("VRHADDuv16i8")
            },
            Opcode.VRHADDuv2i32 => {
                Str("VRHADDuv2i32")
            },
            Opcode.VRHADDuv4i16 => {
                Str("VRHADDuv4i16")
            },
            Opcode.VRHADDuv4i32 => {
                Str("VRHADDuv4i32")
            },
            Opcode.VRHADDuv8i16 => {
                Str("VRHADDuv8i16")
            },
            Opcode.VRHADDuv8i8 => {
                Str("VRHADDuv8i8")
            },
            Opcode.VRINTAD => {
                Str("VRINTAD")
            },
            Opcode.VRINTAH => {
                Str("VRINTAH")
            },
            Opcode.VRINTANDf => {
                Str("VRINTANDf")
            },
            _ => {
                self.name_page26()
            },
        }
    };
    func name_page26(self):Str {
        match self do {
            Opcode.VRINTANDh => {
                Str("VRINTANDh")
            },
            Opcode.VRINTANQf => {
                Str("VRINTANQf")
            },
            Opcode.VRINTANQh => {
                Str("VRINTANQh")
            },
            Opcode.VRINTAS => {
                Str("VRINTAS")
            },
            Opcode.VRINTMD => {
                Str("VRINTMD")
            },
            Opcode.VRINTMH => {
                Str("VRINTMH")
            },
            Opcode.VRINTMNDf => {
                Str("VRINTMNDf")
            },
            Opcode.VRINTMNDh => {
                Str("VRINTMNDh")
            },
            Opcode.VRINTMNQf => {
                Str("VRINTMNQf")
            },
            Opcode.VRINTMNQh => {
                Str("VRINTMNQh")
            },
            Opcode.VRINTMS => {
                Str("VRINTMS")
            },
            Opcode.VRINTND => {
                Str("VRINTND")
            },
            Opcode.VRINTNH => {
                Str("VRINTNH")
            },
            Opcode.VRINTNNDf => {
                Str("VRINTNNDf")
            },
            Opcode.VRINTNNDh => {
                Str("VRINTNNDh")
            },
            Opcode.VRINTNNQf => {
                Str("VRINTNNQf")
            },
            Opcode.VRINTNNQh => {
                Str("VRINTNNQh")
            },
            Opcode.VRINTNS => {
                Str("VRINTNS")
            },
            Opcode.VRINTPD => {
                Str("VRINTPD")
            },
            Opcode.VRINTPH => {
                Str("VRINTPH")
            },
            Opcode.VRINTPNDf => {
                Str("VRINTPNDf")
            },
            Opcode.VRINTPNDh => {
                Str("VRINTPNDh")
            },
            Opcode.VRINTPNQf => {
                Str("VRINTPNQf")
            },
            Opcode.VRINTPNQh => {
                Str("VRINTPNQh")
            },
            Opcode.VRINTPS => {
                Str("VRINTPS")
            },
            Opcode.VRINTRD => {
                Str("VRINTRD")
            },
            Opcode.VRINTRH => {
                Str("VRINTRH")
            },
            Opcode.VRINTRS => {
                Str("VRINTRS")
            },
            Opcode.VRINTXD => {
                Str("VRINTXD")
            },
            Opcode.VRINTXH => {
                Str("VRINTXH")
            },
            Opcode.VRINTXNDf => {
                Str("VRINTXNDf")
            },
            Opcode.VRINTXNDh => {
                Str("VRINTXNDh")
            },
            Opcode.VRINTXNQf => {
                Str("VRINTXNQf")
            },
            Opcode.VRINTXNQh => {
                Str("VRINTXNQh")
            },
            Opcode.VRINTXS => {
                Str("VRINTXS")
            },
            Opcode.VRINTZD => {
                Str("VRINTZD")
            },
            Opcode.VRINTZH => {
                Str("VRINTZH")
            },
            Opcode.VRINTZNDf => {
                Str("VRINTZNDf")
            },
            Opcode.VRINTZNDh => {
                Str("VRINTZNDh")
            },
            Opcode.VRINTZNQf => {
                Str("VRINTZNQf")
            },
            Opcode.VRINTZNQh => {
                Str("VRINTZNQh")
            },
            Opcode.VRINTZS => {
                Str("VRINTZS")
            },
            Opcode.VRSHLsv16i8 => {
                Str("VRSHLsv16i8")
            },
            Opcode.VRSHLsv1i64 => {
                Str("VRSHLsv1i64")
            },
            Opcode.VRSHLsv2i32 => {
                Str("VRSHLsv2i32")
            },
            Opcode.VRSHLsv2i64 => {
                Str("VRSHLsv2i64")
            },
            Opcode.VRSHLsv4i16 => {
                Str("VRSHLsv4i16")
            },
            Opcode.VRSHLsv4i32 => {
                Str("VRSHLsv4i32")
            },
            Opcode.VRSHLsv8i16 => {
                Str("VRSHLsv8i16")
            },
            Opcode.VRSHLsv8i8 => {
                Str("VRSHLsv8i8")
            },
            Opcode.VRSHLuv16i8 => {
                Str("VRSHLuv16i8")
            },
            Opcode.VRSHLuv1i64 => {
                Str("VRSHLuv1i64")
            },
            Opcode.VRSHLuv2i32 => {
                Str("VRSHLuv2i32")
            },
            Opcode.VRSHLuv2i64 => {
                Str("VRSHLuv2i64")
            },
            Opcode.VRSHLuv4i16 => {
                Str("VRSHLuv4i16")
            },
            Opcode.VRSHLuv4i32 => {
                Str("VRSHLuv4i32")
            },
            Opcode.VRSHLuv8i16 => {
                Str("VRSHLuv8i16")
            },
            Opcode.VRSHLuv8i8 => {
                Str("VRSHLuv8i8")
            },
            Opcode.VRSHRNv2i32 => {
                Str("VRSHRNv2i32")
            },
            Opcode.VRSHRNv4i16 => {
                Str("VRSHRNv4i16")
            },
            Opcode.VRSHRNv8i8 => {
                Str("VRSHRNv8i8")
            },
            Opcode.VRSHRsv16i8 => {
                Str("VRSHRsv16i8")
            },
            Opcode.VRSHRsv1i64 => {
                Str("VRSHRsv1i64")
            },
            Opcode.VRSHRsv2i32 => {
                Str("VRSHRsv2i32")
            },
            Opcode.VRSHRsv2i64 => {
                Str("VRSHRsv2i64")
            },
            Opcode.VRSHRsv4i16 => {
                Str("VRSHRsv4i16")
            },
            Opcode.VRSHRsv4i32 => {
                Str("VRSHRsv4i32")
            },
            Opcode.VRSHRsv8i16 => {
                Str("VRSHRsv8i16")
            },
            Opcode.VRSHRsv8i8 => {
                Str("VRSHRsv8i8")
            },
            Opcode.VRSHRuv16i8 => {
                Str("VRSHRuv16i8")
            },
            Opcode.VRSHRuv1i64 => {
                Str("VRSHRuv1i64")
            },
            Opcode.VRSHRuv2i32 => {
                Str("VRSHRuv2i32")
            },
            Opcode.VRSHRuv2i64 => {
                Str("VRSHRuv2i64")
            },
            Opcode.VRSHRuv4i16 => {
                Str("VRSHRuv4i16")
            },
            Opcode.VRSHRuv4i32 => {
                Str("VRSHRuv4i32")
            },
            Opcode.VRSHRuv8i16 => {
                Str("VRSHRuv8i16")
            },
            Opcode.VRSHRuv8i8 => {
                Str("VRSHRuv8i8")
            },
            Opcode.VRSQRTEd => {
                Str("VRSQRTEd")
            },
            Opcode.VRSQRTEfd => {
                Str("VRSQRTEfd")
            },
            Opcode.VRSQRTEfq => {
                Str("VRSQRTEfq")
            },
            Opcode.VRSQRTEhd => {
                Str("VRSQRTEhd")
            },
            Opcode.VRSQRTEhq => {
                Str("VRSQRTEhq")
            },
            Opcode.VRSQRTEq => {
                Str("VRSQRTEq")
            },
            Opcode.VRSQRTSfd => {
                Str("VRSQRTSfd")
            },
            Opcode.VRSQRTSfq => {
                Str("VRSQRTSfq")
            },
            Opcode.VRSQRTShd => {
                Str("VRSQRTShd")
            },
            Opcode.VRSQRTShq => {
                Str("VRSQRTShq")
            },
            Opcode.VRSRAsv16i8 => {
                Str("VRSRAsv16i8")
            },
            Opcode.VRSRAsv1i64 => {
                Str("VRSRAsv1i64")
            },
            Opcode.VRSRAsv2i32 => {
                Str("VRSRAsv2i32")
            },
            Opcode.VRSRAsv2i64 => {
                Str("VRSRAsv2i64")
            },
            Opcode.VRSRAsv4i16 => {
                Str("VRSRAsv4i16")
            },
            Opcode.VRSRAsv4i32 => {
                Str("VRSRAsv4i32")
            },
            Opcode.VRSRAsv8i16 => {
                Str("VRSRAsv8i16")
            },
            Opcode.VRSRAsv8i8 => {
                Str("VRSRAsv8i8")
            },
            Opcode.VRSRAuv16i8 => {
                Str("VRSRAuv16i8")
            },
            Opcode.VRSRAuv1i64 => {
                Str("VRSRAuv1i64")
            },
            Opcode.VRSRAuv2i32 => {
                Str("VRSRAuv2i32")
            },
            Opcode.VRSRAuv2i64 => {
                Str("VRSRAuv2i64")
            },
            Opcode.VRSRAuv4i16 => {
                Str("VRSRAuv4i16")
            },
            Opcode.VRSRAuv4i32 => {
                Str("VRSRAuv4i32")
            },
            Opcode.VRSRAuv8i16 => {
                Str("VRSRAuv8i16")
            },
            Opcode.VRSRAuv8i8 => {
                Str("VRSRAuv8i8")
            },
            Opcode.VRSUBHNv2i32 => {
                Str("VRSUBHNv2i32")
            },
            Opcode.VRSUBHNv4i16 => {
                Str("VRSUBHNv4i16")
            },
            Opcode.VRSUBHNv8i8 => {
                Str("VRSUBHNv8i8")
            },
            Opcode.VSCCLRMD => {
                Str("VSCCLRMD")
            },
            Opcode.VSCCLRMS => {
                Str("VSCCLRMS")
            },
            Opcode.VSDOTD => {
                Str("VSDOTD")
            },
            Opcode.VSDOTDI => {
                Str("VSDOTDI")
            },
            Opcode.VSDOTQ => {
                Str("VSDOTQ")
            },
            Opcode.VSDOTQI => {
                Str("VSDOTQI")
            },
            Opcode.VSELEQD => {
                Str("VSELEQD")
            },
            Opcode.VSELEQH => {
                Str("VSELEQH")
            },
            Opcode.VSELEQS => {
                Str("VSELEQS")
            },
            Opcode.VSELGED => {
                Str("VSELGED")
            },
            Opcode.VSELGEH => {
                Str("VSELGEH")
            },
            Opcode.VSELGES => {
                Str("VSELGES")
            },
            Opcode.VSELGTD => {
                Str("VSELGTD")
            },
            Opcode.VSELGTH => {
                Str("VSELGTH")
            },
            Opcode.VSELGTS => {
                Str("VSELGTS")
            },
            Opcode.VSELVSD => {
                Str("VSELVSD")
            },
            Opcode.VSELVSH => {
                Str("VSELVSH")
            },
            Opcode.VSELVSS => {
                Str("VSELVSS")
            },
            Opcode.VSETLNi16 => {
                Str("VSETLNi16")
            },
            Opcode.VSETLNi32 => {
                Str("VSETLNi32")
            },
            Opcode.VSETLNi8 => {
                Str("VSETLNi8")
            },
            Opcode.VSHLLi16 => {
                Str("VSHLLi16")
            },
            _ => {
                self.name_page27()
            },
        }
    };
    func name_page27(self):Str {
        match self do {
            Opcode.VSHLLi32 => {
                Str("VSHLLi32")
            },
            Opcode.VSHLLi8 => {
                Str("VSHLLi8")
            },
            Opcode.VSHLLsv2i64 => {
                Str("VSHLLsv2i64")
            },
            Opcode.VSHLLsv4i32 => {
                Str("VSHLLsv4i32")
            },
            Opcode.VSHLLsv8i16 => {
                Str("VSHLLsv8i16")
            },
            Opcode.VSHLLuv2i64 => {
                Str("VSHLLuv2i64")
            },
            Opcode.VSHLLuv4i32 => {
                Str("VSHLLuv4i32")
            },
            Opcode.VSHLLuv8i16 => {
                Str("VSHLLuv8i16")
            },
            Opcode.VSHLiv16i8 => {
                Str("VSHLiv16i8")
            },
            Opcode.VSHLiv1i64 => {
                Str("VSHLiv1i64")
            },
            Opcode.VSHLiv2i32 => {
                Str("VSHLiv2i32")
            },
            Opcode.VSHLiv2i64 => {
                Str("VSHLiv2i64")
            },
            Opcode.VSHLiv4i16 => {
                Str("VSHLiv4i16")
            },
            Opcode.VSHLiv4i32 => {
                Str("VSHLiv4i32")
            },
            Opcode.VSHLiv8i16 => {
                Str("VSHLiv8i16")
            },
            Opcode.VSHLiv8i8 => {
                Str("VSHLiv8i8")
            },
            Opcode.VSHLsv16i8 => {
                Str("VSHLsv16i8")
            },
            Opcode.VSHLsv1i64 => {
                Str("VSHLsv1i64")
            },
            Opcode.VSHLsv2i32 => {
                Str("VSHLsv2i32")
            },
            Opcode.VSHLsv2i64 => {
                Str("VSHLsv2i64")
            },
            Opcode.VSHLsv4i16 => {
                Str("VSHLsv4i16")
            },
            Opcode.VSHLsv4i32 => {
                Str("VSHLsv4i32")
            },
            Opcode.VSHLsv8i16 => {
                Str("VSHLsv8i16")
            },
            Opcode.VSHLsv8i8 => {
                Str("VSHLsv8i8")
            },
            Opcode.VSHLuv16i8 => {
                Str("VSHLuv16i8")
            },
            Opcode.VSHLuv1i64 => {
                Str("VSHLuv1i64")
            },
            Opcode.VSHLuv2i32 => {
                Str("VSHLuv2i32")
            },
            Opcode.VSHLuv2i64 => {
                Str("VSHLuv2i64")
            },
            Opcode.VSHLuv4i16 => {
                Str("VSHLuv4i16")
            },
            Opcode.VSHLuv4i32 => {
                Str("VSHLuv4i32")
            },
            Opcode.VSHLuv8i16 => {
                Str("VSHLuv8i16")
            },
            Opcode.VSHLuv8i8 => {
                Str("VSHLuv8i8")
            },
            Opcode.VSHRNv2i32 => {
                Str("VSHRNv2i32")
            },
            Opcode.VSHRNv4i16 => {
                Str("VSHRNv4i16")
            },
            Opcode.VSHRNv8i8 => {
                Str("VSHRNv8i8")
            },
            Opcode.VSHRsv16i8 => {
                Str("VSHRsv16i8")
            },
            Opcode.VSHRsv1i64 => {
                Str("VSHRsv1i64")
            },
            Opcode.VSHRsv2i32 => {
                Str("VSHRsv2i32")
            },
            Opcode.VSHRsv2i64 => {
                Str("VSHRsv2i64")
            },
            Opcode.VSHRsv4i16 => {
                Str("VSHRsv4i16")
            },
            Opcode.VSHRsv4i32 => {
                Str("VSHRsv4i32")
            },
            Opcode.VSHRsv8i16 => {
                Str("VSHRsv8i16")
            },
            Opcode.VSHRsv8i8 => {
                Str("VSHRsv8i8")
            },
            Opcode.VSHRuv16i8 => {
                Str("VSHRuv16i8")
            },
            Opcode.VSHRuv1i64 => {
                Str("VSHRuv1i64")
            },
            Opcode.VSHRuv2i32 => {
                Str("VSHRuv2i32")
            },
            Opcode.VSHRuv2i64 => {
                Str("VSHRuv2i64")
            },
            Opcode.VSHRuv4i16 => {
                Str("VSHRuv4i16")
            },
            Opcode.VSHRuv4i32 => {
                Str("VSHRuv4i32")
            },
            Opcode.VSHRuv8i16 => {
                Str("VSHRuv8i16")
            },
            Opcode.VSHRuv8i8 => {
                Str("VSHRuv8i8")
            },
            Opcode.VSHTOD => {
                Str("VSHTOD")
            },
            Opcode.VSHTOH => {
                Str("VSHTOH")
            },
            Opcode.VSHTOS => {
                Str("VSHTOS")
            },
            Opcode.VSITOD => {
                Str("VSITOD")
            },
            Opcode.VSITOH => {
                Str("VSITOH")
            },
            Opcode.VSITOS => {
                Str("VSITOS")
            },
            Opcode.VSLIv16i8 => {
                Str("VSLIv16i8")
            },
            Opcode.VSLIv1i64 => {
                Str("VSLIv1i64")
            },
            Opcode.VSLIv2i32 => {
                Str("VSLIv2i32")
            },
            Opcode.VSLIv2i64 => {
                Str("VSLIv2i64")
            },
            Opcode.VSLIv4i16 => {
                Str("VSLIv4i16")
            },
            Opcode.VSLIv4i32 => {
                Str("VSLIv4i32")
            },
            Opcode.VSLIv8i16 => {
                Str("VSLIv8i16")
            },
            Opcode.VSLIv8i8 => {
                Str("VSLIv8i8")
            },
            Opcode.VSLTOD => {
                Str("VSLTOD")
            },
            Opcode.VSLTOH => {
                Str("VSLTOH")
            },
            Opcode.VSLTOS => {
                Str("VSLTOS")
            },
            Opcode.VSMMLA => {
                Str("VSMMLA")
            },
            Opcode.VSQRTD => {
                Str("VSQRTD")
            },
            Opcode.VSQRTH => {
                Str("VSQRTH")
            },
            Opcode.VSQRTS => {
                Str("VSQRTS")
            },
            Opcode.VSRAsv16i8 => {
                Str("VSRAsv16i8")
            },
            Opcode.VSRAsv1i64 => {
                Str("VSRAsv1i64")
            },
            Opcode.VSRAsv2i32 => {
                Str("VSRAsv2i32")
            },
            Opcode.VSRAsv2i64 => {
                Str("VSRAsv2i64")
            },
            Opcode.VSRAsv4i16 => {
                Str("VSRAsv4i16")
            },
            Opcode.VSRAsv4i32 => {
                Str("VSRAsv4i32")
            },
            Opcode.VSRAsv8i16 => {
                Str("VSRAsv8i16")
            },
            Opcode.VSRAsv8i8 => {
                Str("VSRAsv8i8")
            },
            Opcode.VSRAuv16i8 => {
                Str("VSRAuv16i8")
            },
            Opcode.VSRAuv1i64 => {
                Str("VSRAuv1i64")
            },
            Opcode.VSRAuv2i32 => {
                Str("VSRAuv2i32")
            },
            Opcode.VSRAuv2i64 => {
                Str("VSRAuv2i64")
            },
            Opcode.VSRAuv4i16 => {
                Str("VSRAuv4i16")
            },
            Opcode.VSRAuv4i32 => {
                Str("VSRAuv4i32")
            },
            Opcode.VSRAuv8i16 => {
                Str("VSRAuv8i16")
            },
            Opcode.VSRAuv8i8 => {
                Str("VSRAuv8i8")
            },
            Opcode.VSRIv16i8 => {
                Str("VSRIv16i8")
            },
            Opcode.VSRIv1i64 => {
                Str("VSRIv1i64")
            },
            Opcode.VSRIv2i32 => {
                Str("VSRIv2i32")
            },
            Opcode.VSRIv2i64 => {
                Str("VSRIv2i64")
            },
            Opcode.VSRIv4i16 => {
                Str("VSRIv4i16")
            },
            Opcode.VSRIv4i32 => {
                Str("VSRIv4i32")
            },
            Opcode.VSRIv8i16 => {
                Str("VSRIv8i16")
            },
            Opcode.VSRIv8i8 => {
                Str("VSRIv8i8")
            },
            Opcode.VST1LNd16 => {
                Str("VST1LNd16")
            },
            Opcode.VST1LNd16_UPD => {
                Str("VST1LNd16_UPD")
            },
            Opcode.VST1LNd32 => {
                Str("VST1LNd32")
            },
            Opcode.VST1LNd32_UPD => {
                Str("VST1LNd32_UPD")
            },
            Opcode.VST1LNd8 => {
                Str("VST1LNd8")
            },
            Opcode.VST1LNd8_UPD => {
                Str("VST1LNd8_UPD")
            },
            Opcode.VST1LNq16Pseudo => {
                Str("VST1LNq16Pseudo")
            },
            Opcode.VST1LNq16Pseudo_UPD => {
                Str("VST1LNq16Pseudo_UPD")
            },
            Opcode.VST1LNq32Pseudo => {
                Str("VST1LNq32Pseudo")
            },
            Opcode.VST1LNq32Pseudo_UPD => {
                Str("VST1LNq32Pseudo_UPD")
            },
            Opcode.VST1LNq8Pseudo => {
                Str("VST1LNq8Pseudo")
            },
            Opcode.VST1LNq8Pseudo_UPD => {
                Str("VST1LNq8Pseudo_UPD")
            },
            Opcode.VST1d16 => {
                Str("VST1d16")
            },
            Opcode.VST1d16Q => {
                Str("VST1d16Q")
            },
            Opcode.VST1d16QPseudo => {
                Str("VST1d16QPseudo")
            },
            Opcode.VST1d16QPseudoWB_fixed => {
                Str("VST1d16QPseudoWB_fixed")
            },
            Opcode.VST1d16QPseudoWB_register => {
                Str("VST1d16QPseudoWB_register")
            },
            Opcode.VST1d16Qwb_fixed => {
                Str("VST1d16Qwb_fixed")
            },
            Opcode.VST1d16Qwb_register => {
                Str("VST1d16Qwb_register")
            },
            Opcode.VST1d16T => {
                Str("VST1d16T")
            },
            Opcode.VST1d16TPseudo => {
                Str("VST1d16TPseudo")
            },
            Opcode.VST1d16TPseudoWB_fixed => {
                Str("VST1d16TPseudoWB_fixed")
            },
            Opcode.VST1d16TPseudoWB_register => {
                Str("VST1d16TPseudoWB_register")
            },
            Opcode.VST1d16Twb_fixed => {
                Str("VST1d16Twb_fixed")
            },
            Opcode.VST1d16Twb_register => {
                Str("VST1d16Twb_register")
            },
            Opcode.VST1d16wb_fixed => {
                Str("VST1d16wb_fixed")
            },
            Opcode.VST1d16wb_register => {
                Str("VST1d16wb_register")
            },
            Opcode.VST1d32 => {
                Str("VST1d32")
            },
            Opcode.VST1d32Q => {
                Str("VST1d32Q")
            },
            Opcode.VST1d32QPseudo => {
                Str("VST1d32QPseudo")
            },
            Opcode.VST1d32QPseudoWB_fixed => {
                Str("VST1d32QPseudoWB_fixed")
            },
            Opcode.VST1d32QPseudoWB_register => {
                Str("VST1d32QPseudoWB_register")
            },
            _ => {
                self.name_page28()
            },
        }
    };
    func name_page28(self):Str {
        match self do {
            Opcode.VST1d32Qwb_fixed => {
                Str("VST1d32Qwb_fixed")
            },
            Opcode.VST1d32Qwb_register => {
                Str("VST1d32Qwb_register")
            },
            Opcode.VST1d32T => {
                Str("VST1d32T")
            },
            Opcode.VST1d32TPseudo => {
                Str("VST1d32TPseudo")
            },
            Opcode.VST1d32TPseudoWB_fixed => {
                Str("VST1d32TPseudoWB_fixed")
            },
            Opcode.VST1d32TPseudoWB_register => {
                Str("VST1d32TPseudoWB_register")
            },
            Opcode.VST1d32Twb_fixed => {
                Str("VST1d32Twb_fixed")
            },
            Opcode.VST1d32Twb_register => {
                Str("VST1d32Twb_register")
            },
            Opcode.VST1d32wb_fixed => {
                Str("VST1d32wb_fixed")
            },
            Opcode.VST1d32wb_register => {
                Str("VST1d32wb_register")
            },
            Opcode.VST1d64 => {
                Str("VST1d64")
            },
            Opcode.VST1d64Q => {
                Str("VST1d64Q")
            },
            Opcode.VST1d64QPseudo => {
                Str("VST1d64QPseudo")
            },
            Opcode.VST1d64QPseudoWB_fixed => {
                Str("VST1d64QPseudoWB_fixed")
            },
            Opcode.VST1d64QPseudoWB_register => {
                Str("VST1d64QPseudoWB_register")
            },
            Opcode.VST1d64Qwb_fixed => {
                Str("VST1d64Qwb_fixed")
            },
            Opcode.VST1d64Qwb_register => {
                Str("VST1d64Qwb_register")
            },
            Opcode.VST1d64T => {
                Str("VST1d64T")
            },
            Opcode.VST1d64TPseudo => {
                Str("VST1d64TPseudo")
            },
            Opcode.VST1d64TPseudoWB_fixed => {
                Str("VST1d64TPseudoWB_fixed")
            },
            Opcode.VST1d64TPseudoWB_register => {
                Str("VST1d64TPseudoWB_register")
            },
            Opcode.VST1d64Twb_fixed => {
                Str("VST1d64Twb_fixed")
            },
            Opcode.VST1d64Twb_register => {
                Str("VST1d64Twb_register")
            },
            Opcode.VST1d64wb_fixed => {
                Str("VST1d64wb_fixed")
            },
            Opcode.VST1d64wb_register => {
                Str("VST1d64wb_register")
            },
            Opcode.VST1d8 => {
                Str("VST1d8")
            },
            Opcode.VST1d8Q => {
                Str("VST1d8Q")
            },
            Opcode.VST1d8QPseudo => {
                Str("VST1d8QPseudo")
            },
            Opcode.VST1d8QPseudoWB_fixed => {
                Str("VST1d8QPseudoWB_fixed")
            },
            Opcode.VST1d8QPseudoWB_register => {
                Str("VST1d8QPseudoWB_register")
            },
            Opcode.VST1d8Qwb_fixed => {
                Str("VST1d8Qwb_fixed")
            },
            Opcode.VST1d8Qwb_register => {
                Str("VST1d8Qwb_register")
            },
            Opcode.VST1d8T => {
                Str("VST1d8T")
            },
            Opcode.VST1d8TPseudo => {
                Str("VST1d8TPseudo")
            },
            Opcode.VST1d8TPseudoWB_fixed => {
                Str("VST1d8TPseudoWB_fixed")
            },
            Opcode.VST1d8TPseudoWB_register => {
                Str("VST1d8TPseudoWB_register")
            },
            Opcode.VST1d8Twb_fixed => {
                Str("VST1d8Twb_fixed")
            },
            Opcode.VST1d8Twb_register => {
                Str("VST1d8Twb_register")
            },
            Opcode.VST1d8wb_fixed => {
                Str("VST1d8wb_fixed")
            },
            Opcode.VST1d8wb_register => {
                Str("VST1d8wb_register")
            },
            Opcode.VST1q16 => {
                Str("VST1q16")
            },
            Opcode.VST1q16HighQPseudo => {
                Str("VST1q16HighQPseudo")
            },
            Opcode.VST1q16HighQPseudo_UPD => {
                Str("VST1q16HighQPseudo_UPD")
            },
            Opcode.VST1q16HighTPseudo => {
                Str("VST1q16HighTPseudo")
            },
            Opcode.VST1q16HighTPseudo_UPD => {
                Str("VST1q16HighTPseudo_UPD")
            },
            Opcode.VST1q16LowQPseudo_UPD => {
                Str("VST1q16LowQPseudo_UPD")
            },
            Opcode.VST1q16LowTPseudo_UPD => {
                Str("VST1q16LowTPseudo_UPD")
            },
            Opcode.VST1q16wb_fixed => {
                Str("VST1q16wb_fixed")
            },
            Opcode.VST1q16wb_register => {
                Str("VST1q16wb_register")
            },
            Opcode.VST1q32 => {
                Str("VST1q32")
            },
            Opcode.VST1q32HighQPseudo => {
                Str("VST1q32HighQPseudo")
            },
            Opcode.VST1q32HighQPseudo_UPD => {
                Str("VST1q32HighQPseudo_UPD")
            },
            Opcode.VST1q32HighTPseudo => {
                Str("VST1q32HighTPseudo")
            },
            Opcode.VST1q32HighTPseudo_UPD => {
                Str("VST1q32HighTPseudo_UPD")
            },
            Opcode.VST1q32LowQPseudo_UPD => {
                Str("VST1q32LowQPseudo_UPD")
            },
            Opcode.VST1q32LowTPseudo_UPD => {
                Str("VST1q32LowTPseudo_UPD")
            },
            Opcode.VST1q32wb_fixed => {
                Str("VST1q32wb_fixed")
            },
            Opcode.VST1q32wb_register => {
                Str("VST1q32wb_register")
            },
            Opcode.VST1q64 => {
                Str("VST1q64")
            },
            Opcode.VST1q64HighQPseudo => {
                Str("VST1q64HighQPseudo")
            },
            Opcode.VST1q64HighQPseudo_UPD => {
                Str("VST1q64HighQPseudo_UPD")
            },
            Opcode.VST1q64HighTPseudo => {
                Str("VST1q64HighTPseudo")
            },
            Opcode.VST1q64HighTPseudo_UPD => {
                Str("VST1q64HighTPseudo_UPD")
            },
            Opcode.VST1q64LowQPseudo_UPD => {
                Str("VST1q64LowQPseudo_UPD")
            },
            Opcode.VST1q64LowTPseudo_UPD => {
                Str("VST1q64LowTPseudo_UPD")
            },
            Opcode.VST1q64wb_fixed => {
                Str("VST1q64wb_fixed")
            },
            Opcode.VST1q64wb_register => {
                Str("VST1q64wb_register")
            },
            Opcode.VST1q8 => {
                Str("VST1q8")
            },
            Opcode.VST1q8HighQPseudo => {
                Str("VST1q8HighQPseudo")
            },
            Opcode.VST1q8HighQPseudo_UPD => {
                Str("VST1q8HighQPseudo_UPD")
            },
            Opcode.VST1q8HighTPseudo => {
                Str("VST1q8HighTPseudo")
            },
            Opcode.VST1q8HighTPseudo_UPD => {
                Str("VST1q8HighTPseudo_UPD")
            },
            Opcode.VST1q8LowQPseudo_UPD => {
                Str("VST1q8LowQPseudo_UPD")
            },
            Opcode.VST1q8LowTPseudo_UPD => {
                Str("VST1q8LowTPseudo_UPD")
            },
            Opcode.VST1q8wb_fixed => {
                Str("VST1q8wb_fixed")
            },
            Opcode.VST1q8wb_register => {
                Str("VST1q8wb_register")
            },
            Opcode.VST2LNd16 => {
                Str("VST2LNd16")
            },
            Opcode.VST2LNd16Pseudo => {
                Str("VST2LNd16Pseudo")
            },
            Opcode.VST2LNd16Pseudo_UPD => {
                Str("VST2LNd16Pseudo_UPD")
            },
            Opcode.VST2LNd16_UPD => {
                Str("VST2LNd16_UPD")
            },
            Opcode.VST2LNd32 => {
                Str("VST2LNd32")
            },
            Opcode.VST2LNd32Pseudo => {
                Str("VST2LNd32Pseudo")
            },
            Opcode.VST2LNd32Pseudo_UPD => {
                Str("VST2LNd32Pseudo_UPD")
            },
            Opcode.VST2LNd32_UPD => {
                Str("VST2LNd32_UPD")
            },
            Opcode.VST2LNd8 => {
                Str("VST2LNd8")
            },
            Opcode.VST2LNd8Pseudo => {
                Str("VST2LNd8Pseudo")
            },
            Opcode.VST2LNd8Pseudo_UPD => {
                Str("VST2LNd8Pseudo_UPD")
            },
            Opcode.VST2LNd8_UPD => {
                Str("VST2LNd8_UPD")
            },
            Opcode.VST2LNq16 => {
                Str("VST2LNq16")
            },
            Opcode.VST2LNq16Pseudo => {
                Str("VST2LNq16Pseudo")
            },
            Opcode.VST2LNq16Pseudo_UPD => {
                Str("VST2LNq16Pseudo_UPD")
            },
            Opcode.VST2LNq16_UPD => {
                Str("VST2LNq16_UPD")
            },
            Opcode.VST2LNq32 => {
                Str("VST2LNq32")
            },
            Opcode.VST2LNq32Pseudo => {
                Str("VST2LNq32Pseudo")
            },
            Opcode.VST2LNq32Pseudo_UPD => {
                Str("VST2LNq32Pseudo_UPD")
            },
            Opcode.VST2LNq32_UPD => {
                Str("VST2LNq32_UPD")
            },
            Opcode.VST2b16 => {
                Str("VST2b16")
            },
            Opcode.VST2b16wb_fixed => {
                Str("VST2b16wb_fixed")
            },
            Opcode.VST2b16wb_register => {
                Str("VST2b16wb_register")
            },
            Opcode.VST2b32 => {
                Str("VST2b32")
            },
            Opcode.VST2b32wb_fixed => {
                Str("VST2b32wb_fixed")
            },
            Opcode.VST2b32wb_register => {
                Str("VST2b32wb_register")
            },
            Opcode.VST2b8 => {
                Str("VST2b8")
            },
            Opcode.VST2b8wb_fixed => {
                Str("VST2b8wb_fixed")
            },
            Opcode.VST2b8wb_register => {
                Str("VST2b8wb_register")
            },
            Opcode.VST2d16 => {
                Str("VST2d16")
            },
            Opcode.VST2d16wb_fixed => {
                Str("VST2d16wb_fixed")
            },
            Opcode.VST2d16wb_register => {
                Str("VST2d16wb_register")
            },
            Opcode.VST2d32 => {
                Str("VST2d32")
            },
            Opcode.VST2d32wb_fixed => {
                Str("VST2d32wb_fixed")
            },
            Opcode.VST2d32wb_register => {
                Str("VST2d32wb_register")
            },
            Opcode.VST2d8 => {
                Str("VST2d8")
            },
            Opcode.VST2d8wb_fixed => {
                Str("VST2d8wb_fixed")
            },
            Opcode.VST2d8wb_register => {
                Str("VST2d8wb_register")
            },
            Opcode.VST2q16 => {
                Str("VST2q16")
            },
            Opcode.VST2q16Pseudo => {
                Str("VST2q16Pseudo")
            },
            Opcode.VST2q16PseudoWB_fixed => {
                Str("VST2q16PseudoWB_fixed")
            },
            Opcode.VST2q16PseudoWB_register => {
                Str("VST2q16PseudoWB_register")
            },
            Opcode.VST2q16wb_fixed => {
                Str("VST2q16wb_fixed")
            },
            Opcode.VST2q16wb_register => {
                Str("VST2q16wb_register")
            },
            Opcode.VST2q32 => {
                Str("VST2q32")
            },
            Opcode.VST2q32Pseudo => {
                Str("VST2q32Pseudo")
            },
            Opcode.VST2q32PseudoWB_fixed => {
                Str("VST2q32PseudoWB_fixed")
            },
            Opcode.VST2q32PseudoWB_register => {
                Str("VST2q32PseudoWB_register")
            },
            Opcode.VST2q32wb_fixed => {
                Str("VST2q32wb_fixed")
            },
            Opcode.VST2q32wb_register => {
                Str("VST2q32wb_register")
            },
            Opcode.VST2q8 => {
                Str("VST2q8")
            },
            Opcode.VST2q8Pseudo => {
                Str("VST2q8Pseudo")
            },
            _ => {
                self.name_page29()
            },
        }
    };
    func name_page29(self):Str {
        match self do {
            Opcode.VST2q8PseudoWB_fixed => {
                Str("VST2q8PseudoWB_fixed")
            },
            Opcode.VST2q8PseudoWB_register => {
                Str("VST2q8PseudoWB_register")
            },
            Opcode.VST2q8wb_fixed => {
                Str("VST2q8wb_fixed")
            },
            Opcode.VST2q8wb_register => {
                Str("VST2q8wb_register")
            },
            Opcode.VST3LNd16 => {
                Str("VST3LNd16")
            },
            Opcode.VST3LNd16Pseudo => {
                Str("VST3LNd16Pseudo")
            },
            Opcode.VST3LNd16Pseudo_UPD => {
                Str("VST3LNd16Pseudo_UPD")
            },
            Opcode.VST3LNd16_UPD => {
                Str("VST3LNd16_UPD")
            },
            Opcode.VST3LNd32 => {
                Str("VST3LNd32")
            },
            Opcode.VST3LNd32Pseudo => {
                Str("VST3LNd32Pseudo")
            },
            Opcode.VST3LNd32Pseudo_UPD => {
                Str("VST3LNd32Pseudo_UPD")
            },
            Opcode.VST3LNd32_UPD => {
                Str("VST3LNd32_UPD")
            },
            Opcode.VST3LNd8 => {
                Str("VST3LNd8")
            },
            Opcode.VST3LNd8Pseudo => {
                Str("VST3LNd8Pseudo")
            },
            Opcode.VST3LNd8Pseudo_UPD => {
                Str("VST3LNd8Pseudo_UPD")
            },
            Opcode.VST3LNd8_UPD => {
                Str("VST3LNd8_UPD")
            },
            Opcode.VST3LNq16 => {
                Str("VST3LNq16")
            },
            Opcode.VST3LNq16Pseudo => {
                Str("VST3LNq16Pseudo")
            },
            Opcode.VST3LNq16Pseudo_UPD => {
                Str("VST3LNq16Pseudo_UPD")
            },
            Opcode.VST3LNq16_UPD => {
                Str("VST3LNq16_UPD")
            },
            Opcode.VST3LNq32 => {
                Str("VST3LNq32")
            },
            Opcode.VST3LNq32Pseudo => {
                Str("VST3LNq32Pseudo")
            },
            Opcode.VST3LNq32Pseudo_UPD => {
                Str("VST3LNq32Pseudo_UPD")
            },
            Opcode.VST3LNq32_UPD => {
                Str("VST3LNq32_UPD")
            },
            Opcode.VST3d16 => {
                Str("VST3d16")
            },
            Opcode.VST3d16Pseudo => {
                Str("VST3d16Pseudo")
            },
            Opcode.VST3d16Pseudo_UPD => {
                Str("VST3d16Pseudo_UPD")
            },
            Opcode.VST3d16_UPD => {
                Str("VST3d16_UPD")
            },
            Opcode.VST3d32 => {
                Str("VST3d32")
            },
            Opcode.VST3d32Pseudo => {
                Str("VST3d32Pseudo")
            },
            Opcode.VST3d32Pseudo_UPD => {
                Str("VST3d32Pseudo_UPD")
            },
            Opcode.VST3d32_UPD => {
                Str("VST3d32_UPD")
            },
            Opcode.VST3d8 => {
                Str("VST3d8")
            },
            Opcode.VST3d8Pseudo => {
                Str("VST3d8Pseudo")
            },
            Opcode.VST3d8Pseudo_UPD => {
                Str("VST3d8Pseudo_UPD")
            },
            Opcode.VST3d8_UPD => {
                Str("VST3d8_UPD")
            },
            Opcode.VST3q16 => {
                Str("VST3q16")
            },
            Opcode.VST3q16Pseudo_UPD => {
                Str("VST3q16Pseudo_UPD")
            },
            Opcode.VST3q16_UPD => {
                Str("VST3q16_UPD")
            },
            Opcode.VST3q16oddPseudo => {
                Str("VST3q16oddPseudo")
            },
            Opcode.VST3q16oddPseudo_UPD => {
                Str("VST3q16oddPseudo_UPD")
            },
            Opcode.VST3q32 => {
                Str("VST3q32")
            },
            Opcode.VST3q32Pseudo_UPD => {
                Str("VST3q32Pseudo_UPD")
            },
            Opcode.VST3q32_UPD => {
                Str("VST3q32_UPD")
            },
            Opcode.VST3q32oddPseudo => {
                Str("VST3q32oddPseudo")
            },
            Opcode.VST3q32oddPseudo_UPD => {
                Str("VST3q32oddPseudo_UPD")
            },
            Opcode.VST3q8 => {
                Str("VST3q8")
            },
            Opcode.VST3q8Pseudo_UPD => {
                Str("VST3q8Pseudo_UPD")
            },
            Opcode.VST3q8_UPD => {
                Str("VST3q8_UPD")
            },
            Opcode.VST3q8oddPseudo => {
                Str("VST3q8oddPseudo")
            },
            Opcode.VST3q8oddPseudo_UPD => {
                Str("VST3q8oddPseudo_UPD")
            },
            Opcode.VST4LNd16 => {
                Str("VST4LNd16")
            },
            Opcode.VST4LNd16Pseudo => {
                Str("VST4LNd16Pseudo")
            },
            Opcode.VST4LNd16Pseudo_UPD => {
                Str("VST4LNd16Pseudo_UPD")
            },
            Opcode.VST4LNd16_UPD => {
                Str("VST4LNd16_UPD")
            },
            Opcode.VST4LNd32 => {
                Str("VST4LNd32")
            },
            Opcode.VST4LNd32Pseudo => {
                Str("VST4LNd32Pseudo")
            },
            Opcode.VST4LNd32Pseudo_UPD => {
                Str("VST4LNd32Pseudo_UPD")
            },
            Opcode.VST4LNd32_UPD => {
                Str("VST4LNd32_UPD")
            },
            Opcode.VST4LNd8 => {
                Str("VST4LNd8")
            },
            Opcode.VST4LNd8Pseudo => {
                Str("VST4LNd8Pseudo")
            },
            Opcode.VST4LNd8Pseudo_UPD => {
                Str("VST4LNd8Pseudo_UPD")
            },
            Opcode.VST4LNd8_UPD => {
                Str("VST4LNd8_UPD")
            },
            Opcode.VST4LNq16 => {
                Str("VST4LNq16")
            },
            Opcode.VST4LNq16Pseudo => {
                Str("VST4LNq16Pseudo")
            },
            Opcode.VST4LNq16Pseudo_UPD => {
                Str("VST4LNq16Pseudo_UPD")
            },
            Opcode.VST4LNq16_UPD => {
                Str("VST4LNq16_UPD")
            },
            Opcode.VST4LNq32 => {
                Str("VST4LNq32")
            },
            Opcode.VST4LNq32Pseudo => {
                Str("VST4LNq32Pseudo")
            },
            Opcode.VST4LNq32Pseudo_UPD => {
                Str("VST4LNq32Pseudo_UPD")
            },
            Opcode.VST4LNq32_UPD => {
                Str("VST4LNq32_UPD")
            },
            Opcode.VST4d16 => {
                Str("VST4d16")
            },
            Opcode.VST4d16Pseudo => {
                Str("VST4d16Pseudo")
            },
            Opcode.VST4d16Pseudo_UPD => {
                Str("VST4d16Pseudo_UPD")
            },
            Opcode.VST4d16_UPD => {
                Str("VST4d16_UPD")
            },
            Opcode.VST4d32 => {
                Str("VST4d32")
            },
            Opcode.VST4d32Pseudo => {
                Str("VST4d32Pseudo")
            },
            Opcode.VST4d32Pseudo_UPD => {
                Str("VST4d32Pseudo_UPD")
            },
            Opcode.VST4d32_UPD => {
                Str("VST4d32_UPD")
            },
            Opcode.VST4d8 => {
                Str("VST4d8")
            },
            Opcode.VST4d8Pseudo => {
                Str("VST4d8Pseudo")
            },
            Opcode.VST4d8Pseudo_UPD => {
                Str("VST4d8Pseudo_UPD")
            },
            Opcode.VST4d8_UPD => {
                Str("VST4d8_UPD")
            },
            Opcode.VST4q16 => {
                Str("VST4q16")
            },
            Opcode.VST4q16Pseudo_UPD => {
                Str("VST4q16Pseudo_UPD")
            },
            Opcode.VST4q16_UPD => {
                Str("VST4q16_UPD")
            },
            Opcode.VST4q16oddPseudo => {
                Str("VST4q16oddPseudo")
            },
            Opcode.VST4q16oddPseudo_UPD => {
                Str("VST4q16oddPseudo_UPD")
            },
            Opcode.VST4q32 => {
                Str("VST4q32")
            },
            Opcode.VST4q32Pseudo_UPD => {
                Str("VST4q32Pseudo_UPD")
            },
            Opcode.VST4q32_UPD => {
                Str("VST4q32_UPD")
            },
            Opcode.VST4q32oddPseudo => {
                Str("VST4q32oddPseudo")
            },
            Opcode.VST4q32oddPseudo_UPD => {
                Str("VST4q32oddPseudo_UPD")
            },
            Opcode.VST4q8 => {
                Str("VST4q8")
            },
            Opcode.VST4q8Pseudo_UPD => {
                Str("VST4q8Pseudo_UPD")
            },
            Opcode.VST4q8_UPD => {
                Str("VST4q8_UPD")
            },
            Opcode.VST4q8oddPseudo => {
                Str("VST4q8oddPseudo")
            },
            Opcode.VST4q8oddPseudo_UPD => {
                Str("VST4q8oddPseudo_UPD")
            },
            Opcode.VSTMDDB_UPD => {
                Str("VSTMDDB_UPD")
            },
            Opcode.VSTMDIA => {
                Str("VSTMDIA")
            },
            Opcode.VSTMDIA_UPD => {
                Str("VSTMDIA_UPD")
            },
            Opcode.VSTMQIA => {
                Str("VSTMQIA")
            },
            Opcode.VSTMSDB_UPD => {
                Str("VSTMSDB_UPD")
            },
            Opcode.VSTMSIA => {
                Str("VSTMSIA")
            },
            Opcode.VSTMSIA_UPD => {
                Str("VSTMSIA_UPD")
            },
            Opcode.VSTRD => {
                Str("VSTRD")
            },
            Opcode.VSTRH => {
                Str("VSTRH")
            },
            Opcode.VSTRS => {
                Str("VSTRS")
            },
            Opcode.VSTR_FPCXTNS_off => {
                Str("VSTR_FPCXTNS_off")
            },
            Opcode.VSTR_FPCXTNS_post => {
                Str("VSTR_FPCXTNS_post")
            },
            Opcode.VSTR_FPCXTNS_pre => {
                Str("VSTR_FPCXTNS_pre")
            },
            Opcode.VSTR_FPCXTS_off => {
                Str("VSTR_FPCXTS_off")
            },
            Opcode.VSTR_FPCXTS_post => {
                Str("VSTR_FPCXTS_post")
            },
            Opcode.VSTR_FPCXTS_pre => {
                Str("VSTR_FPCXTS_pre")
            },
            Opcode.VSTR_FPSCR_NZCVQC_off => {
                Str("VSTR_FPSCR_NZCVQC_off")
            },
            Opcode.VSTR_FPSCR_NZCVQC_post => {
                Str("VSTR_FPSCR_NZCVQC_post")
            },
            Opcode.VSTR_FPSCR_NZCVQC_pre => {
                Str("VSTR_FPSCR_NZCVQC_pre")
            },
            Opcode.VSTR_FPSCR_off => {
                Str("VSTR_FPSCR_off")
            },
            Opcode.VSTR_FPSCR_post => {
                Str("VSTR_FPSCR_post")
            },
            Opcode.VSTR_FPSCR_pre => {
                Str("VSTR_FPSCR_pre")
            },
            Opcode.VSTR_P0_off => {
                Str("VSTR_P0_off")
            },
            Opcode.VSTR_P0_post => {
                Str("VSTR_P0_post")
            },
            Opcode.VSTR_P0_pre => {
                Str("VSTR_P0_pre")
            },
            Opcode.VSTR_VPR_off => {
                Str("VSTR_VPR_off")
            },
            Opcode.VSTR_VPR_post => {
                Str("VSTR_VPR_post")
            },
            Opcode.VSTR_VPR_pre => {
                Str("VSTR_VPR_pre")
            },
            Opcode.VSUBD => {
                Str("VSUBD")
            },
            Opcode.VSUBH => {
                Str("VSUBH")
            },
            _ => {
                self.name_page30()
            },
        }
    };
    func name_page30(self):Str {
        match self do {
            Opcode.VSUBHNv2i32 => {
                Str("VSUBHNv2i32")
            },
            Opcode.VSUBHNv4i16 => {
                Str("VSUBHNv4i16")
            },
            Opcode.VSUBHNv8i8 => {
                Str("VSUBHNv8i8")
            },
            Opcode.VSUBLsv2i64 => {
                Str("VSUBLsv2i64")
            },
            Opcode.VSUBLsv4i32 => {
                Str("VSUBLsv4i32")
            },
            Opcode.VSUBLsv8i16 => {
                Str("VSUBLsv8i16")
            },
            Opcode.VSUBLuv2i64 => {
                Str("VSUBLuv2i64")
            },
            Opcode.VSUBLuv4i32 => {
                Str("VSUBLuv4i32")
            },
            Opcode.VSUBLuv8i16 => {
                Str("VSUBLuv8i16")
            },
            Opcode.VSUBS => {
                Str("VSUBS")
            },
            Opcode.VSUBWsv2i64 => {
                Str("VSUBWsv2i64")
            },
            Opcode.VSUBWsv4i32 => {
                Str("VSUBWsv4i32")
            },
            Opcode.VSUBWsv8i16 => {
                Str("VSUBWsv8i16")
            },
            Opcode.VSUBWuv2i64 => {
                Str("VSUBWuv2i64")
            },
            Opcode.VSUBWuv4i32 => {
                Str("VSUBWuv4i32")
            },
            Opcode.VSUBWuv8i16 => {
                Str("VSUBWuv8i16")
            },
            Opcode.VSUBfd => {
                Str("VSUBfd")
            },
            Opcode.VSUBfq => {
                Str("VSUBfq")
            },
            Opcode.VSUBhd => {
                Str("VSUBhd")
            },
            Opcode.VSUBhq => {
                Str("VSUBhq")
            },
            Opcode.VSUBv16i8 => {
                Str("VSUBv16i8")
            },
            Opcode.VSUBv1i64 => {
                Str("VSUBv1i64")
            },
            Opcode.VSUBv2i32 => {
                Str("VSUBv2i32")
            },
            Opcode.VSUBv2i64 => {
                Str("VSUBv2i64")
            },
            Opcode.VSUBv4i16 => {
                Str("VSUBv4i16")
            },
            Opcode.VSUBv4i32 => {
                Str("VSUBv4i32")
            },
            Opcode.VSUBv8i16 => {
                Str("VSUBv8i16")
            },
            Opcode.VSUBv8i8 => {
                Str("VSUBv8i8")
            },
            Opcode.VSUDOTDI => {
                Str("VSUDOTDI")
            },
            Opcode.VSUDOTQI => {
                Str("VSUDOTQI")
            },
            Opcode.VSWPd => {
                Str("VSWPd")
            },
            Opcode.VSWPq => {
                Str("VSWPq")
            },
            Opcode.VTBL1 => {
                Str("VTBL1")
            },
            Opcode.VTBL2 => {
                Str("VTBL2")
            },
            Opcode.VTBL3 => {
                Str("VTBL3")
            },
            Opcode.VTBL3Pseudo => {
                Str("VTBL3Pseudo")
            },
            Opcode.VTBL4 => {
                Str("VTBL4")
            },
            Opcode.VTBL4Pseudo => {
                Str("VTBL4Pseudo")
            },
            Opcode.VTBX1 => {
                Str("VTBX1")
            },
            Opcode.VTBX2 => {
                Str("VTBX2")
            },
            Opcode.VTBX3 => {
                Str("VTBX3")
            },
            Opcode.VTBX3Pseudo => {
                Str("VTBX3Pseudo")
            },
            Opcode.VTBX4 => {
                Str("VTBX4")
            },
            Opcode.VTBX4Pseudo => {
                Str("VTBX4Pseudo")
            },
            Opcode.VTOSHD => {
                Str("VTOSHD")
            },
            Opcode.VTOSHH => {
                Str("VTOSHH")
            },
            Opcode.VTOSHS => {
                Str("VTOSHS")
            },
            Opcode.VTOSIRD => {
                Str("VTOSIRD")
            },
            Opcode.VTOSIRH => {
                Str("VTOSIRH")
            },
            Opcode.VTOSIRS => {
                Str("VTOSIRS")
            },
            Opcode.VTOSIZD => {
                Str("VTOSIZD")
            },
            Opcode.VTOSIZH => {
                Str("VTOSIZH")
            },
            Opcode.VTOSIZS => {
                Str("VTOSIZS")
            },
            Opcode.VTOSLD => {
                Str("VTOSLD")
            },
            Opcode.VTOSLH => {
                Str("VTOSLH")
            },
            Opcode.VTOSLS => {
                Str("VTOSLS")
            },
            Opcode.VTOUHD => {
                Str("VTOUHD")
            },
            Opcode.VTOUHH => {
                Str("VTOUHH")
            },
            Opcode.VTOUHS => {
                Str("VTOUHS")
            },
            Opcode.VTOUIRD => {
                Str("VTOUIRD")
            },
            Opcode.VTOUIRH => {
                Str("VTOUIRH")
            },
            Opcode.VTOUIRS => {
                Str("VTOUIRS")
            },
            Opcode.VTOUIZD => {
                Str("VTOUIZD")
            },
            Opcode.VTOUIZH => {
                Str("VTOUIZH")
            },
            Opcode.VTOUIZS => {
                Str("VTOUIZS")
            },
            Opcode.VTOULD => {
                Str("VTOULD")
            },
            Opcode.VTOULH => {
                Str("VTOULH")
            },
            Opcode.VTOULS => {
                Str("VTOULS")
            },
            Opcode.VTRNd16 => {
                Str("VTRNd16")
            },
            Opcode.VTRNd32 => {
                Str("VTRNd32")
            },
            Opcode.VTRNd8 => {
                Str("VTRNd8")
            },
            Opcode.VTRNq16 => {
                Str("VTRNq16")
            },
            Opcode.VTRNq32 => {
                Str("VTRNq32")
            },
            Opcode.VTRNq8 => {
                Str("VTRNq8")
            },
            Opcode.VTSTv16i8 => {
                Str("VTSTv16i8")
            },
            Opcode.VTSTv2i32 => {
                Str("VTSTv2i32")
            },
            Opcode.VTSTv4i16 => {
                Str("VTSTv4i16")
            },
            Opcode.VTSTv4i32 => {
                Str("VTSTv4i32")
            },
            Opcode.VTSTv8i16 => {
                Str("VTSTv8i16")
            },
            Opcode.VTSTv8i8 => {
                Str("VTSTv8i8")
            },
            Opcode.VUDOTD => {
                Str("VUDOTD")
            },
            Opcode.VUDOTDI => {
                Str("VUDOTDI")
            },
            Opcode.VUDOTQ => {
                Str("VUDOTQ")
            },
            Opcode.VUDOTQI => {
                Str("VUDOTQI")
            },
            Opcode.VUHTOD => {
                Str("VUHTOD")
            },
            Opcode.VUHTOH => {
                Str("VUHTOH")
            },
            Opcode.VUHTOS => {
                Str("VUHTOS")
            },
            Opcode.VUITOD => {
                Str("VUITOD")
            },
            Opcode.VUITOH => {
                Str("VUITOH")
            },
            Opcode.VUITOS => {
                Str("VUITOS")
            },
            Opcode.VULTOD => {
                Str("VULTOD")
            },
            Opcode.VULTOH => {
                Str("VULTOH")
            },
            Opcode.VULTOS => {
                Str("VULTOS")
            },
            Opcode.VUMMLA => {
                Str("VUMMLA")
            },
            Opcode.VUSDOTD => {
                Str("VUSDOTD")
            },
            Opcode.VUSDOTDI => {
                Str("VUSDOTDI")
            },
            Opcode.VUSDOTQ => {
                Str("VUSDOTQ")
            },
            Opcode.VUSDOTQI => {
                Str("VUSDOTQI")
            },
            Opcode.VUSMMLA => {
                Str("VUSMMLA")
            },
            Opcode.VUZPd16 => {
                Str("VUZPd16")
            },
            Opcode.VUZPd8 => {
                Str("VUZPd8")
            },
            Opcode.VUZPq16 => {
                Str("VUZPq16")
            },
            Opcode.VUZPq32 => {
                Str("VUZPq32")
            },
            Opcode.VUZPq8 => {
                Str("VUZPq8")
            },
            Opcode.VZIPd16 => {
                Str("VZIPd16")
            },
            Opcode.VZIPd8 => {
                Str("VZIPd8")
            },
            Opcode.VZIPq16 => {
                Str("VZIPq16")
            },
            Opcode.VZIPq32 => {
                Str("VZIPq32")
            },
            Opcode.VZIPq8 => {
                Str("VZIPq8")
            },
            Opcode.sysLDMDA => {
                Str("sysLDMDA")
            },
            Opcode.sysLDMDA_UPD => {
                Str("sysLDMDA_UPD")
            },
            Opcode.sysLDMDB => {
                Str("sysLDMDB")
            },
            Opcode.sysLDMDB_UPD => {
                Str("sysLDMDB_UPD")
            },
            Opcode.sysLDMIA => {
                Str("sysLDMIA")
            },
            Opcode.sysLDMIA_UPD => {
                Str("sysLDMIA_UPD")
            },
            Opcode.sysLDMIB => {
                Str("sysLDMIB")
            },
            Opcode.sysLDMIB_UPD => {
                Str("sysLDMIB_UPD")
            },
            Opcode.sysSTMDA => {
                Str("sysSTMDA")
            },
            Opcode.sysSTMDA_UPD => {
                Str("sysSTMDA_UPD")
            },
            Opcode.sysSTMDB => {
                Str("sysSTMDB")
            },
            Opcode.sysSTMDB_UPD => {
                Str("sysSTMDB_UPD")
            },
            Opcode.sysSTMIA => {
                Str("sysSTMIA")
            },
            Opcode.sysSTMIA_UPD => {
                Str("sysSTMIA_UPD")
            },
            Opcode.sysSTMIB => {
                Str("sysSTMIB")
            },
            Opcode.sysSTMIB_UPD => {
                Str("sysSTMIB_UPD")
            },
            Opcode.t2ADCri => {
                Str("t2ADCri")
            },
            Opcode.t2ADCrr => {
                Str("t2ADCrr")
            },
            Opcode.t2ADCrs => {
                Str("t2ADCrs")
            },
            _ => {
                self.name_page31()
            },
        }
    };
    func name_page31(self):Str {
        match self do {
            Opcode.t2ADDri => {
                Str("t2ADDri")
            },
            Opcode.t2ADDri12 => {
                Str("t2ADDri12")
            },
            Opcode.t2ADDrr => {
                Str("t2ADDrr")
            },
            Opcode.t2ADDrs => {
                Str("t2ADDrs")
            },
            Opcode.t2ADDspImm => {
                Str("t2ADDspImm")
            },
            Opcode.t2ADDspImm12 => {
                Str("t2ADDspImm12")
            },
            Opcode.t2ADR => {
                Str("t2ADR")
            },
            Opcode.t2ANDri => {
                Str("t2ANDri")
            },
            Opcode.t2ANDrr => {
                Str("t2ANDrr")
            },
            Opcode.t2ANDrs => {
                Str("t2ANDrs")
            },
            Opcode.t2ASRri => {
                Str("t2ASRri")
            },
            Opcode.t2ASRrr => {
                Str("t2ASRrr")
            },
            Opcode.t2AUT => {
                Str("t2AUT")
            },
            Opcode.t2AUTG => {
                Str("t2AUTG")
            },
            Opcode.t2B => {
                Str("t2B")
            },
            Opcode.t2BFC => {
                Str("t2BFC")
            },
            Opcode.t2BFI => {
                Str("t2BFI")
            },
            Opcode.t2BFLi => {
                Str("t2BFLi")
            },
            Opcode.t2BFLr => {
                Str("t2BFLr")
            },
            Opcode.t2BFi => {
                Str("t2BFi")
            },
            Opcode.t2BFic => {
                Str("t2BFic")
            },
            Opcode.t2BFr => {
                Str("t2BFr")
            },
            Opcode.t2BICri => {
                Str("t2BICri")
            },
            Opcode.t2BICrr => {
                Str("t2BICrr")
            },
            Opcode.t2BICrs => {
                Str("t2BICrs")
            },
            Opcode.t2BTI => {
                Str("t2BTI")
            },
            Opcode.t2BXAUT => {
                Str("t2BXAUT")
            },
            Opcode.t2BXJ => {
                Str("t2BXJ")
            },
            Opcode.t2Bcc => {
                Str("t2Bcc")
            },
            Opcode.t2CDP => {
                Str("t2CDP")
            },
            Opcode.t2CDP2 => {
                Str("t2CDP2")
            },
            Opcode.t2CLREX => {
                Str("t2CLREX")
            },
            Opcode.t2CLRM => {
                Str("t2CLRM")
            },
            Opcode.t2CLZ => {
                Str("t2CLZ")
            },
            Opcode.t2CMNri => {
                Str("t2CMNri")
            },
            Opcode.t2CMNzrr => {
                Str("t2CMNzrr")
            },
            Opcode.t2CMNzrs => {
                Str("t2CMNzrs")
            },
            Opcode.t2CMPri => {
                Str("t2CMPri")
            },
            Opcode.t2CMPrr => {
                Str("t2CMPrr")
            },
            Opcode.t2CMPrs => {
                Str("t2CMPrs")
            },
            Opcode.t2CPS1p => {
                Str("t2CPS1p")
            },
            Opcode.t2CPS2p => {
                Str("t2CPS2p")
            },
            Opcode.t2CPS3p => {
                Str("t2CPS3p")
            },
            Opcode.t2CRC32B => {
                Str("t2CRC32B")
            },
            Opcode.t2CRC32CB => {
                Str("t2CRC32CB")
            },
            Opcode.t2CRC32CH => {
                Str("t2CRC32CH")
            },
            Opcode.t2CRC32CW => {
                Str("t2CRC32CW")
            },
            Opcode.t2CRC32H => {
                Str("t2CRC32H")
            },
            Opcode.t2CRC32W => {
                Str("t2CRC32W")
            },
            Opcode.t2CSEL => {
                Str("t2CSEL")
            },
            Opcode.t2CSINC => {
                Str("t2CSINC")
            },
            Opcode.t2CSINV => {
                Str("t2CSINV")
            },
            Opcode.t2CSNEG => {
                Str("t2CSNEG")
            },
            Opcode.t2DBG => {
                Str("t2DBG")
            },
            Opcode.t2DCPS1 => {
                Str("t2DCPS1")
            },
            Opcode.t2DCPS2 => {
                Str("t2DCPS2")
            },
            Opcode.t2DCPS3 => {
                Str("t2DCPS3")
            },
            Opcode.t2DLS => {
                Str("t2DLS")
            },
            Opcode.t2DMB => {
                Str("t2DMB")
            },
            Opcode.t2DSB => {
                Str("t2DSB")
            },
            Opcode.t2EORri => {
                Str("t2EORri")
            },
            Opcode.t2EORrr => {
                Str("t2EORrr")
            },
            Opcode.t2EORrs => {
                Str("t2EORrs")
            },
            Opcode.t2HINT => {
                Str("t2HINT")
            },
            Opcode.t2HVC => {
                Str("t2HVC")
            },
            Opcode.t2ISB => {
                Str("t2ISB")
            },
            Opcode.t2IT => {
                Str("t2IT")
            },
            Opcode.t2Int_eh_sjlj_setjmp => {
                Str("t2Int_eh_sjlj_setjmp")
            },
            Opcode.t2Int_eh_sjlj_setjmp_nofp => {
                Str("t2Int_eh_sjlj_setjmp_nofp")
            },
            Opcode.t2LDA => {
                Str("t2LDA")
            },
            Opcode.t2LDAB => {
                Str("t2LDAB")
            },
            Opcode.t2LDAEX => {
                Str("t2LDAEX")
            },
            Opcode.t2LDAEXB => {
                Str("t2LDAEXB")
            },
            Opcode.t2LDAEXD => {
                Str("t2LDAEXD")
            },
            Opcode.t2LDAEXH => {
                Str("t2LDAEXH")
            },
            Opcode.t2LDAH => {
                Str("t2LDAH")
            },
            Opcode.t2LDC2L_OFFSET => {
                Str("t2LDC2L_OFFSET")
            },
            Opcode.t2LDC2L_OPTION => {
                Str("t2LDC2L_OPTION")
            },
            Opcode.t2LDC2L_POST => {
                Str("t2LDC2L_POST")
            },
            Opcode.t2LDC2L_PRE => {
                Str("t2LDC2L_PRE")
            },
            Opcode.t2LDC2_OFFSET => {
                Str("t2LDC2_OFFSET")
            },
            Opcode.t2LDC2_OPTION => {
                Str("t2LDC2_OPTION")
            },
            Opcode.t2LDC2_POST => {
                Str("t2LDC2_POST")
            },
            Opcode.t2LDC2_PRE => {
                Str("t2LDC2_PRE")
            },
            Opcode.t2LDCL_OFFSET => {
                Str("t2LDCL_OFFSET")
            },
            Opcode.t2LDCL_OPTION => {
                Str("t2LDCL_OPTION")
            },
            Opcode.t2LDCL_POST => {
                Str("t2LDCL_POST")
            },
            Opcode.t2LDCL_PRE => {
                Str("t2LDCL_PRE")
            },
            Opcode.t2LDC_OFFSET => {
                Str("t2LDC_OFFSET")
            },
            Opcode.t2LDC_OPTION => {
                Str("t2LDC_OPTION")
            },
            Opcode.t2LDC_POST => {
                Str("t2LDC_POST")
            },
            Opcode.t2LDC_PRE => {
                Str("t2LDC_PRE")
            },
            Opcode.t2LDMDB => {
                Str("t2LDMDB")
            },
            Opcode.t2LDMDB_UPD => {
                Str("t2LDMDB_UPD")
            },
            Opcode.t2LDMIA => {
                Str("t2LDMIA")
            },
            Opcode.t2LDMIA_UPD => {
                Str("t2LDMIA_UPD")
            },
            Opcode.t2LDRBT => {
                Str("t2LDRBT")
            },
            Opcode.t2LDRB_POST => {
                Str("t2LDRB_POST")
            },
            Opcode.t2LDRB_PRE => {
                Str("t2LDRB_PRE")
            },
            Opcode.t2LDRBi12 => {
                Str("t2LDRBi12")
            },
            Opcode.t2LDRBi8 => {
                Str("t2LDRBi8")
            },
            Opcode.t2LDRBpci => {
                Str("t2LDRBpci")
            },
            Opcode.t2LDRBs => {
                Str("t2LDRBs")
            },
            Opcode.t2LDRD_POST => {
                Str("t2LDRD_POST")
            },
            Opcode.t2LDRD_PRE => {
                Str("t2LDRD_PRE")
            },
            Opcode.t2LDRDi8 => {
                Str("t2LDRDi8")
            },
            Opcode.t2LDREX => {
                Str("t2LDREX")
            },
            Opcode.t2LDREXB => {
                Str("t2LDREXB")
            },
            Opcode.t2LDREXD => {
                Str("t2LDREXD")
            },
            Opcode.t2LDREXH => {
                Str("t2LDREXH")
            },
            Opcode.t2LDRHT => {
                Str("t2LDRHT")
            },
            Opcode.t2LDRH_POST => {
                Str("t2LDRH_POST")
            },
            Opcode.t2LDRH_PRE => {
                Str("t2LDRH_PRE")
            },
            Opcode.t2LDRHi12 => {
                Str("t2LDRHi12")
            },
            Opcode.t2LDRHi8 => {
                Str("t2LDRHi8")
            },
            Opcode.t2LDRHpci => {
                Str("t2LDRHpci")
            },
            Opcode.t2LDRHs => {
                Str("t2LDRHs")
            },
            Opcode.t2LDRSBT => {
                Str("t2LDRSBT")
            },
            Opcode.t2LDRSB_POST => {
                Str("t2LDRSB_POST")
            },
            Opcode.t2LDRSB_PRE => {
                Str("t2LDRSB_PRE")
            },
            Opcode.t2LDRSBi12 => {
                Str("t2LDRSBi12")
            },
            Opcode.t2LDRSBi8 => {
                Str("t2LDRSBi8")
            },
            Opcode.t2LDRSBpci => {
                Str("t2LDRSBpci")
            },
            Opcode.t2LDRSBs => {
                Str("t2LDRSBs")
            },
            Opcode.t2LDRSHT => {
                Str("t2LDRSHT")
            },
            Opcode.t2LDRSH_POST => {
                Str("t2LDRSH_POST")
            },
            Opcode.t2LDRSH_PRE => {
                Str("t2LDRSH_PRE")
            },
            Opcode.t2LDRSHi12 => {
                Str("t2LDRSHi12")
            },
            _ => {
                self.name_page32()
            },
        }
    };
    func name_page32(self):Str {
        match self do {
            Opcode.t2LDRSHi8 => {
                Str("t2LDRSHi8")
            },
            Opcode.t2LDRSHpci => {
                Str("t2LDRSHpci")
            },
            Opcode.t2LDRSHs => {
                Str("t2LDRSHs")
            },
            Opcode.t2LDRT => {
                Str("t2LDRT")
            },
            Opcode.t2LDR_POST => {
                Str("t2LDR_POST")
            },
            Opcode.t2LDR_PRE => {
                Str("t2LDR_PRE")
            },
            Opcode.t2LDRi12 => {
                Str("t2LDRi12")
            },
            Opcode.t2LDRi8 => {
                Str("t2LDRi8")
            },
            Opcode.t2LDRpci => {
                Str("t2LDRpci")
            },
            Opcode.t2LDRs => {
                Str("t2LDRs")
            },
            Opcode.t2LE => {
                Str("t2LE")
            },
            Opcode.t2LEUpdate => {
                Str("t2LEUpdate")
            },
            Opcode.t2LSLri => {
                Str("t2LSLri")
            },
            Opcode.t2LSLrr => {
                Str("t2LSLrr")
            },
            Opcode.t2LSRri => {
                Str("t2LSRri")
            },
            Opcode.t2LSRrr => {
                Str("t2LSRrr")
            },
            Opcode.t2MCR => {
                Str("t2MCR")
            },
            Opcode.t2MCR2 => {
                Str("t2MCR2")
            },
            Opcode.t2MCRR => {
                Str("t2MCRR")
            },
            Opcode.t2MCRR2 => {
                Str("t2MCRR2")
            },
            Opcode.t2MLA => {
                Str("t2MLA")
            },
            Opcode.t2MLS => {
                Str("t2MLS")
            },
            Opcode.t2MOVTi16 => {
                Str("t2MOVTi16")
            },
            Opcode.t2MOVi => {
                Str("t2MOVi")
            },
            Opcode.t2MOVi16 => {
                Str("t2MOVi16")
            },
            Opcode.t2MOVr => {
                Str("t2MOVr")
            },
            Opcode.t2MOVsra_glue => {
                Str("t2MOVsra_glue")
            },
            Opcode.t2MOVsrl_glue => {
                Str("t2MOVsrl_glue")
            },
            Opcode.t2MRC => {
                Str("t2MRC")
            },
            Opcode.t2MRC2 => {
                Str("t2MRC2")
            },
            Opcode.t2MRRC => {
                Str("t2MRRC")
            },
            Opcode.t2MRRC2 => {
                Str("t2MRRC2")
            },
            Opcode.t2MRS_AR => {
                Str("t2MRS_AR")
            },
            Opcode.t2MRS_M => {
                Str("t2MRS_M")
            },
            Opcode.t2MRSbanked => {
                Str("t2MRSbanked")
            },
            Opcode.t2MRSsys_AR => {
                Str("t2MRSsys_AR")
            },
            Opcode.t2MSR_AR => {
                Str("t2MSR_AR")
            },
            Opcode.t2MSR_M => {
                Str("t2MSR_M")
            },
            Opcode.t2MSRbanked => {
                Str("t2MSRbanked")
            },
            Opcode.t2MUL => {
                Str("t2MUL")
            },
            Opcode.t2MVNi => {
                Str("t2MVNi")
            },
            Opcode.t2MVNr => {
                Str("t2MVNr")
            },
            Opcode.t2MVNs => {
                Str("t2MVNs")
            },
            Opcode.t2ORNri => {
                Str("t2ORNri")
            },
            Opcode.t2ORNrr => {
                Str("t2ORNrr")
            },
            Opcode.t2ORNrs => {
                Str("t2ORNrs")
            },
            Opcode.t2ORRri => {
                Str("t2ORRri")
            },
            Opcode.t2ORRrr => {
                Str("t2ORRrr")
            },
            Opcode.t2ORRrs => {
                Str("t2ORRrs")
            },
            Opcode.t2PAC => {
                Str("t2PAC")
            },
            Opcode.t2PACBTI => {
                Str("t2PACBTI")
            },
            Opcode.t2PACG => {
                Str("t2PACG")
            },
            Opcode.t2PKHBT => {
                Str("t2PKHBT")
            },
            Opcode.t2PKHTB => {
                Str("t2PKHTB")
            },
            Opcode.t2PLDWi12 => {
                Str("t2PLDWi12")
            },
            Opcode.t2PLDWi8 => {
                Str("t2PLDWi8")
            },
            Opcode.t2PLDWs => {
                Str("t2PLDWs")
            },
            Opcode.t2PLDi12 => {
                Str("t2PLDi12")
            },
            Opcode.t2PLDi8 => {
                Str("t2PLDi8")
            },
            Opcode.t2PLDpci => {
                Str("t2PLDpci")
            },
            Opcode.t2PLDs => {
                Str("t2PLDs")
            },
            Opcode.t2PLIi12 => {
                Str("t2PLIi12")
            },
            Opcode.t2PLIi8 => {
                Str("t2PLIi8")
            },
            Opcode.t2PLIpci => {
                Str("t2PLIpci")
            },
            Opcode.t2PLIs => {
                Str("t2PLIs")
            },
            Opcode.t2QADD => {
                Str("t2QADD")
            },
            Opcode.t2QADD16 => {
                Str("t2QADD16")
            },
            Opcode.t2QADD8 => {
                Str("t2QADD8")
            },
            Opcode.t2QASX => {
                Str("t2QASX")
            },
            Opcode.t2QDADD => {
                Str("t2QDADD")
            },
            Opcode.t2QDSUB => {
                Str("t2QDSUB")
            },
            Opcode.t2QSAX => {
                Str("t2QSAX")
            },
            Opcode.t2QSUB => {
                Str("t2QSUB")
            },
            Opcode.t2QSUB16 => {
                Str("t2QSUB16")
            },
            Opcode.t2QSUB8 => {
                Str("t2QSUB8")
            },
            Opcode.t2RBIT => {
                Str("t2RBIT")
            },
            Opcode.t2REV => {
                Str("t2REV")
            },
            Opcode.t2REV16 => {
                Str("t2REV16")
            },
            Opcode.t2REVSH => {
                Str("t2REVSH")
            },
            Opcode.t2RFEDB => {
                Str("t2RFEDB")
            },
            Opcode.t2RFEDBW => {
                Str("t2RFEDBW")
            },
            Opcode.t2RFEIA => {
                Str("t2RFEIA")
            },
            Opcode.t2RFEIAW => {
                Str("t2RFEIAW")
            },
            Opcode.t2RORri => {
                Str("t2RORri")
            },
            Opcode.t2RORrr => {
                Str("t2RORrr")
            },
            Opcode.t2RRX => {
                Str("t2RRX")
            },
            Opcode.t2RSBri => {
                Str("t2RSBri")
            },
            Opcode.t2RSBrr => {
                Str("t2RSBrr")
            },
            Opcode.t2RSBrs => {
                Str("t2RSBrs")
            },
            Opcode.t2SADD16 => {
                Str("t2SADD16")
            },
            Opcode.t2SADD8 => {
                Str("t2SADD8")
            },
            Opcode.t2SASX => {
                Str("t2SASX")
            },
            Opcode.t2SB => {
                Str("t2SB")
            },
            Opcode.t2SBCri => {
                Str("t2SBCri")
            },
            Opcode.t2SBCrr => {
                Str("t2SBCrr")
            },
            Opcode.t2SBCrs => {
                Str("t2SBCrs")
            },
            Opcode.t2SBFX => {
                Str("t2SBFX")
            },
            Opcode.t2SDIV => {
                Str("t2SDIV")
            },
            Opcode.t2SEL => {
                Str("t2SEL")
            },
            Opcode.t2SETPAN => {
                Str("t2SETPAN")
            },
            Opcode.t2SG => {
                Str("t2SG")
            },
            Opcode.t2SHADD16 => {
                Str("t2SHADD16")
            },
            Opcode.t2SHADD8 => {
                Str("t2SHADD8")
            },
            Opcode.t2SHASX => {
                Str("t2SHASX")
            },
            Opcode.t2SHSAX => {
                Str("t2SHSAX")
            },
            Opcode.t2SHSUB16 => {
                Str("t2SHSUB16")
            },
            Opcode.t2SHSUB8 => {
                Str("t2SHSUB8")
            },
            Opcode.t2SMC => {
                Str("t2SMC")
            },
            Opcode.t2SMLABB => {
                Str("t2SMLABB")
            },
            Opcode.t2SMLABT => {
                Str("t2SMLABT")
            },
            Opcode.t2SMLAD => {
                Str("t2SMLAD")
            },
            Opcode.t2SMLADX => {
                Str("t2SMLADX")
            },
            Opcode.t2SMLAL => {
                Str("t2SMLAL")
            },
            Opcode.t2SMLALBB => {
                Str("t2SMLALBB")
            },
            Opcode.t2SMLALBT => {
                Str("t2SMLALBT")
            },
            Opcode.t2SMLALD => {
                Str("t2SMLALD")
            },
            Opcode.t2SMLALDX => {
                Str("t2SMLALDX")
            },
            Opcode.t2SMLALTB => {
                Str("t2SMLALTB")
            },
            Opcode.t2SMLALTT => {
                Str("t2SMLALTT")
            },
            Opcode.t2SMLATB => {
                Str("t2SMLATB")
            },
            Opcode.t2SMLATT => {
                Str("t2SMLATT")
            },
            Opcode.t2SMLAWB => {
                Str("t2SMLAWB")
            },
            Opcode.t2SMLAWT => {
                Str("t2SMLAWT")
            },
            Opcode.t2SMLSD => {
                Str("t2SMLSD")
            },
            Opcode.t2SMLSDX => {
                Str("t2SMLSDX")
            },
            Opcode.t2SMLSLD => {
                Str("t2SMLSLD")
            },
            Opcode.t2SMLSLDX => {
                Str("t2SMLSLDX")
            },
            Opcode.t2SMMLA => {
                Str("t2SMMLA")
            },
            _ => {
                self.name_page33()
            },
        }
    };
    func name_page33(self):Str {
        match self do {
            Opcode.t2SMMLAR => {
                Str("t2SMMLAR")
            },
            Opcode.t2SMMLS => {
                Str("t2SMMLS")
            },
            Opcode.t2SMMLSR => {
                Str("t2SMMLSR")
            },
            Opcode.t2SMMUL => {
                Str("t2SMMUL")
            },
            Opcode.t2SMMULR => {
                Str("t2SMMULR")
            },
            Opcode.t2SMUAD => {
                Str("t2SMUAD")
            },
            Opcode.t2SMUADX => {
                Str("t2SMUADX")
            },
            Opcode.t2SMULBB => {
                Str("t2SMULBB")
            },
            Opcode.t2SMULBT => {
                Str("t2SMULBT")
            },
            Opcode.t2SMULL => {
                Str("t2SMULL")
            },
            Opcode.t2SMULTB => {
                Str("t2SMULTB")
            },
            Opcode.t2SMULTT => {
                Str("t2SMULTT")
            },
            Opcode.t2SMULWB => {
                Str("t2SMULWB")
            },
            Opcode.t2SMULWT => {
                Str("t2SMULWT")
            },
            Opcode.t2SMUSD => {
                Str("t2SMUSD")
            },
            Opcode.t2SMUSDX => {
                Str("t2SMUSDX")
            },
            Opcode.t2SRSDB => {
                Str("t2SRSDB")
            },
            Opcode.t2SRSDB_UPD => {
                Str("t2SRSDB_UPD")
            },
            Opcode.t2SRSIA => {
                Str("t2SRSIA")
            },
            Opcode.t2SRSIA_UPD => {
                Str("t2SRSIA_UPD")
            },
            Opcode.t2SSAT => {
                Str("t2SSAT")
            },
            Opcode.t2SSAT16 => {
                Str("t2SSAT16")
            },
            Opcode.t2SSAX => {
                Str("t2SSAX")
            },
            Opcode.t2SSUB16 => {
                Str("t2SSUB16")
            },
            Opcode.t2SSUB8 => {
                Str("t2SSUB8")
            },
            Opcode.t2STC2L_OFFSET => {
                Str("t2STC2L_OFFSET")
            },
            Opcode.t2STC2L_OPTION => {
                Str("t2STC2L_OPTION")
            },
            Opcode.t2STC2L_POST => {
                Str("t2STC2L_POST")
            },
            Opcode.t2STC2L_PRE => {
                Str("t2STC2L_PRE")
            },
            Opcode.t2STC2_OFFSET => {
                Str("t2STC2_OFFSET")
            },
            Opcode.t2STC2_OPTION => {
                Str("t2STC2_OPTION")
            },
            Opcode.t2STC2_POST => {
                Str("t2STC2_POST")
            },
            Opcode.t2STC2_PRE => {
                Str("t2STC2_PRE")
            },
            Opcode.t2STCL_OFFSET => {
                Str("t2STCL_OFFSET")
            },
            Opcode.t2STCL_OPTION => {
                Str("t2STCL_OPTION")
            },
            Opcode.t2STCL_POST => {
                Str("t2STCL_POST")
            },
            Opcode.t2STCL_PRE => {
                Str("t2STCL_PRE")
            },
            Opcode.t2STC_OFFSET => {
                Str("t2STC_OFFSET")
            },
            Opcode.t2STC_OPTION => {
                Str("t2STC_OPTION")
            },
            Opcode.t2STC_POST => {
                Str("t2STC_POST")
            },
            Opcode.t2STC_PRE => {
                Str("t2STC_PRE")
            },
            Opcode.t2STL => {
                Str("t2STL")
            },
            Opcode.t2STLB => {
                Str("t2STLB")
            },
            Opcode.t2STLEX => {
                Str("t2STLEX")
            },
            Opcode.t2STLEXB => {
                Str("t2STLEXB")
            },
            Opcode.t2STLEXD => {
                Str("t2STLEXD")
            },
            Opcode.t2STLEXH => {
                Str("t2STLEXH")
            },
            Opcode.t2STLH => {
                Str("t2STLH")
            },
            Opcode.t2STMDB => {
                Str("t2STMDB")
            },
            Opcode.t2STMDB_UPD => {
                Str("t2STMDB_UPD")
            },
            Opcode.t2STMIA => {
                Str("t2STMIA")
            },
            Opcode.t2STMIA_UPD => {
                Str("t2STMIA_UPD")
            },
            Opcode.t2STRBT => {
                Str("t2STRBT")
            },
            Opcode.t2STRB_POST => {
                Str("t2STRB_POST")
            },
            Opcode.t2STRB_PRE => {
                Str("t2STRB_PRE")
            },
            Opcode.t2STRBi12 => {
                Str("t2STRBi12")
            },
            Opcode.t2STRBi8 => {
                Str("t2STRBi8")
            },
            Opcode.t2STRBs => {
                Str("t2STRBs")
            },
            Opcode.t2STRD_POST => {
                Str("t2STRD_POST")
            },
            Opcode.t2STRD_PRE => {
                Str("t2STRD_PRE")
            },
            Opcode.t2STRDi8 => {
                Str("t2STRDi8")
            },
            Opcode.t2STREX => {
                Str("t2STREX")
            },
            Opcode.t2STREXB => {
                Str("t2STREXB")
            },
            Opcode.t2STREXD => {
                Str("t2STREXD")
            },
            Opcode.t2STREXH => {
                Str("t2STREXH")
            },
            Opcode.t2STRHT => {
                Str("t2STRHT")
            },
            Opcode.t2STRH_POST => {
                Str("t2STRH_POST")
            },
            Opcode.t2STRH_PRE => {
                Str("t2STRH_PRE")
            },
            Opcode.t2STRHi12 => {
                Str("t2STRHi12")
            },
            Opcode.t2STRHi8 => {
                Str("t2STRHi8")
            },
            Opcode.t2STRHs => {
                Str("t2STRHs")
            },
            Opcode.t2STRT => {
                Str("t2STRT")
            },
            Opcode.t2STR_POST => {
                Str("t2STR_POST")
            },
            Opcode.t2STR_PRE => {
                Str("t2STR_PRE")
            },
            Opcode.t2STRi12 => {
                Str("t2STRi12")
            },
            Opcode.t2STRi8 => {
                Str("t2STRi8")
            },
            Opcode.t2STRs => {
                Str("t2STRs")
            },
            Opcode.t2SUBS_PC_LR => {
                Str("t2SUBS_PC_LR")
            },
            Opcode.t2SUBri => {
                Str("t2SUBri")
            },
            Opcode.t2SUBri12 => {
                Str("t2SUBri12")
            },
            Opcode.t2SUBrr => {
                Str("t2SUBrr")
            },
            Opcode.t2SUBrs => {
                Str("t2SUBrs")
            },
            Opcode.t2SUBspImm => {
                Str("t2SUBspImm")
            },
            Opcode.t2SUBspImm12 => {
                Str("t2SUBspImm12")
            },
            Opcode.t2SXTAB => {
                Str("t2SXTAB")
            },
            Opcode.t2SXTAB16 => {
                Str("t2SXTAB16")
            },
            Opcode.t2SXTAH => {
                Str("t2SXTAH")
            },
            Opcode.t2SXTB => {
                Str("t2SXTB")
            },
            Opcode.t2SXTB16 => {
                Str("t2SXTB16")
            },
            Opcode.t2SXTH => {
                Str("t2SXTH")
            },
            Opcode.t2TBB => {
                Str("t2TBB")
            },
            Opcode.t2TBH => {
                Str("t2TBH")
            },
            Opcode.t2TEQri => {
                Str("t2TEQri")
            },
            Opcode.t2TEQrr => {
                Str("t2TEQrr")
            },
            Opcode.t2TEQrs => {
                Str("t2TEQrs")
            },
            Opcode.t2TSB => {
                Str("t2TSB")
            },
            Opcode.t2TSTri => {
                Str("t2TSTri")
            },
            Opcode.t2TSTrr => {
                Str("t2TSTrr")
            },
            Opcode.t2TSTrs => {
                Str("t2TSTrs")
            },
            Opcode.t2TT => {
                Str("t2TT")
            },
            Opcode.t2TTA => {
                Str("t2TTA")
            },
            Opcode.t2TTAT => {
                Str("t2TTAT")
            },
            Opcode.t2TTT => {
                Str("t2TTT")
            },
            Opcode.t2UADD16 => {
                Str("t2UADD16")
            },
            Opcode.t2UADD8 => {
                Str("t2UADD8")
            },
            Opcode.t2UASX => {
                Str("t2UASX")
            },
            Opcode.t2UBFX => {
                Str("t2UBFX")
            },
            Opcode.t2UDF => {
                Str("t2UDF")
            },
            Opcode.t2UDIV => {
                Str("t2UDIV")
            },
            Opcode.t2UHADD16 => {
                Str("t2UHADD16")
            },
            Opcode.t2UHADD8 => {
                Str("t2UHADD8")
            },
            Opcode.t2UHASX => {
                Str("t2UHASX")
            },
            Opcode.t2UHSAX => {
                Str("t2UHSAX")
            },
            Opcode.t2UHSUB16 => {
                Str("t2UHSUB16")
            },
            Opcode.t2UHSUB8 => {
                Str("t2UHSUB8")
            },
            Opcode.t2UMAAL => {
                Str("t2UMAAL")
            },
            Opcode.t2UMLAL => {
                Str("t2UMLAL")
            },
            Opcode.t2UMULL => {
                Str("t2UMULL")
            },
            Opcode.t2UQADD16 => {
                Str("t2UQADD16")
            },
            Opcode.t2UQADD8 => {
                Str("t2UQADD8")
            },
            Opcode.t2UQASX => {
                Str("t2UQASX")
            },
            Opcode.t2UQSAX => {
                Str("t2UQSAX")
            },
            Opcode.t2UQSUB16 => {
                Str("t2UQSUB16")
            },
            Opcode.t2UQSUB8 => {
                Str("t2UQSUB8")
            },
            Opcode.t2USAD8 => {
                Str("t2USAD8")
            },
            Opcode.t2USADA8 => {
                Str("t2USADA8")
            },
            Opcode.t2USAT => {
                Str("t2USAT")
            },
            Opcode.t2USAT16 => {
                Str("t2USAT16")
            },
            _ => {
                self.name_page34()
            },
        }
    };
    func name_page34(self):Str {
        match self do {
            Opcode.t2USAX => {
                Str("t2USAX")
            },
            Opcode.t2USUB16 => {
                Str("t2USUB16")
            },
            Opcode.t2USUB8 => {
                Str("t2USUB8")
            },
            Opcode.t2UXTAB => {
                Str("t2UXTAB")
            },
            Opcode.t2UXTAB16 => {
                Str("t2UXTAB16")
            },
            Opcode.t2UXTAH => {
                Str("t2UXTAH")
            },
            Opcode.t2UXTB => {
                Str("t2UXTB")
            },
            Opcode.t2UXTB16 => {
                Str("t2UXTB16")
            },
            Opcode.t2UXTH => {
                Str("t2UXTH")
            },
            Opcode.t2WLS => {
                Str("t2WLS")
            },
            Opcode.tADC => {
                Str("tADC")
            },
            Opcode.tADDhirr => {
                Str("tADDhirr")
            },
            Opcode.tADDi3 => {
                Str("tADDi3")
            },
            Opcode.tADDi8 => {
                Str("tADDi8")
            },
            Opcode.tADDrSP => {
                Str("tADDrSP")
            },
            Opcode.tADDrSPi => {
                Str("tADDrSPi")
            },
            Opcode.tADDrr => {
                Str("tADDrr")
            },
            Opcode.tADDspi => {
                Str("tADDspi")
            },
            Opcode.tADDspr => {
                Str("tADDspr")
            },
            Opcode.tADR => {
                Str("tADR")
            },
            Opcode.tAND => {
                Str("tAND")
            },
            Opcode.tASRri => {
                Str("tASRri")
            },
            Opcode.tASRrr => {
                Str("tASRrr")
            },
            Opcode.tB => {
                Str("tB")
            },
            Opcode.tBIC => {
                Str("tBIC")
            },
            Opcode.tBKPT => {
                Str("tBKPT")
            },
            Opcode.tBL => {
                Str("tBL")
            },
            Opcode.tBLXNSr => {
                Str("tBLXNSr")
            },
            Opcode.tBLXi => {
                Str("tBLXi")
            },
            Opcode.tBLXr => {
                Str("tBLXr")
            },
            Opcode.tBX => {
                Str("tBX")
            },
            Opcode.tBXNS => {
                Str("tBXNS")
            },
            Opcode.tBcc => {
                Str("tBcc")
            },
            Opcode.tCBNZ => {
                Str("tCBNZ")
            },
            Opcode.tCBZ => {
                Str("tCBZ")
            },
            Opcode.tCMNz => {
                Str("tCMNz")
            },
            Opcode.tCMPhir => {
                Str("tCMPhir")
            },
            Opcode.tCMPi8 => {
                Str("tCMPi8")
            },
            Opcode.tCMPr => {
                Str("tCMPr")
            },
            Opcode.tCPS => {
                Str("tCPS")
            },
            Opcode.tEOR => {
                Str("tEOR")
            },
            Opcode.tHINT => {
                Str("tHINT")
            },
            Opcode.tHLT => {
                Str("tHLT")
            },
            Opcode.tInt_WIN_eh_sjlj_longjmp => {
                Str("tInt_WIN_eh_sjlj_longjmp")
            },
            Opcode.tInt_eh_sjlj_longjmp => {
                Str("tInt_eh_sjlj_longjmp")
            },
            Opcode.tInt_eh_sjlj_setjmp => {
                Str("tInt_eh_sjlj_setjmp")
            },
            Opcode.tLDMIA => {
                Str("tLDMIA")
            },
            Opcode.tLDRBi => {
                Str("tLDRBi")
            },
            Opcode.tLDRBr => {
                Str("tLDRBr")
            },
            Opcode.tLDRHi => {
                Str("tLDRHi")
            },
            Opcode.tLDRHr => {
                Str("tLDRHr")
            },
            Opcode.tLDRSB => {
                Str("tLDRSB")
            },
            Opcode.tLDRSH => {
                Str("tLDRSH")
            },
            Opcode.tLDRi => {
                Str("tLDRi")
            },
            Opcode.tLDRpci => {
                Str("tLDRpci")
            },
            Opcode.tLDRr => {
                Str("tLDRr")
            },
            Opcode.tLDRspi => {
                Str("tLDRspi")
            },
            Opcode.tLSLri => {
                Str("tLSLri")
            },
            Opcode.tLSLrr => {
                Str("tLSLrr")
            },
            Opcode.tLSRri => {
                Str("tLSRri")
            },
            Opcode.tLSRrr => {
                Str("tLSRrr")
            },
            Opcode.tMOVSr => {
                Str("tMOVSr")
            },
            Opcode.tMOVi8 => {
                Str("tMOVi8")
            },
            Opcode.tMOVr => {
                Str("tMOVr")
            },
            Opcode.tMUL => {
                Str("tMUL")
            },
            Opcode.tMVN => {
                Str("tMVN")
            },
            Opcode.tORR => {
                Str("tORR")
            },
            Opcode.tPICADD => {
                Str("tPICADD")
            },
            Opcode.tPOP => {
                Str("tPOP")
            },
            Opcode.tPUSH => {
                Str("tPUSH")
            },
            Opcode.tREV => {
                Str("tREV")
            },
            Opcode.tREV16 => {
                Str("tREV16")
            },
            Opcode.tREVSH => {
                Str("tREVSH")
            },
            Opcode.tROR => {
                Str("tROR")
            },
            Opcode.tRSB => {
                Str("tRSB")
            },
            Opcode.tSBC => {
                Str("tSBC")
            },
            Opcode.tSETEND => {
                Str("tSETEND")
            },
            Opcode.tSTMIA_UPD => {
                Str("tSTMIA_UPD")
            },
            Opcode.tSTRBi => {
                Str("tSTRBi")
            },
            Opcode.tSTRBr => {
                Str("tSTRBr")
            },
            Opcode.tSTRHi => {
                Str("tSTRHi")
            },
            Opcode.tSTRHr => {
                Str("tSTRHr")
            },
            Opcode.tSTRi => {
                Str("tSTRi")
            },
            Opcode.tSTRr => {
                Str("tSTRr")
            },
            Opcode.tSTRspi => {
                Str("tSTRspi")
            },
            Opcode.tSUBi3 => {
                Str("tSUBi3")
            },
            Opcode.tSUBi8 => {
                Str("tSUBi8")
            },
            Opcode.tSUBrr => {
                Str("tSUBrr")
            },
            Opcode.tSUBspi => {
                Str("tSUBspi")
            },
            Opcode.tSVC => {
                Str("tSVC")
            },
            Opcode.tSXTB => {
                Str("tSXTB")
            },
            Opcode.tSXTH => {
                Str("tSXTH")
            },
            Opcode.tTRAP => {
                Str("tTRAP")
            },
            Opcode.tTST => {
                Str("tTST")
            },
            Opcode.tUDF => {
                Str("tUDF")
            },
            Opcode.tUXTB => {
                Str("tUXTB")
            },
            Opcode.tUXTH => {
                Str("tUXTH")
            },
            Opcode.t__brkdiv0 => {
                Str("t__brkdiv0")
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
func opcode_from_id_page0(value:USize):Opcode {
    match value do {
        0u => {
            Opcode.PHI
        },
        1u => {
            Opcode.INLINEASM
        },
        2u => {
            Opcode.INLINEASM_BR
        },
        3u => {
            Opcode.CFI_INSTRUCTION
        },
        4u => {
            Opcode.EH_LABEL
        },
        5u => {
            Opcode.GC_LABEL
        },
        6u => {
            Opcode.ANNOTATION_LABEL
        },
        7u => {
            Opcode.KILL
        },
        8u => {
            Opcode.EXTRACT_SUBREG
        },
        9u => {
            Opcode.INSERT_SUBREG
        },
        10u => {
            Opcode.IMPLICIT_DEF
        },
        11u => {
            Opcode.SUBREG_TO_REG
        },
        12u => {
            Opcode.COPY_TO_REGCLASS
        },
        13u => {
            Opcode.DBG_VALUE
        },
        14u => {
            Opcode.DBG_VALUE_LIST
        },
        15u => {
            Opcode.DBG_INSTR_REF
        },
        16u => {
            Opcode.DBG_PHI
        },
        17u => {
            Opcode.DBG_LABEL
        },
        18u => {
            Opcode.REG_SEQUENCE
        },
        19u => {
            Opcode.COPY
        },
        20u => {
            Opcode.BUNDLE
        },
        21u => {
            Opcode.LIFETIME_START
        },
        22u => {
            Opcode.LIFETIME_END
        },
        23u => {
            Opcode.PSEUDO_PROBE
        },
        24u => {
            Opcode.ARITH_FENCE
        },
        25u => {
            Opcode.STACKMAP
        },
        26u => {
            Opcode.FENTRY_CALL
        },
        27u => {
            Opcode.PATCHPOINT
        },
        28u => {
            Opcode.LOAD_STACK_GUARD
        },
        29u => {
            Opcode.PREALLOCATED_SETUP
        },
        30u => {
            Opcode.PREALLOCATED_ARG
        },
        31u => {
            Opcode.STATEPOINT
        },
        32u => {
            Opcode.LOCAL_ESCAPE
        },
        33u => {
            Opcode.FAULTING_OP
        },
        34u => {
            Opcode.PATCHABLE_OP
        },
        35u => {
            Opcode.PATCHABLE_FUNCTION_ENTER
        },
        36u => {
            Opcode.PATCHABLE_RET
        },
        37u => {
            Opcode.PATCHABLE_FUNCTION_EXIT
        },
        38u => {
            Opcode.PATCHABLE_TAIL_CALL
        },
        39u => {
            Opcode.PATCHABLE_EVENT_CALL
        },
        40u => {
            Opcode.PATCHABLE_TYPED_EVENT_CALL
        },
        41u => {
            Opcode.ICALL_BRANCH_FUNNEL
        },
        42u => {
            Opcode.MEMBARRIER
        },
        43u => {
            Opcode.G_ASSERT_SEXT
        },
        44u => {
            Opcode.G_ASSERT_ZEXT
        },
        45u => {
            Opcode.G_ASSERT_ALIGN
        },
        46u => {
            Opcode.G_ADD
        },
        47u => {
            Opcode.G_SUB
        },
        48u => {
            Opcode.G_MUL
        },
        49u => {
            Opcode.G_SDIV
        },
        50u => {
            Opcode.G_UDIV
        },
        51u => {
            Opcode.G_SREM
        },
        52u => {
            Opcode.G_UREM
        },
        53u => {
            Opcode.G_SDIVREM
        },
        54u => {
            Opcode.G_UDIVREM
        },
        55u => {
            Opcode.G_AND
        },
        56u => {
            Opcode.G_OR
        },
        57u => {
            Opcode.G_XOR
        },
        58u => {
            Opcode.G_IMPLICIT_DEF
        },
        59u => {
            Opcode.G_PHI
        },
        60u => {
            Opcode.G_FRAME_INDEX
        },
        61u => {
            Opcode.G_GLOBAL_VALUE
        },
        62u => {
            Opcode.G_CONSTANT_POOL
        },
        63u => {
            Opcode.G_EXTRACT
        },
        64u => {
            Opcode.G_UNMERGE_VALUES
        },
        65u => {
            Opcode.G_INSERT
        },
        66u => {
            Opcode.G_MERGE_VALUES
        },
        67u => {
            Opcode.G_BUILD_VECTOR
        },
        68u => {
            Opcode.G_BUILD_VECTOR_TRUNC
        },
        69u => {
            Opcode.G_CONCAT_VECTORS
        },
        70u => {
            Opcode.G_PTRTOINT
        },
        71u => {
            Opcode.G_INTTOPTR
        },
        72u => {
            Opcode.G_BITCAST
        },
        73u => {
            Opcode.G_FREEZE
        },
        74u => {
            Opcode.G_CONSTANT_FOLD_BARRIER
        },
        75u => {
            Opcode.G_INTRINSIC_FPTRUNC_ROUND
        },
        76u => {
            Opcode.G_INTRINSIC_TRUNC
        },
        77u => {
            Opcode.G_INTRINSIC_ROUND
        },
        78u => {
            Opcode.G_INTRINSIC_LRINT
        },
        79u => {
            Opcode.G_INTRINSIC_ROUNDEVEN
        },
        80u => {
            Opcode.G_READCYCLECOUNTER
        },
        81u => {
            Opcode.G_LOAD
        },
        82u => {
            Opcode.G_SEXTLOAD
        },
        83u => {
            Opcode.G_ZEXTLOAD
        },
        84u => {
            Opcode.G_INDEXED_LOAD
        },
        85u => {
            Opcode.G_INDEXED_SEXTLOAD
        },
        86u => {
            Opcode.G_INDEXED_ZEXTLOAD
        },
        87u => {
            Opcode.G_STORE
        },
        88u => {
            Opcode.G_INDEXED_STORE
        },
        89u => {
            Opcode.G_ATOMIC_CMPXCHG_WITH_SUCCESS
        },
        90u => {
            Opcode.G_ATOMIC_CMPXCHG
        },
        91u => {
            Opcode.G_ATOMICRMW_XCHG
        },
        92u => {
            Opcode.G_ATOMICRMW_ADD
        },
        93u => {
            Opcode.G_ATOMICRMW_SUB
        },
        94u => {
            Opcode.G_ATOMICRMW_AND
        },
        95u => {
            Opcode.G_ATOMICRMW_NAND
        },
        96u => {
            Opcode.G_ATOMICRMW_OR
        },
        97u => {
            Opcode.G_ATOMICRMW_XOR
        },
        98u => {
            Opcode.G_ATOMICRMW_MAX
        },
        99u => {
            Opcode.G_ATOMICRMW_MIN
        },
        100u => {
            Opcode.G_ATOMICRMW_UMAX
        },
        101u => {
            Opcode.G_ATOMICRMW_UMIN
        },
        102u => {
            Opcode.G_ATOMICRMW_FADD
        },
        103u => {
            Opcode.G_ATOMICRMW_FSUB
        },
        104u => {
            Opcode.G_ATOMICRMW_FMAX
        },
        105u => {
            Opcode.G_ATOMICRMW_FMIN
        },
        106u => {
            Opcode.G_ATOMICRMW_UINC_WRAP
        },
        107u => {
            Opcode.G_ATOMICRMW_UDEC_WRAP
        },
        108u => {
            Opcode.G_FENCE
        },
        109u => {
            Opcode.G_BRCOND
        },
        110u => {
            Opcode.G_BRINDIRECT
        },
        111u => {
            Opcode.G_INVOKE_REGION_START
        },
        112u => {
            Opcode.G_INTRINSIC
        },
        113u => {
            Opcode.G_INTRINSIC_W_SIDE_EFFECTS
        },
        114u => {
            Opcode.G_ANYEXT
        },
        115u => {
            Opcode.G_TRUNC
        },
        116u => {
            Opcode.G_CONSTANT
        },
        117u => {
            Opcode.G_FCONSTANT
        },
        118u => {
            Opcode.G_VASTART
        },
        119u => {
            Opcode.G_VAARG
        },
        120u => {
            Opcode.G_SEXT
        },
        121u => {
            Opcode.G_SEXT_INREG
        },
        122u => {
            Opcode.G_ZEXT
        },
        123u => {
            Opcode.G_SHL
        },
        124u => {
            Opcode.G_LSHR
        },
        125u => {
            Opcode.G_ASHR
        },
        126u => {
            Opcode.G_FSHL
        },
        127u => {
            Opcode.G_FSHR
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page1(value:USize):Opcode {
    match value do {
        128u => {
            Opcode.G_ROTR
        },
        129u => {
            Opcode.G_ROTL
        },
        130u => {
            Opcode.G_ICMP
        },
        131u => {
            Opcode.G_FCMP
        },
        132u => {
            Opcode.G_SELECT
        },
        133u => {
            Opcode.G_UADDO
        },
        134u => {
            Opcode.G_UADDE
        },
        135u => {
            Opcode.G_USUBO
        },
        136u => {
            Opcode.G_USUBE
        },
        137u => {
            Opcode.G_SADDO
        },
        138u => {
            Opcode.G_SADDE
        },
        139u => {
            Opcode.G_SSUBO
        },
        140u => {
            Opcode.G_SSUBE
        },
        141u => {
            Opcode.G_UMULO
        },
        142u => {
            Opcode.G_SMULO
        },
        143u => {
            Opcode.G_UMULH
        },
        144u => {
            Opcode.G_SMULH
        },
        145u => {
            Opcode.G_UADDSAT
        },
        146u => {
            Opcode.G_SADDSAT
        },
        147u => {
            Opcode.G_USUBSAT
        },
        148u => {
            Opcode.G_SSUBSAT
        },
        149u => {
            Opcode.G_USHLSAT
        },
        150u => {
            Opcode.G_SSHLSAT
        },
        151u => {
            Opcode.G_SMULFIX
        },
        152u => {
            Opcode.G_UMULFIX
        },
        153u => {
            Opcode.G_SMULFIXSAT
        },
        154u => {
            Opcode.G_UMULFIXSAT
        },
        155u => {
            Opcode.G_SDIVFIX
        },
        156u => {
            Opcode.G_UDIVFIX
        },
        157u => {
            Opcode.G_SDIVFIXSAT
        },
        158u => {
            Opcode.G_UDIVFIXSAT
        },
        159u => {
            Opcode.G_FADD
        },
        160u => {
            Opcode.G_FSUB
        },
        161u => {
            Opcode.G_FMUL
        },
        162u => {
            Opcode.G_FMA
        },
        163u => {
            Opcode.G_FMAD
        },
        164u => {
            Opcode.G_FDIV
        },
        165u => {
            Opcode.G_FREM
        },
        166u => {
            Opcode.G_FPOW
        },
        167u => {
            Opcode.G_FPOWI
        },
        168u => {
            Opcode.G_FEXP
        },
        169u => {
            Opcode.G_FEXP2
        },
        170u => {
            Opcode.G_FLOG
        },
        171u => {
            Opcode.G_FLOG2
        },
        172u => {
            Opcode.G_FLOG10
        },
        173u => {
            Opcode.G_FLDEXP
        },
        174u => {
            Opcode.G_FFREXP
        },
        175u => {
            Opcode.G_FNEG
        },
        176u => {
            Opcode.G_FPEXT
        },
        177u => {
            Opcode.G_FPTRUNC
        },
        178u => {
            Opcode.G_FPTOSI
        },
        179u => {
            Opcode.G_FPTOUI
        },
        180u => {
            Opcode.G_SITOFP
        },
        181u => {
            Opcode.G_UITOFP
        },
        182u => {
            Opcode.G_FABS
        },
        183u => {
            Opcode.G_FCOPYSIGN
        },
        184u => {
            Opcode.G_IS_FPCLASS
        },
        185u => {
            Opcode.G_FCANONICALIZE
        },
        186u => {
            Opcode.G_FMINNUM
        },
        187u => {
            Opcode.G_FMAXNUM
        },
        188u => {
            Opcode.G_FMINNUM_IEEE
        },
        189u => {
            Opcode.G_FMAXNUM_IEEE
        },
        190u => {
            Opcode.G_FMINIMUM
        },
        191u => {
            Opcode.G_FMAXIMUM
        },
        192u => {
            Opcode.G_PTR_ADD
        },
        193u => {
            Opcode.G_PTRMASK
        },
        194u => {
            Opcode.G_SMIN
        },
        195u => {
            Opcode.G_SMAX
        },
        196u => {
            Opcode.G_UMIN
        },
        197u => {
            Opcode.G_UMAX
        },
        198u => {
            Opcode.G_ABS
        },
        199u => {
            Opcode.G_LROUND
        },
        200u => {
            Opcode.G_LLROUND
        },
        201u => {
            Opcode.G_BR
        },
        202u => {
            Opcode.G_BRJT
        },
        203u => {
            Opcode.G_INSERT_VECTOR_ELT
        },
        204u => {
            Opcode.G_EXTRACT_VECTOR_ELT
        },
        205u => {
            Opcode.G_SHUFFLE_VECTOR
        },
        206u => {
            Opcode.G_CTTZ
        },
        207u => {
            Opcode.G_CTTZ_ZERO_UNDEF
        },
        208u => {
            Opcode.G_CTLZ
        },
        209u => {
            Opcode.G_CTLZ_ZERO_UNDEF
        },
        210u => {
            Opcode.G_CTPOP
        },
        211u => {
            Opcode.G_BSWAP
        },
        212u => {
            Opcode.G_BITREVERSE
        },
        213u => {
            Opcode.G_FCEIL
        },
        214u => {
            Opcode.G_FCOS
        },
        215u => {
            Opcode.G_FSIN
        },
        216u => {
            Opcode.G_FSQRT
        },
        217u => {
            Opcode.G_FFLOOR
        },
        218u => {
            Opcode.G_FRINT
        },
        219u => {
            Opcode.G_FNEARBYINT
        },
        220u => {
            Opcode.G_ADDRSPACE_CAST
        },
        221u => {
            Opcode.G_BLOCK_ADDR
        },
        222u => {
            Opcode.G_JUMP_TABLE
        },
        223u => {
            Opcode.G_DYN_STACKALLOC
        },
        224u => {
            Opcode.G_STRICT_FADD
        },
        225u => {
            Opcode.G_STRICT_FSUB
        },
        226u => {
            Opcode.G_STRICT_FMUL
        },
        227u => {
            Opcode.G_STRICT_FDIV
        },
        228u => {
            Opcode.G_STRICT_FREM
        },
        229u => {
            Opcode.G_STRICT_FMA
        },
        230u => {
            Opcode.G_STRICT_FSQRT
        },
        231u => {
            Opcode.G_STRICT_FLDEXP
        },
        232u => {
            Opcode.G_READ_REGISTER
        },
        233u => {
            Opcode.G_WRITE_REGISTER
        },
        234u => {
            Opcode.G_MEMCPY
        },
        235u => {
            Opcode.G_MEMCPY_INLINE
        },
        236u => {
            Opcode.G_MEMMOVE
        },
        237u => {
            Opcode.G_MEMSET
        },
        238u => {
            Opcode.G_BZERO
        },
        239u => {
            Opcode.G_VECREDUCE_SEQ_FADD
        },
        240u => {
            Opcode.G_VECREDUCE_SEQ_FMUL
        },
        241u => {
            Opcode.G_VECREDUCE_FADD
        },
        242u => {
            Opcode.G_VECREDUCE_FMUL
        },
        243u => {
            Opcode.G_VECREDUCE_FMAX
        },
        244u => {
            Opcode.G_VECREDUCE_FMIN
        },
        245u => {
            Opcode.G_VECREDUCE_ADD
        },
        246u => {
            Opcode.G_VECREDUCE_MUL
        },
        247u => {
            Opcode.G_VECREDUCE_AND
        },
        248u => {
            Opcode.G_VECREDUCE_OR
        },
        249u => {
            Opcode.G_VECREDUCE_XOR
        },
        250u => {
            Opcode.G_VECREDUCE_SMAX
        },
        251u => {
            Opcode.G_VECREDUCE_SMIN
        },
        252u => {
            Opcode.G_VECREDUCE_UMAX
        },
        253u => {
            Opcode.G_VECREDUCE_UMIN
        },
        254u => {
            Opcode.G_SBFX
        },
        255u => {
            Opcode.G_UBFX
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page2(value:USize):Opcode {
    match value do {
        256u => {
            Opcode.ABS
        },
        257u => {
            Opcode.ADDSri
        },
        258u => {
            Opcode.ADDSrr
        },
        259u => {
            Opcode.ADDSrsi
        },
        260u => {
            Opcode.ADDSrsr
        },
        261u => {
            Opcode.ADJCALLSTACKDOWN
        },
        262u => {
            Opcode.ADJCALLSTACKUP
        },
        263u => {
            Opcode.ASRi
        },
        264u => {
            Opcode.ASRr
        },
        265u => {
            Opcode.B
        },
        266u => {
            Opcode.BCCZi64
        },
        267u => {
            Opcode.BCCi64
        },
        268u => {
            Opcode.BLX_noip
        },
        269u => {
            Opcode.BLX_pred_noip
        },
        270u => {
            Opcode.BL_PUSHLR
        },
        271u => {
            Opcode.BMOVPCB_CALL
        },
        272u => {
            Opcode.BMOVPCRX_CALL
        },
        273u => {
            Opcode.BR_JTadd
        },
        274u => {
            Opcode.BR_JTm_i12
        },
        275u => {
            Opcode.BR_JTm_rs
        },
        276u => {
            Opcode.BR_JTr
        },
        277u => {
            Opcode.BX_CALL
        },
        278u => {
            Opcode.CMP_SWAP_16
        },
        279u => {
            Opcode.CMP_SWAP_32
        },
        280u => {
            Opcode.CMP_SWAP_64
        },
        281u => {
            Opcode.CMP_SWAP_8
        },
        282u => {
            Opcode.CONSTPOOL_ENTRY
        },
        283u => {
            Opcode.COPY_STRUCT_BYVAL_I32
        },
        284u => {
            Opcode.ITasm
        },
        285u => {
            Opcode.Int_eh_sjlj_dispatchsetup
        },
        286u => {
            Opcode.Int_eh_sjlj_longjmp
        },
        287u => {
            Opcode.Int_eh_sjlj_setjmp
        },
        288u => {
            Opcode.Int_eh_sjlj_setjmp_nofp
        },
        289u => {
            Opcode.Int_eh_sjlj_setup_dispatch
        },
        290u => {
            Opcode.JUMPTABLE_ADDRS
        },
        291u => {
            Opcode.JUMPTABLE_INSTS
        },
        292u => {
            Opcode.JUMPTABLE_TBB
        },
        293u => {
            Opcode.JUMPTABLE_TBH
        },
        294u => {
            Opcode.LDMIA_RET
        },
        295u => {
            Opcode.LDRBT_POST
        },
        296u => {
            Opcode.LDRConstPool
        },
        297u => {
            Opcode.LDRHTii
        },
        298u => {
            Opcode.LDRLIT_ga_abs
        },
        299u => {
            Opcode.LDRLIT_ga_pcrel
        },
        300u => {
            Opcode.LDRLIT_ga_pcrel_ldr
        },
        301u => {
            Opcode.LDRSBTii
        },
        302u => {
            Opcode.LDRSHTii
        },
        303u => {
            Opcode.LDRT_POST
        },
        304u => {
            Opcode.LEApcrel
        },
        305u => {
            Opcode.LEApcrelJT
        },
        306u => {
            Opcode.LOADDUAL
        },
        307u => {
            Opcode.LSLi
        },
        308u => {
            Opcode.LSLr
        },
        309u => {
            Opcode.LSRi
        },
        310u => {
            Opcode.LSRr
        },
        311u => {
            Opcode.MEMCPY
        },
        312u => {
            Opcode.MLAv5
        },
        313u => {
            Opcode.MOVCCi
        },
        314u => {
            Opcode.MOVCCi16
        },
        315u => {
            Opcode.MOVCCi32imm
        },
        316u => {
            Opcode.MOVCCr
        },
        317u => {
            Opcode.MOVCCsi
        },
        318u => {
            Opcode.MOVCCsr
        },
        319u => {
            Opcode.MOVPCRX
        },
        320u => {
            Opcode.MOVTi16_ga_pcrel
        },
        321u => {
            Opcode.MOV_ga_pcrel
        },
        322u => {
            Opcode.MOV_ga_pcrel_ldr
        },
        323u => {
            Opcode.MOVi16_ga_pcrel
        },
        324u => {
            Opcode.MOVi32imm
        },
        325u => {
            Opcode.MOVsra_glue
        },
        326u => {
            Opcode.MOVsrl_glue
        },
        327u => {
            Opcode.MQPRCopy
        },
        328u => {
            Opcode.MQQPRLoad
        },
        329u => {
            Opcode.MQQPRStore
        },
        330u => {
            Opcode.MQQQQPRLoad
        },
        331u => {
            Opcode.MQQQQPRStore
        },
        332u => {
            Opcode.MULv5
        },
        333u => {
            Opcode.MVE_MEMCPYLOOPINST
        },
        334u => {
            Opcode.MVE_MEMSETLOOPINST
        },
        335u => {
            Opcode.MVNCCi
        },
        336u => {
            Opcode.PICADD
        },
        337u => {
            Opcode.PICLDR
        },
        338u => {
            Opcode.PICLDRB
        },
        339u => {
            Opcode.PICLDRH
        },
        340u => {
            Opcode.PICLDRSB
        },
        341u => {
            Opcode.PICLDRSH
        },
        342u => {
            Opcode.PICSTR
        },
        343u => {
            Opcode.PICSTRB
        },
        344u => {
            Opcode.PICSTRH
        },
        345u => {
            Opcode.RORi
        },
        346u => {
            Opcode.RORr
        },
        347u => {
            Opcode.RRX
        },
        348u => {
            Opcode.RRXi
        },
        349u => {
            Opcode.RSBSri
        },
        350u => {
            Opcode.RSBSrsi
        },
        351u => {
            Opcode.RSBSrsr
        },
        352u => {
            Opcode.SEH_EpilogEnd
        },
        353u => {
            Opcode.SEH_EpilogStart
        },
        354u => {
            Opcode.SEH_Nop
        },
        355u => {
            Opcode.SEH_Nop_Ret
        },
        356u => {
            Opcode.SEH_PrologEnd
        },
        357u => {
            Opcode.SEH_SaveFRegs
        },
        358u => {
            Opcode.SEH_SaveLR
        },
        359u => {
            Opcode.SEH_SaveRegs
        },
        360u => {
            Opcode.SEH_SaveRegs_Ret
        },
        361u => {
            Opcode.SEH_SaveSP
        },
        362u => {
            Opcode.SEH_StackAlloc
        },
        363u => {
            Opcode.SMLALv5
        },
        364u => {
            Opcode.SMULLv5
        },
        365u => {
            Opcode.SPACE
        },
        366u => {
            Opcode.STOREDUAL
        },
        367u => {
            Opcode.STRBT_POST
        },
        368u => {
            Opcode.STRBi_preidx
        },
        369u => {
            Opcode.STRBr_preidx
        },
        370u => {
            Opcode.STRH_preidx
        },
        371u => {
            Opcode.STRT_POST
        },
        372u => {
            Opcode.STRi_preidx
        },
        373u => {
            Opcode.STRr_preidx
        },
        374u => {
            Opcode.SUBS_PC_LR
        },
        375u => {
            Opcode.SUBSri
        },
        376u => {
            Opcode.SUBSrr
        },
        377u => {
            Opcode.SUBSrsi
        },
        378u => {
            Opcode.SUBSrsr
        },
        379u => {
            Opcode.SpeculationBarrierISBDSBEndBB
        },
        380u => {
            Opcode.SpeculationBarrierSBEndBB
        },
        381u => {
            Opcode.TAILJMPd
        },
        382u => {
            Opcode.TAILJMPr
        },
        383u => {
            Opcode.TAILJMPr4
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page3(value:USize):Opcode {
    match value do {
        384u => {
            Opcode.TCRETURNdi
        },
        385u => {
            Opcode.TCRETURNri
        },
        386u => {
            Opcode.TPsoft
        },
        387u => {
            Opcode.UMLALv5
        },
        388u => {
            Opcode.UMULLv5
        },
        389u => {
            Opcode.VLD1LNdAsm_16
        },
        390u => {
            Opcode.VLD1LNdAsm_32
        },
        391u => {
            Opcode.VLD1LNdAsm_8
        },
        392u => {
            Opcode.VLD1LNdWB_fixed_Asm_16
        },
        393u => {
            Opcode.VLD1LNdWB_fixed_Asm_32
        },
        394u => {
            Opcode.VLD1LNdWB_fixed_Asm_8
        },
        395u => {
            Opcode.VLD1LNdWB_register_Asm_16
        },
        396u => {
            Opcode.VLD1LNdWB_register_Asm_32
        },
        397u => {
            Opcode.VLD1LNdWB_register_Asm_8
        },
        398u => {
            Opcode.VLD2LNdAsm_16
        },
        399u => {
            Opcode.VLD2LNdAsm_32
        },
        400u => {
            Opcode.VLD2LNdAsm_8
        },
        401u => {
            Opcode.VLD2LNdWB_fixed_Asm_16
        },
        402u => {
            Opcode.VLD2LNdWB_fixed_Asm_32
        },
        403u => {
            Opcode.VLD2LNdWB_fixed_Asm_8
        },
        404u => {
            Opcode.VLD2LNdWB_register_Asm_16
        },
        405u => {
            Opcode.VLD2LNdWB_register_Asm_32
        },
        406u => {
            Opcode.VLD2LNdWB_register_Asm_8
        },
        407u => {
            Opcode.VLD2LNqAsm_16
        },
        408u => {
            Opcode.VLD2LNqAsm_32
        },
        409u => {
            Opcode.VLD2LNqWB_fixed_Asm_16
        },
        410u => {
            Opcode.VLD2LNqWB_fixed_Asm_32
        },
        411u => {
            Opcode.VLD2LNqWB_register_Asm_16
        },
        412u => {
            Opcode.VLD2LNqWB_register_Asm_32
        },
        413u => {
            Opcode.VLD3DUPdAsm_16
        },
        414u => {
            Opcode.VLD3DUPdAsm_32
        },
        415u => {
            Opcode.VLD3DUPdAsm_8
        },
        416u => {
            Opcode.VLD3DUPdWB_fixed_Asm_16
        },
        417u => {
            Opcode.VLD3DUPdWB_fixed_Asm_32
        },
        418u => {
            Opcode.VLD3DUPdWB_fixed_Asm_8
        },
        419u => {
            Opcode.VLD3DUPdWB_register_Asm_16
        },
        420u => {
            Opcode.VLD3DUPdWB_register_Asm_32
        },
        421u => {
            Opcode.VLD3DUPdWB_register_Asm_8
        },
        422u => {
            Opcode.VLD3DUPqAsm_16
        },
        423u => {
            Opcode.VLD3DUPqAsm_32
        },
        424u => {
            Opcode.VLD3DUPqAsm_8
        },
        425u => {
            Opcode.VLD3DUPqWB_fixed_Asm_16
        },
        426u => {
            Opcode.VLD3DUPqWB_fixed_Asm_32
        },
        427u => {
            Opcode.VLD3DUPqWB_fixed_Asm_8
        },
        428u => {
            Opcode.VLD3DUPqWB_register_Asm_16
        },
        429u => {
            Opcode.VLD3DUPqWB_register_Asm_32
        },
        430u => {
            Opcode.VLD3DUPqWB_register_Asm_8
        },
        431u => {
            Opcode.VLD3LNdAsm_16
        },
        432u => {
            Opcode.VLD3LNdAsm_32
        },
        433u => {
            Opcode.VLD3LNdAsm_8
        },
        434u => {
            Opcode.VLD3LNdWB_fixed_Asm_16
        },
        435u => {
            Opcode.VLD3LNdWB_fixed_Asm_32
        },
        436u => {
            Opcode.VLD3LNdWB_fixed_Asm_8
        },
        437u => {
            Opcode.VLD3LNdWB_register_Asm_16
        },
        438u => {
            Opcode.VLD3LNdWB_register_Asm_32
        },
        439u => {
            Opcode.VLD3LNdWB_register_Asm_8
        },
        440u => {
            Opcode.VLD3LNqAsm_16
        },
        441u => {
            Opcode.VLD3LNqAsm_32
        },
        442u => {
            Opcode.VLD3LNqWB_fixed_Asm_16
        },
        443u => {
            Opcode.VLD3LNqWB_fixed_Asm_32
        },
        444u => {
            Opcode.VLD3LNqWB_register_Asm_16
        },
        445u => {
            Opcode.VLD3LNqWB_register_Asm_32
        },
        446u => {
            Opcode.VLD3dAsm_16
        },
        447u => {
            Opcode.VLD3dAsm_32
        },
        448u => {
            Opcode.VLD3dAsm_8
        },
        449u => {
            Opcode.VLD3dWB_fixed_Asm_16
        },
        450u => {
            Opcode.VLD3dWB_fixed_Asm_32
        },
        451u => {
            Opcode.VLD3dWB_fixed_Asm_8
        },
        452u => {
            Opcode.VLD3dWB_register_Asm_16
        },
        453u => {
            Opcode.VLD3dWB_register_Asm_32
        },
        454u => {
            Opcode.VLD3dWB_register_Asm_8
        },
        455u => {
            Opcode.VLD3qAsm_16
        },
        456u => {
            Opcode.VLD3qAsm_32
        },
        457u => {
            Opcode.VLD3qAsm_8
        },
        458u => {
            Opcode.VLD3qWB_fixed_Asm_16
        },
        459u => {
            Opcode.VLD3qWB_fixed_Asm_32
        },
        460u => {
            Opcode.VLD3qWB_fixed_Asm_8
        },
        461u => {
            Opcode.VLD3qWB_register_Asm_16
        },
        462u => {
            Opcode.VLD3qWB_register_Asm_32
        },
        463u => {
            Opcode.VLD3qWB_register_Asm_8
        },
        464u => {
            Opcode.VLD4DUPdAsm_16
        },
        465u => {
            Opcode.VLD4DUPdAsm_32
        },
        466u => {
            Opcode.VLD4DUPdAsm_8
        },
        467u => {
            Opcode.VLD4DUPdWB_fixed_Asm_16
        },
        468u => {
            Opcode.VLD4DUPdWB_fixed_Asm_32
        },
        469u => {
            Opcode.VLD4DUPdWB_fixed_Asm_8
        },
        470u => {
            Opcode.VLD4DUPdWB_register_Asm_16
        },
        471u => {
            Opcode.VLD4DUPdWB_register_Asm_32
        },
        472u => {
            Opcode.VLD4DUPdWB_register_Asm_8
        },
        473u => {
            Opcode.VLD4DUPqAsm_16
        },
        474u => {
            Opcode.VLD4DUPqAsm_32
        },
        475u => {
            Opcode.VLD4DUPqAsm_8
        },
        476u => {
            Opcode.VLD4DUPqWB_fixed_Asm_16
        },
        477u => {
            Opcode.VLD4DUPqWB_fixed_Asm_32
        },
        478u => {
            Opcode.VLD4DUPqWB_fixed_Asm_8
        },
        479u => {
            Opcode.VLD4DUPqWB_register_Asm_16
        },
        480u => {
            Opcode.VLD4DUPqWB_register_Asm_32
        },
        481u => {
            Opcode.VLD4DUPqWB_register_Asm_8
        },
        482u => {
            Opcode.VLD4LNdAsm_16
        },
        483u => {
            Opcode.VLD4LNdAsm_32
        },
        484u => {
            Opcode.VLD4LNdAsm_8
        },
        485u => {
            Opcode.VLD4LNdWB_fixed_Asm_16
        },
        486u => {
            Opcode.VLD4LNdWB_fixed_Asm_32
        },
        487u => {
            Opcode.VLD4LNdWB_fixed_Asm_8
        },
        488u => {
            Opcode.VLD4LNdWB_register_Asm_16
        },
        489u => {
            Opcode.VLD4LNdWB_register_Asm_32
        },
        490u => {
            Opcode.VLD4LNdWB_register_Asm_8
        },
        491u => {
            Opcode.VLD4LNqAsm_16
        },
        492u => {
            Opcode.VLD4LNqAsm_32
        },
        493u => {
            Opcode.VLD4LNqWB_fixed_Asm_16
        },
        494u => {
            Opcode.VLD4LNqWB_fixed_Asm_32
        },
        495u => {
            Opcode.VLD4LNqWB_register_Asm_16
        },
        496u => {
            Opcode.VLD4LNqWB_register_Asm_32
        },
        497u => {
            Opcode.VLD4dAsm_16
        },
        498u => {
            Opcode.VLD4dAsm_32
        },
        499u => {
            Opcode.VLD4dAsm_8
        },
        500u => {
            Opcode.VLD4dWB_fixed_Asm_16
        },
        501u => {
            Opcode.VLD4dWB_fixed_Asm_32
        },
        502u => {
            Opcode.VLD4dWB_fixed_Asm_8
        },
        503u => {
            Opcode.VLD4dWB_register_Asm_16
        },
        504u => {
            Opcode.VLD4dWB_register_Asm_32
        },
        505u => {
            Opcode.VLD4dWB_register_Asm_8
        },
        506u => {
            Opcode.VLD4qAsm_16
        },
        507u => {
            Opcode.VLD4qAsm_32
        },
        508u => {
            Opcode.VLD4qAsm_8
        },
        509u => {
            Opcode.VLD4qWB_fixed_Asm_16
        },
        510u => {
            Opcode.VLD4qWB_fixed_Asm_32
        },
        511u => {
            Opcode.VLD4qWB_fixed_Asm_8
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page4(value:USize):Opcode {
    match value do {
        512u => {
            Opcode.VLD4qWB_register_Asm_16
        },
        513u => {
            Opcode.VLD4qWB_register_Asm_32
        },
        514u => {
            Opcode.VLD4qWB_register_Asm_8
        },
        515u => {
            Opcode.VMOVD0
        },
        516u => {
            Opcode.VMOVDcc
        },
        517u => {
            Opcode.VMOVHcc
        },
        518u => {
            Opcode.VMOVQ0
        },
        519u => {
            Opcode.VMOVScc
        },
        520u => {
            Opcode.VST1LNdAsm_16
        },
        521u => {
            Opcode.VST1LNdAsm_32
        },
        522u => {
            Opcode.VST1LNdAsm_8
        },
        523u => {
            Opcode.VST1LNdWB_fixed_Asm_16
        },
        524u => {
            Opcode.VST1LNdWB_fixed_Asm_32
        },
        525u => {
            Opcode.VST1LNdWB_fixed_Asm_8
        },
        526u => {
            Opcode.VST1LNdWB_register_Asm_16
        },
        527u => {
            Opcode.VST1LNdWB_register_Asm_32
        },
        528u => {
            Opcode.VST1LNdWB_register_Asm_8
        },
        529u => {
            Opcode.VST2LNdAsm_16
        },
        530u => {
            Opcode.VST2LNdAsm_32
        },
        531u => {
            Opcode.VST2LNdAsm_8
        },
        532u => {
            Opcode.VST2LNdWB_fixed_Asm_16
        },
        533u => {
            Opcode.VST2LNdWB_fixed_Asm_32
        },
        534u => {
            Opcode.VST2LNdWB_fixed_Asm_8
        },
        535u => {
            Opcode.VST2LNdWB_register_Asm_16
        },
        536u => {
            Opcode.VST2LNdWB_register_Asm_32
        },
        537u => {
            Opcode.VST2LNdWB_register_Asm_8
        },
        538u => {
            Opcode.VST2LNqAsm_16
        },
        539u => {
            Opcode.VST2LNqAsm_32
        },
        540u => {
            Opcode.VST2LNqWB_fixed_Asm_16
        },
        541u => {
            Opcode.VST2LNqWB_fixed_Asm_32
        },
        542u => {
            Opcode.VST2LNqWB_register_Asm_16
        },
        543u => {
            Opcode.VST2LNqWB_register_Asm_32
        },
        544u => {
            Opcode.VST3LNdAsm_16
        },
        545u => {
            Opcode.VST3LNdAsm_32
        },
        546u => {
            Opcode.VST3LNdAsm_8
        },
        547u => {
            Opcode.VST3LNdWB_fixed_Asm_16
        },
        548u => {
            Opcode.VST3LNdWB_fixed_Asm_32
        },
        549u => {
            Opcode.VST3LNdWB_fixed_Asm_8
        },
        550u => {
            Opcode.VST3LNdWB_register_Asm_16
        },
        551u => {
            Opcode.VST3LNdWB_register_Asm_32
        },
        552u => {
            Opcode.VST3LNdWB_register_Asm_8
        },
        553u => {
            Opcode.VST3LNqAsm_16
        },
        554u => {
            Opcode.VST3LNqAsm_32
        },
        555u => {
            Opcode.VST3LNqWB_fixed_Asm_16
        },
        556u => {
            Opcode.VST3LNqWB_fixed_Asm_32
        },
        557u => {
            Opcode.VST3LNqWB_register_Asm_16
        },
        558u => {
            Opcode.VST3LNqWB_register_Asm_32
        },
        559u => {
            Opcode.VST3dAsm_16
        },
        560u => {
            Opcode.VST3dAsm_32
        },
        561u => {
            Opcode.VST3dAsm_8
        },
        562u => {
            Opcode.VST3dWB_fixed_Asm_16
        },
        563u => {
            Opcode.VST3dWB_fixed_Asm_32
        },
        564u => {
            Opcode.VST3dWB_fixed_Asm_8
        },
        565u => {
            Opcode.VST3dWB_register_Asm_16
        },
        566u => {
            Opcode.VST3dWB_register_Asm_32
        },
        567u => {
            Opcode.VST3dWB_register_Asm_8
        },
        568u => {
            Opcode.VST3qAsm_16
        },
        569u => {
            Opcode.VST3qAsm_32
        },
        570u => {
            Opcode.VST3qAsm_8
        },
        571u => {
            Opcode.VST3qWB_fixed_Asm_16
        },
        572u => {
            Opcode.VST3qWB_fixed_Asm_32
        },
        573u => {
            Opcode.VST3qWB_fixed_Asm_8
        },
        574u => {
            Opcode.VST3qWB_register_Asm_16
        },
        575u => {
            Opcode.VST3qWB_register_Asm_32
        },
        576u => {
            Opcode.VST3qWB_register_Asm_8
        },
        577u => {
            Opcode.VST4LNdAsm_16
        },
        578u => {
            Opcode.VST4LNdAsm_32
        },
        579u => {
            Opcode.VST4LNdAsm_8
        },
        580u => {
            Opcode.VST4LNdWB_fixed_Asm_16
        },
        581u => {
            Opcode.VST4LNdWB_fixed_Asm_32
        },
        582u => {
            Opcode.VST4LNdWB_fixed_Asm_8
        },
        583u => {
            Opcode.VST4LNdWB_register_Asm_16
        },
        584u => {
            Opcode.VST4LNdWB_register_Asm_32
        },
        585u => {
            Opcode.VST4LNdWB_register_Asm_8
        },
        586u => {
            Opcode.VST4LNqAsm_16
        },
        587u => {
            Opcode.VST4LNqAsm_32
        },
        588u => {
            Opcode.VST4LNqWB_fixed_Asm_16
        },
        589u => {
            Opcode.VST4LNqWB_fixed_Asm_32
        },
        590u => {
            Opcode.VST4LNqWB_register_Asm_16
        },
        591u => {
            Opcode.VST4LNqWB_register_Asm_32
        },
        592u => {
            Opcode.VST4dAsm_16
        },
        593u => {
            Opcode.VST4dAsm_32
        },
        594u => {
            Opcode.VST4dAsm_8
        },
        595u => {
            Opcode.VST4dWB_fixed_Asm_16
        },
        596u => {
            Opcode.VST4dWB_fixed_Asm_32
        },
        597u => {
            Opcode.VST4dWB_fixed_Asm_8
        },
        598u => {
            Opcode.VST4dWB_register_Asm_16
        },
        599u => {
            Opcode.VST4dWB_register_Asm_32
        },
        600u => {
            Opcode.VST4dWB_register_Asm_8
        },
        601u => {
            Opcode.VST4qAsm_16
        },
        602u => {
            Opcode.VST4qAsm_32
        },
        603u => {
            Opcode.VST4qAsm_8
        },
        604u => {
            Opcode.VST4qWB_fixed_Asm_16
        },
        605u => {
            Opcode.VST4qWB_fixed_Asm_32
        },
        606u => {
            Opcode.VST4qWB_fixed_Asm_8
        },
        607u => {
            Opcode.VST4qWB_register_Asm_16
        },
        608u => {
            Opcode.VST4qWB_register_Asm_32
        },
        609u => {
            Opcode.VST4qWB_register_Asm_8
        },
        610u => {
            Opcode.WIN__CHKSTK
        },
        611u => {
            Opcode.WIN__DBZCHK
        },
        612u => {
            Opcode.t2ABS
        },
        613u => {
            Opcode.t2ADDSri
        },
        614u => {
            Opcode.t2ADDSrr
        },
        615u => {
            Opcode.t2ADDSrs
        },
        616u => {
            Opcode.t2BF_LabelPseudo
        },
        617u => {
            Opcode.t2BR_JT
        },
        618u => {
            Opcode.t2CALL_BTI
        },
        619u => {
            Opcode.t2DoLoopStart
        },
        620u => {
            Opcode.t2DoLoopStartTP
        },
        621u => {
            Opcode.t2LDMIA_RET
        },
        622u => {
            Opcode.t2LDRB_OFFSET_imm
        },
        623u => {
            Opcode.t2LDRB_POST_imm
        },
        624u => {
            Opcode.t2LDRB_PRE_imm
        },
        625u => {
            Opcode.t2LDRBpcrel
        },
        626u => {
            Opcode.t2LDRConstPool
        },
        627u => {
            Opcode.t2LDRH_OFFSET_imm
        },
        628u => {
            Opcode.t2LDRH_POST_imm
        },
        629u => {
            Opcode.t2LDRH_PRE_imm
        },
        630u => {
            Opcode.t2LDRHpcrel
        },
        631u => {
            Opcode.t2LDRLIT_ga_pcrel
        },
        632u => {
            Opcode.t2LDRSB_OFFSET_imm
        },
        633u => {
            Opcode.t2LDRSB_POST_imm
        },
        634u => {
            Opcode.t2LDRSB_PRE_imm
        },
        635u => {
            Opcode.t2LDRSBpcrel
        },
        636u => {
            Opcode.t2LDRSH_OFFSET_imm
        },
        637u => {
            Opcode.t2LDRSH_POST_imm
        },
        638u => {
            Opcode.t2LDRSH_PRE_imm
        },
        639u => {
            Opcode.t2LDRSHpcrel
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page5(value:USize):Opcode {
    match value do {
        640u => {
            Opcode.t2LDR_POST_imm
        },
        641u => {
            Opcode.t2LDR_PRE_imm
        },
        642u => {
            Opcode.t2LDRpci_pic
        },
        643u => {
            Opcode.t2LDRpcrel
        },
        644u => {
            Opcode.t2LEApcrel
        },
        645u => {
            Opcode.t2LEApcrelJT
        },
        646u => {
            Opcode.t2LoopDec
        },
        647u => {
            Opcode.t2LoopEnd
        },
        648u => {
            Opcode.t2LoopEndDec
        },
        649u => {
            Opcode.t2MOVCCasr
        },
        650u => {
            Opcode.t2MOVCCi
        },
        651u => {
            Opcode.t2MOVCCi16
        },
        652u => {
            Opcode.t2MOVCCi32imm
        },
        653u => {
            Opcode.t2MOVCClsl
        },
        654u => {
            Opcode.t2MOVCClsr
        },
        655u => {
            Opcode.t2MOVCCr
        },
        656u => {
            Opcode.t2MOVCCror
        },
        657u => {
            Opcode.t2MOVSsi
        },
        658u => {
            Opcode.t2MOVSsr
        },
        659u => {
            Opcode.t2MOVTi16_ga_pcrel
        },
        660u => {
            Opcode.t2MOV_ga_pcrel
        },
        661u => {
            Opcode.t2MOVi16_ga_pcrel
        },
        662u => {
            Opcode.t2MOVi32imm
        },
        663u => {
            Opcode.t2MOVsi
        },
        664u => {
            Opcode.t2MOVsr
        },
        665u => {
            Opcode.t2MVNCCi
        },
        666u => {
            Opcode.t2RSBSri
        },
        667u => {
            Opcode.t2RSBSrs
        },
        668u => {
            Opcode.t2STRB_OFFSET_imm
        },
        669u => {
            Opcode.t2STRB_POST_imm
        },
        670u => {
            Opcode.t2STRB_PRE_imm
        },
        671u => {
            Opcode.t2STRB_preidx
        },
        672u => {
            Opcode.t2STRH_OFFSET_imm
        },
        673u => {
            Opcode.t2STRH_POST_imm
        },
        674u => {
            Opcode.t2STRH_PRE_imm
        },
        675u => {
            Opcode.t2STRH_preidx
        },
        676u => {
            Opcode.t2STR_POST_imm
        },
        677u => {
            Opcode.t2STR_PRE_imm
        },
        678u => {
            Opcode.t2STR_preidx
        },
        679u => {
            Opcode.t2SUBSri
        },
        680u => {
            Opcode.t2SUBSrr
        },
        681u => {
            Opcode.t2SUBSrs
        },
        682u => {
            Opcode.t2SpeculationBarrierISBDSBEndBB
        },
        683u => {
            Opcode.t2SpeculationBarrierSBEndBB
        },
        684u => {
            Opcode.t2TBB_JT
        },
        685u => {
            Opcode.t2TBH_JT
        },
        686u => {
            Opcode.t2WhileLoopSetup
        },
        687u => {
            Opcode.t2WhileLoopStart
        },
        688u => {
            Opcode.t2WhileLoopStartLR
        },
        689u => {
            Opcode.t2WhileLoopStartTP
        },
        690u => {
            Opcode.tADCS
        },
        691u => {
            Opcode.tADDSi3
        },
        692u => {
            Opcode.tADDSi8
        },
        693u => {
            Opcode.tADDSrr
        },
        694u => {
            Opcode.tADDframe
        },
        695u => {
            Opcode.tADJCALLSTACKDOWN
        },
        696u => {
            Opcode.tADJCALLSTACKUP
        },
        697u => {
            Opcode.tBLXNS_CALL
        },
        698u => {
            Opcode.tBLXr_noip
        },
        699u => {
            Opcode.tBL_PUSHLR
        },
        700u => {
            Opcode.tBRIND
        },
        701u => {
            Opcode.tBR_JTr
        },
        702u => {
            Opcode.tBXNS_RET
        },
        703u => {
            Opcode.tBX_CALL
        },
        704u => {
            Opcode.tBX_RET
        },
        705u => {
            Opcode.tBX_RET_vararg
        },
        706u => {
            Opcode.tBfar
        },
        707u => {
            Opcode.tCMP_SWAP_16
        },
        708u => {
            Opcode.tCMP_SWAP_32
        },
        709u => {
            Opcode.tCMP_SWAP_8
        },
        710u => {
            Opcode.tLDMIA_UPD
        },
        711u => {
            Opcode.tLDRConstPool
        },
        712u => {
            Opcode.tLDRLIT_ga_abs
        },
        713u => {
            Opcode.tLDRLIT_ga_pcrel
        },
        714u => {
            Opcode.tLDR_postidx
        },
        715u => {
            Opcode.tLDRpci_pic
        },
        716u => {
            Opcode.tLEApcrel
        },
        717u => {
            Opcode.tLEApcrelJT
        },
        718u => {
            Opcode.tLSLSri
        },
        719u => {
            Opcode.tMOVCCr_pseudo
        },
        720u => {
            Opcode.tMOVi32imm
        },
        721u => {
            Opcode.tPOP_RET
        },
        722u => {
            Opcode.tRSBS
        },
        723u => {
            Opcode.tSBCS
        },
        724u => {
            Opcode.tSUBSi3
        },
        725u => {
            Opcode.tSUBSi8
        },
        726u => {
            Opcode.tSUBSrr
        },
        727u => {
            Opcode.tTAILJMPd
        },
        728u => {
            Opcode.tTAILJMPdND
        },
        729u => {
            Opcode.tTAILJMPr
        },
        730u => {
            Opcode.tTBB_JT
        },
        731u => {
            Opcode.tTBH_JT
        },
        732u => {
            Opcode.tTPsoft
        },
        733u => {
            Opcode.ADCri
        },
        734u => {
            Opcode.ADCrr
        },
        735u => {
            Opcode.ADCrsi
        },
        736u => {
            Opcode.ADCrsr
        },
        737u => {
            Opcode.ADDri
        },
        738u => {
            Opcode.ADDrr
        },
        739u => {
            Opcode.ADDrsi
        },
        740u => {
            Opcode.ADDrsr
        },
        741u => {
            Opcode.ADR
        },
        742u => {
            Opcode.AESD
        },
        743u => {
            Opcode.AESE
        },
        744u => {
            Opcode.AESIMC
        },
        745u => {
            Opcode.AESMC
        },
        746u => {
            Opcode.ANDri
        },
        747u => {
            Opcode.ANDrr
        },
        748u => {
            Opcode.ANDrsi
        },
        749u => {
            Opcode.ANDrsr
        },
        750u => {
            Opcode.BF16VDOTI_VDOTD
        },
        751u => {
            Opcode.BF16VDOTI_VDOTQ
        },
        752u => {
            Opcode.BF16VDOTS_VDOTD
        },
        753u => {
            Opcode.BF16VDOTS_VDOTQ
        },
        754u => {
            Opcode.BF16_VCVT
        },
        755u => {
            Opcode.BF16_VCVTB
        },
        756u => {
            Opcode.BF16_VCVTT
        },
        757u => {
            Opcode.BFC
        },
        758u => {
            Opcode.BFI
        },
        759u => {
            Opcode.BICri
        },
        760u => {
            Opcode.BICrr
        },
        761u => {
            Opcode.BICrsi
        },
        762u => {
            Opcode.BICrsr
        },
        763u => {
            Opcode.BKPT
        },
        764u => {
            Opcode.BL
        },
        765u => {
            Opcode.BLX
        },
        766u => {
            Opcode.BLX_pred
        },
        767u => {
            Opcode.BLXi
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page6(value:USize):Opcode {
    match value do {
        768u => {
            Opcode.BL_pred
        },
        769u => {
            Opcode.BX
        },
        770u => {
            Opcode.BXJ
        },
        771u => {
            Opcode.BX_RET
        },
        772u => {
            Opcode.BX_pred
        },
        773u => {
            Opcode.Bcc
        },
        774u => {
            Opcode.CDE_CX1
        },
        775u => {
            Opcode.CDE_CX1A
        },
        776u => {
            Opcode.CDE_CX1D
        },
        777u => {
            Opcode.CDE_CX1DA
        },
        778u => {
            Opcode.CDE_CX2
        },
        779u => {
            Opcode.CDE_CX2A
        },
        780u => {
            Opcode.CDE_CX2D
        },
        781u => {
            Opcode.CDE_CX2DA
        },
        782u => {
            Opcode.CDE_CX3
        },
        783u => {
            Opcode.CDE_CX3A
        },
        784u => {
            Opcode.CDE_CX3D
        },
        785u => {
            Opcode.CDE_CX3DA
        },
        786u => {
            Opcode.CDE_VCX1A_fpdp
        },
        787u => {
            Opcode.CDE_VCX1A_fpsp
        },
        788u => {
            Opcode.CDE_VCX1A_vec
        },
        789u => {
            Opcode.CDE_VCX1_fpdp
        },
        790u => {
            Opcode.CDE_VCX1_fpsp
        },
        791u => {
            Opcode.CDE_VCX1_vec
        },
        792u => {
            Opcode.CDE_VCX2A_fpdp
        },
        793u => {
            Opcode.CDE_VCX2A_fpsp
        },
        794u => {
            Opcode.CDE_VCX2A_vec
        },
        795u => {
            Opcode.CDE_VCX2_fpdp
        },
        796u => {
            Opcode.CDE_VCX2_fpsp
        },
        797u => {
            Opcode.CDE_VCX2_vec
        },
        798u => {
            Opcode.CDE_VCX3A_fpdp
        },
        799u => {
            Opcode.CDE_VCX3A_fpsp
        },
        800u => {
            Opcode.CDE_VCX3A_vec
        },
        801u => {
            Opcode.CDE_VCX3_fpdp
        },
        802u => {
            Opcode.CDE_VCX3_fpsp
        },
        803u => {
            Opcode.CDE_VCX3_vec
        },
        804u => {
            Opcode.CDP
        },
        805u => {
            Opcode.CDP2
        },
        806u => {
            Opcode.CLREX
        },
        807u => {
            Opcode.CLZ
        },
        808u => {
            Opcode.CMNri
        },
        809u => {
            Opcode.CMNzrr
        },
        810u => {
            Opcode.CMNzrsi
        },
        811u => {
            Opcode.CMNzrsr
        },
        812u => {
            Opcode.CMPri
        },
        813u => {
            Opcode.CMPrr
        },
        814u => {
            Opcode.CMPrsi
        },
        815u => {
            Opcode.CMPrsr
        },
        816u => {
            Opcode.CPS1p
        },
        817u => {
            Opcode.CPS2p
        },
        818u => {
            Opcode.CPS3p
        },
        819u => {
            Opcode.CRC32B
        },
        820u => {
            Opcode.CRC32CB
        },
        821u => {
            Opcode.CRC32CH
        },
        822u => {
            Opcode.CRC32CW
        },
        823u => {
            Opcode.CRC32H
        },
        824u => {
            Opcode.CRC32W
        },
        825u => {
            Opcode.DBG
        },
        826u => {
            Opcode.DMB
        },
        827u => {
            Opcode.DSB
        },
        828u => {
            Opcode.EORri
        },
        829u => {
            Opcode.EORrr
        },
        830u => {
            Opcode.EORrsi
        },
        831u => {
            Opcode.EORrsr
        },
        832u => {
            Opcode.ERET
        },
        833u => {
            Opcode.FCONSTD
        },
        834u => {
            Opcode.FCONSTH
        },
        835u => {
            Opcode.FCONSTS
        },
        836u => {
            Opcode.FLDMXDB_UPD
        },
        837u => {
            Opcode.FLDMXIA
        },
        838u => {
            Opcode.FLDMXIA_UPD
        },
        839u => {
            Opcode.FMSTAT
        },
        840u => {
            Opcode.FSTMXDB_UPD
        },
        841u => {
            Opcode.FSTMXIA
        },
        842u => {
            Opcode.FSTMXIA_UPD
        },
        843u => {
            Opcode.HINT
        },
        844u => {
            Opcode.HLT
        },
        845u => {
            Opcode.HVC
        },
        846u => {
            Opcode.ISB
        },
        847u => {
            Opcode.LDA
        },
        848u => {
            Opcode.LDAB
        },
        849u => {
            Opcode.LDAEX
        },
        850u => {
            Opcode.LDAEXB
        },
        851u => {
            Opcode.LDAEXD
        },
        852u => {
            Opcode.LDAEXH
        },
        853u => {
            Opcode.LDAH
        },
        854u => {
            Opcode.LDC2L_OFFSET
        },
        855u => {
            Opcode.LDC2L_OPTION
        },
        856u => {
            Opcode.LDC2L_POST
        },
        857u => {
            Opcode.LDC2L_PRE
        },
        858u => {
            Opcode.LDC2_OFFSET
        },
        859u => {
            Opcode.LDC2_OPTION
        },
        860u => {
            Opcode.LDC2_POST
        },
        861u => {
            Opcode.LDC2_PRE
        },
        862u => {
            Opcode.LDCL_OFFSET
        },
        863u => {
            Opcode.LDCL_OPTION
        },
        864u => {
            Opcode.LDCL_POST
        },
        865u => {
            Opcode.LDCL_PRE
        },
        866u => {
            Opcode.LDC_OFFSET
        },
        867u => {
            Opcode.LDC_OPTION
        },
        868u => {
            Opcode.LDC_POST
        },
        869u => {
            Opcode.LDC_PRE
        },
        870u => {
            Opcode.LDMDA
        },
        871u => {
            Opcode.LDMDA_UPD
        },
        872u => {
            Opcode.LDMDB
        },
        873u => {
            Opcode.LDMDB_UPD
        },
        874u => {
            Opcode.LDMIA
        },
        875u => {
            Opcode.LDMIA_UPD
        },
        876u => {
            Opcode.LDMIB
        },
        877u => {
            Opcode.LDMIB_UPD
        },
        878u => {
            Opcode.LDRBT_POST_IMM
        },
        879u => {
            Opcode.LDRBT_POST_REG
        },
        880u => {
            Opcode.LDRB_POST_IMM
        },
        881u => {
            Opcode.LDRB_POST_REG
        },
        882u => {
            Opcode.LDRB_PRE_IMM
        },
        883u => {
            Opcode.LDRB_PRE_REG
        },
        884u => {
            Opcode.LDRBi12
        },
        885u => {
            Opcode.LDRBrs
        },
        886u => {
            Opcode.LDRD
        },
        887u => {
            Opcode.LDRD_POST
        },
        888u => {
            Opcode.LDRD_PRE
        },
        889u => {
            Opcode.LDREX
        },
        890u => {
            Opcode.LDREXB
        },
        891u => {
            Opcode.LDREXD
        },
        892u => {
            Opcode.LDREXH
        },
        893u => {
            Opcode.LDRH
        },
        894u => {
            Opcode.LDRHTi
        },
        895u => {
            Opcode.LDRHTr
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page7(value:USize):Opcode {
    match value do {
        896u => {
            Opcode.LDRH_POST
        },
        897u => {
            Opcode.LDRH_PRE
        },
        898u => {
            Opcode.LDRSB
        },
        899u => {
            Opcode.LDRSBTi
        },
        900u => {
            Opcode.LDRSBTr
        },
        901u => {
            Opcode.LDRSB_POST
        },
        902u => {
            Opcode.LDRSB_PRE
        },
        903u => {
            Opcode.LDRSH
        },
        904u => {
            Opcode.LDRSHTi
        },
        905u => {
            Opcode.LDRSHTr
        },
        906u => {
            Opcode.LDRSH_POST
        },
        907u => {
            Opcode.LDRSH_PRE
        },
        908u => {
            Opcode.LDRT_POST_IMM
        },
        909u => {
            Opcode.LDRT_POST_REG
        },
        910u => {
            Opcode.LDR_POST_IMM
        },
        911u => {
            Opcode.LDR_POST_REG
        },
        912u => {
            Opcode.LDR_PRE_IMM
        },
        913u => {
            Opcode.LDR_PRE_REG
        },
        914u => {
            Opcode.LDRcp
        },
        915u => {
            Opcode.LDRi12
        },
        916u => {
            Opcode.LDRrs
        },
        917u => {
            Opcode.MCR
        },
        918u => {
            Opcode.MCR2
        },
        919u => {
            Opcode.MCRR
        },
        920u => {
            Opcode.MCRR2
        },
        921u => {
            Opcode.MLA
        },
        922u => {
            Opcode.MLS
        },
        923u => {
            Opcode.MOVPCLR
        },
        924u => {
            Opcode.MOVTi16
        },
        925u => {
            Opcode.MOVi
        },
        926u => {
            Opcode.MOVi16
        },
        927u => {
            Opcode.MOVr
        },
        928u => {
            Opcode.MOVr_TC
        },
        929u => {
            Opcode.MOVsi
        },
        930u => {
            Opcode.MOVsr
        },
        931u => {
            Opcode.MRC
        },
        932u => {
            Opcode.MRC2
        },
        933u => {
            Opcode.MRRC
        },
        934u => {
            Opcode.MRRC2
        },
        935u => {
            Opcode.MRS
        },
        936u => {
            Opcode.MRSbanked
        },
        937u => {
            Opcode.MRSsys
        },
        938u => {
            Opcode.MSR
        },
        939u => {
            Opcode.MSRbanked
        },
        940u => {
            Opcode.MSRi
        },
        941u => {
            Opcode.MUL
        },
        942u => {
            Opcode.MVE_ASRLi
        },
        943u => {
            Opcode.MVE_ASRLr
        },
        944u => {
            Opcode.MVE_DLSTP_16
        },
        945u => {
            Opcode.MVE_DLSTP_32
        },
        946u => {
            Opcode.MVE_DLSTP_64
        },
        947u => {
            Opcode.MVE_DLSTP_8
        },
        948u => {
            Opcode.MVE_LCTP
        },
        949u => {
            Opcode.MVE_LETP
        },
        950u => {
            Opcode.MVE_LSLLi
        },
        951u => {
            Opcode.MVE_LSLLr
        },
        952u => {
            Opcode.MVE_LSRL
        },
        953u => {
            Opcode.MVE_SQRSHR
        },
        954u => {
            Opcode.MVE_SQRSHRL
        },
        955u => {
            Opcode.MVE_SQSHL
        },
        956u => {
            Opcode.MVE_SQSHLL
        },
        957u => {
            Opcode.MVE_SRSHR
        },
        958u => {
            Opcode.MVE_SRSHRL
        },
        959u => {
            Opcode.MVE_UQRSHL
        },
        960u => {
            Opcode.MVE_UQRSHLL
        },
        961u => {
            Opcode.MVE_UQSHL
        },
        962u => {
            Opcode.MVE_UQSHLL
        },
        963u => {
            Opcode.MVE_URSHR
        },
        964u => {
            Opcode.MVE_URSHRL
        },
        965u => {
            Opcode.MVE_VABAVs16
        },
        966u => {
            Opcode.MVE_VABAVs32
        },
        967u => {
            Opcode.MVE_VABAVs8
        },
        968u => {
            Opcode.MVE_VABAVu16
        },
        969u => {
            Opcode.MVE_VABAVu32
        },
        970u => {
            Opcode.MVE_VABAVu8
        },
        971u => {
            Opcode.MVE_VABDf16
        },
        972u => {
            Opcode.MVE_VABDf32
        },
        973u => {
            Opcode.MVE_VABDs16
        },
        974u => {
            Opcode.MVE_VABDs32
        },
        975u => {
            Opcode.MVE_VABDs8
        },
        976u => {
            Opcode.MVE_VABDu16
        },
        977u => {
            Opcode.MVE_VABDu32
        },
        978u => {
            Opcode.MVE_VABDu8
        },
        979u => {
            Opcode.MVE_VABSf16
        },
        980u => {
            Opcode.MVE_VABSf32
        },
        981u => {
            Opcode.MVE_VABSs16
        },
        982u => {
            Opcode.MVE_VABSs32
        },
        983u => {
            Opcode.MVE_VABSs8
        },
        984u => {
            Opcode.MVE_VADC
        },
        985u => {
            Opcode.MVE_VADCI
        },
        986u => {
            Opcode.MVE_VADDLVs32acc
        },
        987u => {
            Opcode.MVE_VADDLVs32no_acc
        },
        988u => {
            Opcode.MVE_VADDLVu32acc
        },
        989u => {
            Opcode.MVE_VADDLVu32no_acc
        },
        990u => {
            Opcode.MVE_VADDVs16acc
        },
        991u => {
            Opcode.MVE_VADDVs16no_acc
        },
        992u => {
            Opcode.MVE_VADDVs32acc
        },
        993u => {
            Opcode.MVE_VADDVs32no_acc
        },
        994u => {
            Opcode.MVE_VADDVs8acc
        },
        995u => {
            Opcode.MVE_VADDVs8no_acc
        },
        996u => {
            Opcode.MVE_VADDVu16acc
        },
        997u => {
            Opcode.MVE_VADDVu16no_acc
        },
        998u => {
            Opcode.MVE_VADDVu32acc
        },
        999u => {
            Opcode.MVE_VADDVu32no_acc
        },
        1000u => {
            Opcode.MVE_VADDVu8acc
        },
        1001u => {
            Opcode.MVE_VADDVu8no_acc
        },
        1002u => {
            Opcode.MVE_VADD_qr_f16
        },
        1003u => {
            Opcode.MVE_VADD_qr_f32
        },
        1004u => {
            Opcode.MVE_VADD_qr_i16
        },
        1005u => {
            Opcode.MVE_VADD_qr_i32
        },
        1006u => {
            Opcode.MVE_VADD_qr_i8
        },
        1007u => {
            Opcode.MVE_VADDf16
        },
        1008u => {
            Opcode.MVE_VADDf32
        },
        1009u => {
            Opcode.MVE_VADDi16
        },
        1010u => {
            Opcode.MVE_VADDi32
        },
        1011u => {
            Opcode.MVE_VADDi8
        },
        1012u => {
            Opcode.MVE_VAND
        },
        1013u => {
            Opcode.MVE_VBIC
        },
        1014u => {
            Opcode.MVE_VBICimmi16
        },
        1015u => {
            Opcode.MVE_VBICimmi32
        },
        1016u => {
            Opcode.MVE_VBRSR16
        },
        1017u => {
            Opcode.MVE_VBRSR32
        },
        1018u => {
            Opcode.MVE_VBRSR8
        },
        1019u => {
            Opcode.MVE_VCADDf16
        },
        1020u => {
            Opcode.MVE_VCADDf32
        },
        1021u => {
            Opcode.MVE_VCADDi16
        },
        1022u => {
            Opcode.MVE_VCADDi32
        },
        1023u => {
            Opcode.MVE_VCADDi8
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page8(value:USize):Opcode {
    match value do {
        1024u => {
            Opcode.MVE_VCLSs16
        },
        1025u => {
            Opcode.MVE_VCLSs32
        },
        1026u => {
            Opcode.MVE_VCLSs8
        },
        1027u => {
            Opcode.MVE_VCLZs16
        },
        1028u => {
            Opcode.MVE_VCLZs32
        },
        1029u => {
            Opcode.MVE_VCLZs8
        },
        1030u => {
            Opcode.MVE_VCMLAf16
        },
        1031u => {
            Opcode.MVE_VCMLAf32
        },
        1032u => {
            Opcode.MVE_VCMPf16
        },
        1033u => {
            Opcode.MVE_VCMPf16r
        },
        1034u => {
            Opcode.MVE_VCMPf32
        },
        1035u => {
            Opcode.MVE_VCMPf32r
        },
        1036u => {
            Opcode.MVE_VCMPi16
        },
        1037u => {
            Opcode.MVE_VCMPi16r
        },
        1038u => {
            Opcode.MVE_VCMPi32
        },
        1039u => {
            Opcode.MVE_VCMPi32r
        },
        1040u => {
            Opcode.MVE_VCMPi8
        },
        1041u => {
            Opcode.MVE_VCMPi8r
        },
        1042u => {
            Opcode.MVE_VCMPs16
        },
        1043u => {
            Opcode.MVE_VCMPs16r
        },
        1044u => {
            Opcode.MVE_VCMPs32
        },
        1045u => {
            Opcode.MVE_VCMPs32r
        },
        1046u => {
            Opcode.MVE_VCMPs8
        },
        1047u => {
            Opcode.MVE_VCMPs8r
        },
        1048u => {
            Opcode.MVE_VCMPu16
        },
        1049u => {
            Opcode.MVE_VCMPu16r
        },
        1050u => {
            Opcode.MVE_VCMPu32
        },
        1051u => {
            Opcode.MVE_VCMPu32r
        },
        1052u => {
            Opcode.MVE_VCMPu8
        },
        1053u => {
            Opcode.MVE_VCMPu8r
        },
        1054u => {
            Opcode.MVE_VCMULf16
        },
        1055u => {
            Opcode.MVE_VCMULf32
        },
        1056u => {
            Opcode.MVE_VCTP16
        },
        1057u => {
            Opcode.MVE_VCTP32
        },
        1058u => {
            Opcode.MVE_VCTP64
        },
        1059u => {
            Opcode.MVE_VCTP8
        },
        1060u => {
            Opcode.MVE_VCVTf16f32bh
        },
        1061u => {
            Opcode.MVE_VCVTf16f32th
        },
        1062u => {
            Opcode.MVE_VCVTf16s16_fix
        },
        1063u => {
            Opcode.MVE_VCVTf16s16n
        },
        1064u => {
            Opcode.MVE_VCVTf16u16_fix
        },
        1065u => {
            Opcode.MVE_VCVTf16u16n
        },
        1066u => {
            Opcode.MVE_VCVTf32f16bh
        },
        1067u => {
            Opcode.MVE_VCVTf32f16th
        },
        1068u => {
            Opcode.MVE_VCVTf32s32_fix
        },
        1069u => {
            Opcode.MVE_VCVTf32s32n
        },
        1070u => {
            Opcode.MVE_VCVTf32u32_fix
        },
        1071u => {
            Opcode.MVE_VCVTf32u32n
        },
        1072u => {
            Opcode.MVE_VCVTs16f16_fix
        },
        1073u => {
            Opcode.MVE_VCVTs16f16a
        },
        1074u => {
            Opcode.MVE_VCVTs16f16m
        },
        1075u => {
            Opcode.MVE_VCVTs16f16n
        },
        1076u => {
            Opcode.MVE_VCVTs16f16p
        },
        1077u => {
            Opcode.MVE_VCVTs16f16z
        },
        1078u => {
            Opcode.MVE_VCVTs32f32_fix
        },
        1079u => {
            Opcode.MVE_VCVTs32f32a
        },
        1080u => {
            Opcode.MVE_VCVTs32f32m
        },
        1081u => {
            Opcode.MVE_VCVTs32f32n
        },
        1082u => {
            Opcode.MVE_VCVTs32f32p
        },
        1083u => {
            Opcode.MVE_VCVTs32f32z
        },
        1084u => {
            Opcode.MVE_VCVTu16f16_fix
        },
        1085u => {
            Opcode.MVE_VCVTu16f16a
        },
        1086u => {
            Opcode.MVE_VCVTu16f16m
        },
        1087u => {
            Opcode.MVE_VCVTu16f16n
        },
        1088u => {
            Opcode.MVE_VCVTu16f16p
        },
        1089u => {
            Opcode.MVE_VCVTu16f16z
        },
        1090u => {
            Opcode.MVE_VCVTu32f32_fix
        },
        1091u => {
            Opcode.MVE_VCVTu32f32a
        },
        1092u => {
            Opcode.MVE_VCVTu32f32m
        },
        1093u => {
            Opcode.MVE_VCVTu32f32n
        },
        1094u => {
            Opcode.MVE_VCVTu32f32p
        },
        1095u => {
            Opcode.MVE_VCVTu32f32z
        },
        1096u => {
            Opcode.MVE_VDDUPu16
        },
        1097u => {
            Opcode.MVE_VDDUPu32
        },
        1098u => {
            Opcode.MVE_VDDUPu8
        },
        1099u => {
            Opcode.MVE_VDUP16
        },
        1100u => {
            Opcode.MVE_VDUP32
        },
        1101u => {
            Opcode.MVE_VDUP8
        },
        1102u => {
            Opcode.MVE_VDWDUPu16
        },
        1103u => {
            Opcode.MVE_VDWDUPu32
        },
        1104u => {
            Opcode.MVE_VDWDUPu8
        },
        1105u => {
            Opcode.MVE_VEOR
        },
        1106u => {
            Opcode.MVE_VFMA_qr_Sf16
        },
        1107u => {
            Opcode.MVE_VFMA_qr_Sf32
        },
        1108u => {
            Opcode.MVE_VFMA_qr_f16
        },
        1109u => {
            Opcode.MVE_VFMA_qr_f32
        },
        1110u => {
            Opcode.MVE_VFMAf16
        },
        1111u => {
            Opcode.MVE_VFMAf32
        },
        1112u => {
            Opcode.MVE_VFMSf16
        },
        1113u => {
            Opcode.MVE_VFMSf32
        },
        1114u => {
            Opcode.MVE_VHADD_qr_s16
        },
        1115u => {
            Opcode.MVE_VHADD_qr_s32
        },
        1116u => {
            Opcode.MVE_VHADD_qr_s8
        },
        1117u => {
            Opcode.MVE_VHADD_qr_u16
        },
        1118u => {
            Opcode.MVE_VHADD_qr_u32
        },
        1119u => {
            Opcode.MVE_VHADD_qr_u8
        },
        1120u => {
            Opcode.MVE_VHADDs16
        },
        1121u => {
            Opcode.MVE_VHADDs32
        },
        1122u => {
            Opcode.MVE_VHADDs8
        },
        1123u => {
            Opcode.MVE_VHADDu16
        },
        1124u => {
            Opcode.MVE_VHADDu32
        },
        1125u => {
            Opcode.MVE_VHADDu8
        },
        1126u => {
            Opcode.MVE_VHCADDs16
        },
        1127u => {
            Opcode.MVE_VHCADDs32
        },
        1128u => {
            Opcode.MVE_VHCADDs8
        },
        1129u => {
            Opcode.MVE_VHSUB_qr_s16
        },
        1130u => {
            Opcode.MVE_VHSUB_qr_s32
        },
        1131u => {
            Opcode.MVE_VHSUB_qr_s8
        },
        1132u => {
            Opcode.MVE_VHSUB_qr_u16
        },
        1133u => {
            Opcode.MVE_VHSUB_qr_u32
        },
        1134u => {
            Opcode.MVE_VHSUB_qr_u8
        },
        1135u => {
            Opcode.MVE_VHSUBs16
        },
        1136u => {
            Opcode.MVE_VHSUBs32
        },
        1137u => {
            Opcode.MVE_VHSUBs8
        },
        1138u => {
            Opcode.MVE_VHSUBu16
        },
        1139u => {
            Opcode.MVE_VHSUBu32
        },
        1140u => {
            Opcode.MVE_VHSUBu8
        },
        1141u => {
            Opcode.MVE_VIDUPu16
        },
        1142u => {
            Opcode.MVE_VIDUPu32
        },
        1143u => {
            Opcode.MVE_VIDUPu8
        },
        1144u => {
            Opcode.MVE_VIWDUPu16
        },
        1145u => {
            Opcode.MVE_VIWDUPu32
        },
        1146u => {
            Opcode.MVE_VIWDUPu8
        },
        1147u => {
            Opcode.MVE_VLD20_16
        },
        1148u => {
            Opcode.MVE_VLD20_16_wb
        },
        1149u => {
            Opcode.MVE_VLD20_32
        },
        1150u => {
            Opcode.MVE_VLD20_32_wb
        },
        1151u => {
            Opcode.MVE_VLD20_8
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page9(value:USize):Opcode {
    match value do {
        1152u => {
            Opcode.MVE_VLD20_8_wb
        },
        1153u => {
            Opcode.MVE_VLD21_16
        },
        1154u => {
            Opcode.MVE_VLD21_16_wb
        },
        1155u => {
            Opcode.MVE_VLD21_32
        },
        1156u => {
            Opcode.MVE_VLD21_32_wb
        },
        1157u => {
            Opcode.MVE_VLD21_8
        },
        1158u => {
            Opcode.MVE_VLD21_8_wb
        },
        1159u => {
            Opcode.MVE_VLD40_16
        },
        1160u => {
            Opcode.MVE_VLD40_16_wb
        },
        1161u => {
            Opcode.MVE_VLD40_32
        },
        1162u => {
            Opcode.MVE_VLD40_32_wb
        },
        1163u => {
            Opcode.MVE_VLD40_8
        },
        1164u => {
            Opcode.MVE_VLD40_8_wb
        },
        1165u => {
            Opcode.MVE_VLD41_16
        },
        1166u => {
            Opcode.MVE_VLD41_16_wb
        },
        1167u => {
            Opcode.MVE_VLD41_32
        },
        1168u => {
            Opcode.MVE_VLD41_32_wb
        },
        1169u => {
            Opcode.MVE_VLD41_8
        },
        1170u => {
            Opcode.MVE_VLD41_8_wb
        },
        1171u => {
            Opcode.MVE_VLD42_16
        },
        1172u => {
            Opcode.MVE_VLD42_16_wb
        },
        1173u => {
            Opcode.MVE_VLD42_32
        },
        1174u => {
            Opcode.MVE_VLD42_32_wb
        },
        1175u => {
            Opcode.MVE_VLD42_8
        },
        1176u => {
            Opcode.MVE_VLD42_8_wb
        },
        1177u => {
            Opcode.MVE_VLD43_16
        },
        1178u => {
            Opcode.MVE_VLD43_16_wb
        },
        1179u => {
            Opcode.MVE_VLD43_32
        },
        1180u => {
            Opcode.MVE_VLD43_32_wb
        },
        1181u => {
            Opcode.MVE_VLD43_8
        },
        1182u => {
            Opcode.MVE_VLD43_8_wb
        },
        1183u => {
            Opcode.MVE_VLDRBS16
        },
        1184u => {
            Opcode.MVE_VLDRBS16_post
        },
        1185u => {
            Opcode.MVE_VLDRBS16_pre
        },
        1186u => {
            Opcode.MVE_VLDRBS16_rq
        },
        1187u => {
            Opcode.MVE_VLDRBS32
        },
        1188u => {
            Opcode.MVE_VLDRBS32_post
        },
        1189u => {
            Opcode.MVE_VLDRBS32_pre
        },
        1190u => {
            Opcode.MVE_VLDRBS32_rq
        },
        1191u => {
            Opcode.MVE_VLDRBU16
        },
        1192u => {
            Opcode.MVE_VLDRBU16_post
        },
        1193u => {
            Opcode.MVE_VLDRBU16_pre
        },
        1194u => {
            Opcode.MVE_VLDRBU16_rq
        },
        1195u => {
            Opcode.MVE_VLDRBU32
        },
        1196u => {
            Opcode.MVE_VLDRBU32_post
        },
        1197u => {
            Opcode.MVE_VLDRBU32_pre
        },
        1198u => {
            Opcode.MVE_VLDRBU32_rq
        },
        1199u => {
            Opcode.MVE_VLDRBU8
        },
        1200u => {
            Opcode.MVE_VLDRBU8_post
        },
        1201u => {
            Opcode.MVE_VLDRBU8_pre
        },
        1202u => {
            Opcode.MVE_VLDRBU8_rq
        },
        1203u => {
            Opcode.MVE_VLDRDU64_qi
        },
        1204u => {
            Opcode.MVE_VLDRDU64_qi_pre
        },
        1205u => {
            Opcode.MVE_VLDRDU64_rq
        },
        1206u => {
            Opcode.MVE_VLDRDU64_rq_u
        },
        1207u => {
            Opcode.MVE_VLDRHS32
        },
        1208u => {
            Opcode.MVE_VLDRHS32_post
        },
        1209u => {
            Opcode.MVE_VLDRHS32_pre
        },
        1210u => {
            Opcode.MVE_VLDRHS32_rq
        },
        1211u => {
            Opcode.MVE_VLDRHS32_rq_u
        },
        1212u => {
            Opcode.MVE_VLDRHU16
        },
        1213u => {
            Opcode.MVE_VLDRHU16_post
        },
        1214u => {
            Opcode.MVE_VLDRHU16_pre
        },
        1215u => {
            Opcode.MVE_VLDRHU16_rq
        },
        1216u => {
            Opcode.MVE_VLDRHU16_rq_u
        },
        1217u => {
            Opcode.MVE_VLDRHU32
        },
        1218u => {
            Opcode.MVE_VLDRHU32_post
        },
        1219u => {
            Opcode.MVE_VLDRHU32_pre
        },
        1220u => {
            Opcode.MVE_VLDRHU32_rq
        },
        1221u => {
            Opcode.MVE_VLDRHU32_rq_u
        },
        1222u => {
            Opcode.MVE_VLDRWU32
        },
        1223u => {
            Opcode.MVE_VLDRWU32_post
        },
        1224u => {
            Opcode.MVE_VLDRWU32_pre
        },
        1225u => {
            Opcode.MVE_VLDRWU32_qi
        },
        1226u => {
            Opcode.MVE_VLDRWU32_qi_pre
        },
        1227u => {
            Opcode.MVE_VLDRWU32_rq
        },
        1228u => {
            Opcode.MVE_VLDRWU32_rq_u
        },
        1229u => {
            Opcode.MVE_VMAXAVs16
        },
        1230u => {
            Opcode.MVE_VMAXAVs32
        },
        1231u => {
            Opcode.MVE_VMAXAVs8
        },
        1232u => {
            Opcode.MVE_VMAXAs16
        },
        1233u => {
            Opcode.MVE_VMAXAs32
        },
        1234u => {
            Opcode.MVE_VMAXAs8
        },
        1235u => {
            Opcode.MVE_VMAXNMAVf16
        },
        1236u => {
            Opcode.MVE_VMAXNMAVf32
        },
        1237u => {
            Opcode.MVE_VMAXNMAf16
        },
        1238u => {
            Opcode.MVE_VMAXNMAf32
        },
        1239u => {
            Opcode.MVE_VMAXNMVf16
        },
        1240u => {
            Opcode.MVE_VMAXNMVf32
        },
        1241u => {
            Opcode.MVE_VMAXNMf16
        },
        1242u => {
            Opcode.MVE_VMAXNMf32
        },
        1243u => {
            Opcode.MVE_VMAXVs16
        },
        1244u => {
            Opcode.MVE_VMAXVs32
        },
        1245u => {
            Opcode.MVE_VMAXVs8
        },
        1246u => {
            Opcode.MVE_VMAXVu16
        },
        1247u => {
            Opcode.MVE_VMAXVu32
        },
        1248u => {
            Opcode.MVE_VMAXVu8
        },
        1249u => {
            Opcode.MVE_VMAXs16
        },
        1250u => {
            Opcode.MVE_VMAXs32
        },
        1251u => {
            Opcode.MVE_VMAXs8
        },
        1252u => {
            Opcode.MVE_VMAXu16
        },
        1253u => {
            Opcode.MVE_VMAXu32
        },
        1254u => {
            Opcode.MVE_VMAXu8
        },
        1255u => {
            Opcode.MVE_VMINAVs16
        },
        1256u => {
            Opcode.MVE_VMINAVs32
        },
        1257u => {
            Opcode.MVE_VMINAVs8
        },
        1258u => {
            Opcode.MVE_VMINAs16
        },
        1259u => {
            Opcode.MVE_VMINAs32
        },
        1260u => {
            Opcode.MVE_VMINAs8
        },
        1261u => {
            Opcode.MVE_VMINNMAVf16
        },
        1262u => {
            Opcode.MVE_VMINNMAVf32
        },
        1263u => {
            Opcode.MVE_VMINNMAf16
        },
        1264u => {
            Opcode.MVE_VMINNMAf32
        },
        1265u => {
            Opcode.MVE_VMINNMVf16
        },
        1266u => {
            Opcode.MVE_VMINNMVf32
        },
        1267u => {
            Opcode.MVE_VMINNMf16
        },
        1268u => {
            Opcode.MVE_VMINNMf32
        },
        1269u => {
            Opcode.MVE_VMINVs16
        },
        1270u => {
            Opcode.MVE_VMINVs32
        },
        1271u => {
            Opcode.MVE_VMINVs8
        },
        1272u => {
            Opcode.MVE_VMINVu16
        },
        1273u => {
            Opcode.MVE_VMINVu32
        },
        1274u => {
            Opcode.MVE_VMINVu8
        },
        1275u => {
            Opcode.MVE_VMINs16
        },
        1276u => {
            Opcode.MVE_VMINs32
        },
        1277u => {
            Opcode.MVE_VMINs8
        },
        1278u => {
            Opcode.MVE_VMINu16
        },
        1279u => {
            Opcode.MVE_VMINu32
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page10(value:USize):Opcode {
    match value do {
        1280u => {
            Opcode.MVE_VMINu8
        },
        1281u => {
            Opcode.MVE_VMLADAVas16
        },
        1282u => {
            Opcode.MVE_VMLADAVas32
        },
        1283u => {
            Opcode.MVE_VMLADAVas8
        },
        1284u => {
            Opcode.MVE_VMLADAVau16
        },
        1285u => {
            Opcode.MVE_VMLADAVau32
        },
        1286u => {
            Opcode.MVE_VMLADAVau8
        },
        1287u => {
            Opcode.MVE_VMLADAVaxs16
        },
        1288u => {
            Opcode.MVE_VMLADAVaxs32
        },
        1289u => {
            Opcode.MVE_VMLADAVaxs8
        },
        1290u => {
            Opcode.MVE_VMLADAVs16
        },
        1291u => {
            Opcode.MVE_VMLADAVs32
        },
        1292u => {
            Opcode.MVE_VMLADAVs8
        },
        1293u => {
            Opcode.MVE_VMLADAVu16
        },
        1294u => {
            Opcode.MVE_VMLADAVu32
        },
        1295u => {
            Opcode.MVE_VMLADAVu8
        },
        1296u => {
            Opcode.MVE_VMLADAVxs16
        },
        1297u => {
            Opcode.MVE_VMLADAVxs32
        },
        1298u => {
            Opcode.MVE_VMLADAVxs8
        },
        1299u => {
            Opcode.MVE_VMLALDAVas16
        },
        1300u => {
            Opcode.MVE_VMLALDAVas32
        },
        1301u => {
            Opcode.MVE_VMLALDAVau16
        },
        1302u => {
            Opcode.MVE_VMLALDAVau32
        },
        1303u => {
            Opcode.MVE_VMLALDAVaxs16
        },
        1304u => {
            Opcode.MVE_VMLALDAVaxs32
        },
        1305u => {
            Opcode.MVE_VMLALDAVs16
        },
        1306u => {
            Opcode.MVE_VMLALDAVs32
        },
        1307u => {
            Opcode.MVE_VMLALDAVu16
        },
        1308u => {
            Opcode.MVE_VMLALDAVu32
        },
        1309u => {
            Opcode.MVE_VMLALDAVxs16
        },
        1310u => {
            Opcode.MVE_VMLALDAVxs32
        },
        1311u => {
            Opcode.MVE_VMLAS_qr_i16
        },
        1312u => {
            Opcode.MVE_VMLAS_qr_i32
        },
        1313u => {
            Opcode.MVE_VMLAS_qr_i8
        },
        1314u => {
            Opcode.MVE_VMLA_qr_i16
        },
        1315u => {
            Opcode.MVE_VMLA_qr_i32
        },
        1316u => {
            Opcode.MVE_VMLA_qr_i8
        },
        1317u => {
            Opcode.MVE_VMLSDAVas16
        },
        1318u => {
            Opcode.MVE_VMLSDAVas32
        },
        1319u => {
            Opcode.MVE_VMLSDAVas8
        },
        1320u => {
            Opcode.MVE_VMLSDAVaxs16
        },
        1321u => {
            Opcode.MVE_VMLSDAVaxs32
        },
        1322u => {
            Opcode.MVE_VMLSDAVaxs8
        },
        1323u => {
            Opcode.MVE_VMLSDAVs16
        },
        1324u => {
            Opcode.MVE_VMLSDAVs32
        },
        1325u => {
            Opcode.MVE_VMLSDAVs8
        },
        1326u => {
            Opcode.MVE_VMLSDAVxs16
        },
        1327u => {
            Opcode.MVE_VMLSDAVxs32
        },
        1328u => {
            Opcode.MVE_VMLSDAVxs8
        },
        1329u => {
            Opcode.MVE_VMLSLDAVas16
        },
        1330u => {
            Opcode.MVE_VMLSLDAVas32
        },
        1331u => {
            Opcode.MVE_VMLSLDAVaxs16
        },
        1332u => {
            Opcode.MVE_VMLSLDAVaxs32
        },
        1333u => {
            Opcode.MVE_VMLSLDAVs16
        },
        1334u => {
            Opcode.MVE_VMLSLDAVs32
        },
        1335u => {
            Opcode.MVE_VMLSLDAVxs16
        },
        1336u => {
            Opcode.MVE_VMLSLDAVxs32
        },
        1337u => {
            Opcode.MVE_VMOVLs16bh
        },
        1338u => {
            Opcode.MVE_VMOVLs16th
        },
        1339u => {
            Opcode.MVE_VMOVLs8bh
        },
        1340u => {
            Opcode.MVE_VMOVLs8th
        },
        1341u => {
            Opcode.MVE_VMOVLu16bh
        },
        1342u => {
            Opcode.MVE_VMOVLu16th
        },
        1343u => {
            Opcode.MVE_VMOVLu8bh
        },
        1344u => {
            Opcode.MVE_VMOVLu8th
        },
        1345u => {
            Opcode.MVE_VMOVNi16bh
        },
        1346u => {
            Opcode.MVE_VMOVNi16th
        },
        1347u => {
            Opcode.MVE_VMOVNi32bh
        },
        1348u => {
            Opcode.MVE_VMOVNi32th
        },
        1349u => {
            Opcode.MVE_VMOV_from_lane_32
        },
        1350u => {
            Opcode.MVE_VMOV_from_lane_s16
        },
        1351u => {
            Opcode.MVE_VMOV_from_lane_s8
        },
        1352u => {
            Opcode.MVE_VMOV_from_lane_u16
        },
        1353u => {
            Opcode.MVE_VMOV_from_lane_u8
        },
        1354u => {
            Opcode.MVE_VMOV_q_rr
        },
        1355u => {
            Opcode.MVE_VMOV_rr_q
        },
        1356u => {
            Opcode.MVE_VMOV_to_lane_16
        },
        1357u => {
            Opcode.MVE_VMOV_to_lane_32
        },
        1358u => {
            Opcode.MVE_VMOV_to_lane_8
        },
        1359u => {
            Opcode.MVE_VMOVimmf32
        },
        1360u => {
            Opcode.MVE_VMOVimmi16
        },
        1361u => {
            Opcode.MVE_VMOVimmi32
        },
        1362u => {
            Opcode.MVE_VMOVimmi64
        },
        1363u => {
            Opcode.MVE_VMOVimmi8
        },
        1364u => {
            Opcode.MVE_VMULHs16
        },
        1365u => {
            Opcode.MVE_VMULHs32
        },
        1366u => {
            Opcode.MVE_VMULHs8
        },
        1367u => {
            Opcode.MVE_VMULHu16
        },
        1368u => {
            Opcode.MVE_VMULHu32
        },
        1369u => {
            Opcode.MVE_VMULHu8
        },
        1370u => {
            Opcode.MVE_VMULLBp16
        },
        1371u => {
            Opcode.MVE_VMULLBp8
        },
        1372u => {
            Opcode.MVE_VMULLBs16
        },
        1373u => {
            Opcode.MVE_VMULLBs32
        },
        1374u => {
            Opcode.MVE_VMULLBs8
        },
        1375u => {
            Opcode.MVE_VMULLBu16
        },
        1376u => {
            Opcode.MVE_VMULLBu32
        },
        1377u => {
            Opcode.MVE_VMULLBu8
        },
        1378u => {
            Opcode.MVE_VMULLTp16
        },
        1379u => {
            Opcode.MVE_VMULLTp8
        },
        1380u => {
            Opcode.MVE_VMULLTs16
        },
        1381u => {
            Opcode.MVE_VMULLTs32
        },
        1382u => {
            Opcode.MVE_VMULLTs8
        },
        1383u => {
            Opcode.MVE_VMULLTu16
        },
        1384u => {
            Opcode.MVE_VMULLTu32
        },
        1385u => {
            Opcode.MVE_VMULLTu8
        },
        1386u => {
            Opcode.MVE_VMUL_qr_f16
        },
        1387u => {
            Opcode.MVE_VMUL_qr_f32
        },
        1388u => {
            Opcode.MVE_VMUL_qr_i16
        },
        1389u => {
            Opcode.MVE_VMUL_qr_i32
        },
        1390u => {
            Opcode.MVE_VMUL_qr_i8
        },
        1391u => {
            Opcode.MVE_VMULf16
        },
        1392u => {
            Opcode.MVE_VMULf32
        },
        1393u => {
            Opcode.MVE_VMULi16
        },
        1394u => {
            Opcode.MVE_VMULi32
        },
        1395u => {
            Opcode.MVE_VMULi8
        },
        1396u => {
            Opcode.MVE_VMVN
        },
        1397u => {
            Opcode.MVE_VMVNimmi16
        },
        1398u => {
            Opcode.MVE_VMVNimmi32
        },
        1399u => {
            Opcode.MVE_VNEGf16
        },
        1400u => {
            Opcode.MVE_VNEGf32
        },
        1401u => {
            Opcode.MVE_VNEGs16
        },
        1402u => {
            Opcode.MVE_VNEGs32
        },
        1403u => {
            Opcode.MVE_VNEGs8
        },
        1404u => {
            Opcode.MVE_VORN
        },
        1405u => {
            Opcode.MVE_VORR
        },
        1406u => {
            Opcode.MVE_VORRimmi16
        },
        1407u => {
            Opcode.MVE_VORRimmi32
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page11(value:USize):Opcode {
    match value do {
        1408u => {
            Opcode.MVE_VPNOT
        },
        1409u => {
            Opcode.MVE_VPSEL
        },
        1410u => {
            Opcode.MVE_VPST
        },
        1411u => {
            Opcode.MVE_VPTv16i8
        },
        1412u => {
            Opcode.MVE_VPTv16i8r
        },
        1413u => {
            Opcode.MVE_VPTv16s8
        },
        1414u => {
            Opcode.MVE_VPTv16s8r
        },
        1415u => {
            Opcode.MVE_VPTv16u8
        },
        1416u => {
            Opcode.MVE_VPTv16u8r
        },
        1417u => {
            Opcode.MVE_VPTv4f32
        },
        1418u => {
            Opcode.MVE_VPTv4f32r
        },
        1419u => {
            Opcode.MVE_VPTv4i32
        },
        1420u => {
            Opcode.MVE_VPTv4i32r
        },
        1421u => {
            Opcode.MVE_VPTv4s32
        },
        1422u => {
            Opcode.MVE_VPTv4s32r
        },
        1423u => {
            Opcode.MVE_VPTv4u32
        },
        1424u => {
            Opcode.MVE_VPTv4u32r
        },
        1425u => {
            Opcode.MVE_VPTv8f16
        },
        1426u => {
            Opcode.MVE_VPTv8f16r
        },
        1427u => {
            Opcode.MVE_VPTv8i16
        },
        1428u => {
            Opcode.MVE_VPTv8i16r
        },
        1429u => {
            Opcode.MVE_VPTv8s16
        },
        1430u => {
            Opcode.MVE_VPTv8s16r
        },
        1431u => {
            Opcode.MVE_VPTv8u16
        },
        1432u => {
            Opcode.MVE_VPTv8u16r
        },
        1433u => {
            Opcode.MVE_VQABSs16
        },
        1434u => {
            Opcode.MVE_VQABSs32
        },
        1435u => {
            Opcode.MVE_VQABSs8
        },
        1436u => {
            Opcode.MVE_VQADD_qr_s16
        },
        1437u => {
            Opcode.MVE_VQADD_qr_s32
        },
        1438u => {
            Opcode.MVE_VQADD_qr_s8
        },
        1439u => {
            Opcode.MVE_VQADD_qr_u16
        },
        1440u => {
            Opcode.MVE_VQADD_qr_u32
        },
        1441u => {
            Opcode.MVE_VQADD_qr_u8
        },
        1442u => {
            Opcode.MVE_VQADDs16
        },
        1443u => {
            Opcode.MVE_VQADDs32
        },
        1444u => {
            Opcode.MVE_VQADDs8
        },
        1445u => {
            Opcode.MVE_VQADDu16
        },
        1446u => {
            Opcode.MVE_VQADDu32
        },
        1447u => {
            Opcode.MVE_VQADDu8
        },
        1448u => {
            Opcode.MVE_VQDMLADHXs16
        },
        1449u => {
            Opcode.MVE_VQDMLADHXs32
        },
        1450u => {
            Opcode.MVE_VQDMLADHXs8
        },
        1451u => {
            Opcode.MVE_VQDMLADHs16
        },
        1452u => {
            Opcode.MVE_VQDMLADHs32
        },
        1453u => {
            Opcode.MVE_VQDMLADHs8
        },
        1454u => {
            Opcode.MVE_VQDMLAH_qrs16
        },
        1455u => {
            Opcode.MVE_VQDMLAH_qrs32
        },
        1456u => {
            Opcode.MVE_VQDMLAH_qrs8
        },
        1457u => {
            Opcode.MVE_VQDMLASH_qrs16
        },
        1458u => {
            Opcode.MVE_VQDMLASH_qrs32
        },
        1459u => {
            Opcode.MVE_VQDMLASH_qrs8
        },
        1460u => {
            Opcode.MVE_VQDMLSDHXs16
        },
        1461u => {
            Opcode.MVE_VQDMLSDHXs32
        },
        1462u => {
            Opcode.MVE_VQDMLSDHXs8
        },
        1463u => {
            Opcode.MVE_VQDMLSDHs16
        },
        1464u => {
            Opcode.MVE_VQDMLSDHs32
        },
        1465u => {
            Opcode.MVE_VQDMLSDHs8
        },
        1466u => {
            Opcode.MVE_VQDMULH_qr_s16
        },
        1467u => {
            Opcode.MVE_VQDMULH_qr_s32
        },
        1468u => {
            Opcode.MVE_VQDMULH_qr_s8
        },
        1469u => {
            Opcode.MVE_VQDMULHi16
        },
        1470u => {
            Opcode.MVE_VQDMULHi32
        },
        1471u => {
            Opcode.MVE_VQDMULHi8
        },
        1472u => {
            Opcode.MVE_VQDMULL_qr_s16bh
        },
        1473u => {
            Opcode.MVE_VQDMULL_qr_s16th
        },
        1474u => {
            Opcode.MVE_VQDMULL_qr_s32bh
        },
        1475u => {
            Opcode.MVE_VQDMULL_qr_s32th
        },
        1476u => {
            Opcode.MVE_VQDMULLs16bh
        },
        1477u => {
            Opcode.MVE_VQDMULLs16th
        },
        1478u => {
            Opcode.MVE_VQDMULLs32bh
        },
        1479u => {
            Opcode.MVE_VQDMULLs32th
        },
        1480u => {
            Opcode.MVE_VQMOVNs16bh
        },
        1481u => {
            Opcode.MVE_VQMOVNs16th
        },
        1482u => {
            Opcode.MVE_VQMOVNs32bh
        },
        1483u => {
            Opcode.MVE_VQMOVNs32th
        },
        1484u => {
            Opcode.MVE_VQMOVNu16bh
        },
        1485u => {
            Opcode.MVE_VQMOVNu16th
        },
        1486u => {
            Opcode.MVE_VQMOVNu32bh
        },
        1487u => {
            Opcode.MVE_VQMOVNu32th
        },
        1488u => {
            Opcode.MVE_VQMOVUNs16bh
        },
        1489u => {
            Opcode.MVE_VQMOVUNs16th
        },
        1490u => {
            Opcode.MVE_VQMOVUNs32bh
        },
        1491u => {
            Opcode.MVE_VQMOVUNs32th
        },
        1492u => {
            Opcode.MVE_VQNEGs16
        },
        1493u => {
            Opcode.MVE_VQNEGs32
        },
        1494u => {
            Opcode.MVE_VQNEGs8
        },
        1495u => {
            Opcode.MVE_VQRDMLADHXs16
        },
        1496u => {
            Opcode.MVE_VQRDMLADHXs32
        },
        1497u => {
            Opcode.MVE_VQRDMLADHXs8
        },
        1498u => {
            Opcode.MVE_VQRDMLADHs16
        },
        1499u => {
            Opcode.MVE_VQRDMLADHs32
        },
        1500u => {
            Opcode.MVE_VQRDMLADHs8
        },
        1501u => {
            Opcode.MVE_VQRDMLAH_qrs16
        },
        1502u => {
            Opcode.MVE_VQRDMLAH_qrs32
        },
        1503u => {
            Opcode.MVE_VQRDMLAH_qrs8
        },
        1504u => {
            Opcode.MVE_VQRDMLASH_qrs16
        },
        1505u => {
            Opcode.MVE_VQRDMLASH_qrs32
        },
        1506u => {
            Opcode.MVE_VQRDMLASH_qrs8
        },
        1507u => {
            Opcode.MVE_VQRDMLSDHXs16
        },
        1508u => {
            Opcode.MVE_VQRDMLSDHXs32
        },
        1509u => {
            Opcode.MVE_VQRDMLSDHXs8
        },
        1510u => {
            Opcode.MVE_VQRDMLSDHs16
        },
        1511u => {
            Opcode.MVE_VQRDMLSDHs32
        },
        1512u => {
            Opcode.MVE_VQRDMLSDHs8
        },
        1513u => {
            Opcode.MVE_VQRDMULH_qr_s16
        },
        1514u => {
            Opcode.MVE_VQRDMULH_qr_s32
        },
        1515u => {
            Opcode.MVE_VQRDMULH_qr_s8
        },
        1516u => {
            Opcode.MVE_VQRDMULHi16
        },
        1517u => {
            Opcode.MVE_VQRDMULHi32
        },
        1518u => {
            Opcode.MVE_VQRDMULHi8
        },
        1519u => {
            Opcode.MVE_VQRSHL_by_vecs16
        },
        1520u => {
            Opcode.MVE_VQRSHL_by_vecs32
        },
        1521u => {
            Opcode.MVE_VQRSHL_by_vecs8
        },
        1522u => {
            Opcode.MVE_VQRSHL_by_vecu16
        },
        1523u => {
            Opcode.MVE_VQRSHL_by_vecu32
        },
        1524u => {
            Opcode.MVE_VQRSHL_by_vecu8
        },
        1525u => {
            Opcode.MVE_VQRSHL_qrs16
        },
        1526u => {
            Opcode.MVE_VQRSHL_qrs32
        },
        1527u => {
            Opcode.MVE_VQRSHL_qrs8
        },
        1528u => {
            Opcode.MVE_VQRSHL_qru16
        },
        1529u => {
            Opcode.MVE_VQRSHL_qru32
        },
        1530u => {
            Opcode.MVE_VQRSHL_qru8
        },
        1531u => {
            Opcode.MVE_VQRSHRNbhs16
        },
        1532u => {
            Opcode.MVE_VQRSHRNbhs32
        },
        1533u => {
            Opcode.MVE_VQRSHRNbhu16
        },
        1534u => {
            Opcode.MVE_VQRSHRNbhu32
        },
        1535u => {
            Opcode.MVE_VQRSHRNths16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page12(value:USize):Opcode {
    match value do {
        1536u => {
            Opcode.MVE_VQRSHRNths32
        },
        1537u => {
            Opcode.MVE_VQRSHRNthu16
        },
        1538u => {
            Opcode.MVE_VQRSHRNthu32
        },
        1539u => {
            Opcode.MVE_VQRSHRUNs16bh
        },
        1540u => {
            Opcode.MVE_VQRSHRUNs16th
        },
        1541u => {
            Opcode.MVE_VQRSHRUNs32bh
        },
        1542u => {
            Opcode.MVE_VQRSHRUNs32th
        },
        1543u => {
            Opcode.MVE_VQSHLU_imms16
        },
        1544u => {
            Opcode.MVE_VQSHLU_imms32
        },
        1545u => {
            Opcode.MVE_VQSHLU_imms8
        },
        1546u => {
            Opcode.MVE_VQSHL_by_vecs16
        },
        1547u => {
            Opcode.MVE_VQSHL_by_vecs32
        },
        1548u => {
            Opcode.MVE_VQSHL_by_vecs8
        },
        1549u => {
            Opcode.MVE_VQSHL_by_vecu16
        },
        1550u => {
            Opcode.MVE_VQSHL_by_vecu32
        },
        1551u => {
            Opcode.MVE_VQSHL_by_vecu8
        },
        1552u => {
            Opcode.MVE_VQSHL_qrs16
        },
        1553u => {
            Opcode.MVE_VQSHL_qrs32
        },
        1554u => {
            Opcode.MVE_VQSHL_qrs8
        },
        1555u => {
            Opcode.MVE_VQSHL_qru16
        },
        1556u => {
            Opcode.MVE_VQSHL_qru32
        },
        1557u => {
            Opcode.MVE_VQSHL_qru8
        },
        1558u => {
            Opcode.MVE_VQSHLimms16
        },
        1559u => {
            Opcode.MVE_VQSHLimms32
        },
        1560u => {
            Opcode.MVE_VQSHLimms8
        },
        1561u => {
            Opcode.MVE_VQSHLimmu16
        },
        1562u => {
            Opcode.MVE_VQSHLimmu32
        },
        1563u => {
            Opcode.MVE_VQSHLimmu8
        },
        1564u => {
            Opcode.MVE_VQSHRNbhs16
        },
        1565u => {
            Opcode.MVE_VQSHRNbhs32
        },
        1566u => {
            Opcode.MVE_VQSHRNbhu16
        },
        1567u => {
            Opcode.MVE_VQSHRNbhu32
        },
        1568u => {
            Opcode.MVE_VQSHRNths16
        },
        1569u => {
            Opcode.MVE_VQSHRNths32
        },
        1570u => {
            Opcode.MVE_VQSHRNthu16
        },
        1571u => {
            Opcode.MVE_VQSHRNthu32
        },
        1572u => {
            Opcode.MVE_VQSHRUNs16bh
        },
        1573u => {
            Opcode.MVE_VQSHRUNs16th
        },
        1574u => {
            Opcode.MVE_VQSHRUNs32bh
        },
        1575u => {
            Opcode.MVE_VQSHRUNs32th
        },
        1576u => {
            Opcode.MVE_VQSUB_qr_s16
        },
        1577u => {
            Opcode.MVE_VQSUB_qr_s32
        },
        1578u => {
            Opcode.MVE_VQSUB_qr_s8
        },
        1579u => {
            Opcode.MVE_VQSUB_qr_u16
        },
        1580u => {
            Opcode.MVE_VQSUB_qr_u32
        },
        1581u => {
            Opcode.MVE_VQSUB_qr_u8
        },
        1582u => {
            Opcode.MVE_VQSUBs16
        },
        1583u => {
            Opcode.MVE_VQSUBs32
        },
        1584u => {
            Opcode.MVE_VQSUBs8
        },
        1585u => {
            Opcode.MVE_VQSUBu16
        },
        1586u => {
            Opcode.MVE_VQSUBu32
        },
        1587u => {
            Opcode.MVE_VQSUBu8
        },
        1588u => {
            Opcode.MVE_VREV16_8
        },
        1589u => {
            Opcode.MVE_VREV32_16
        },
        1590u => {
            Opcode.MVE_VREV32_8
        },
        1591u => {
            Opcode.MVE_VREV64_16
        },
        1592u => {
            Opcode.MVE_VREV64_32
        },
        1593u => {
            Opcode.MVE_VREV64_8
        },
        1594u => {
            Opcode.MVE_VRHADDs16
        },
        1595u => {
            Opcode.MVE_VRHADDs32
        },
        1596u => {
            Opcode.MVE_VRHADDs8
        },
        1597u => {
            Opcode.MVE_VRHADDu16
        },
        1598u => {
            Opcode.MVE_VRHADDu32
        },
        1599u => {
            Opcode.MVE_VRHADDu8
        },
        1600u => {
            Opcode.MVE_VRINTf16A
        },
        1601u => {
            Opcode.MVE_VRINTf16M
        },
        1602u => {
            Opcode.MVE_VRINTf16N
        },
        1603u => {
            Opcode.MVE_VRINTf16P
        },
        1604u => {
            Opcode.MVE_VRINTf16X
        },
        1605u => {
            Opcode.MVE_VRINTf16Z
        },
        1606u => {
            Opcode.MVE_VRINTf32A
        },
        1607u => {
            Opcode.MVE_VRINTf32M
        },
        1608u => {
            Opcode.MVE_VRINTf32N
        },
        1609u => {
            Opcode.MVE_VRINTf32P
        },
        1610u => {
            Opcode.MVE_VRINTf32X
        },
        1611u => {
            Opcode.MVE_VRINTf32Z
        },
        1612u => {
            Opcode.MVE_VRMLALDAVHas32
        },
        1613u => {
            Opcode.MVE_VRMLALDAVHau32
        },
        1614u => {
            Opcode.MVE_VRMLALDAVHaxs32
        },
        1615u => {
            Opcode.MVE_VRMLALDAVHs32
        },
        1616u => {
            Opcode.MVE_VRMLALDAVHu32
        },
        1617u => {
            Opcode.MVE_VRMLALDAVHxs32
        },
        1618u => {
            Opcode.MVE_VRMLSLDAVHas32
        },
        1619u => {
            Opcode.MVE_VRMLSLDAVHaxs32
        },
        1620u => {
            Opcode.MVE_VRMLSLDAVHs32
        },
        1621u => {
            Opcode.MVE_VRMLSLDAVHxs32
        },
        1622u => {
            Opcode.MVE_VRMULHs16
        },
        1623u => {
            Opcode.MVE_VRMULHs32
        },
        1624u => {
            Opcode.MVE_VRMULHs8
        },
        1625u => {
            Opcode.MVE_VRMULHu16
        },
        1626u => {
            Opcode.MVE_VRMULHu32
        },
        1627u => {
            Opcode.MVE_VRMULHu8
        },
        1628u => {
            Opcode.MVE_VRSHL_by_vecs16
        },
        1629u => {
            Opcode.MVE_VRSHL_by_vecs32
        },
        1630u => {
            Opcode.MVE_VRSHL_by_vecs8
        },
        1631u => {
            Opcode.MVE_VRSHL_by_vecu16
        },
        1632u => {
            Opcode.MVE_VRSHL_by_vecu32
        },
        1633u => {
            Opcode.MVE_VRSHL_by_vecu8
        },
        1634u => {
            Opcode.MVE_VRSHL_qrs16
        },
        1635u => {
            Opcode.MVE_VRSHL_qrs32
        },
        1636u => {
            Opcode.MVE_VRSHL_qrs8
        },
        1637u => {
            Opcode.MVE_VRSHL_qru16
        },
        1638u => {
            Opcode.MVE_VRSHL_qru32
        },
        1639u => {
            Opcode.MVE_VRSHL_qru8
        },
        1640u => {
            Opcode.MVE_VRSHRNi16bh
        },
        1641u => {
            Opcode.MVE_VRSHRNi16th
        },
        1642u => {
            Opcode.MVE_VRSHRNi32bh
        },
        1643u => {
            Opcode.MVE_VRSHRNi32th
        },
        1644u => {
            Opcode.MVE_VRSHR_imms16
        },
        1645u => {
            Opcode.MVE_VRSHR_imms32
        },
        1646u => {
            Opcode.MVE_VRSHR_imms8
        },
        1647u => {
            Opcode.MVE_VRSHR_immu16
        },
        1648u => {
            Opcode.MVE_VRSHR_immu32
        },
        1649u => {
            Opcode.MVE_VRSHR_immu8
        },
        1650u => {
            Opcode.MVE_VSBC
        },
        1651u => {
            Opcode.MVE_VSBCI
        },
        1652u => {
            Opcode.MVE_VSHLC
        },
        1653u => {
            Opcode.MVE_VSHLL_imms16bh
        },
        1654u => {
            Opcode.MVE_VSHLL_imms16th
        },
        1655u => {
            Opcode.MVE_VSHLL_imms8bh
        },
        1656u => {
            Opcode.MVE_VSHLL_imms8th
        },
        1657u => {
            Opcode.MVE_VSHLL_immu16bh
        },
        1658u => {
            Opcode.MVE_VSHLL_immu16th
        },
        1659u => {
            Opcode.MVE_VSHLL_immu8bh
        },
        1660u => {
            Opcode.MVE_VSHLL_immu8th
        },
        1661u => {
            Opcode.MVE_VSHLL_lws16bh
        },
        1662u => {
            Opcode.MVE_VSHLL_lws16th
        },
        1663u => {
            Opcode.MVE_VSHLL_lws8bh
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page13(value:USize):Opcode {
    match value do {
        1664u => {
            Opcode.MVE_VSHLL_lws8th
        },
        1665u => {
            Opcode.MVE_VSHLL_lwu16bh
        },
        1666u => {
            Opcode.MVE_VSHLL_lwu16th
        },
        1667u => {
            Opcode.MVE_VSHLL_lwu8bh
        },
        1668u => {
            Opcode.MVE_VSHLL_lwu8th
        },
        1669u => {
            Opcode.MVE_VSHL_by_vecs16
        },
        1670u => {
            Opcode.MVE_VSHL_by_vecs32
        },
        1671u => {
            Opcode.MVE_VSHL_by_vecs8
        },
        1672u => {
            Opcode.MVE_VSHL_by_vecu16
        },
        1673u => {
            Opcode.MVE_VSHL_by_vecu32
        },
        1674u => {
            Opcode.MVE_VSHL_by_vecu8
        },
        1675u => {
            Opcode.MVE_VSHL_immi16
        },
        1676u => {
            Opcode.MVE_VSHL_immi32
        },
        1677u => {
            Opcode.MVE_VSHL_immi8
        },
        1678u => {
            Opcode.MVE_VSHL_qrs16
        },
        1679u => {
            Opcode.MVE_VSHL_qrs32
        },
        1680u => {
            Opcode.MVE_VSHL_qrs8
        },
        1681u => {
            Opcode.MVE_VSHL_qru16
        },
        1682u => {
            Opcode.MVE_VSHL_qru32
        },
        1683u => {
            Opcode.MVE_VSHL_qru8
        },
        1684u => {
            Opcode.MVE_VSHRNi16bh
        },
        1685u => {
            Opcode.MVE_VSHRNi16th
        },
        1686u => {
            Opcode.MVE_VSHRNi32bh
        },
        1687u => {
            Opcode.MVE_VSHRNi32th
        },
        1688u => {
            Opcode.MVE_VSHR_imms16
        },
        1689u => {
            Opcode.MVE_VSHR_imms32
        },
        1690u => {
            Opcode.MVE_VSHR_imms8
        },
        1691u => {
            Opcode.MVE_VSHR_immu16
        },
        1692u => {
            Opcode.MVE_VSHR_immu32
        },
        1693u => {
            Opcode.MVE_VSHR_immu8
        },
        1694u => {
            Opcode.MVE_VSLIimm16
        },
        1695u => {
            Opcode.MVE_VSLIimm32
        },
        1696u => {
            Opcode.MVE_VSLIimm8
        },
        1697u => {
            Opcode.MVE_VSRIimm16
        },
        1698u => {
            Opcode.MVE_VSRIimm32
        },
        1699u => {
            Opcode.MVE_VSRIimm8
        },
        1700u => {
            Opcode.MVE_VST20_16
        },
        1701u => {
            Opcode.MVE_VST20_16_wb
        },
        1702u => {
            Opcode.MVE_VST20_32
        },
        1703u => {
            Opcode.MVE_VST20_32_wb
        },
        1704u => {
            Opcode.MVE_VST20_8
        },
        1705u => {
            Opcode.MVE_VST20_8_wb
        },
        1706u => {
            Opcode.MVE_VST21_16
        },
        1707u => {
            Opcode.MVE_VST21_16_wb
        },
        1708u => {
            Opcode.MVE_VST21_32
        },
        1709u => {
            Opcode.MVE_VST21_32_wb
        },
        1710u => {
            Opcode.MVE_VST21_8
        },
        1711u => {
            Opcode.MVE_VST21_8_wb
        },
        1712u => {
            Opcode.MVE_VST40_16
        },
        1713u => {
            Opcode.MVE_VST40_16_wb
        },
        1714u => {
            Opcode.MVE_VST40_32
        },
        1715u => {
            Opcode.MVE_VST40_32_wb
        },
        1716u => {
            Opcode.MVE_VST40_8
        },
        1717u => {
            Opcode.MVE_VST40_8_wb
        },
        1718u => {
            Opcode.MVE_VST41_16
        },
        1719u => {
            Opcode.MVE_VST41_16_wb
        },
        1720u => {
            Opcode.MVE_VST41_32
        },
        1721u => {
            Opcode.MVE_VST41_32_wb
        },
        1722u => {
            Opcode.MVE_VST41_8
        },
        1723u => {
            Opcode.MVE_VST41_8_wb
        },
        1724u => {
            Opcode.MVE_VST42_16
        },
        1725u => {
            Opcode.MVE_VST42_16_wb
        },
        1726u => {
            Opcode.MVE_VST42_32
        },
        1727u => {
            Opcode.MVE_VST42_32_wb
        },
        1728u => {
            Opcode.MVE_VST42_8
        },
        1729u => {
            Opcode.MVE_VST42_8_wb
        },
        1730u => {
            Opcode.MVE_VST43_16
        },
        1731u => {
            Opcode.MVE_VST43_16_wb
        },
        1732u => {
            Opcode.MVE_VST43_32
        },
        1733u => {
            Opcode.MVE_VST43_32_wb
        },
        1734u => {
            Opcode.MVE_VST43_8
        },
        1735u => {
            Opcode.MVE_VST43_8_wb
        },
        1736u => {
            Opcode.MVE_VSTRB16
        },
        1737u => {
            Opcode.MVE_VSTRB16_post
        },
        1738u => {
            Opcode.MVE_VSTRB16_pre
        },
        1739u => {
            Opcode.MVE_VSTRB16_rq
        },
        1740u => {
            Opcode.MVE_VSTRB32
        },
        1741u => {
            Opcode.MVE_VSTRB32_post
        },
        1742u => {
            Opcode.MVE_VSTRB32_pre
        },
        1743u => {
            Opcode.MVE_VSTRB32_rq
        },
        1744u => {
            Opcode.MVE_VSTRB8_rq
        },
        1745u => {
            Opcode.MVE_VSTRBU8
        },
        1746u => {
            Opcode.MVE_VSTRBU8_post
        },
        1747u => {
            Opcode.MVE_VSTRBU8_pre
        },
        1748u => {
            Opcode.MVE_VSTRD64_qi
        },
        1749u => {
            Opcode.MVE_VSTRD64_qi_pre
        },
        1750u => {
            Opcode.MVE_VSTRD64_rq
        },
        1751u => {
            Opcode.MVE_VSTRD64_rq_u
        },
        1752u => {
            Opcode.MVE_VSTRH16_rq
        },
        1753u => {
            Opcode.MVE_VSTRH16_rq_u
        },
        1754u => {
            Opcode.MVE_VSTRH32
        },
        1755u => {
            Opcode.MVE_VSTRH32_post
        },
        1756u => {
            Opcode.MVE_VSTRH32_pre
        },
        1757u => {
            Opcode.MVE_VSTRH32_rq
        },
        1758u => {
            Opcode.MVE_VSTRH32_rq_u
        },
        1759u => {
            Opcode.MVE_VSTRHU16
        },
        1760u => {
            Opcode.MVE_VSTRHU16_post
        },
        1761u => {
            Opcode.MVE_VSTRHU16_pre
        },
        1762u => {
            Opcode.MVE_VSTRW32_qi
        },
        1763u => {
            Opcode.MVE_VSTRW32_qi_pre
        },
        1764u => {
            Opcode.MVE_VSTRW32_rq
        },
        1765u => {
            Opcode.MVE_VSTRW32_rq_u
        },
        1766u => {
            Opcode.MVE_VSTRWU32
        },
        1767u => {
            Opcode.MVE_VSTRWU32_post
        },
        1768u => {
            Opcode.MVE_VSTRWU32_pre
        },
        1769u => {
            Opcode.MVE_VSUB_qr_f16
        },
        1770u => {
            Opcode.MVE_VSUB_qr_f32
        },
        1771u => {
            Opcode.MVE_VSUB_qr_i16
        },
        1772u => {
            Opcode.MVE_VSUB_qr_i32
        },
        1773u => {
            Opcode.MVE_VSUB_qr_i8
        },
        1774u => {
            Opcode.MVE_VSUBf16
        },
        1775u => {
            Opcode.MVE_VSUBf32
        },
        1776u => {
            Opcode.MVE_VSUBi16
        },
        1777u => {
            Opcode.MVE_VSUBi32
        },
        1778u => {
            Opcode.MVE_VSUBi8
        },
        1779u => {
            Opcode.MVE_WLSTP_16
        },
        1780u => {
            Opcode.MVE_WLSTP_32
        },
        1781u => {
            Opcode.MVE_WLSTP_64
        },
        1782u => {
            Opcode.MVE_WLSTP_8
        },
        1783u => {
            Opcode.MVNi
        },
        1784u => {
            Opcode.MVNr
        },
        1785u => {
            Opcode.MVNsi
        },
        1786u => {
            Opcode.MVNsr
        },
        1787u => {
            Opcode.NEON_VMAXNMNDf
        },
        1788u => {
            Opcode.NEON_VMAXNMNDh
        },
        1789u => {
            Opcode.NEON_VMAXNMNQf
        },
        1790u => {
            Opcode.NEON_VMAXNMNQh
        },
        1791u => {
            Opcode.NEON_VMINNMNDf
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page14(value:USize):Opcode {
    match value do {
        1792u => {
            Opcode.NEON_VMINNMNDh
        },
        1793u => {
            Opcode.NEON_VMINNMNQf
        },
        1794u => {
            Opcode.NEON_VMINNMNQh
        },
        1795u => {
            Opcode.ORRri
        },
        1796u => {
            Opcode.ORRrr
        },
        1797u => {
            Opcode.ORRrsi
        },
        1798u => {
            Opcode.ORRrsr
        },
        1799u => {
            Opcode.PKHBT
        },
        1800u => {
            Opcode.PKHTB
        },
        1801u => {
            Opcode.PLDWi12
        },
        1802u => {
            Opcode.PLDWrs
        },
        1803u => {
            Opcode.PLDi12
        },
        1804u => {
            Opcode.PLDrs
        },
        1805u => {
            Opcode.PLIi12
        },
        1806u => {
            Opcode.PLIrs
        },
        1807u => {
            Opcode.QADD
        },
        1808u => {
            Opcode.QADD16
        },
        1809u => {
            Opcode.QADD8
        },
        1810u => {
            Opcode.QASX
        },
        1811u => {
            Opcode.QDADD
        },
        1812u => {
            Opcode.QDSUB
        },
        1813u => {
            Opcode.QSAX
        },
        1814u => {
            Opcode.QSUB
        },
        1815u => {
            Opcode.QSUB16
        },
        1816u => {
            Opcode.QSUB8
        },
        1817u => {
            Opcode.RBIT
        },
        1818u => {
            Opcode.REV
        },
        1819u => {
            Opcode.REV16
        },
        1820u => {
            Opcode.REVSH
        },
        1821u => {
            Opcode.RFEDA
        },
        1822u => {
            Opcode.RFEDA_UPD
        },
        1823u => {
            Opcode.RFEDB
        },
        1824u => {
            Opcode.RFEDB_UPD
        },
        1825u => {
            Opcode.RFEIA
        },
        1826u => {
            Opcode.RFEIA_UPD
        },
        1827u => {
            Opcode.RFEIB
        },
        1828u => {
            Opcode.RFEIB_UPD
        },
        1829u => {
            Opcode.RSBri
        },
        1830u => {
            Opcode.RSBrr
        },
        1831u => {
            Opcode.RSBrsi
        },
        1832u => {
            Opcode.RSBrsr
        },
        1833u => {
            Opcode.RSCri
        },
        1834u => {
            Opcode.RSCrr
        },
        1835u => {
            Opcode.RSCrsi
        },
        1836u => {
            Opcode.RSCrsr
        },
        1837u => {
            Opcode.SADD16
        },
        1838u => {
            Opcode.SADD8
        },
        1839u => {
            Opcode.SASX
        },
        1840u => {
            Opcode.SB
        },
        1841u => {
            Opcode.SBCri
        },
        1842u => {
            Opcode.SBCrr
        },
        1843u => {
            Opcode.SBCrsi
        },
        1844u => {
            Opcode.SBCrsr
        },
        1845u => {
            Opcode.SBFX
        },
        1846u => {
            Opcode.SDIV
        },
        1847u => {
            Opcode.SEL
        },
        1848u => {
            Opcode.SETEND
        },
        1849u => {
            Opcode.SETPAN
        },
        1850u => {
            Opcode.SHA1C
        },
        1851u => {
            Opcode.SHA1H
        },
        1852u => {
            Opcode.SHA1M
        },
        1853u => {
            Opcode.SHA1P
        },
        1854u => {
            Opcode.SHA1SU0
        },
        1855u => {
            Opcode.SHA1SU1
        },
        1856u => {
            Opcode.SHA256H
        },
        1857u => {
            Opcode.SHA256H2
        },
        1858u => {
            Opcode.SHA256SU0
        },
        1859u => {
            Opcode.SHA256SU1
        },
        1860u => {
            Opcode.SHADD16
        },
        1861u => {
            Opcode.SHADD8
        },
        1862u => {
            Opcode.SHASX
        },
        1863u => {
            Opcode.SHSAX
        },
        1864u => {
            Opcode.SHSUB16
        },
        1865u => {
            Opcode.SHSUB8
        },
        1866u => {
            Opcode.SMC
        },
        1867u => {
            Opcode.SMLABB
        },
        1868u => {
            Opcode.SMLABT
        },
        1869u => {
            Opcode.SMLAD
        },
        1870u => {
            Opcode.SMLADX
        },
        1871u => {
            Opcode.SMLAL
        },
        1872u => {
            Opcode.SMLALBB
        },
        1873u => {
            Opcode.SMLALBT
        },
        1874u => {
            Opcode.SMLALD
        },
        1875u => {
            Opcode.SMLALDX
        },
        1876u => {
            Opcode.SMLALTB
        },
        1877u => {
            Opcode.SMLALTT
        },
        1878u => {
            Opcode.SMLATB
        },
        1879u => {
            Opcode.SMLATT
        },
        1880u => {
            Opcode.SMLAWB
        },
        1881u => {
            Opcode.SMLAWT
        },
        1882u => {
            Opcode.SMLSD
        },
        1883u => {
            Opcode.SMLSDX
        },
        1884u => {
            Opcode.SMLSLD
        },
        1885u => {
            Opcode.SMLSLDX
        },
        1886u => {
            Opcode.SMMLA
        },
        1887u => {
            Opcode.SMMLAR
        },
        1888u => {
            Opcode.SMMLS
        },
        1889u => {
            Opcode.SMMLSR
        },
        1890u => {
            Opcode.SMMUL
        },
        1891u => {
            Opcode.SMMULR
        },
        1892u => {
            Opcode.SMUAD
        },
        1893u => {
            Opcode.SMUADX
        },
        1894u => {
            Opcode.SMULBB
        },
        1895u => {
            Opcode.SMULBT
        },
        1896u => {
            Opcode.SMULL
        },
        1897u => {
            Opcode.SMULTB
        },
        1898u => {
            Opcode.SMULTT
        },
        1899u => {
            Opcode.SMULWB
        },
        1900u => {
            Opcode.SMULWT
        },
        1901u => {
            Opcode.SMUSD
        },
        1902u => {
            Opcode.SMUSDX
        },
        1903u => {
            Opcode.SRSDA
        },
        1904u => {
            Opcode.SRSDA_UPD
        },
        1905u => {
            Opcode.SRSDB
        },
        1906u => {
            Opcode.SRSDB_UPD
        },
        1907u => {
            Opcode.SRSIA
        },
        1908u => {
            Opcode.SRSIA_UPD
        },
        1909u => {
            Opcode.SRSIB
        },
        1910u => {
            Opcode.SRSIB_UPD
        },
        1911u => {
            Opcode.SSAT
        },
        1912u => {
            Opcode.SSAT16
        },
        1913u => {
            Opcode.SSAX
        },
        1914u => {
            Opcode.SSUB16
        },
        1915u => {
            Opcode.SSUB8
        },
        1916u => {
            Opcode.STC2L_OFFSET
        },
        1917u => {
            Opcode.STC2L_OPTION
        },
        1918u => {
            Opcode.STC2L_POST
        },
        1919u => {
            Opcode.STC2L_PRE
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page15(value:USize):Opcode {
    match value do {
        1920u => {
            Opcode.STC2_OFFSET
        },
        1921u => {
            Opcode.STC2_OPTION
        },
        1922u => {
            Opcode.STC2_POST
        },
        1923u => {
            Opcode.STC2_PRE
        },
        1924u => {
            Opcode.STCL_OFFSET
        },
        1925u => {
            Opcode.STCL_OPTION
        },
        1926u => {
            Opcode.STCL_POST
        },
        1927u => {
            Opcode.STCL_PRE
        },
        1928u => {
            Opcode.STC_OFFSET
        },
        1929u => {
            Opcode.STC_OPTION
        },
        1930u => {
            Opcode.STC_POST
        },
        1931u => {
            Opcode.STC_PRE
        },
        1932u => {
            Opcode.STL
        },
        1933u => {
            Opcode.STLB
        },
        1934u => {
            Opcode.STLEX
        },
        1935u => {
            Opcode.STLEXB
        },
        1936u => {
            Opcode.STLEXD
        },
        1937u => {
            Opcode.STLEXH
        },
        1938u => {
            Opcode.STLH
        },
        1939u => {
            Opcode.STMDA
        },
        1940u => {
            Opcode.STMDA_UPD
        },
        1941u => {
            Opcode.STMDB
        },
        1942u => {
            Opcode.STMDB_UPD
        },
        1943u => {
            Opcode.STMIA
        },
        1944u => {
            Opcode.STMIA_UPD
        },
        1945u => {
            Opcode.STMIB
        },
        1946u => {
            Opcode.STMIB_UPD
        },
        1947u => {
            Opcode.STRBT_POST_IMM
        },
        1948u => {
            Opcode.STRBT_POST_REG
        },
        1949u => {
            Opcode.STRB_POST_IMM
        },
        1950u => {
            Opcode.STRB_POST_REG
        },
        1951u => {
            Opcode.STRB_PRE_IMM
        },
        1952u => {
            Opcode.STRB_PRE_REG
        },
        1953u => {
            Opcode.STRBi12
        },
        1954u => {
            Opcode.STRBrs
        },
        1955u => {
            Opcode.STRD
        },
        1956u => {
            Opcode.STRD_POST
        },
        1957u => {
            Opcode.STRD_PRE
        },
        1958u => {
            Opcode.STREX
        },
        1959u => {
            Opcode.STREXB
        },
        1960u => {
            Opcode.STREXD
        },
        1961u => {
            Opcode.STREXH
        },
        1962u => {
            Opcode.STRH
        },
        1963u => {
            Opcode.STRHTi
        },
        1964u => {
            Opcode.STRHTr
        },
        1965u => {
            Opcode.STRH_POST
        },
        1966u => {
            Opcode.STRH_PRE
        },
        1967u => {
            Opcode.STRT_POST_IMM
        },
        1968u => {
            Opcode.STRT_POST_REG
        },
        1969u => {
            Opcode.STR_POST_IMM
        },
        1970u => {
            Opcode.STR_POST_REG
        },
        1971u => {
            Opcode.STR_PRE_IMM
        },
        1972u => {
            Opcode.STR_PRE_REG
        },
        1973u => {
            Opcode.STRi12
        },
        1974u => {
            Opcode.STRrs
        },
        1975u => {
            Opcode.SUBri
        },
        1976u => {
            Opcode.SUBrr
        },
        1977u => {
            Opcode.SUBrsi
        },
        1978u => {
            Opcode.SUBrsr
        },
        1979u => {
            Opcode.SVC
        },
        1980u => {
            Opcode.SWP
        },
        1981u => {
            Opcode.SWPB
        },
        1982u => {
            Opcode.SXTAB
        },
        1983u => {
            Opcode.SXTAB16
        },
        1984u => {
            Opcode.SXTAH
        },
        1985u => {
            Opcode.SXTB
        },
        1986u => {
            Opcode.SXTB16
        },
        1987u => {
            Opcode.SXTH
        },
        1988u => {
            Opcode.TEQri
        },
        1989u => {
            Opcode.TEQrr
        },
        1990u => {
            Opcode.TEQrsi
        },
        1991u => {
            Opcode.TEQrsr
        },
        1992u => {
            Opcode.TRAP
        },
        1993u => {
            Opcode.TRAPNaCl
        },
        1994u => {
            Opcode.TSB
        },
        1995u => {
            Opcode.TSTri
        },
        1996u => {
            Opcode.TSTrr
        },
        1997u => {
            Opcode.TSTrsi
        },
        1998u => {
            Opcode.TSTrsr
        },
        1999u => {
            Opcode.UADD16
        },
        2000u => {
            Opcode.UADD8
        },
        2001u => {
            Opcode.UASX
        },
        2002u => {
            Opcode.UBFX
        },
        2003u => {
            Opcode.UDF
        },
        2004u => {
            Opcode.UDIV
        },
        2005u => {
            Opcode.UHADD16
        },
        2006u => {
            Opcode.UHADD8
        },
        2007u => {
            Opcode.UHASX
        },
        2008u => {
            Opcode.UHSAX
        },
        2009u => {
            Opcode.UHSUB16
        },
        2010u => {
            Opcode.UHSUB8
        },
        2011u => {
            Opcode.UMAAL
        },
        2012u => {
            Opcode.UMLAL
        },
        2013u => {
            Opcode.UMULL
        },
        2014u => {
            Opcode.UQADD16
        },
        2015u => {
            Opcode.UQADD8
        },
        2016u => {
            Opcode.UQASX
        },
        2017u => {
            Opcode.UQSAX
        },
        2018u => {
            Opcode.UQSUB16
        },
        2019u => {
            Opcode.UQSUB8
        },
        2020u => {
            Opcode.USAD8
        },
        2021u => {
            Opcode.USADA8
        },
        2022u => {
            Opcode.USAT
        },
        2023u => {
            Opcode.USAT16
        },
        2024u => {
            Opcode.USAX
        },
        2025u => {
            Opcode.USUB16
        },
        2026u => {
            Opcode.USUB8
        },
        2027u => {
            Opcode.UXTAB
        },
        2028u => {
            Opcode.UXTAB16
        },
        2029u => {
            Opcode.UXTAH
        },
        2030u => {
            Opcode.UXTB
        },
        2031u => {
            Opcode.UXTB16
        },
        2032u => {
            Opcode.UXTH
        },
        2033u => {
            Opcode.VABALsv2i64
        },
        2034u => {
            Opcode.VABALsv4i32
        },
        2035u => {
            Opcode.VABALsv8i16
        },
        2036u => {
            Opcode.VABALuv2i64
        },
        2037u => {
            Opcode.VABALuv4i32
        },
        2038u => {
            Opcode.VABALuv8i16
        },
        2039u => {
            Opcode.VABAsv16i8
        },
        2040u => {
            Opcode.VABAsv2i32
        },
        2041u => {
            Opcode.VABAsv4i16
        },
        2042u => {
            Opcode.VABAsv4i32
        },
        2043u => {
            Opcode.VABAsv8i16
        },
        2044u => {
            Opcode.VABAsv8i8
        },
        2045u => {
            Opcode.VABAuv16i8
        },
        2046u => {
            Opcode.VABAuv2i32
        },
        2047u => {
            Opcode.VABAuv4i16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page16(value:USize):Opcode {
    match value do {
        2048u => {
            Opcode.VABAuv4i32
        },
        2049u => {
            Opcode.VABAuv8i16
        },
        2050u => {
            Opcode.VABAuv8i8
        },
        2051u => {
            Opcode.VABDLsv2i64
        },
        2052u => {
            Opcode.VABDLsv4i32
        },
        2053u => {
            Opcode.VABDLsv8i16
        },
        2054u => {
            Opcode.VABDLuv2i64
        },
        2055u => {
            Opcode.VABDLuv4i32
        },
        2056u => {
            Opcode.VABDLuv8i16
        },
        2057u => {
            Opcode.VABDfd
        },
        2058u => {
            Opcode.VABDfq
        },
        2059u => {
            Opcode.VABDhd
        },
        2060u => {
            Opcode.VABDhq
        },
        2061u => {
            Opcode.VABDsv16i8
        },
        2062u => {
            Opcode.VABDsv2i32
        },
        2063u => {
            Opcode.VABDsv4i16
        },
        2064u => {
            Opcode.VABDsv4i32
        },
        2065u => {
            Opcode.VABDsv8i16
        },
        2066u => {
            Opcode.VABDsv8i8
        },
        2067u => {
            Opcode.VABDuv16i8
        },
        2068u => {
            Opcode.VABDuv2i32
        },
        2069u => {
            Opcode.VABDuv4i16
        },
        2070u => {
            Opcode.VABDuv4i32
        },
        2071u => {
            Opcode.VABDuv8i16
        },
        2072u => {
            Opcode.VABDuv8i8
        },
        2073u => {
            Opcode.VABSD
        },
        2074u => {
            Opcode.VABSH
        },
        2075u => {
            Opcode.VABSS
        },
        2076u => {
            Opcode.VABSfd
        },
        2077u => {
            Opcode.VABSfq
        },
        2078u => {
            Opcode.VABShd
        },
        2079u => {
            Opcode.VABShq
        },
        2080u => {
            Opcode.VABSv16i8
        },
        2081u => {
            Opcode.VABSv2i32
        },
        2082u => {
            Opcode.VABSv4i16
        },
        2083u => {
            Opcode.VABSv4i32
        },
        2084u => {
            Opcode.VABSv8i16
        },
        2085u => {
            Opcode.VABSv8i8
        },
        2086u => {
            Opcode.VACGEfd
        },
        2087u => {
            Opcode.VACGEfq
        },
        2088u => {
            Opcode.VACGEhd
        },
        2089u => {
            Opcode.VACGEhq
        },
        2090u => {
            Opcode.VACGTfd
        },
        2091u => {
            Opcode.VACGTfq
        },
        2092u => {
            Opcode.VACGThd
        },
        2093u => {
            Opcode.VACGThq
        },
        2094u => {
            Opcode.VADDD
        },
        2095u => {
            Opcode.VADDH
        },
        2096u => {
            Opcode.VADDHNv2i32
        },
        2097u => {
            Opcode.VADDHNv4i16
        },
        2098u => {
            Opcode.VADDHNv8i8
        },
        2099u => {
            Opcode.VADDLsv2i64
        },
        2100u => {
            Opcode.VADDLsv4i32
        },
        2101u => {
            Opcode.VADDLsv8i16
        },
        2102u => {
            Opcode.VADDLuv2i64
        },
        2103u => {
            Opcode.VADDLuv4i32
        },
        2104u => {
            Opcode.VADDLuv8i16
        },
        2105u => {
            Opcode.VADDS
        },
        2106u => {
            Opcode.VADDWsv2i64
        },
        2107u => {
            Opcode.VADDWsv4i32
        },
        2108u => {
            Opcode.VADDWsv8i16
        },
        2109u => {
            Opcode.VADDWuv2i64
        },
        2110u => {
            Opcode.VADDWuv4i32
        },
        2111u => {
            Opcode.VADDWuv8i16
        },
        2112u => {
            Opcode.VADDfd
        },
        2113u => {
            Opcode.VADDfq
        },
        2114u => {
            Opcode.VADDhd
        },
        2115u => {
            Opcode.VADDhq
        },
        2116u => {
            Opcode.VADDv16i8
        },
        2117u => {
            Opcode.VADDv1i64
        },
        2118u => {
            Opcode.VADDv2i32
        },
        2119u => {
            Opcode.VADDv2i64
        },
        2120u => {
            Opcode.VADDv4i16
        },
        2121u => {
            Opcode.VADDv4i32
        },
        2122u => {
            Opcode.VADDv8i16
        },
        2123u => {
            Opcode.VADDv8i8
        },
        2124u => {
            Opcode.VANDd
        },
        2125u => {
            Opcode.VANDq
        },
        2126u => {
            Opcode.VBF16MALBQ
        },
        2127u => {
            Opcode.VBF16MALBQI
        },
        2128u => {
            Opcode.VBF16MALTQ
        },
        2129u => {
            Opcode.VBF16MALTQI
        },
        2130u => {
            Opcode.VBICd
        },
        2131u => {
            Opcode.VBICiv2i32
        },
        2132u => {
            Opcode.VBICiv4i16
        },
        2133u => {
            Opcode.VBICiv4i32
        },
        2134u => {
            Opcode.VBICiv8i16
        },
        2135u => {
            Opcode.VBICq
        },
        2136u => {
            Opcode.VBIFd
        },
        2137u => {
            Opcode.VBIFq
        },
        2138u => {
            Opcode.VBITd
        },
        2139u => {
            Opcode.VBITq
        },
        2140u => {
            Opcode.VBSLd
        },
        2141u => {
            Opcode.VBSLq
        },
        2142u => {
            Opcode.VBSPd
        },
        2143u => {
            Opcode.VBSPq
        },
        2144u => {
            Opcode.VCADDv2f32
        },
        2145u => {
            Opcode.VCADDv4f16
        },
        2146u => {
            Opcode.VCADDv4f32
        },
        2147u => {
            Opcode.VCADDv8f16
        },
        2148u => {
            Opcode.VCEQfd
        },
        2149u => {
            Opcode.VCEQfq
        },
        2150u => {
            Opcode.VCEQhd
        },
        2151u => {
            Opcode.VCEQhq
        },
        2152u => {
            Opcode.VCEQv16i8
        },
        2153u => {
            Opcode.VCEQv2i32
        },
        2154u => {
            Opcode.VCEQv4i16
        },
        2155u => {
            Opcode.VCEQv4i32
        },
        2156u => {
            Opcode.VCEQv8i16
        },
        2157u => {
            Opcode.VCEQv8i8
        },
        2158u => {
            Opcode.VCEQzv16i8
        },
        2159u => {
            Opcode.VCEQzv2f32
        },
        2160u => {
            Opcode.VCEQzv2i32
        },
        2161u => {
            Opcode.VCEQzv4f16
        },
        2162u => {
            Opcode.VCEQzv4f32
        },
        2163u => {
            Opcode.VCEQzv4i16
        },
        2164u => {
            Opcode.VCEQzv4i32
        },
        2165u => {
            Opcode.VCEQzv8f16
        },
        2166u => {
            Opcode.VCEQzv8i16
        },
        2167u => {
            Opcode.VCEQzv8i8
        },
        2168u => {
            Opcode.VCGEfd
        },
        2169u => {
            Opcode.VCGEfq
        },
        2170u => {
            Opcode.VCGEhd
        },
        2171u => {
            Opcode.VCGEhq
        },
        2172u => {
            Opcode.VCGEsv16i8
        },
        2173u => {
            Opcode.VCGEsv2i32
        },
        2174u => {
            Opcode.VCGEsv4i16
        },
        2175u => {
            Opcode.VCGEsv4i32
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page17(value:USize):Opcode {
    match value do {
        2176u => {
            Opcode.VCGEsv8i16
        },
        2177u => {
            Opcode.VCGEsv8i8
        },
        2178u => {
            Opcode.VCGEuv16i8
        },
        2179u => {
            Opcode.VCGEuv2i32
        },
        2180u => {
            Opcode.VCGEuv4i16
        },
        2181u => {
            Opcode.VCGEuv4i32
        },
        2182u => {
            Opcode.VCGEuv8i16
        },
        2183u => {
            Opcode.VCGEuv8i8
        },
        2184u => {
            Opcode.VCGEzv16i8
        },
        2185u => {
            Opcode.VCGEzv2f32
        },
        2186u => {
            Opcode.VCGEzv2i32
        },
        2187u => {
            Opcode.VCGEzv4f16
        },
        2188u => {
            Opcode.VCGEzv4f32
        },
        2189u => {
            Opcode.VCGEzv4i16
        },
        2190u => {
            Opcode.VCGEzv4i32
        },
        2191u => {
            Opcode.VCGEzv8f16
        },
        2192u => {
            Opcode.VCGEzv8i16
        },
        2193u => {
            Opcode.VCGEzv8i8
        },
        2194u => {
            Opcode.VCGTfd
        },
        2195u => {
            Opcode.VCGTfq
        },
        2196u => {
            Opcode.VCGThd
        },
        2197u => {
            Opcode.VCGThq
        },
        2198u => {
            Opcode.VCGTsv16i8
        },
        2199u => {
            Opcode.VCGTsv2i32
        },
        2200u => {
            Opcode.VCGTsv4i16
        },
        2201u => {
            Opcode.VCGTsv4i32
        },
        2202u => {
            Opcode.VCGTsv8i16
        },
        2203u => {
            Opcode.VCGTsv8i8
        },
        2204u => {
            Opcode.VCGTuv16i8
        },
        2205u => {
            Opcode.VCGTuv2i32
        },
        2206u => {
            Opcode.VCGTuv4i16
        },
        2207u => {
            Opcode.VCGTuv4i32
        },
        2208u => {
            Opcode.VCGTuv8i16
        },
        2209u => {
            Opcode.VCGTuv8i8
        },
        2210u => {
            Opcode.VCGTzv16i8
        },
        2211u => {
            Opcode.VCGTzv2f32
        },
        2212u => {
            Opcode.VCGTzv2i32
        },
        2213u => {
            Opcode.VCGTzv4f16
        },
        2214u => {
            Opcode.VCGTzv4f32
        },
        2215u => {
            Opcode.VCGTzv4i16
        },
        2216u => {
            Opcode.VCGTzv4i32
        },
        2217u => {
            Opcode.VCGTzv8f16
        },
        2218u => {
            Opcode.VCGTzv8i16
        },
        2219u => {
            Opcode.VCGTzv8i8
        },
        2220u => {
            Opcode.VCLEzv16i8
        },
        2221u => {
            Opcode.VCLEzv2f32
        },
        2222u => {
            Opcode.VCLEzv2i32
        },
        2223u => {
            Opcode.VCLEzv4f16
        },
        2224u => {
            Opcode.VCLEzv4f32
        },
        2225u => {
            Opcode.VCLEzv4i16
        },
        2226u => {
            Opcode.VCLEzv4i32
        },
        2227u => {
            Opcode.VCLEzv8f16
        },
        2228u => {
            Opcode.VCLEzv8i16
        },
        2229u => {
            Opcode.VCLEzv8i8
        },
        2230u => {
            Opcode.VCLSv16i8
        },
        2231u => {
            Opcode.VCLSv2i32
        },
        2232u => {
            Opcode.VCLSv4i16
        },
        2233u => {
            Opcode.VCLSv4i32
        },
        2234u => {
            Opcode.VCLSv8i16
        },
        2235u => {
            Opcode.VCLSv8i8
        },
        2236u => {
            Opcode.VCLTzv16i8
        },
        2237u => {
            Opcode.VCLTzv2f32
        },
        2238u => {
            Opcode.VCLTzv2i32
        },
        2239u => {
            Opcode.VCLTzv4f16
        },
        2240u => {
            Opcode.VCLTzv4f32
        },
        2241u => {
            Opcode.VCLTzv4i16
        },
        2242u => {
            Opcode.VCLTzv4i32
        },
        2243u => {
            Opcode.VCLTzv8f16
        },
        2244u => {
            Opcode.VCLTzv8i16
        },
        2245u => {
            Opcode.VCLTzv8i8
        },
        2246u => {
            Opcode.VCLZv16i8
        },
        2247u => {
            Opcode.VCLZv2i32
        },
        2248u => {
            Opcode.VCLZv4i16
        },
        2249u => {
            Opcode.VCLZv4i32
        },
        2250u => {
            Opcode.VCLZv8i16
        },
        2251u => {
            Opcode.VCLZv8i8
        },
        2252u => {
            Opcode.VCMLAv2f32
        },
        2253u => {
            Opcode.VCMLAv2f32_indexed
        },
        2254u => {
            Opcode.VCMLAv4f16
        },
        2255u => {
            Opcode.VCMLAv4f16_indexed
        },
        2256u => {
            Opcode.VCMLAv4f32
        },
        2257u => {
            Opcode.VCMLAv4f32_indexed
        },
        2258u => {
            Opcode.VCMLAv8f16
        },
        2259u => {
            Opcode.VCMLAv8f16_indexed
        },
        2260u => {
            Opcode.VCMPD
        },
        2261u => {
            Opcode.VCMPED
        },
        2262u => {
            Opcode.VCMPEH
        },
        2263u => {
            Opcode.VCMPES
        },
        2264u => {
            Opcode.VCMPEZD
        },
        2265u => {
            Opcode.VCMPEZH
        },
        2266u => {
            Opcode.VCMPEZS
        },
        2267u => {
            Opcode.VCMPH
        },
        2268u => {
            Opcode.VCMPS
        },
        2269u => {
            Opcode.VCMPZD
        },
        2270u => {
            Opcode.VCMPZH
        },
        2271u => {
            Opcode.VCMPZS
        },
        2272u => {
            Opcode.VCNTd
        },
        2273u => {
            Opcode.VCNTq
        },
        2274u => {
            Opcode.VCVTANSDf
        },
        2275u => {
            Opcode.VCVTANSDh
        },
        2276u => {
            Opcode.VCVTANSQf
        },
        2277u => {
            Opcode.VCVTANSQh
        },
        2278u => {
            Opcode.VCVTANUDf
        },
        2279u => {
            Opcode.VCVTANUDh
        },
        2280u => {
            Opcode.VCVTANUQf
        },
        2281u => {
            Opcode.VCVTANUQh
        },
        2282u => {
            Opcode.VCVTASD
        },
        2283u => {
            Opcode.VCVTASH
        },
        2284u => {
            Opcode.VCVTASS
        },
        2285u => {
            Opcode.VCVTAUD
        },
        2286u => {
            Opcode.VCVTAUH
        },
        2287u => {
            Opcode.VCVTAUS
        },
        2288u => {
            Opcode.VCVTBDH
        },
        2289u => {
            Opcode.VCVTBHD
        },
        2290u => {
            Opcode.VCVTBHS
        },
        2291u => {
            Opcode.VCVTBSH
        },
        2292u => {
            Opcode.VCVTDS
        },
        2293u => {
            Opcode.VCVTMNSDf
        },
        2294u => {
            Opcode.VCVTMNSDh
        },
        2295u => {
            Opcode.VCVTMNSQf
        },
        2296u => {
            Opcode.VCVTMNSQh
        },
        2297u => {
            Opcode.VCVTMNUDf
        },
        2298u => {
            Opcode.VCVTMNUDh
        },
        2299u => {
            Opcode.VCVTMNUQf
        },
        2300u => {
            Opcode.VCVTMNUQh
        },
        2301u => {
            Opcode.VCVTMSD
        },
        2302u => {
            Opcode.VCVTMSH
        },
        2303u => {
            Opcode.VCVTMSS
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page18(value:USize):Opcode {
    match value do {
        2304u => {
            Opcode.VCVTMUD
        },
        2305u => {
            Opcode.VCVTMUH
        },
        2306u => {
            Opcode.VCVTMUS
        },
        2307u => {
            Opcode.VCVTNNSDf
        },
        2308u => {
            Opcode.VCVTNNSDh
        },
        2309u => {
            Opcode.VCVTNNSQf
        },
        2310u => {
            Opcode.VCVTNNSQh
        },
        2311u => {
            Opcode.VCVTNNUDf
        },
        2312u => {
            Opcode.VCVTNNUDh
        },
        2313u => {
            Opcode.VCVTNNUQf
        },
        2314u => {
            Opcode.VCVTNNUQh
        },
        2315u => {
            Opcode.VCVTNSD
        },
        2316u => {
            Opcode.VCVTNSH
        },
        2317u => {
            Opcode.VCVTNSS
        },
        2318u => {
            Opcode.VCVTNUD
        },
        2319u => {
            Opcode.VCVTNUH
        },
        2320u => {
            Opcode.VCVTNUS
        },
        2321u => {
            Opcode.VCVTPNSDf
        },
        2322u => {
            Opcode.VCVTPNSDh
        },
        2323u => {
            Opcode.VCVTPNSQf
        },
        2324u => {
            Opcode.VCVTPNSQh
        },
        2325u => {
            Opcode.VCVTPNUDf
        },
        2326u => {
            Opcode.VCVTPNUDh
        },
        2327u => {
            Opcode.VCVTPNUQf
        },
        2328u => {
            Opcode.VCVTPNUQh
        },
        2329u => {
            Opcode.VCVTPSD
        },
        2330u => {
            Opcode.VCVTPSH
        },
        2331u => {
            Opcode.VCVTPSS
        },
        2332u => {
            Opcode.VCVTPUD
        },
        2333u => {
            Opcode.VCVTPUH
        },
        2334u => {
            Opcode.VCVTPUS
        },
        2335u => {
            Opcode.VCVTSD
        },
        2336u => {
            Opcode.VCVTTDH
        },
        2337u => {
            Opcode.VCVTTHD
        },
        2338u => {
            Opcode.VCVTTHS
        },
        2339u => {
            Opcode.VCVTTSH
        },
        2340u => {
            Opcode.VCVTf2h
        },
        2341u => {
            Opcode.VCVTf2sd
        },
        2342u => {
            Opcode.VCVTf2sq
        },
        2343u => {
            Opcode.VCVTf2ud
        },
        2344u => {
            Opcode.VCVTf2uq
        },
        2345u => {
            Opcode.VCVTf2xsd
        },
        2346u => {
            Opcode.VCVTf2xsq
        },
        2347u => {
            Opcode.VCVTf2xud
        },
        2348u => {
            Opcode.VCVTf2xuq
        },
        2349u => {
            Opcode.VCVTh2f
        },
        2350u => {
            Opcode.VCVTh2sd
        },
        2351u => {
            Opcode.VCVTh2sq
        },
        2352u => {
            Opcode.VCVTh2ud
        },
        2353u => {
            Opcode.VCVTh2uq
        },
        2354u => {
            Opcode.VCVTh2xsd
        },
        2355u => {
            Opcode.VCVTh2xsq
        },
        2356u => {
            Opcode.VCVTh2xud
        },
        2357u => {
            Opcode.VCVTh2xuq
        },
        2358u => {
            Opcode.VCVTs2fd
        },
        2359u => {
            Opcode.VCVTs2fq
        },
        2360u => {
            Opcode.VCVTs2hd
        },
        2361u => {
            Opcode.VCVTs2hq
        },
        2362u => {
            Opcode.VCVTu2fd
        },
        2363u => {
            Opcode.VCVTu2fq
        },
        2364u => {
            Opcode.VCVTu2hd
        },
        2365u => {
            Opcode.VCVTu2hq
        },
        2366u => {
            Opcode.VCVTxs2fd
        },
        2367u => {
            Opcode.VCVTxs2fq
        },
        2368u => {
            Opcode.VCVTxs2hd
        },
        2369u => {
            Opcode.VCVTxs2hq
        },
        2370u => {
            Opcode.VCVTxu2fd
        },
        2371u => {
            Opcode.VCVTxu2fq
        },
        2372u => {
            Opcode.VCVTxu2hd
        },
        2373u => {
            Opcode.VCVTxu2hq
        },
        2374u => {
            Opcode.VDIVD
        },
        2375u => {
            Opcode.VDIVH
        },
        2376u => {
            Opcode.VDIVS
        },
        2377u => {
            Opcode.VDUP16d
        },
        2378u => {
            Opcode.VDUP16q
        },
        2379u => {
            Opcode.VDUP32d
        },
        2380u => {
            Opcode.VDUP32q
        },
        2381u => {
            Opcode.VDUP8d
        },
        2382u => {
            Opcode.VDUP8q
        },
        2383u => {
            Opcode.VDUPLN16d
        },
        2384u => {
            Opcode.VDUPLN16q
        },
        2385u => {
            Opcode.VDUPLN32d
        },
        2386u => {
            Opcode.VDUPLN32q
        },
        2387u => {
            Opcode.VDUPLN8d
        },
        2388u => {
            Opcode.VDUPLN8q
        },
        2389u => {
            Opcode.VEORd
        },
        2390u => {
            Opcode.VEORq
        },
        2391u => {
            Opcode.VEXTd16
        },
        2392u => {
            Opcode.VEXTd32
        },
        2393u => {
            Opcode.VEXTd8
        },
        2394u => {
            Opcode.VEXTq16
        },
        2395u => {
            Opcode.VEXTq32
        },
        2396u => {
            Opcode.VEXTq64
        },
        2397u => {
            Opcode.VEXTq8
        },
        2398u => {
            Opcode.VFMAD
        },
        2399u => {
            Opcode.VFMAH
        },
        2400u => {
            Opcode.VFMALD
        },
        2401u => {
            Opcode.VFMALDI
        },
        2402u => {
            Opcode.VFMALQ
        },
        2403u => {
            Opcode.VFMALQI
        },
        2404u => {
            Opcode.VFMAS
        },
        2405u => {
            Opcode.VFMAfd
        },
        2406u => {
            Opcode.VFMAfq
        },
        2407u => {
            Opcode.VFMAhd
        },
        2408u => {
            Opcode.VFMAhq
        },
        2409u => {
            Opcode.VFMSD
        },
        2410u => {
            Opcode.VFMSH
        },
        2411u => {
            Opcode.VFMSLD
        },
        2412u => {
            Opcode.VFMSLDI
        },
        2413u => {
            Opcode.VFMSLQ
        },
        2414u => {
            Opcode.VFMSLQI
        },
        2415u => {
            Opcode.VFMSS
        },
        2416u => {
            Opcode.VFMSfd
        },
        2417u => {
            Opcode.VFMSfq
        },
        2418u => {
            Opcode.VFMShd
        },
        2419u => {
            Opcode.VFMShq
        },
        2420u => {
            Opcode.VFNMAD
        },
        2421u => {
            Opcode.VFNMAH
        },
        2422u => {
            Opcode.VFNMAS
        },
        2423u => {
            Opcode.VFNMSD
        },
        2424u => {
            Opcode.VFNMSH
        },
        2425u => {
            Opcode.VFNMSS
        },
        2426u => {
            Opcode.VFP_VMAXNMD
        },
        2427u => {
            Opcode.VFP_VMAXNMH
        },
        2428u => {
            Opcode.VFP_VMAXNMS
        },
        2429u => {
            Opcode.VFP_VMINNMD
        },
        2430u => {
            Opcode.VFP_VMINNMH
        },
        2431u => {
            Opcode.VFP_VMINNMS
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page19(value:USize):Opcode {
    match value do {
        2432u => {
            Opcode.VGETLNi32
        },
        2433u => {
            Opcode.VGETLNs16
        },
        2434u => {
            Opcode.VGETLNs8
        },
        2435u => {
            Opcode.VGETLNu16
        },
        2436u => {
            Opcode.VGETLNu8
        },
        2437u => {
            Opcode.VHADDsv16i8
        },
        2438u => {
            Opcode.VHADDsv2i32
        },
        2439u => {
            Opcode.VHADDsv4i16
        },
        2440u => {
            Opcode.VHADDsv4i32
        },
        2441u => {
            Opcode.VHADDsv8i16
        },
        2442u => {
            Opcode.VHADDsv8i8
        },
        2443u => {
            Opcode.VHADDuv16i8
        },
        2444u => {
            Opcode.VHADDuv2i32
        },
        2445u => {
            Opcode.VHADDuv4i16
        },
        2446u => {
            Opcode.VHADDuv4i32
        },
        2447u => {
            Opcode.VHADDuv8i16
        },
        2448u => {
            Opcode.VHADDuv8i8
        },
        2449u => {
            Opcode.VHSUBsv16i8
        },
        2450u => {
            Opcode.VHSUBsv2i32
        },
        2451u => {
            Opcode.VHSUBsv4i16
        },
        2452u => {
            Opcode.VHSUBsv4i32
        },
        2453u => {
            Opcode.VHSUBsv8i16
        },
        2454u => {
            Opcode.VHSUBsv8i8
        },
        2455u => {
            Opcode.VHSUBuv16i8
        },
        2456u => {
            Opcode.VHSUBuv2i32
        },
        2457u => {
            Opcode.VHSUBuv4i16
        },
        2458u => {
            Opcode.VHSUBuv4i32
        },
        2459u => {
            Opcode.VHSUBuv8i16
        },
        2460u => {
            Opcode.VHSUBuv8i8
        },
        2461u => {
            Opcode.VINSH
        },
        2462u => {
            Opcode.VJCVT
        },
        2463u => {
            Opcode.VLD1DUPd16
        },
        2464u => {
            Opcode.VLD1DUPd16wb_fixed
        },
        2465u => {
            Opcode.VLD1DUPd16wb_register
        },
        2466u => {
            Opcode.VLD1DUPd32
        },
        2467u => {
            Opcode.VLD1DUPd32wb_fixed
        },
        2468u => {
            Opcode.VLD1DUPd32wb_register
        },
        2469u => {
            Opcode.VLD1DUPd8
        },
        2470u => {
            Opcode.VLD1DUPd8wb_fixed
        },
        2471u => {
            Opcode.VLD1DUPd8wb_register
        },
        2472u => {
            Opcode.VLD1DUPq16
        },
        2473u => {
            Opcode.VLD1DUPq16wb_fixed
        },
        2474u => {
            Opcode.VLD1DUPq16wb_register
        },
        2475u => {
            Opcode.VLD1DUPq32
        },
        2476u => {
            Opcode.VLD1DUPq32wb_fixed
        },
        2477u => {
            Opcode.VLD1DUPq32wb_register
        },
        2478u => {
            Opcode.VLD1DUPq8
        },
        2479u => {
            Opcode.VLD1DUPq8wb_fixed
        },
        2480u => {
            Opcode.VLD1DUPq8wb_register
        },
        2481u => {
            Opcode.VLD1LNd16
        },
        2482u => {
            Opcode.VLD1LNd16_UPD
        },
        2483u => {
            Opcode.VLD1LNd32
        },
        2484u => {
            Opcode.VLD1LNd32_UPD
        },
        2485u => {
            Opcode.VLD1LNd8
        },
        2486u => {
            Opcode.VLD1LNd8_UPD
        },
        2487u => {
            Opcode.VLD1LNq16Pseudo
        },
        2488u => {
            Opcode.VLD1LNq16Pseudo_UPD
        },
        2489u => {
            Opcode.VLD1LNq32Pseudo
        },
        2490u => {
            Opcode.VLD1LNq32Pseudo_UPD
        },
        2491u => {
            Opcode.VLD1LNq8Pseudo
        },
        2492u => {
            Opcode.VLD1LNq8Pseudo_UPD
        },
        2493u => {
            Opcode.VLD1d16
        },
        2494u => {
            Opcode.VLD1d16Q
        },
        2495u => {
            Opcode.VLD1d16QPseudo
        },
        2496u => {
            Opcode.VLD1d16QPseudoWB_fixed
        },
        2497u => {
            Opcode.VLD1d16QPseudoWB_register
        },
        2498u => {
            Opcode.VLD1d16Qwb_fixed
        },
        2499u => {
            Opcode.VLD1d16Qwb_register
        },
        2500u => {
            Opcode.VLD1d16T
        },
        2501u => {
            Opcode.VLD1d16TPseudo
        },
        2502u => {
            Opcode.VLD1d16TPseudoWB_fixed
        },
        2503u => {
            Opcode.VLD1d16TPseudoWB_register
        },
        2504u => {
            Opcode.VLD1d16Twb_fixed
        },
        2505u => {
            Opcode.VLD1d16Twb_register
        },
        2506u => {
            Opcode.VLD1d16wb_fixed
        },
        2507u => {
            Opcode.VLD1d16wb_register
        },
        2508u => {
            Opcode.VLD1d32
        },
        2509u => {
            Opcode.VLD1d32Q
        },
        2510u => {
            Opcode.VLD1d32QPseudo
        },
        2511u => {
            Opcode.VLD1d32QPseudoWB_fixed
        },
        2512u => {
            Opcode.VLD1d32QPseudoWB_register
        },
        2513u => {
            Opcode.VLD1d32Qwb_fixed
        },
        2514u => {
            Opcode.VLD1d32Qwb_register
        },
        2515u => {
            Opcode.VLD1d32T
        },
        2516u => {
            Opcode.VLD1d32TPseudo
        },
        2517u => {
            Opcode.VLD1d32TPseudoWB_fixed
        },
        2518u => {
            Opcode.VLD1d32TPseudoWB_register
        },
        2519u => {
            Opcode.VLD1d32Twb_fixed
        },
        2520u => {
            Opcode.VLD1d32Twb_register
        },
        2521u => {
            Opcode.VLD1d32wb_fixed
        },
        2522u => {
            Opcode.VLD1d32wb_register
        },
        2523u => {
            Opcode.VLD1d64
        },
        2524u => {
            Opcode.VLD1d64Q
        },
        2525u => {
            Opcode.VLD1d64QPseudo
        },
        2526u => {
            Opcode.VLD1d64QPseudoWB_fixed
        },
        2527u => {
            Opcode.VLD1d64QPseudoWB_register
        },
        2528u => {
            Opcode.VLD1d64Qwb_fixed
        },
        2529u => {
            Opcode.VLD1d64Qwb_register
        },
        2530u => {
            Opcode.VLD1d64T
        },
        2531u => {
            Opcode.VLD1d64TPseudo
        },
        2532u => {
            Opcode.VLD1d64TPseudoWB_fixed
        },
        2533u => {
            Opcode.VLD1d64TPseudoWB_register
        },
        2534u => {
            Opcode.VLD1d64Twb_fixed
        },
        2535u => {
            Opcode.VLD1d64Twb_register
        },
        2536u => {
            Opcode.VLD1d64wb_fixed
        },
        2537u => {
            Opcode.VLD1d64wb_register
        },
        2538u => {
            Opcode.VLD1d8
        },
        2539u => {
            Opcode.VLD1d8Q
        },
        2540u => {
            Opcode.VLD1d8QPseudo
        },
        2541u => {
            Opcode.VLD1d8QPseudoWB_fixed
        },
        2542u => {
            Opcode.VLD1d8QPseudoWB_register
        },
        2543u => {
            Opcode.VLD1d8Qwb_fixed
        },
        2544u => {
            Opcode.VLD1d8Qwb_register
        },
        2545u => {
            Opcode.VLD1d8T
        },
        2546u => {
            Opcode.VLD1d8TPseudo
        },
        2547u => {
            Opcode.VLD1d8TPseudoWB_fixed
        },
        2548u => {
            Opcode.VLD1d8TPseudoWB_register
        },
        2549u => {
            Opcode.VLD1d8Twb_fixed
        },
        2550u => {
            Opcode.VLD1d8Twb_register
        },
        2551u => {
            Opcode.VLD1d8wb_fixed
        },
        2552u => {
            Opcode.VLD1d8wb_register
        },
        2553u => {
            Opcode.VLD1q16
        },
        2554u => {
            Opcode.VLD1q16HighQPseudo
        },
        2555u => {
            Opcode.VLD1q16HighQPseudo_UPD
        },
        2556u => {
            Opcode.VLD1q16HighTPseudo
        },
        2557u => {
            Opcode.VLD1q16HighTPseudo_UPD
        },
        2558u => {
            Opcode.VLD1q16LowQPseudo_UPD
        },
        2559u => {
            Opcode.VLD1q16LowTPseudo_UPD
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page20(value:USize):Opcode {
    match value do {
        2560u => {
            Opcode.VLD1q16wb_fixed
        },
        2561u => {
            Opcode.VLD1q16wb_register
        },
        2562u => {
            Opcode.VLD1q32
        },
        2563u => {
            Opcode.VLD1q32HighQPseudo
        },
        2564u => {
            Opcode.VLD1q32HighQPseudo_UPD
        },
        2565u => {
            Opcode.VLD1q32HighTPseudo
        },
        2566u => {
            Opcode.VLD1q32HighTPseudo_UPD
        },
        2567u => {
            Opcode.VLD1q32LowQPseudo_UPD
        },
        2568u => {
            Opcode.VLD1q32LowTPseudo_UPD
        },
        2569u => {
            Opcode.VLD1q32wb_fixed
        },
        2570u => {
            Opcode.VLD1q32wb_register
        },
        2571u => {
            Opcode.VLD1q64
        },
        2572u => {
            Opcode.VLD1q64HighQPseudo
        },
        2573u => {
            Opcode.VLD1q64HighQPseudo_UPD
        },
        2574u => {
            Opcode.VLD1q64HighTPseudo
        },
        2575u => {
            Opcode.VLD1q64HighTPseudo_UPD
        },
        2576u => {
            Opcode.VLD1q64LowQPseudo_UPD
        },
        2577u => {
            Opcode.VLD1q64LowTPseudo_UPD
        },
        2578u => {
            Opcode.VLD1q64wb_fixed
        },
        2579u => {
            Opcode.VLD1q64wb_register
        },
        2580u => {
            Opcode.VLD1q8
        },
        2581u => {
            Opcode.VLD1q8HighQPseudo
        },
        2582u => {
            Opcode.VLD1q8HighQPseudo_UPD
        },
        2583u => {
            Opcode.VLD1q8HighTPseudo
        },
        2584u => {
            Opcode.VLD1q8HighTPseudo_UPD
        },
        2585u => {
            Opcode.VLD1q8LowQPseudo_UPD
        },
        2586u => {
            Opcode.VLD1q8LowTPseudo_UPD
        },
        2587u => {
            Opcode.VLD1q8wb_fixed
        },
        2588u => {
            Opcode.VLD1q8wb_register
        },
        2589u => {
            Opcode.VLD2DUPd16
        },
        2590u => {
            Opcode.VLD2DUPd16wb_fixed
        },
        2591u => {
            Opcode.VLD2DUPd16wb_register
        },
        2592u => {
            Opcode.VLD2DUPd16x2
        },
        2593u => {
            Opcode.VLD2DUPd16x2wb_fixed
        },
        2594u => {
            Opcode.VLD2DUPd16x2wb_register
        },
        2595u => {
            Opcode.VLD2DUPd32
        },
        2596u => {
            Opcode.VLD2DUPd32wb_fixed
        },
        2597u => {
            Opcode.VLD2DUPd32wb_register
        },
        2598u => {
            Opcode.VLD2DUPd32x2
        },
        2599u => {
            Opcode.VLD2DUPd32x2wb_fixed
        },
        2600u => {
            Opcode.VLD2DUPd32x2wb_register
        },
        2601u => {
            Opcode.VLD2DUPd8
        },
        2602u => {
            Opcode.VLD2DUPd8wb_fixed
        },
        2603u => {
            Opcode.VLD2DUPd8wb_register
        },
        2604u => {
            Opcode.VLD2DUPd8x2
        },
        2605u => {
            Opcode.VLD2DUPd8x2wb_fixed
        },
        2606u => {
            Opcode.VLD2DUPd8x2wb_register
        },
        2607u => {
            Opcode.VLD2DUPq16EvenPseudo
        },
        2608u => {
            Opcode.VLD2DUPq16OddPseudo
        },
        2609u => {
            Opcode.VLD2DUPq16OddPseudoWB_fixed
        },
        2610u => {
            Opcode.VLD2DUPq16OddPseudoWB_register
        },
        2611u => {
            Opcode.VLD2DUPq32EvenPseudo
        },
        2612u => {
            Opcode.VLD2DUPq32OddPseudo
        },
        2613u => {
            Opcode.VLD2DUPq32OddPseudoWB_fixed
        },
        2614u => {
            Opcode.VLD2DUPq32OddPseudoWB_register
        },
        2615u => {
            Opcode.VLD2DUPq8EvenPseudo
        },
        2616u => {
            Opcode.VLD2DUPq8OddPseudo
        },
        2617u => {
            Opcode.VLD2DUPq8OddPseudoWB_fixed
        },
        2618u => {
            Opcode.VLD2DUPq8OddPseudoWB_register
        },
        2619u => {
            Opcode.VLD2LNd16
        },
        2620u => {
            Opcode.VLD2LNd16Pseudo
        },
        2621u => {
            Opcode.VLD2LNd16Pseudo_UPD
        },
        2622u => {
            Opcode.VLD2LNd16_UPD
        },
        2623u => {
            Opcode.VLD2LNd32
        },
        2624u => {
            Opcode.VLD2LNd32Pseudo
        },
        2625u => {
            Opcode.VLD2LNd32Pseudo_UPD
        },
        2626u => {
            Opcode.VLD2LNd32_UPD
        },
        2627u => {
            Opcode.VLD2LNd8
        },
        2628u => {
            Opcode.VLD2LNd8Pseudo
        },
        2629u => {
            Opcode.VLD2LNd8Pseudo_UPD
        },
        2630u => {
            Opcode.VLD2LNd8_UPD
        },
        2631u => {
            Opcode.VLD2LNq16
        },
        2632u => {
            Opcode.VLD2LNq16Pseudo
        },
        2633u => {
            Opcode.VLD2LNq16Pseudo_UPD
        },
        2634u => {
            Opcode.VLD2LNq16_UPD
        },
        2635u => {
            Opcode.VLD2LNq32
        },
        2636u => {
            Opcode.VLD2LNq32Pseudo
        },
        2637u => {
            Opcode.VLD2LNq32Pseudo_UPD
        },
        2638u => {
            Opcode.VLD2LNq32_UPD
        },
        2639u => {
            Opcode.VLD2b16
        },
        2640u => {
            Opcode.VLD2b16wb_fixed
        },
        2641u => {
            Opcode.VLD2b16wb_register
        },
        2642u => {
            Opcode.VLD2b32
        },
        2643u => {
            Opcode.VLD2b32wb_fixed
        },
        2644u => {
            Opcode.VLD2b32wb_register
        },
        2645u => {
            Opcode.VLD2b8
        },
        2646u => {
            Opcode.VLD2b8wb_fixed
        },
        2647u => {
            Opcode.VLD2b8wb_register
        },
        2648u => {
            Opcode.VLD2d16
        },
        2649u => {
            Opcode.VLD2d16wb_fixed
        },
        2650u => {
            Opcode.VLD2d16wb_register
        },
        2651u => {
            Opcode.VLD2d32
        },
        2652u => {
            Opcode.VLD2d32wb_fixed
        },
        2653u => {
            Opcode.VLD2d32wb_register
        },
        2654u => {
            Opcode.VLD2d8
        },
        2655u => {
            Opcode.VLD2d8wb_fixed
        },
        2656u => {
            Opcode.VLD2d8wb_register
        },
        2657u => {
            Opcode.VLD2q16
        },
        2658u => {
            Opcode.VLD2q16Pseudo
        },
        2659u => {
            Opcode.VLD2q16PseudoWB_fixed
        },
        2660u => {
            Opcode.VLD2q16PseudoWB_register
        },
        2661u => {
            Opcode.VLD2q16wb_fixed
        },
        2662u => {
            Opcode.VLD2q16wb_register
        },
        2663u => {
            Opcode.VLD2q32
        },
        2664u => {
            Opcode.VLD2q32Pseudo
        },
        2665u => {
            Opcode.VLD2q32PseudoWB_fixed
        },
        2666u => {
            Opcode.VLD2q32PseudoWB_register
        },
        2667u => {
            Opcode.VLD2q32wb_fixed
        },
        2668u => {
            Opcode.VLD2q32wb_register
        },
        2669u => {
            Opcode.VLD2q8
        },
        2670u => {
            Opcode.VLD2q8Pseudo
        },
        2671u => {
            Opcode.VLD2q8PseudoWB_fixed
        },
        2672u => {
            Opcode.VLD2q8PseudoWB_register
        },
        2673u => {
            Opcode.VLD2q8wb_fixed
        },
        2674u => {
            Opcode.VLD2q8wb_register
        },
        2675u => {
            Opcode.VLD3DUPd16
        },
        2676u => {
            Opcode.VLD3DUPd16Pseudo
        },
        2677u => {
            Opcode.VLD3DUPd16Pseudo_UPD
        },
        2678u => {
            Opcode.VLD3DUPd16_UPD
        },
        2679u => {
            Opcode.VLD3DUPd32
        },
        2680u => {
            Opcode.VLD3DUPd32Pseudo
        },
        2681u => {
            Opcode.VLD3DUPd32Pseudo_UPD
        },
        2682u => {
            Opcode.VLD3DUPd32_UPD
        },
        2683u => {
            Opcode.VLD3DUPd8
        },
        2684u => {
            Opcode.VLD3DUPd8Pseudo
        },
        2685u => {
            Opcode.VLD3DUPd8Pseudo_UPD
        },
        2686u => {
            Opcode.VLD3DUPd8_UPD
        },
        2687u => {
            Opcode.VLD3DUPq16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page21(value:USize):Opcode {
    match value do {
        2688u => {
            Opcode.VLD3DUPq16EvenPseudo
        },
        2689u => {
            Opcode.VLD3DUPq16OddPseudo
        },
        2690u => {
            Opcode.VLD3DUPq16OddPseudo_UPD
        },
        2691u => {
            Opcode.VLD3DUPq16_UPD
        },
        2692u => {
            Opcode.VLD3DUPq32
        },
        2693u => {
            Opcode.VLD3DUPq32EvenPseudo
        },
        2694u => {
            Opcode.VLD3DUPq32OddPseudo
        },
        2695u => {
            Opcode.VLD3DUPq32OddPseudo_UPD
        },
        2696u => {
            Opcode.VLD3DUPq32_UPD
        },
        2697u => {
            Opcode.VLD3DUPq8
        },
        2698u => {
            Opcode.VLD3DUPq8EvenPseudo
        },
        2699u => {
            Opcode.VLD3DUPq8OddPseudo
        },
        2700u => {
            Opcode.VLD3DUPq8OddPseudo_UPD
        },
        2701u => {
            Opcode.VLD3DUPq8_UPD
        },
        2702u => {
            Opcode.VLD3LNd16
        },
        2703u => {
            Opcode.VLD3LNd16Pseudo
        },
        2704u => {
            Opcode.VLD3LNd16Pseudo_UPD
        },
        2705u => {
            Opcode.VLD3LNd16_UPD
        },
        2706u => {
            Opcode.VLD3LNd32
        },
        2707u => {
            Opcode.VLD3LNd32Pseudo
        },
        2708u => {
            Opcode.VLD3LNd32Pseudo_UPD
        },
        2709u => {
            Opcode.VLD3LNd32_UPD
        },
        2710u => {
            Opcode.VLD3LNd8
        },
        2711u => {
            Opcode.VLD3LNd8Pseudo
        },
        2712u => {
            Opcode.VLD3LNd8Pseudo_UPD
        },
        2713u => {
            Opcode.VLD3LNd8_UPD
        },
        2714u => {
            Opcode.VLD3LNq16
        },
        2715u => {
            Opcode.VLD3LNq16Pseudo
        },
        2716u => {
            Opcode.VLD3LNq16Pseudo_UPD
        },
        2717u => {
            Opcode.VLD3LNq16_UPD
        },
        2718u => {
            Opcode.VLD3LNq32
        },
        2719u => {
            Opcode.VLD3LNq32Pseudo
        },
        2720u => {
            Opcode.VLD3LNq32Pseudo_UPD
        },
        2721u => {
            Opcode.VLD3LNq32_UPD
        },
        2722u => {
            Opcode.VLD3d16
        },
        2723u => {
            Opcode.VLD3d16Pseudo
        },
        2724u => {
            Opcode.VLD3d16Pseudo_UPD
        },
        2725u => {
            Opcode.VLD3d16_UPD
        },
        2726u => {
            Opcode.VLD3d32
        },
        2727u => {
            Opcode.VLD3d32Pseudo
        },
        2728u => {
            Opcode.VLD3d32Pseudo_UPD
        },
        2729u => {
            Opcode.VLD3d32_UPD
        },
        2730u => {
            Opcode.VLD3d8
        },
        2731u => {
            Opcode.VLD3d8Pseudo
        },
        2732u => {
            Opcode.VLD3d8Pseudo_UPD
        },
        2733u => {
            Opcode.VLD3d8_UPD
        },
        2734u => {
            Opcode.VLD3q16
        },
        2735u => {
            Opcode.VLD3q16Pseudo_UPD
        },
        2736u => {
            Opcode.VLD3q16_UPD
        },
        2737u => {
            Opcode.VLD3q16oddPseudo
        },
        2738u => {
            Opcode.VLD3q16oddPseudo_UPD
        },
        2739u => {
            Opcode.VLD3q32
        },
        2740u => {
            Opcode.VLD3q32Pseudo_UPD
        },
        2741u => {
            Opcode.VLD3q32_UPD
        },
        2742u => {
            Opcode.VLD3q32oddPseudo
        },
        2743u => {
            Opcode.VLD3q32oddPseudo_UPD
        },
        2744u => {
            Opcode.VLD3q8
        },
        2745u => {
            Opcode.VLD3q8Pseudo_UPD
        },
        2746u => {
            Opcode.VLD3q8_UPD
        },
        2747u => {
            Opcode.VLD3q8oddPseudo
        },
        2748u => {
            Opcode.VLD3q8oddPseudo_UPD
        },
        2749u => {
            Opcode.VLD4DUPd16
        },
        2750u => {
            Opcode.VLD4DUPd16Pseudo
        },
        2751u => {
            Opcode.VLD4DUPd16Pseudo_UPD
        },
        2752u => {
            Opcode.VLD4DUPd16_UPD
        },
        2753u => {
            Opcode.VLD4DUPd32
        },
        2754u => {
            Opcode.VLD4DUPd32Pseudo
        },
        2755u => {
            Opcode.VLD4DUPd32Pseudo_UPD
        },
        2756u => {
            Opcode.VLD4DUPd32_UPD
        },
        2757u => {
            Opcode.VLD4DUPd8
        },
        2758u => {
            Opcode.VLD4DUPd8Pseudo
        },
        2759u => {
            Opcode.VLD4DUPd8Pseudo_UPD
        },
        2760u => {
            Opcode.VLD4DUPd8_UPD
        },
        2761u => {
            Opcode.VLD4DUPq16
        },
        2762u => {
            Opcode.VLD4DUPq16EvenPseudo
        },
        2763u => {
            Opcode.VLD4DUPq16OddPseudo
        },
        2764u => {
            Opcode.VLD4DUPq16OddPseudo_UPD
        },
        2765u => {
            Opcode.VLD4DUPq16_UPD
        },
        2766u => {
            Opcode.VLD4DUPq32
        },
        2767u => {
            Opcode.VLD4DUPq32EvenPseudo
        },
        2768u => {
            Opcode.VLD4DUPq32OddPseudo
        },
        2769u => {
            Opcode.VLD4DUPq32OddPseudo_UPD
        },
        2770u => {
            Opcode.VLD4DUPq32_UPD
        },
        2771u => {
            Opcode.VLD4DUPq8
        },
        2772u => {
            Opcode.VLD4DUPq8EvenPseudo
        },
        2773u => {
            Opcode.VLD4DUPq8OddPseudo
        },
        2774u => {
            Opcode.VLD4DUPq8OddPseudo_UPD
        },
        2775u => {
            Opcode.VLD4DUPq8_UPD
        },
        2776u => {
            Opcode.VLD4LNd16
        },
        2777u => {
            Opcode.VLD4LNd16Pseudo
        },
        2778u => {
            Opcode.VLD4LNd16Pseudo_UPD
        },
        2779u => {
            Opcode.VLD4LNd16_UPD
        },
        2780u => {
            Opcode.VLD4LNd32
        },
        2781u => {
            Opcode.VLD4LNd32Pseudo
        },
        2782u => {
            Opcode.VLD4LNd32Pseudo_UPD
        },
        2783u => {
            Opcode.VLD4LNd32_UPD
        },
        2784u => {
            Opcode.VLD4LNd8
        },
        2785u => {
            Opcode.VLD4LNd8Pseudo
        },
        2786u => {
            Opcode.VLD4LNd8Pseudo_UPD
        },
        2787u => {
            Opcode.VLD4LNd8_UPD
        },
        2788u => {
            Opcode.VLD4LNq16
        },
        2789u => {
            Opcode.VLD4LNq16Pseudo
        },
        2790u => {
            Opcode.VLD4LNq16Pseudo_UPD
        },
        2791u => {
            Opcode.VLD4LNq16_UPD
        },
        2792u => {
            Opcode.VLD4LNq32
        },
        2793u => {
            Opcode.VLD4LNq32Pseudo
        },
        2794u => {
            Opcode.VLD4LNq32Pseudo_UPD
        },
        2795u => {
            Opcode.VLD4LNq32_UPD
        },
        2796u => {
            Opcode.VLD4d16
        },
        2797u => {
            Opcode.VLD4d16Pseudo
        },
        2798u => {
            Opcode.VLD4d16Pseudo_UPD
        },
        2799u => {
            Opcode.VLD4d16_UPD
        },
        2800u => {
            Opcode.VLD4d32
        },
        2801u => {
            Opcode.VLD4d32Pseudo
        },
        2802u => {
            Opcode.VLD4d32Pseudo_UPD
        },
        2803u => {
            Opcode.VLD4d32_UPD
        },
        2804u => {
            Opcode.VLD4d8
        },
        2805u => {
            Opcode.VLD4d8Pseudo
        },
        2806u => {
            Opcode.VLD4d8Pseudo_UPD
        },
        2807u => {
            Opcode.VLD4d8_UPD
        },
        2808u => {
            Opcode.VLD4q16
        },
        2809u => {
            Opcode.VLD4q16Pseudo_UPD
        },
        2810u => {
            Opcode.VLD4q16_UPD
        },
        2811u => {
            Opcode.VLD4q16oddPseudo
        },
        2812u => {
            Opcode.VLD4q16oddPseudo_UPD
        },
        2813u => {
            Opcode.VLD4q32
        },
        2814u => {
            Opcode.VLD4q32Pseudo_UPD
        },
        2815u => {
            Opcode.VLD4q32_UPD
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page22(value:USize):Opcode {
    match value do {
        2816u => {
            Opcode.VLD4q32oddPseudo
        },
        2817u => {
            Opcode.VLD4q32oddPseudo_UPD
        },
        2818u => {
            Opcode.VLD4q8
        },
        2819u => {
            Opcode.VLD4q8Pseudo_UPD
        },
        2820u => {
            Opcode.VLD4q8_UPD
        },
        2821u => {
            Opcode.VLD4q8oddPseudo
        },
        2822u => {
            Opcode.VLD4q8oddPseudo_UPD
        },
        2823u => {
            Opcode.VLDMDDB_UPD
        },
        2824u => {
            Opcode.VLDMDIA
        },
        2825u => {
            Opcode.VLDMDIA_UPD
        },
        2826u => {
            Opcode.VLDMQIA
        },
        2827u => {
            Opcode.VLDMSDB_UPD
        },
        2828u => {
            Opcode.VLDMSIA
        },
        2829u => {
            Opcode.VLDMSIA_UPD
        },
        2830u => {
            Opcode.VLDRD
        },
        2831u => {
            Opcode.VLDRH
        },
        2832u => {
            Opcode.VLDRS
        },
        2833u => {
            Opcode.VLDR_FPCXTNS_off
        },
        2834u => {
            Opcode.VLDR_FPCXTNS_post
        },
        2835u => {
            Opcode.VLDR_FPCXTNS_pre
        },
        2836u => {
            Opcode.VLDR_FPCXTS_off
        },
        2837u => {
            Opcode.VLDR_FPCXTS_post
        },
        2838u => {
            Opcode.VLDR_FPCXTS_pre
        },
        2839u => {
            Opcode.VLDR_FPSCR_NZCVQC_off
        },
        2840u => {
            Opcode.VLDR_FPSCR_NZCVQC_post
        },
        2841u => {
            Opcode.VLDR_FPSCR_NZCVQC_pre
        },
        2842u => {
            Opcode.VLDR_FPSCR_off
        },
        2843u => {
            Opcode.VLDR_FPSCR_post
        },
        2844u => {
            Opcode.VLDR_FPSCR_pre
        },
        2845u => {
            Opcode.VLDR_P0_off
        },
        2846u => {
            Opcode.VLDR_P0_post
        },
        2847u => {
            Opcode.VLDR_P0_pre
        },
        2848u => {
            Opcode.VLDR_VPR_off
        },
        2849u => {
            Opcode.VLDR_VPR_post
        },
        2850u => {
            Opcode.VLDR_VPR_pre
        },
        2851u => {
            Opcode.VLLDM
        },
        2852u => {
            Opcode.VLSTM
        },
        2853u => {
            Opcode.VMAXfd
        },
        2854u => {
            Opcode.VMAXfq
        },
        2855u => {
            Opcode.VMAXhd
        },
        2856u => {
            Opcode.VMAXhq
        },
        2857u => {
            Opcode.VMAXsv16i8
        },
        2858u => {
            Opcode.VMAXsv2i32
        },
        2859u => {
            Opcode.VMAXsv4i16
        },
        2860u => {
            Opcode.VMAXsv4i32
        },
        2861u => {
            Opcode.VMAXsv8i16
        },
        2862u => {
            Opcode.VMAXsv8i8
        },
        2863u => {
            Opcode.VMAXuv16i8
        },
        2864u => {
            Opcode.VMAXuv2i32
        },
        2865u => {
            Opcode.VMAXuv4i16
        },
        2866u => {
            Opcode.VMAXuv4i32
        },
        2867u => {
            Opcode.VMAXuv8i16
        },
        2868u => {
            Opcode.VMAXuv8i8
        },
        2869u => {
            Opcode.VMINfd
        },
        2870u => {
            Opcode.VMINfq
        },
        2871u => {
            Opcode.VMINhd
        },
        2872u => {
            Opcode.VMINhq
        },
        2873u => {
            Opcode.VMINsv16i8
        },
        2874u => {
            Opcode.VMINsv2i32
        },
        2875u => {
            Opcode.VMINsv4i16
        },
        2876u => {
            Opcode.VMINsv4i32
        },
        2877u => {
            Opcode.VMINsv8i16
        },
        2878u => {
            Opcode.VMINsv8i8
        },
        2879u => {
            Opcode.VMINuv16i8
        },
        2880u => {
            Opcode.VMINuv2i32
        },
        2881u => {
            Opcode.VMINuv4i16
        },
        2882u => {
            Opcode.VMINuv4i32
        },
        2883u => {
            Opcode.VMINuv8i16
        },
        2884u => {
            Opcode.VMINuv8i8
        },
        2885u => {
            Opcode.VMLAD
        },
        2886u => {
            Opcode.VMLAH
        },
        2887u => {
            Opcode.VMLALslsv2i32
        },
        2888u => {
            Opcode.VMLALslsv4i16
        },
        2889u => {
            Opcode.VMLALsluv2i32
        },
        2890u => {
            Opcode.VMLALsluv4i16
        },
        2891u => {
            Opcode.VMLALsv2i64
        },
        2892u => {
            Opcode.VMLALsv4i32
        },
        2893u => {
            Opcode.VMLALsv8i16
        },
        2894u => {
            Opcode.VMLALuv2i64
        },
        2895u => {
            Opcode.VMLALuv4i32
        },
        2896u => {
            Opcode.VMLALuv8i16
        },
        2897u => {
            Opcode.VMLAS
        },
        2898u => {
            Opcode.VMLAfd
        },
        2899u => {
            Opcode.VMLAfq
        },
        2900u => {
            Opcode.VMLAhd
        },
        2901u => {
            Opcode.VMLAhq
        },
        2902u => {
            Opcode.VMLAslfd
        },
        2903u => {
            Opcode.VMLAslfq
        },
        2904u => {
            Opcode.VMLAslhd
        },
        2905u => {
            Opcode.VMLAslhq
        },
        2906u => {
            Opcode.VMLAslv2i32
        },
        2907u => {
            Opcode.VMLAslv4i16
        },
        2908u => {
            Opcode.VMLAslv4i32
        },
        2909u => {
            Opcode.VMLAslv8i16
        },
        2910u => {
            Opcode.VMLAv16i8
        },
        2911u => {
            Opcode.VMLAv2i32
        },
        2912u => {
            Opcode.VMLAv4i16
        },
        2913u => {
            Opcode.VMLAv4i32
        },
        2914u => {
            Opcode.VMLAv8i16
        },
        2915u => {
            Opcode.VMLAv8i8
        },
        2916u => {
            Opcode.VMLSD
        },
        2917u => {
            Opcode.VMLSH
        },
        2918u => {
            Opcode.VMLSLslsv2i32
        },
        2919u => {
            Opcode.VMLSLslsv4i16
        },
        2920u => {
            Opcode.VMLSLsluv2i32
        },
        2921u => {
            Opcode.VMLSLsluv4i16
        },
        2922u => {
            Opcode.VMLSLsv2i64
        },
        2923u => {
            Opcode.VMLSLsv4i32
        },
        2924u => {
            Opcode.VMLSLsv8i16
        },
        2925u => {
            Opcode.VMLSLuv2i64
        },
        2926u => {
            Opcode.VMLSLuv4i32
        },
        2927u => {
            Opcode.VMLSLuv8i16
        },
        2928u => {
            Opcode.VMLSS
        },
        2929u => {
            Opcode.VMLSfd
        },
        2930u => {
            Opcode.VMLSfq
        },
        2931u => {
            Opcode.VMLShd
        },
        2932u => {
            Opcode.VMLShq
        },
        2933u => {
            Opcode.VMLSslfd
        },
        2934u => {
            Opcode.VMLSslfq
        },
        2935u => {
            Opcode.VMLSslhd
        },
        2936u => {
            Opcode.VMLSslhq
        },
        2937u => {
            Opcode.VMLSslv2i32
        },
        2938u => {
            Opcode.VMLSslv4i16
        },
        2939u => {
            Opcode.VMLSslv4i32
        },
        2940u => {
            Opcode.VMLSslv8i16
        },
        2941u => {
            Opcode.VMLSv16i8
        },
        2942u => {
            Opcode.VMLSv2i32
        },
        2943u => {
            Opcode.VMLSv4i16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page23(value:USize):Opcode {
    match value do {
        2944u => {
            Opcode.VMLSv4i32
        },
        2945u => {
            Opcode.VMLSv8i16
        },
        2946u => {
            Opcode.VMLSv8i8
        },
        2947u => {
            Opcode.VMMLA
        },
        2948u => {
            Opcode.VMOVD
        },
        2949u => {
            Opcode.VMOVDRR
        },
        2950u => {
            Opcode.VMOVH
        },
        2951u => {
            Opcode.VMOVHR
        },
        2952u => {
            Opcode.VMOVLsv2i64
        },
        2953u => {
            Opcode.VMOVLsv4i32
        },
        2954u => {
            Opcode.VMOVLsv8i16
        },
        2955u => {
            Opcode.VMOVLuv2i64
        },
        2956u => {
            Opcode.VMOVLuv4i32
        },
        2957u => {
            Opcode.VMOVLuv8i16
        },
        2958u => {
            Opcode.VMOVNv2i32
        },
        2959u => {
            Opcode.VMOVNv4i16
        },
        2960u => {
            Opcode.VMOVNv8i8
        },
        2961u => {
            Opcode.VMOVRH
        },
        2962u => {
            Opcode.VMOVRRD
        },
        2963u => {
            Opcode.VMOVRRS
        },
        2964u => {
            Opcode.VMOVRS
        },
        2965u => {
            Opcode.VMOVS
        },
        2966u => {
            Opcode.VMOVSR
        },
        2967u => {
            Opcode.VMOVSRR
        },
        2968u => {
            Opcode.VMOVv16i8
        },
        2969u => {
            Opcode.VMOVv1i64
        },
        2970u => {
            Opcode.VMOVv2f32
        },
        2971u => {
            Opcode.VMOVv2i32
        },
        2972u => {
            Opcode.VMOVv2i64
        },
        2973u => {
            Opcode.VMOVv4f32
        },
        2974u => {
            Opcode.VMOVv4i16
        },
        2975u => {
            Opcode.VMOVv4i32
        },
        2976u => {
            Opcode.VMOVv8i16
        },
        2977u => {
            Opcode.VMOVv8i8
        },
        2978u => {
            Opcode.VMRS
        },
        2979u => {
            Opcode.VMRS_FPCXTNS
        },
        2980u => {
            Opcode.VMRS_FPCXTS
        },
        2981u => {
            Opcode.VMRS_FPEXC
        },
        2982u => {
            Opcode.VMRS_FPINST
        },
        2983u => {
            Opcode.VMRS_FPINST2
        },
        2984u => {
            Opcode.VMRS_FPSCR_NZCVQC
        },
        2985u => {
            Opcode.VMRS_FPSID
        },
        2986u => {
            Opcode.VMRS_MVFR0
        },
        2987u => {
            Opcode.VMRS_MVFR1
        },
        2988u => {
            Opcode.VMRS_MVFR2
        },
        2989u => {
            Opcode.VMRS_P0
        },
        2990u => {
            Opcode.VMRS_VPR
        },
        2991u => {
            Opcode.VMSR
        },
        2992u => {
            Opcode.VMSR_FPCXTNS
        },
        2993u => {
            Opcode.VMSR_FPCXTS
        },
        2994u => {
            Opcode.VMSR_FPEXC
        },
        2995u => {
            Opcode.VMSR_FPINST
        },
        2996u => {
            Opcode.VMSR_FPINST2
        },
        2997u => {
            Opcode.VMSR_FPSCR_NZCVQC
        },
        2998u => {
            Opcode.VMSR_FPSID
        },
        2999u => {
            Opcode.VMSR_P0
        },
        3000u => {
            Opcode.VMSR_VPR
        },
        3001u => {
            Opcode.VMULD
        },
        3002u => {
            Opcode.VMULH
        },
        3003u => {
            Opcode.VMULLp64
        },
        3004u => {
            Opcode.VMULLp8
        },
        3005u => {
            Opcode.VMULLslsv2i32
        },
        3006u => {
            Opcode.VMULLslsv4i16
        },
        3007u => {
            Opcode.VMULLsluv2i32
        },
        3008u => {
            Opcode.VMULLsluv4i16
        },
        3009u => {
            Opcode.VMULLsv2i64
        },
        3010u => {
            Opcode.VMULLsv4i32
        },
        3011u => {
            Opcode.VMULLsv8i16
        },
        3012u => {
            Opcode.VMULLuv2i64
        },
        3013u => {
            Opcode.VMULLuv4i32
        },
        3014u => {
            Opcode.VMULLuv8i16
        },
        3015u => {
            Opcode.VMULS
        },
        3016u => {
            Opcode.VMULfd
        },
        3017u => {
            Opcode.VMULfq
        },
        3018u => {
            Opcode.VMULhd
        },
        3019u => {
            Opcode.VMULhq
        },
        3020u => {
            Opcode.VMULpd
        },
        3021u => {
            Opcode.VMULpq
        },
        3022u => {
            Opcode.VMULslfd
        },
        3023u => {
            Opcode.VMULslfq
        },
        3024u => {
            Opcode.VMULslhd
        },
        3025u => {
            Opcode.VMULslhq
        },
        3026u => {
            Opcode.VMULslv2i32
        },
        3027u => {
            Opcode.VMULslv4i16
        },
        3028u => {
            Opcode.VMULslv4i32
        },
        3029u => {
            Opcode.VMULslv8i16
        },
        3030u => {
            Opcode.VMULv16i8
        },
        3031u => {
            Opcode.VMULv2i32
        },
        3032u => {
            Opcode.VMULv4i16
        },
        3033u => {
            Opcode.VMULv4i32
        },
        3034u => {
            Opcode.VMULv8i16
        },
        3035u => {
            Opcode.VMULv8i8
        },
        3036u => {
            Opcode.VMVNd
        },
        3037u => {
            Opcode.VMVNq
        },
        3038u => {
            Opcode.VMVNv2i32
        },
        3039u => {
            Opcode.VMVNv4i16
        },
        3040u => {
            Opcode.VMVNv4i32
        },
        3041u => {
            Opcode.VMVNv8i16
        },
        3042u => {
            Opcode.VNEGD
        },
        3043u => {
            Opcode.VNEGH
        },
        3044u => {
            Opcode.VNEGS
        },
        3045u => {
            Opcode.VNEGf32q
        },
        3046u => {
            Opcode.VNEGfd
        },
        3047u => {
            Opcode.VNEGhd
        },
        3048u => {
            Opcode.VNEGhq
        },
        3049u => {
            Opcode.VNEGs16d
        },
        3050u => {
            Opcode.VNEGs16q
        },
        3051u => {
            Opcode.VNEGs32d
        },
        3052u => {
            Opcode.VNEGs32q
        },
        3053u => {
            Opcode.VNEGs8d
        },
        3054u => {
            Opcode.VNEGs8q
        },
        3055u => {
            Opcode.VNMLAD
        },
        3056u => {
            Opcode.VNMLAH
        },
        3057u => {
            Opcode.VNMLAS
        },
        3058u => {
            Opcode.VNMLSD
        },
        3059u => {
            Opcode.VNMLSH
        },
        3060u => {
            Opcode.VNMLSS
        },
        3061u => {
            Opcode.VNMULD
        },
        3062u => {
            Opcode.VNMULH
        },
        3063u => {
            Opcode.VNMULS
        },
        3064u => {
            Opcode.VORNd
        },
        3065u => {
            Opcode.VORNq
        },
        3066u => {
            Opcode.VORRd
        },
        3067u => {
            Opcode.VORRiv2i32
        },
        3068u => {
            Opcode.VORRiv4i16
        },
        3069u => {
            Opcode.VORRiv4i32
        },
        3070u => {
            Opcode.VORRiv8i16
        },
        3071u => {
            Opcode.VORRq
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page24(value:USize):Opcode {
    match value do {
        3072u => {
            Opcode.VPADALsv16i8
        },
        3073u => {
            Opcode.VPADALsv2i32
        },
        3074u => {
            Opcode.VPADALsv4i16
        },
        3075u => {
            Opcode.VPADALsv4i32
        },
        3076u => {
            Opcode.VPADALsv8i16
        },
        3077u => {
            Opcode.VPADALsv8i8
        },
        3078u => {
            Opcode.VPADALuv16i8
        },
        3079u => {
            Opcode.VPADALuv2i32
        },
        3080u => {
            Opcode.VPADALuv4i16
        },
        3081u => {
            Opcode.VPADALuv4i32
        },
        3082u => {
            Opcode.VPADALuv8i16
        },
        3083u => {
            Opcode.VPADALuv8i8
        },
        3084u => {
            Opcode.VPADDLsv16i8
        },
        3085u => {
            Opcode.VPADDLsv2i32
        },
        3086u => {
            Opcode.VPADDLsv4i16
        },
        3087u => {
            Opcode.VPADDLsv4i32
        },
        3088u => {
            Opcode.VPADDLsv8i16
        },
        3089u => {
            Opcode.VPADDLsv8i8
        },
        3090u => {
            Opcode.VPADDLuv16i8
        },
        3091u => {
            Opcode.VPADDLuv2i32
        },
        3092u => {
            Opcode.VPADDLuv4i16
        },
        3093u => {
            Opcode.VPADDLuv4i32
        },
        3094u => {
            Opcode.VPADDLuv8i16
        },
        3095u => {
            Opcode.VPADDLuv8i8
        },
        3096u => {
            Opcode.VPADDf
        },
        3097u => {
            Opcode.VPADDh
        },
        3098u => {
            Opcode.VPADDi16
        },
        3099u => {
            Opcode.VPADDi32
        },
        3100u => {
            Opcode.VPADDi8
        },
        3101u => {
            Opcode.VPMAXf
        },
        3102u => {
            Opcode.VPMAXh
        },
        3103u => {
            Opcode.VPMAXs16
        },
        3104u => {
            Opcode.VPMAXs32
        },
        3105u => {
            Opcode.VPMAXs8
        },
        3106u => {
            Opcode.VPMAXu16
        },
        3107u => {
            Opcode.VPMAXu32
        },
        3108u => {
            Opcode.VPMAXu8
        },
        3109u => {
            Opcode.VPMINf
        },
        3110u => {
            Opcode.VPMINh
        },
        3111u => {
            Opcode.VPMINs16
        },
        3112u => {
            Opcode.VPMINs32
        },
        3113u => {
            Opcode.VPMINs8
        },
        3114u => {
            Opcode.VPMINu16
        },
        3115u => {
            Opcode.VPMINu32
        },
        3116u => {
            Opcode.VPMINu8
        },
        3117u => {
            Opcode.VQABSv16i8
        },
        3118u => {
            Opcode.VQABSv2i32
        },
        3119u => {
            Opcode.VQABSv4i16
        },
        3120u => {
            Opcode.VQABSv4i32
        },
        3121u => {
            Opcode.VQABSv8i16
        },
        3122u => {
            Opcode.VQABSv8i8
        },
        3123u => {
            Opcode.VQADDsv16i8
        },
        3124u => {
            Opcode.VQADDsv1i64
        },
        3125u => {
            Opcode.VQADDsv2i32
        },
        3126u => {
            Opcode.VQADDsv2i64
        },
        3127u => {
            Opcode.VQADDsv4i16
        },
        3128u => {
            Opcode.VQADDsv4i32
        },
        3129u => {
            Opcode.VQADDsv8i16
        },
        3130u => {
            Opcode.VQADDsv8i8
        },
        3131u => {
            Opcode.VQADDuv16i8
        },
        3132u => {
            Opcode.VQADDuv1i64
        },
        3133u => {
            Opcode.VQADDuv2i32
        },
        3134u => {
            Opcode.VQADDuv2i64
        },
        3135u => {
            Opcode.VQADDuv4i16
        },
        3136u => {
            Opcode.VQADDuv4i32
        },
        3137u => {
            Opcode.VQADDuv8i16
        },
        3138u => {
            Opcode.VQADDuv8i8
        },
        3139u => {
            Opcode.VQDMLALslv2i32
        },
        3140u => {
            Opcode.VQDMLALslv4i16
        },
        3141u => {
            Opcode.VQDMLALv2i64
        },
        3142u => {
            Opcode.VQDMLALv4i32
        },
        3143u => {
            Opcode.VQDMLSLslv2i32
        },
        3144u => {
            Opcode.VQDMLSLslv4i16
        },
        3145u => {
            Opcode.VQDMLSLv2i64
        },
        3146u => {
            Opcode.VQDMLSLv4i32
        },
        3147u => {
            Opcode.VQDMULHslv2i32
        },
        3148u => {
            Opcode.VQDMULHslv4i16
        },
        3149u => {
            Opcode.VQDMULHslv4i32
        },
        3150u => {
            Opcode.VQDMULHslv8i16
        },
        3151u => {
            Opcode.VQDMULHv2i32
        },
        3152u => {
            Opcode.VQDMULHv4i16
        },
        3153u => {
            Opcode.VQDMULHv4i32
        },
        3154u => {
            Opcode.VQDMULHv8i16
        },
        3155u => {
            Opcode.VQDMULLslv2i32
        },
        3156u => {
            Opcode.VQDMULLslv4i16
        },
        3157u => {
            Opcode.VQDMULLv2i64
        },
        3158u => {
            Opcode.VQDMULLv4i32
        },
        3159u => {
            Opcode.VQMOVNsuv2i32
        },
        3160u => {
            Opcode.VQMOVNsuv4i16
        },
        3161u => {
            Opcode.VQMOVNsuv8i8
        },
        3162u => {
            Opcode.VQMOVNsv2i32
        },
        3163u => {
            Opcode.VQMOVNsv4i16
        },
        3164u => {
            Opcode.VQMOVNsv8i8
        },
        3165u => {
            Opcode.VQMOVNuv2i32
        },
        3166u => {
            Opcode.VQMOVNuv4i16
        },
        3167u => {
            Opcode.VQMOVNuv8i8
        },
        3168u => {
            Opcode.VQNEGv16i8
        },
        3169u => {
            Opcode.VQNEGv2i32
        },
        3170u => {
            Opcode.VQNEGv4i16
        },
        3171u => {
            Opcode.VQNEGv4i32
        },
        3172u => {
            Opcode.VQNEGv8i16
        },
        3173u => {
            Opcode.VQNEGv8i8
        },
        3174u => {
            Opcode.VQRDMLAHslv2i32
        },
        3175u => {
            Opcode.VQRDMLAHslv4i16
        },
        3176u => {
            Opcode.VQRDMLAHslv4i32
        },
        3177u => {
            Opcode.VQRDMLAHslv8i16
        },
        3178u => {
            Opcode.VQRDMLAHv2i32
        },
        3179u => {
            Opcode.VQRDMLAHv4i16
        },
        3180u => {
            Opcode.VQRDMLAHv4i32
        },
        3181u => {
            Opcode.VQRDMLAHv8i16
        },
        3182u => {
            Opcode.VQRDMLSHslv2i32
        },
        3183u => {
            Opcode.VQRDMLSHslv4i16
        },
        3184u => {
            Opcode.VQRDMLSHslv4i32
        },
        3185u => {
            Opcode.VQRDMLSHslv8i16
        },
        3186u => {
            Opcode.VQRDMLSHv2i32
        },
        3187u => {
            Opcode.VQRDMLSHv4i16
        },
        3188u => {
            Opcode.VQRDMLSHv4i32
        },
        3189u => {
            Opcode.VQRDMLSHv8i16
        },
        3190u => {
            Opcode.VQRDMULHslv2i32
        },
        3191u => {
            Opcode.VQRDMULHslv4i16
        },
        3192u => {
            Opcode.VQRDMULHslv4i32
        },
        3193u => {
            Opcode.VQRDMULHslv8i16
        },
        3194u => {
            Opcode.VQRDMULHv2i32
        },
        3195u => {
            Opcode.VQRDMULHv4i16
        },
        3196u => {
            Opcode.VQRDMULHv4i32
        },
        3197u => {
            Opcode.VQRDMULHv8i16
        },
        3198u => {
            Opcode.VQRSHLsv16i8
        },
        3199u => {
            Opcode.VQRSHLsv1i64
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page25(value:USize):Opcode {
    match value do {
        3200u => {
            Opcode.VQRSHLsv2i32
        },
        3201u => {
            Opcode.VQRSHLsv2i64
        },
        3202u => {
            Opcode.VQRSHLsv4i16
        },
        3203u => {
            Opcode.VQRSHLsv4i32
        },
        3204u => {
            Opcode.VQRSHLsv8i16
        },
        3205u => {
            Opcode.VQRSHLsv8i8
        },
        3206u => {
            Opcode.VQRSHLuv16i8
        },
        3207u => {
            Opcode.VQRSHLuv1i64
        },
        3208u => {
            Opcode.VQRSHLuv2i32
        },
        3209u => {
            Opcode.VQRSHLuv2i64
        },
        3210u => {
            Opcode.VQRSHLuv4i16
        },
        3211u => {
            Opcode.VQRSHLuv4i32
        },
        3212u => {
            Opcode.VQRSHLuv8i16
        },
        3213u => {
            Opcode.VQRSHLuv8i8
        },
        3214u => {
            Opcode.VQRSHRNsv2i32
        },
        3215u => {
            Opcode.VQRSHRNsv4i16
        },
        3216u => {
            Opcode.VQRSHRNsv8i8
        },
        3217u => {
            Opcode.VQRSHRNuv2i32
        },
        3218u => {
            Opcode.VQRSHRNuv4i16
        },
        3219u => {
            Opcode.VQRSHRNuv8i8
        },
        3220u => {
            Opcode.VQRSHRUNv2i32
        },
        3221u => {
            Opcode.VQRSHRUNv4i16
        },
        3222u => {
            Opcode.VQRSHRUNv8i8
        },
        3223u => {
            Opcode.VQSHLsiv16i8
        },
        3224u => {
            Opcode.VQSHLsiv1i64
        },
        3225u => {
            Opcode.VQSHLsiv2i32
        },
        3226u => {
            Opcode.VQSHLsiv2i64
        },
        3227u => {
            Opcode.VQSHLsiv4i16
        },
        3228u => {
            Opcode.VQSHLsiv4i32
        },
        3229u => {
            Opcode.VQSHLsiv8i16
        },
        3230u => {
            Opcode.VQSHLsiv8i8
        },
        3231u => {
            Opcode.VQSHLsuv16i8
        },
        3232u => {
            Opcode.VQSHLsuv1i64
        },
        3233u => {
            Opcode.VQSHLsuv2i32
        },
        3234u => {
            Opcode.VQSHLsuv2i64
        },
        3235u => {
            Opcode.VQSHLsuv4i16
        },
        3236u => {
            Opcode.VQSHLsuv4i32
        },
        3237u => {
            Opcode.VQSHLsuv8i16
        },
        3238u => {
            Opcode.VQSHLsuv8i8
        },
        3239u => {
            Opcode.VQSHLsv16i8
        },
        3240u => {
            Opcode.VQSHLsv1i64
        },
        3241u => {
            Opcode.VQSHLsv2i32
        },
        3242u => {
            Opcode.VQSHLsv2i64
        },
        3243u => {
            Opcode.VQSHLsv4i16
        },
        3244u => {
            Opcode.VQSHLsv4i32
        },
        3245u => {
            Opcode.VQSHLsv8i16
        },
        3246u => {
            Opcode.VQSHLsv8i8
        },
        3247u => {
            Opcode.VQSHLuiv16i8
        },
        3248u => {
            Opcode.VQSHLuiv1i64
        },
        3249u => {
            Opcode.VQSHLuiv2i32
        },
        3250u => {
            Opcode.VQSHLuiv2i64
        },
        3251u => {
            Opcode.VQSHLuiv4i16
        },
        3252u => {
            Opcode.VQSHLuiv4i32
        },
        3253u => {
            Opcode.VQSHLuiv8i16
        },
        3254u => {
            Opcode.VQSHLuiv8i8
        },
        3255u => {
            Opcode.VQSHLuv16i8
        },
        3256u => {
            Opcode.VQSHLuv1i64
        },
        3257u => {
            Opcode.VQSHLuv2i32
        },
        3258u => {
            Opcode.VQSHLuv2i64
        },
        3259u => {
            Opcode.VQSHLuv4i16
        },
        3260u => {
            Opcode.VQSHLuv4i32
        },
        3261u => {
            Opcode.VQSHLuv8i16
        },
        3262u => {
            Opcode.VQSHLuv8i8
        },
        3263u => {
            Opcode.VQSHRNsv2i32
        },
        3264u => {
            Opcode.VQSHRNsv4i16
        },
        3265u => {
            Opcode.VQSHRNsv8i8
        },
        3266u => {
            Opcode.VQSHRNuv2i32
        },
        3267u => {
            Opcode.VQSHRNuv4i16
        },
        3268u => {
            Opcode.VQSHRNuv8i8
        },
        3269u => {
            Opcode.VQSHRUNv2i32
        },
        3270u => {
            Opcode.VQSHRUNv4i16
        },
        3271u => {
            Opcode.VQSHRUNv8i8
        },
        3272u => {
            Opcode.VQSUBsv16i8
        },
        3273u => {
            Opcode.VQSUBsv1i64
        },
        3274u => {
            Opcode.VQSUBsv2i32
        },
        3275u => {
            Opcode.VQSUBsv2i64
        },
        3276u => {
            Opcode.VQSUBsv4i16
        },
        3277u => {
            Opcode.VQSUBsv4i32
        },
        3278u => {
            Opcode.VQSUBsv8i16
        },
        3279u => {
            Opcode.VQSUBsv8i8
        },
        3280u => {
            Opcode.VQSUBuv16i8
        },
        3281u => {
            Opcode.VQSUBuv1i64
        },
        3282u => {
            Opcode.VQSUBuv2i32
        },
        3283u => {
            Opcode.VQSUBuv2i64
        },
        3284u => {
            Opcode.VQSUBuv4i16
        },
        3285u => {
            Opcode.VQSUBuv4i32
        },
        3286u => {
            Opcode.VQSUBuv8i16
        },
        3287u => {
            Opcode.VQSUBuv8i8
        },
        3288u => {
            Opcode.VRADDHNv2i32
        },
        3289u => {
            Opcode.VRADDHNv4i16
        },
        3290u => {
            Opcode.VRADDHNv8i8
        },
        3291u => {
            Opcode.VRECPEd
        },
        3292u => {
            Opcode.VRECPEfd
        },
        3293u => {
            Opcode.VRECPEfq
        },
        3294u => {
            Opcode.VRECPEhd
        },
        3295u => {
            Opcode.VRECPEhq
        },
        3296u => {
            Opcode.VRECPEq
        },
        3297u => {
            Opcode.VRECPSfd
        },
        3298u => {
            Opcode.VRECPSfq
        },
        3299u => {
            Opcode.VRECPShd
        },
        3300u => {
            Opcode.VRECPShq
        },
        3301u => {
            Opcode.VREV16d8
        },
        3302u => {
            Opcode.VREV16q8
        },
        3303u => {
            Opcode.VREV32d16
        },
        3304u => {
            Opcode.VREV32d8
        },
        3305u => {
            Opcode.VREV32q16
        },
        3306u => {
            Opcode.VREV32q8
        },
        3307u => {
            Opcode.VREV64d16
        },
        3308u => {
            Opcode.VREV64d32
        },
        3309u => {
            Opcode.VREV64d8
        },
        3310u => {
            Opcode.VREV64q16
        },
        3311u => {
            Opcode.VREV64q32
        },
        3312u => {
            Opcode.VREV64q8
        },
        3313u => {
            Opcode.VRHADDsv16i8
        },
        3314u => {
            Opcode.VRHADDsv2i32
        },
        3315u => {
            Opcode.VRHADDsv4i16
        },
        3316u => {
            Opcode.VRHADDsv4i32
        },
        3317u => {
            Opcode.VRHADDsv8i16
        },
        3318u => {
            Opcode.VRHADDsv8i8
        },
        3319u => {
            Opcode.VRHADDuv16i8
        },
        3320u => {
            Opcode.VRHADDuv2i32
        },
        3321u => {
            Opcode.VRHADDuv4i16
        },
        3322u => {
            Opcode.VRHADDuv4i32
        },
        3323u => {
            Opcode.VRHADDuv8i16
        },
        3324u => {
            Opcode.VRHADDuv8i8
        },
        3325u => {
            Opcode.VRINTAD
        },
        3326u => {
            Opcode.VRINTAH
        },
        3327u => {
            Opcode.VRINTANDf
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page26(value:USize):Opcode {
    match value do {
        3328u => {
            Opcode.VRINTANDh
        },
        3329u => {
            Opcode.VRINTANQf
        },
        3330u => {
            Opcode.VRINTANQh
        },
        3331u => {
            Opcode.VRINTAS
        },
        3332u => {
            Opcode.VRINTMD
        },
        3333u => {
            Opcode.VRINTMH
        },
        3334u => {
            Opcode.VRINTMNDf
        },
        3335u => {
            Opcode.VRINTMNDh
        },
        3336u => {
            Opcode.VRINTMNQf
        },
        3337u => {
            Opcode.VRINTMNQh
        },
        3338u => {
            Opcode.VRINTMS
        },
        3339u => {
            Opcode.VRINTND
        },
        3340u => {
            Opcode.VRINTNH
        },
        3341u => {
            Opcode.VRINTNNDf
        },
        3342u => {
            Opcode.VRINTNNDh
        },
        3343u => {
            Opcode.VRINTNNQf
        },
        3344u => {
            Opcode.VRINTNNQh
        },
        3345u => {
            Opcode.VRINTNS
        },
        3346u => {
            Opcode.VRINTPD
        },
        3347u => {
            Opcode.VRINTPH
        },
        3348u => {
            Opcode.VRINTPNDf
        },
        3349u => {
            Opcode.VRINTPNDh
        },
        3350u => {
            Opcode.VRINTPNQf
        },
        3351u => {
            Opcode.VRINTPNQh
        },
        3352u => {
            Opcode.VRINTPS
        },
        3353u => {
            Opcode.VRINTRD
        },
        3354u => {
            Opcode.VRINTRH
        },
        3355u => {
            Opcode.VRINTRS
        },
        3356u => {
            Opcode.VRINTXD
        },
        3357u => {
            Opcode.VRINTXH
        },
        3358u => {
            Opcode.VRINTXNDf
        },
        3359u => {
            Opcode.VRINTXNDh
        },
        3360u => {
            Opcode.VRINTXNQf
        },
        3361u => {
            Opcode.VRINTXNQh
        },
        3362u => {
            Opcode.VRINTXS
        },
        3363u => {
            Opcode.VRINTZD
        },
        3364u => {
            Opcode.VRINTZH
        },
        3365u => {
            Opcode.VRINTZNDf
        },
        3366u => {
            Opcode.VRINTZNDh
        },
        3367u => {
            Opcode.VRINTZNQf
        },
        3368u => {
            Opcode.VRINTZNQh
        },
        3369u => {
            Opcode.VRINTZS
        },
        3370u => {
            Opcode.VRSHLsv16i8
        },
        3371u => {
            Opcode.VRSHLsv1i64
        },
        3372u => {
            Opcode.VRSHLsv2i32
        },
        3373u => {
            Opcode.VRSHLsv2i64
        },
        3374u => {
            Opcode.VRSHLsv4i16
        },
        3375u => {
            Opcode.VRSHLsv4i32
        },
        3376u => {
            Opcode.VRSHLsv8i16
        },
        3377u => {
            Opcode.VRSHLsv8i8
        },
        3378u => {
            Opcode.VRSHLuv16i8
        },
        3379u => {
            Opcode.VRSHLuv1i64
        },
        3380u => {
            Opcode.VRSHLuv2i32
        },
        3381u => {
            Opcode.VRSHLuv2i64
        },
        3382u => {
            Opcode.VRSHLuv4i16
        },
        3383u => {
            Opcode.VRSHLuv4i32
        },
        3384u => {
            Opcode.VRSHLuv8i16
        },
        3385u => {
            Opcode.VRSHLuv8i8
        },
        3386u => {
            Opcode.VRSHRNv2i32
        },
        3387u => {
            Opcode.VRSHRNv4i16
        },
        3388u => {
            Opcode.VRSHRNv8i8
        },
        3389u => {
            Opcode.VRSHRsv16i8
        },
        3390u => {
            Opcode.VRSHRsv1i64
        },
        3391u => {
            Opcode.VRSHRsv2i32
        },
        3392u => {
            Opcode.VRSHRsv2i64
        },
        3393u => {
            Opcode.VRSHRsv4i16
        },
        3394u => {
            Opcode.VRSHRsv4i32
        },
        3395u => {
            Opcode.VRSHRsv8i16
        },
        3396u => {
            Opcode.VRSHRsv8i8
        },
        3397u => {
            Opcode.VRSHRuv16i8
        },
        3398u => {
            Opcode.VRSHRuv1i64
        },
        3399u => {
            Opcode.VRSHRuv2i32
        },
        3400u => {
            Opcode.VRSHRuv2i64
        },
        3401u => {
            Opcode.VRSHRuv4i16
        },
        3402u => {
            Opcode.VRSHRuv4i32
        },
        3403u => {
            Opcode.VRSHRuv8i16
        },
        3404u => {
            Opcode.VRSHRuv8i8
        },
        3405u => {
            Opcode.VRSQRTEd
        },
        3406u => {
            Opcode.VRSQRTEfd
        },
        3407u => {
            Opcode.VRSQRTEfq
        },
        3408u => {
            Opcode.VRSQRTEhd
        },
        3409u => {
            Opcode.VRSQRTEhq
        },
        3410u => {
            Opcode.VRSQRTEq
        },
        3411u => {
            Opcode.VRSQRTSfd
        },
        3412u => {
            Opcode.VRSQRTSfq
        },
        3413u => {
            Opcode.VRSQRTShd
        },
        3414u => {
            Opcode.VRSQRTShq
        },
        3415u => {
            Opcode.VRSRAsv16i8
        },
        3416u => {
            Opcode.VRSRAsv1i64
        },
        3417u => {
            Opcode.VRSRAsv2i32
        },
        3418u => {
            Opcode.VRSRAsv2i64
        },
        3419u => {
            Opcode.VRSRAsv4i16
        },
        3420u => {
            Opcode.VRSRAsv4i32
        },
        3421u => {
            Opcode.VRSRAsv8i16
        },
        3422u => {
            Opcode.VRSRAsv8i8
        },
        3423u => {
            Opcode.VRSRAuv16i8
        },
        3424u => {
            Opcode.VRSRAuv1i64
        },
        3425u => {
            Opcode.VRSRAuv2i32
        },
        3426u => {
            Opcode.VRSRAuv2i64
        },
        3427u => {
            Opcode.VRSRAuv4i16
        },
        3428u => {
            Opcode.VRSRAuv4i32
        },
        3429u => {
            Opcode.VRSRAuv8i16
        },
        3430u => {
            Opcode.VRSRAuv8i8
        },
        3431u => {
            Opcode.VRSUBHNv2i32
        },
        3432u => {
            Opcode.VRSUBHNv4i16
        },
        3433u => {
            Opcode.VRSUBHNv8i8
        },
        3434u => {
            Opcode.VSCCLRMD
        },
        3435u => {
            Opcode.VSCCLRMS
        },
        3436u => {
            Opcode.VSDOTD
        },
        3437u => {
            Opcode.VSDOTDI
        },
        3438u => {
            Opcode.VSDOTQ
        },
        3439u => {
            Opcode.VSDOTQI
        },
        3440u => {
            Opcode.VSELEQD
        },
        3441u => {
            Opcode.VSELEQH
        },
        3442u => {
            Opcode.VSELEQS
        },
        3443u => {
            Opcode.VSELGED
        },
        3444u => {
            Opcode.VSELGEH
        },
        3445u => {
            Opcode.VSELGES
        },
        3446u => {
            Opcode.VSELGTD
        },
        3447u => {
            Opcode.VSELGTH
        },
        3448u => {
            Opcode.VSELGTS
        },
        3449u => {
            Opcode.VSELVSD
        },
        3450u => {
            Opcode.VSELVSH
        },
        3451u => {
            Opcode.VSELVSS
        },
        3452u => {
            Opcode.VSETLNi16
        },
        3453u => {
            Opcode.VSETLNi32
        },
        3454u => {
            Opcode.VSETLNi8
        },
        3455u => {
            Opcode.VSHLLi16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page27(value:USize):Opcode {
    match value do {
        3456u => {
            Opcode.VSHLLi32
        },
        3457u => {
            Opcode.VSHLLi8
        },
        3458u => {
            Opcode.VSHLLsv2i64
        },
        3459u => {
            Opcode.VSHLLsv4i32
        },
        3460u => {
            Opcode.VSHLLsv8i16
        },
        3461u => {
            Opcode.VSHLLuv2i64
        },
        3462u => {
            Opcode.VSHLLuv4i32
        },
        3463u => {
            Opcode.VSHLLuv8i16
        },
        3464u => {
            Opcode.VSHLiv16i8
        },
        3465u => {
            Opcode.VSHLiv1i64
        },
        3466u => {
            Opcode.VSHLiv2i32
        },
        3467u => {
            Opcode.VSHLiv2i64
        },
        3468u => {
            Opcode.VSHLiv4i16
        },
        3469u => {
            Opcode.VSHLiv4i32
        },
        3470u => {
            Opcode.VSHLiv8i16
        },
        3471u => {
            Opcode.VSHLiv8i8
        },
        3472u => {
            Opcode.VSHLsv16i8
        },
        3473u => {
            Opcode.VSHLsv1i64
        },
        3474u => {
            Opcode.VSHLsv2i32
        },
        3475u => {
            Opcode.VSHLsv2i64
        },
        3476u => {
            Opcode.VSHLsv4i16
        },
        3477u => {
            Opcode.VSHLsv4i32
        },
        3478u => {
            Opcode.VSHLsv8i16
        },
        3479u => {
            Opcode.VSHLsv8i8
        },
        3480u => {
            Opcode.VSHLuv16i8
        },
        3481u => {
            Opcode.VSHLuv1i64
        },
        3482u => {
            Opcode.VSHLuv2i32
        },
        3483u => {
            Opcode.VSHLuv2i64
        },
        3484u => {
            Opcode.VSHLuv4i16
        },
        3485u => {
            Opcode.VSHLuv4i32
        },
        3486u => {
            Opcode.VSHLuv8i16
        },
        3487u => {
            Opcode.VSHLuv8i8
        },
        3488u => {
            Opcode.VSHRNv2i32
        },
        3489u => {
            Opcode.VSHRNv4i16
        },
        3490u => {
            Opcode.VSHRNv8i8
        },
        3491u => {
            Opcode.VSHRsv16i8
        },
        3492u => {
            Opcode.VSHRsv1i64
        },
        3493u => {
            Opcode.VSHRsv2i32
        },
        3494u => {
            Opcode.VSHRsv2i64
        },
        3495u => {
            Opcode.VSHRsv4i16
        },
        3496u => {
            Opcode.VSHRsv4i32
        },
        3497u => {
            Opcode.VSHRsv8i16
        },
        3498u => {
            Opcode.VSHRsv8i8
        },
        3499u => {
            Opcode.VSHRuv16i8
        },
        3500u => {
            Opcode.VSHRuv1i64
        },
        3501u => {
            Opcode.VSHRuv2i32
        },
        3502u => {
            Opcode.VSHRuv2i64
        },
        3503u => {
            Opcode.VSHRuv4i16
        },
        3504u => {
            Opcode.VSHRuv4i32
        },
        3505u => {
            Opcode.VSHRuv8i16
        },
        3506u => {
            Opcode.VSHRuv8i8
        },
        3507u => {
            Opcode.VSHTOD
        },
        3508u => {
            Opcode.VSHTOH
        },
        3509u => {
            Opcode.VSHTOS
        },
        3510u => {
            Opcode.VSITOD
        },
        3511u => {
            Opcode.VSITOH
        },
        3512u => {
            Opcode.VSITOS
        },
        3513u => {
            Opcode.VSLIv16i8
        },
        3514u => {
            Opcode.VSLIv1i64
        },
        3515u => {
            Opcode.VSLIv2i32
        },
        3516u => {
            Opcode.VSLIv2i64
        },
        3517u => {
            Opcode.VSLIv4i16
        },
        3518u => {
            Opcode.VSLIv4i32
        },
        3519u => {
            Opcode.VSLIv8i16
        },
        3520u => {
            Opcode.VSLIv8i8
        },
        3521u => {
            Opcode.VSLTOD
        },
        3522u => {
            Opcode.VSLTOH
        },
        3523u => {
            Opcode.VSLTOS
        },
        3524u => {
            Opcode.VSMMLA
        },
        3525u => {
            Opcode.VSQRTD
        },
        3526u => {
            Opcode.VSQRTH
        },
        3527u => {
            Opcode.VSQRTS
        },
        3528u => {
            Opcode.VSRAsv16i8
        },
        3529u => {
            Opcode.VSRAsv1i64
        },
        3530u => {
            Opcode.VSRAsv2i32
        },
        3531u => {
            Opcode.VSRAsv2i64
        },
        3532u => {
            Opcode.VSRAsv4i16
        },
        3533u => {
            Opcode.VSRAsv4i32
        },
        3534u => {
            Opcode.VSRAsv8i16
        },
        3535u => {
            Opcode.VSRAsv8i8
        },
        3536u => {
            Opcode.VSRAuv16i8
        },
        3537u => {
            Opcode.VSRAuv1i64
        },
        3538u => {
            Opcode.VSRAuv2i32
        },
        3539u => {
            Opcode.VSRAuv2i64
        },
        3540u => {
            Opcode.VSRAuv4i16
        },
        3541u => {
            Opcode.VSRAuv4i32
        },
        3542u => {
            Opcode.VSRAuv8i16
        },
        3543u => {
            Opcode.VSRAuv8i8
        },
        3544u => {
            Opcode.VSRIv16i8
        },
        3545u => {
            Opcode.VSRIv1i64
        },
        3546u => {
            Opcode.VSRIv2i32
        },
        3547u => {
            Opcode.VSRIv2i64
        },
        3548u => {
            Opcode.VSRIv4i16
        },
        3549u => {
            Opcode.VSRIv4i32
        },
        3550u => {
            Opcode.VSRIv8i16
        },
        3551u => {
            Opcode.VSRIv8i8
        },
        3552u => {
            Opcode.VST1LNd16
        },
        3553u => {
            Opcode.VST1LNd16_UPD
        },
        3554u => {
            Opcode.VST1LNd32
        },
        3555u => {
            Opcode.VST1LNd32_UPD
        },
        3556u => {
            Opcode.VST1LNd8
        },
        3557u => {
            Opcode.VST1LNd8_UPD
        },
        3558u => {
            Opcode.VST1LNq16Pseudo
        },
        3559u => {
            Opcode.VST1LNq16Pseudo_UPD
        },
        3560u => {
            Opcode.VST1LNq32Pseudo
        },
        3561u => {
            Opcode.VST1LNq32Pseudo_UPD
        },
        3562u => {
            Opcode.VST1LNq8Pseudo
        },
        3563u => {
            Opcode.VST1LNq8Pseudo_UPD
        },
        3564u => {
            Opcode.VST1d16
        },
        3565u => {
            Opcode.VST1d16Q
        },
        3566u => {
            Opcode.VST1d16QPseudo
        },
        3567u => {
            Opcode.VST1d16QPseudoWB_fixed
        },
        3568u => {
            Opcode.VST1d16QPseudoWB_register
        },
        3569u => {
            Opcode.VST1d16Qwb_fixed
        },
        3570u => {
            Opcode.VST1d16Qwb_register
        },
        3571u => {
            Opcode.VST1d16T
        },
        3572u => {
            Opcode.VST1d16TPseudo
        },
        3573u => {
            Opcode.VST1d16TPseudoWB_fixed
        },
        3574u => {
            Opcode.VST1d16TPseudoWB_register
        },
        3575u => {
            Opcode.VST1d16Twb_fixed
        },
        3576u => {
            Opcode.VST1d16Twb_register
        },
        3577u => {
            Opcode.VST1d16wb_fixed
        },
        3578u => {
            Opcode.VST1d16wb_register
        },
        3579u => {
            Opcode.VST1d32
        },
        3580u => {
            Opcode.VST1d32Q
        },
        3581u => {
            Opcode.VST1d32QPseudo
        },
        3582u => {
            Opcode.VST1d32QPseudoWB_fixed
        },
        3583u => {
            Opcode.VST1d32QPseudoWB_register
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page28(value:USize):Opcode {
    match value do {
        3584u => {
            Opcode.VST1d32Qwb_fixed
        },
        3585u => {
            Opcode.VST1d32Qwb_register
        },
        3586u => {
            Opcode.VST1d32T
        },
        3587u => {
            Opcode.VST1d32TPseudo
        },
        3588u => {
            Opcode.VST1d32TPseudoWB_fixed
        },
        3589u => {
            Opcode.VST1d32TPseudoWB_register
        },
        3590u => {
            Opcode.VST1d32Twb_fixed
        },
        3591u => {
            Opcode.VST1d32Twb_register
        },
        3592u => {
            Opcode.VST1d32wb_fixed
        },
        3593u => {
            Opcode.VST1d32wb_register
        },
        3594u => {
            Opcode.VST1d64
        },
        3595u => {
            Opcode.VST1d64Q
        },
        3596u => {
            Opcode.VST1d64QPseudo
        },
        3597u => {
            Opcode.VST1d64QPseudoWB_fixed
        },
        3598u => {
            Opcode.VST1d64QPseudoWB_register
        },
        3599u => {
            Opcode.VST1d64Qwb_fixed
        },
        3600u => {
            Opcode.VST1d64Qwb_register
        },
        3601u => {
            Opcode.VST1d64T
        },
        3602u => {
            Opcode.VST1d64TPseudo
        },
        3603u => {
            Opcode.VST1d64TPseudoWB_fixed
        },
        3604u => {
            Opcode.VST1d64TPseudoWB_register
        },
        3605u => {
            Opcode.VST1d64Twb_fixed
        },
        3606u => {
            Opcode.VST1d64Twb_register
        },
        3607u => {
            Opcode.VST1d64wb_fixed
        },
        3608u => {
            Opcode.VST1d64wb_register
        },
        3609u => {
            Opcode.VST1d8
        },
        3610u => {
            Opcode.VST1d8Q
        },
        3611u => {
            Opcode.VST1d8QPseudo
        },
        3612u => {
            Opcode.VST1d8QPseudoWB_fixed
        },
        3613u => {
            Opcode.VST1d8QPseudoWB_register
        },
        3614u => {
            Opcode.VST1d8Qwb_fixed
        },
        3615u => {
            Opcode.VST1d8Qwb_register
        },
        3616u => {
            Opcode.VST1d8T
        },
        3617u => {
            Opcode.VST1d8TPseudo
        },
        3618u => {
            Opcode.VST1d8TPseudoWB_fixed
        },
        3619u => {
            Opcode.VST1d8TPseudoWB_register
        },
        3620u => {
            Opcode.VST1d8Twb_fixed
        },
        3621u => {
            Opcode.VST1d8Twb_register
        },
        3622u => {
            Opcode.VST1d8wb_fixed
        },
        3623u => {
            Opcode.VST1d8wb_register
        },
        3624u => {
            Opcode.VST1q16
        },
        3625u => {
            Opcode.VST1q16HighQPseudo
        },
        3626u => {
            Opcode.VST1q16HighQPseudo_UPD
        },
        3627u => {
            Opcode.VST1q16HighTPseudo
        },
        3628u => {
            Opcode.VST1q16HighTPseudo_UPD
        },
        3629u => {
            Opcode.VST1q16LowQPseudo_UPD
        },
        3630u => {
            Opcode.VST1q16LowTPseudo_UPD
        },
        3631u => {
            Opcode.VST1q16wb_fixed
        },
        3632u => {
            Opcode.VST1q16wb_register
        },
        3633u => {
            Opcode.VST1q32
        },
        3634u => {
            Opcode.VST1q32HighQPseudo
        },
        3635u => {
            Opcode.VST1q32HighQPseudo_UPD
        },
        3636u => {
            Opcode.VST1q32HighTPseudo
        },
        3637u => {
            Opcode.VST1q32HighTPseudo_UPD
        },
        3638u => {
            Opcode.VST1q32LowQPseudo_UPD
        },
        3639u => {
            Opcode.VST1q32LowTPseudo_UPD
        },
        3640u => {
            Opcode.VST1q32wb_fixed
        },
        3641u => {
            Opcode.VST1q32wb_register
        },
        3642u => {
            Opcode.VST1q64
        },
        3643u => {
            Opcode.VST1q64HighQPseudo
        },
        3644u => {
            Opcode.VST1q64HighQPseudo_UPD
        },
        3645u => {
            Opcode.VST1q64HighTPseudo
        },
        3646u => {
            Opcode.VST1q64HighTPseudo_UPD
        },
        3647u => {
            Opcode.VST1q64LowQPseudo_UPD
        },
        3648u => {
            Opcode.VST1q64LowTPseudo_UPD
        },
        3649u => {
            Opcode.VST1q64wb_fixed
        },
        3650u => {
            Opcode.VST1q64wb_register
        },
        3651u => {
            Opcode.VST1q8
        },
        3652u => {
            Opcode.VST1q8HighQPseudo
        },
        3653u => {
            Opcode.VST1q8HighQPseudo_UPD
        },
        3654u => {
            Opcode.VST1q8HighTPseudo
        },
        3655u => {
            Opcode.VST1q8HighTPseudo_UPD
        },
        3656u => {
            Opcode.VST1q8LowQPseudo_UPD
        },
        3657u => {
            Opcode.VST1q8LowTPseudo_UPD
        },
        3658u => {
            Opcode.VST1q8wb_fixed
        },
        3659u => {
            Opcode.VST1q8wb_register
        },
        3660u => {
            Opcode.VST2LNd16
        },
        3661u => {
            Opcode.VST2LNd16Pseudo
        },
        3662u => {
            Opcode.VST2LNd16Pseudo_UPD
        },
        3663u => {
            Opcode.VST2LNd16_UPD
        },
        3664u => {
            Opcode.VST2LNd32
        },
        3665u => {
            Opcode.VST2LNd32Pseudo
        },
        3666u => {
            Opcode.VST2LNd32Pseudo_UPD
        },
        3667u => {
            Opcode.VST2LNd32_UPD
        },
        3668u => {
            Opcode.VST2LNd8
        },
        3669u => {
            Opcode.VST2LNd8Pseudo
        },
        3670u => {
            Opcode.VST2LNd8Pseudo_UPD
        },
        3671u => {
            Opcode.VST2LNd8_UPD
        },
        3672u => {
            Opcode.VST2LNq16
        },
        3673u => {
            Opcode.VST2LNq16Pseudo
        },
        3674u => {
            Opcode.VST2LNq16Pseudo_UPD
        },
        3675u => {
            Opcode.VST2LNq16_UPD
        },
        3676u => {
            Opcode.VST2LNq32
        },
        3677u => {
            Opcode.VST2LNq32Pseudo
        },
        3678u => {
            Opcode.VST2LNq32Pseudo_UPD
        },
        3679u => {
            Opcode.VST2LNq32_UPD
        },
        3680u => {
            Opcode.VST2b16
        },
        3681u => {
            Opcode.VST2b16wb_fixed
        },
        3682u => {
            Opcode.VST2b16wb_register
        },
        3683u => {
            Opcode.VST2b32
        },
        3684u => {
            Opcode.VST2b32wb_fixed
        },
        3685u => {
            Opcode.VST2b32wb_register
        },
        3686u => {
            Opcode.VST2b8
        },
        3687u => {
            Opcode.VST2b8wb_fixed
        },
        3688u => {
            Opcode.VST2b8wb_register
        },
        3689u => {
            Opcode.VST2d16
        },
        3690u => {
            Opcode.VST2d16wb_fixed
        },
        3691u => {
            Opcode.VST2d16wb_register
        },
        3692u => {
            Opcode.VST2d32
        },
        3693u => {
            Opcode.VST2d32wb_fixed
        },
        3694u => {
            Opcode.VST2d32wb_register
        },
        3695u => {
            Opcode.VST2d8
        },
        3696u => {
            Opcode.VST2d8wb_fixed
        },
        3697u => {
            Opcode.VST2d8wb_register
        },
        3698u => {
            Opcode.VST2q16
        },
        3699u => {
            Opcode.VST2q16Pseudo
        },
        3700u => {
            Opcode.VST2q16PseudoWB_fixed
        },
        3701u => {
            Opcode.VST2q16PseudoWB_register
        },
        3702u => {
            Opcode.VST2q16wb_fixed
        },
        3703u => {
            Opcode.VST2q16wb_register
        },
        3704u => {
            Opcode.VST2q32
        },
        3705u => {
            Opcode.VST2q32Pseudo
        },
        3706u => {
            Opcode.VST2q32PseudoWB_fixed
        },
        3707u => {
            Opcode.VST2q32PseudoWB_register
        },
        3708u => {
            Opcode.VST2q32wb_fixed
        },
        3709u => {
            Opcode.VST2q32wb_register
        },
        3710u => {
            Opcode.VST2q8
        },
        3711u => {
            Opcode.VST2q8Pseudo
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page29(value:USize):Opcode {
    match value do {
        3712u => {
            Opcode.VST2q8PseudoWB_fixed
        },
        3713u => {
            Opcode.VST2q8PseudoWB_register
        },
        3714u => {
            Opcode.VST2q8wb_fixed
        },
        3715u => {
            Opcode.VST2q8wb_register
        },
        3716u => {
            Opcode.VST3LNd16
        },
        3717u => {
            Opcode.VST3LNd16Pseudo
        },
        3718u => {
            Opcode.VST3LNd16Pseudo_UPD
        },
        3719u => {
            Opcode.VST3LNd16_UPD
        },
        3720u => {
            Opcode.VST3LNd32
        },
        3721u => {
            Opcode.VST3LNd32Pseudo
        },
        3722u => {
            Opcode.VST3LNd32Pseudo_UPD
        },
        3723u => {
            Opcode.VST3LNd32_UPD
        },
        3724u => {
            Opcode.VST3LNd8
        },
        3725u => {
            Opcode.VST3LNd8Pseudo
        },
        3726u => {
            Opcode.VST3LNd8Pseudo_UPD
        },
        3727u => {
            Opcode.VST3LNd8_UPD
        },
        3728u => {
            Opcode.VST3LNq16
        },
        3729u => {
            Opcode.VST3LNq16Pseudo
        },
        3730u => {
            Opcode.VST3LNq16Pseudo_UPD
        },
        3731u => {
            Opcode.VST3LNq16_UPD
        },
        3732u => {
            Opcode.VST3LNq32
        },
        3733u => {
            Opcode.VST3LNq32Pseudo
        },
        3734u => {
            Opcode.VST3LNq32Pseudo_UPD
        },
        3735u => {
            Opcode.VST3LNq32_UPD
        },
        3736u => {
            Opcode.VST3d16
        },
        3737u => {
            Opcode.VST3d16Pseudo
        },
        3738u => {
            Opcode.VST3d16Pseudo_UPD
        },
        3739u => {
            Opcode.VST3d16_UPD
        },
        3740u => {
            Opcode.VST3d32
        },
        3741u => {
            Opcode.VST3d32Pseudo
        },
        3742u => {
            Opcode.VST3d32Pseudo_UPD
        },
        3743u => {
            Opcode.VST3d32_UPD
        },
        3744u => {
            Opcode.VST3d8
        },
        3745u => {
            Opcode.VST3d8Pseudo
        },
        3746u => {
            Opcode.VST3d8Pseudo_UPD
        },
        3747u => {
            Opcode.VST3d8_UPD
        },
        3748u => {
            Opcode.VST3q16
        },
        3749u => {
            Opcode.VST3q16Pseudo_UPD
        },
        3750u => {
            Opcode.VST3q16_UPD
        },
        3751u => {
            Opcode.VST3q16oddPseudo
        },
        3752u => {
            Opcode.VST3q16oddPseudo_UPD
        },
        3753u => {
            Opcode.VST3q32
        },
        3754u => {
            Opcode.VST3q32Pseudo_UPD
        },
        3755u => {
            Opcode.VST3q32_UPD
        },
        3756u => {
            Opcode.VST3q32oddPseudo
        },
        3757u => {
            Opcode.VST3q32oddPseudo_UPD
        },
        3758u => {
            Opcode.VST3q8
        },
        3759u => {
            Opcode.VST3q8Pseudo_UPD
        },
        3760u => {
            Opcode.VST3q8_UPD
        },
        3761u => {
            Opcode.VST3q8oddPseudo
        },
        3762u => {
            Opcode.VST3q8oddPseudo_UPD
        },
        3763u => {
            Opcode.VST4LNd16
        },
        3764u => {
            Opcode.VST4LNd16Pseudo
        },
        3765u => {
            Opcode.VST4LNd16Pseudo_UPD
        },
        3766u => {
            Opcode.VST4LNd16_UPD
        },
        3767u => {
            Opcode.VST4LNd32
        },
        3768u => {
            Opcode.VST4LNd32Pseudo
        },
        3769u => {
            Opcode.VST4LNd32Pseudo_UPD
        },
        3770u => {
            Opcode.VST4LNd32_UPD
        },
        3771u => {
            Opcode.VST4LNd8
        },
        3772u => {
            Opcode.VST4LNd8Pseudo
        },
        3773u => {
            Opcode.VST4LNd8Pseudo_UPD
        },
        3774u => {
            Opcode.VST4LNd8_UPD
        },
        3775u => {
            Opcode.VST4LNq16
        },
        3776u => {
            Opcode.VST4LNq16Pseudo
        },
        3777u => {
            Opcode.VST4LNq16Pseudo_UPD
        },
        3778u => {
            Opcode.VST4LNq16_UPD
        },
        3779u => {
            Opcode.VST4LNq32
        },
        3780u => {
            Opcode.VST4LNq32Pseudo
        },
        3781u => {
            Opcode.VST4LNq32Pseudo_UPD
        },
        3782u => {
            Opcode.VST4LNq32_UPD
        },
        3783u => {
            Opcode.VST4d16
        },
        3784u => {
            Opcode.VST4d16Pseudo
        },
        3785u => {
            Opcode.VST4d16Pseudo_UPD
        },
        3786u => {
            Opcode.VST4d16_UPD
        },
        3787u => {
            Opcode.VST4d32
        },
        3788u => {
            Opcode.VST4d32Pseudo
        },
        3789u => {
            Opcode.VST4d32Pseudo_UPD
        },
        3790u => {
            Opcode.VST4d32_UPD
        },
        3791u => {
            Opcode.VST4d8
        },
        3792u => {
            Opcode.VST4d8Pseudo
        },
        3793u => {
            Opcode.VST4d8Pseudo_UPD
        },
        3794u => {
            Opcode.VST4d8_UPD
        },
        3795u => {
            Opcode.VST4q16
        },
        3796u => {
            Opcode.VST4q16Pseudo_UPD
        },
        3797u => {
            Opcode.VST4q16_UPD
        },
        3798u => {
            Opcode.VST4q16oddPseudo
        },
        3799u => {
            Opcode.VST4q16oddPseudo_UPD
        },
        3800u => {
            Opcode.VST4q32
        },
        3801u => {
            Opcode.VST4q32Pseudo_UPD
        },
        3802u => {
            Opcode.VST4q32_UPD
        },
        3803u => {
            Opcode.VST4q32oddPseudo
        },
        3804u => {
            Opcode.VST4q32oddPseudo_UPD
        },
        3805u => {
            Opcode.VST4q8
        },
        3806u => {
            Opcode.VST4q8Pseudo_UPD
        },
        3807u => {
            Opcode.VST4q8_UPD
        },
        3808u => {
            Opcode.VST4q8oddPseudo
        },
        3809u => {
            Opcode.VST4q8oddPseudo_UPD
        },
        3810u => {
            Opcode.VSTMDDB_UPD
        },
        3811u => {
            Opcode.VSTMDIA
        },
        3812u => {
            Opcode.VSTMDIA_UPD
        },
        3813u => {
            Opcode.VSTMQIA
        },
        3814u => {
            Opcode.VSTMSDB_UPD
        },
        3815u => {
            Opcode.VSTMSIA
        },
        3816u => {
            Opcode.VSTMSIA_UPD
        },
        3817u => {
            Opcode.VSTRD
        },
        3818u => {
            Opcode.VSTRH
        },
        3819u => {
            Opcode.VSTRS
        },
        3820u => {
            Opcode.VSTR_FPCXTNS_off
        },
        3821u => {
            Opcode.VSTR_FPCXTNS_post
        },
        3822u => {
            Opcode.VSTR_FPCXTNS_pre
        },
        3823u => {
            Opcode.VSTR_FPCXTS_off
        },
        3824u => {
            Opcode.VSTR_FPCXTS_post
        },
        3825u => {
            Opcode.VSTR_FPCXTS_pre
        },
        3826u => {
            Opcode.VSTR_FPSCR_NZCVQC_off
        },
        3827u => {
            Opcode.VSTR_FPSCR_NZCVQC_post
        },
        3828u => {
            Opcode.VSTR_FPSCR_NZCVQC_pre
        },
        3829u => {
            Opcode.VSTR_FPSCR_off
        },
        3830u => {
            Opcode.VSTR_FPSCR_post
        },
        3831u => {
            Opcode.VSTR_FPSCR_pre
        },
        3832u => {
            Opcode.VSTR_P0_off
        },
        3833u => {
            Opcode.VSTR_P0_post
        },
        3834u => {
            Opcode.VSTR_P0_pre
        },
        3835u => {
            Opcode.VSTR_VPR_off
        },
        3836u => {
            Opcode.VSTR_VPR_post
        },
        3837u => {
            Opcode.VSTR_VPR_pre
        },
        3838u => {
            Opcode.VSUBD
        },
        3839u => {
            Opcode.VSUBH
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page30(value:USize):Opcode {
    match value do {
        3840u => {
            Opcode.VSUBHNv2i32
        },
        3841u => {
            Opcode.VSUBHNv4i16
        },
        3842u => {
            Opcode.VSUBHNv8i8
        },
        3843u => {
            Opcode.VSUBLsv2i64
        },
        3844u => {
            Opcode.VSUBLsv4i32
        },
        3845u => {
            Opcode.VSUBLsv8i16
        },
        3846u => {
            Opcode.VSUBLuv2i64
        },
        3847u => {
            Opcode.VSUBLuv4i32
        },
        3848u => {
            Opcode.VSUBLuv8i16
        },
        3849u => {
            Opcode.VSUBS
        },
        3850u => {
            Opcode.VSUBWsv2i64
        },
        3851u => {
            Opcode.VSUBWsv4i32
        },
        3852u => {
            Opcode.VSUBWsv8i16
        },
        3853u => {
            Opcode.VSUBWuv2i64
        },
        3854u => {
            Opcode.VSUBWuv4i32
        },
        3855u => {
            Opcode.VSUBWuv8i16
        },
        3856u => {
            Opcode.VSUBfd
        },
        3857u => {
            Opcode.VSUBfq
        },
        3858u => {
            Opcode.VSUBhd
        },
        3859u => {
            Opcode.VSUBhq
        },
        3860u => {
            Opcode.VSUBv16i8
        },
        3861u => {
            Opcode.VSUBv1i64
        },
        3862u => {
            Opcode.VSUBv2i32
        },
        3863u => {
            Opcode.VSUBv2i64
        },
        3864u => {
            Opcode.VSUBv4i16
        },
        3865u => {
            Opcode.VSUBv4i32
        },
        3866u => {
            Opcode.VSUBv8i16
        },
        3867u => {
            Opcode.VSUBv8i8
        },
        3868u => {
            Opcode.VSUDOTDI
        },
        3869u => {
            Opcode.VSUDOTQI
        },
        3870u => {
            Opcode.VSWPd
        },
        3871u => {
            Opcode.VSWPq
        },
        3872u => {
            Opcode.VTBL1
        },
        3873u => {
            Opcode.VTBL2
        },
        3874u => {
            Opcode.VTBL3
        },
        3875u => {
            Opcode.VTBL3Pseudo
        },
        3876u => {
            Opcode.VTBL4
        },
        3877u => {
            Opcode.VTBL4Pseudo
        },
        3878u => {
            Opcode.VTBX1
        },
        3879u => {
            Opcode.VTBX2
        },
        3880u => {
            Opcode.VTBX3
        },
        3881u => {
            Opcode.VTBX3Pseudo
        },
        3882u => {
            Opcode.VTBX4
        },
        3883u => {
            Opcode.VTBX4Pseudo
        },
        3884u => {
            Opcode.VTOSHD
        },
        3885u => {
            Opcode.VTOSHH
        },
        3886u => {
            Opcode.VTOSHS
        },
        3887u => {
            Opcode.VTOSIRD
        },
        3888u => {
            Opcode.VTOSIRH
        },
        3889u => {
            Opcode.VTOSIRS
        },
        3890u => {
            Opcode.VTOSIZD
        },
        3891u => {
            Opcode.VTOSIZH
        },
        3892u => {
            Opcode.VTOSIZS
        },
        3893u => {
            Opcode.VTOSLD
        },
        3894u => {
            Opcode.VTOSLH
        },
        3895u => {
            Opcode.VTOSLS
        },
        3896u => {
            Opcode.VTOUHD
        },
        3897u => {
            Opcode.VTOUHH
        },
        3898u => {
            Opcode.VTOUHS
        },
        3899u => {
            Opcode.VTOUIRD
        },
        3900u => {
            Opcode.VTOUIRH
        },
        3901u => {
            Opcode.VTOUIRS
        },
        3902u => {
            Opcode.VTOUIZD
        },
        3903u => {
            Opcode.VTOUIZH
        },
        3904u => {
            Opcode.VTOUIZS
        },
        3905u => {
            Opcode.VTOULD
        },
        3906u => {
            Opcode.VTOULH
        },
        3907u => {
            Opcode.VTOULS
        },
        3908u => {
            Opcode.VTRNd16
        },
        3909u => {
            Opcode.VTRNd32
        },
        3910u => {
            Opcode.VTRNd8
        },
        3911u => {
            Opcode.VTRNq16
        },
        3912u => {
            Opcode.VTRNq32
        },
        3913u => {
            Opcode.VTRNq8
        },
        3914u => {
            Opcode.VTSTv16i8
        },
        3915u => {
            Opcode.VTSTv2i32
        },
        3916u => {
            Opcode.VTSTv4i16
        },
        3917u => {
            Opcode.VTSTv4i32
        },
        3918u => {
            Opcode.VTSTv8i16
        },
        3919u => {
            Opcode.VTSTv8i8
        },
        3920u => {
            Opcode.VUDOTD
        },
        3921u => {
            Opcode.VUDOTDI
        },
        3922u => {
            Opcode.VUDOTQ
        },
        3923u => {
            Opcode.VUDOTQI
        },
        3924u => {
            Opcode.VUHTOD
        },
        3925u => {
            Opcode.VUHTOH
        },
        3926u => {
            Opcode.VUHTOS
        },
        3927u => {
            Opcode.VUITOD
        },
        3928u => {
            Opcode.VUITOH
        },
        3929u => {
            Opcode.VUITOS
        },
        3930u => {
            Opcode.VULTOD
        },
        3931u => {
            Opcode.VULTOH
        },
        3932u => {
            Opcode.VULTOS
        },
        3933u => {
            Opcode.VUMMLA
        },
        3934u => {
            Opcode.VUSDOTD
        },
        3935u => {
            Opcode.VUSDOTDI
        },
        3936u => {
            Opcode.VUSDOTQ
        },
        3937u => {
            Opcode.VUSDOTQI
        },
        3938u => {
            Opcode.VUSMMLA
        },
        3939u => {
            Opcode.VUZPd16
        },
        3940u => {
            Opcode.VUZPd8
        },
        3941u => {
            Opcode.VUZPq16
        },
        3942u => {
            Opcode.VUZPq32
        },
        3943u => {
            Opcode.VUZPq8
        },
        3944u => {
            Opcode.VZIPd16
        },
        3945u => {
            Opcode.VZIPd8
        },
        3946u => {
            Opcode.VZIPq16
        },
        3947u => {
            Opcode.VZIPq32
        },
        3948u => {
            Opcode.VZIPq8
        },
        3949u => {
            Opcode.sysLDMDA
        },
        3950u => {
            Opcode.sysLDMDA_UPD
        },
        3951u => {
            Opcode.sysLDMDB
        },
        3952u => {
            Opcode.sysLDMDB_UPD
        },
        3953u => {
            Opcode.sysLDMIA
        },
        3954u => {
            Opcode.sysLDMIA_UPD
        },
        3955u => {
            Opcode.sysLDMIB
        },
        3956u => {
            Opcode.sysLDMIB_UPD
        },
        3957u => {
            Opcode.sysSTMDA
        },
        3958u => {
            Opcode.sysSTMDA_UPD
        },
        3959u => {
            Opcode.sysSTMDB
        },
        3960u => {
            Opcode.sysSTMDB_UPD
        },
        3961u => {
            Opcode.sysSTMIA
        },
        3962u => {
            Opcode.sysSTMIA_UPD
        },
        3963u => {
            Opcode.sysSTMIB
        },
        3964u => {
            Opcode.sysSTMIB_UPD
        },
        3965u => {
            Opcode.t2ADCri
        },
        3966u => {
            Opcode.t2ADCrr
        },
        3967u => {
            Opcode.t2ADCrs
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page31(value:USize):Opcode {
    match value do {
        3968u => {
            Opcode.t2ADDri
        },
        3969u => {
            Opcode.t2ADDri12
        },
        3970u => {
            Opcode.t2ADDrr
        },
        3971u => {
            Opcode.t2ADDrs
        },
        3972u => {
            Opcode.t2ADDspImm
        },
        3973u => {
            Opcode.t2ADDspImm12
        },
        3974u => {
            Opcode.t2ADR
        },
        3975u => {
            Opcode.t2ANDri
        },
        3976u => {
            Opcode.t2ANDrr
        },
        3977u => {
            Opcode.t2ANDrs
        },
        3978u => {
            Opcode.t2ASRri
        },
        3979u => {
            Opcode.t2ASRrr
        },
        3980u => {
            Opcode.t2AUT
        },
        3981u => {
            Opcode.t2AUTG
        },
        3982u => {
            Opcode.t2B
        },
        3983u => {
            Opcode.t2BFC
        },
        3984u => {
            Opcode.t2BFI
        },
        3985u => {
            Opcode.t2BFLi
        },
        3986u => {
            Opcode.t2BFLr
        },
        3987u => {
            Opcode.t2BFi
        },
        3988u => {
            Opcode.t2BFic
        },
        3989u => {
            Opcode.t2BFr
        },
        3990u => {
            Opcode.t2BICri
        },
        3991u => {
            Opcode.t2BICrr
        },
        3992u => {
            Opcode.t2BICrs
        },
        3993u => {
            Opcode.t2BTI
        },
        3994u => {
            Opcode.t2BXAUT
        },
        3995u => {
            Opcode.t2BXJ
        },
        3996u => {
            Opcode.t2Bcc
        },
        3997u => {
            Opcode.t2CDP
        },
        3998u => {
            Opcode.t2CDP2
        },
        3999u => {
            Opcode.t2CLREX
        },
        4000u => {
            Opcode.t2CLRM
        },
        4001u => {
            Opcode.t2CLZ
        },
        4002u => {
            Opcode.t2CMNri
        },
        4003u => {
            Opcode.t2CMNzrr
        },
        4004u => {
            Opcode.t2CMNzrs
        },
        4005u => {
            Opcode.t2CMPri
        },
        4006u => {
            Opcode.t2CMPrr
        },
        4007u => {
            Opcode.t2CMPrs
        },
        4008u => {
            Opcode.t2CPS1p
        },
        4009u => {
            Opcode.t2CPS2p
        },
        4010u => {
            Opcode.t2CPS3p
        },
        4011u => {
            Opcode.t2CRC32B
        },
        4012u => {
            Opcode.t2CRC32CB
        },
        4013u => {
            Opcode.t2CRC32CH
        },
        4014u => {
            Opcode.t2CRC32CW
        },
        4015u => {
            Opcode.t2CRC32H
        },
        4016u => {
            Opcode.t2CRC32W
        },
        4017u => {
            Opcode.t2CSEL
        },
        4018u => {
            Opcode.t2CSINC
        },
        4019u => {
            Opcode.t2CSINV
        },
        4020u => {
            Opcode.t2CSNEG
        },
        4021u => {
            Opcode.t2DBG
        },
        4022u => {
            Opcode.t2DCPS1
        },
        4023u => {
            Opcode.t2DCPS2
        },
        4024u => {
            Opcode.t2DCPS3
        },
        4025u => {
            Opcode.t2DLS
        },
        4026u => {
            Opcode.t2DMB
        },
        4027u => {
            Opcode.t2DSB
        },
        4028u => {
            Opcode.t2EORri
        },
        4029u => {
            Opcode.t2EORrr
        },
        4030u => {
            Opcode.t2EORrs
        },
        4031u => {
            Opcode.t2HINT
        },
        4032u => {
            Opcode.t2HVC
        },
        4033u => {
            Opcode.t2ISB
        },
        4034u => {
            Opcode.t2IT
        },
        4035u => {
            Opcode.t2Int_eh_sjlj_setjmp
        },
        4036u => {
            Opcode.t2Int_eh_sjlj_setjmp_nofp
        },
        4037u => {
            Opcode.t2LDA
        },
        4038u => {
            Opcode.t2LDAB
        },
        4039u => {
            Opcode.t2LDAEX
        },
        4040u => {
            Opcode.t2LDAEXB
        },
        4041u => {
            Opcode.t2LDAEXD
        },
        4042u => {
            Opcode.t2LDAEXH
        },
        4043u => {
            Opcode.t2LDAH
        },
        4044u => {
            Opcode.t2LDC2L_OFFSET
        },
        4045u => {
            Opcode.t2LDC2L_OPTION
        },
        4046u => {
            Opcode.t2LDC2L_POST
        },
        4047u => {
            Opcode.t2LDC2L_PRE
        },
        4048u => {
            Opcode.t2LDC2_OFFSET
        },
        4049u => {
            Opcode.t2LDC2_OPTION
        },
        4050u => {
            Opcode.t2LDC2_POST
        },
        4051u => {
            Opcode.t2LDC2_PRE
        },
        4052u => {
            Opcode.t2LDCL_OFFSET
        },
        4053u => {
            Opcode.t2LDCL_OPTION
        },
        4054u => {
            Opcode.t2LDCL_POST
        },
        4055u => {
            Opcode.t2LDCL_PRE
        },
        4056u => {
            Opcode.t2LDC_OFFSET
        },
        4057u => {
            Opcode.t2LDC_OPTION
        },
        4058u => {
            Opcode.t2LDC_POST
        },
        4059u => {
            Opcode.t2LDC_PRE
        },
        4060u => {
            Opcode.t2LDMDB
        },
        4061u => {
            Opcode.t2LDMDB_UPD
        },
        4062u => {
            Opcode.t2LDMIA
        },
        4063u => {
            Opcode.t2LDMIA_UPD
        },
        4064u => {
            Opcode.t2LDRBT
        },
        4065u => {
            Opcode.t2LDRB_POST
        },
        4066u => {
            Opcode.t2LDRB_PRE
        },
        4067u => {
            Opcode.t2LDRBi12
        },
        4068u => {
            Opcode.t2LDRBi8
        },
        4069u => {
            Opcode.t2LDRBpci
        },
        4070u => {
            Opcode.t2LDRBs
        },
        4071u => {
            Opcode.t2LDRD_POST
        },
        4072u => {
            Opcode.t2LDRD_PRE
        },
        4073u => {
            Opcode.t2LDRDi8
        },
        4074u => {
            Opcode.t2LDREX
        },
        4075u => {
            Opcode.t2LDREXB
        },
        4076u => {
            Opcode.t2LDREXD
        },
        4077u => {
            Opcode.t2LDREXH
        },
        4078u => {
            Opcode.t2LDRHT
        },
        4079u => {
            Opcode.t2LDRH_POST
        },
        4080u => {
            Opcode.t2LDRH_PRE
        },
        4081u => {
            Opcode.t2LDRHi12
        },
        4082u => {
            Opcode.t2LDRHi8
        },
        4083u => {
            Opcode.t2LDRHpci
        },
        4084u => {
            Opcode.t2LDRHs
        },
        4085u => {
            Opcode.t2LDRSBT
        },
        4086u => {
            Opcode.t2LDRSB_POST
        },
        4087u => {
            Opcode.t2LDRSB_PRE
        },
        4088u => {
            Opcode.t2LDRSBi12
        },
        4089u => {
            Opcode.t2LDRSBi8
        },
        4090u => {
            Opcode.t2LDRSBpci
        },
        4091u => {
            Opcode.t2LDRSBs
        },
        4092u => {
            Opcode.t2LDRSHT
        },
        4093u => {
            Opcode.t2LDRSH_POST
        },
        4094u => {
            Opcode.t2LDRSH_PRE
        },
        4095u => {
            Opcode.t2LDRSHi12
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page32(value:USize):Opcode {
    match value do {
        4096u => {
            Opcode.t2LDRSHi8
        },
        4097u => {
            Opcode.t2LDRSHpci
        },
        4098u => {
            Opcode.t2LDRSHs
        },
        4099u => {
            Opcode.t2LDRT
        },
        4100u => {
            Opcode.t2LDR_POST
        },
        4101u => {
            Opcode.t2LDR_PRE
        },
        4102u => {
            Opcode.t2LDRi12
        },
        4103u => {
            Opcode.t2LDRi8
        },
        4104u => {
            Opcode.t2LDRpci
        },
        4105u => {
            Opcode.t2LDRs
        },
        4106u => {
            Opcode.t2LE
        },
        4107u => {
            Opcode.t2LEUpdate
        },
        4108u => {
            Opcode.t2LSLri
        },
        4109u => {
            Opcode.t2LSLrr
        },
        4110u => {
            Opcode.t2LSRri
        },
        4111u => {
            Opcode.t2LSRrr
        },
        4112u => {
            Opcode.t2MCR
        },
        4113u => {
            Opcode.t2MCR2
        },
        4114u => {
            Opcode.t2MCRR
        },
        4115u => {
            Opcode.t2MCRR2
        },
        4116u => {
            Opcode.t2MLA
        },
        4117u => {
            Opcode.t2MLS
        },
        4118u => {
            Opcode.t2MOVTi16
        },
        4119u => {
            Opcode.t2MOVi
        },
        4120u => {
            Opcode.t2MOVi16
        },
        4121u => {
            Opcode.t2MOVr
        },
        4122u => {
            Opcode.t2MOVsra_glue
        },
        4123u => {
            Opcode.t2MOVsrl_glue
        },
        4124u => {
            Opcode.t2MRC
        },
        4125u => {
            Opcode.t2MRC2
        },
        4126u => {
            Opcode.t2MRRC
        },
        4127u => {
            Opcode.t2MRRC2
        },
        4128u => {
            Opcode.t2MRS_AR
        },
        4129u => {
            Opcode.t2MRS_M
        },
        4130u => {
            Opcode.t2MRSbanked
        },
        4131u => {
            Opcode.t2MRSsys_AR
        },
        4132u => {
            Opcode.t2MSR_AR
        },
        4133u => {
            Opcode.t2MSR_M
        },
        4134u => {
            Opcode.t2MSRbanked
        },
        4135u => {
            Opcode.t2MUL
        },
        4136u => {
            Opcode.t2MVNi
        },
        4137u => {
            Opcode.t2MVNr
        },
        4138u => {
            Opcode.t2MVNs
        },
        4139u => {
            Opcode.t2ORNri
        },
        4140u => {
            Opcode.t2ORNrr
        },
        4141u => {
            Opcode.t2ORNrs
        },
        4142u => {
            Opcode.t2ORRri
        },
        4143u => {
            Opcode.t2ORRrr
        },
        4144u => {
            Opcode.t2ORRrs
        },
        4145u => {
            Opcode.t2PAC
        },
        4146u => {
            Opcode.t2PACBTI
        },
        4147u => {
            Opcode.t2PACG
        },
        4148u => {
            Opcode.t2PKHBT
        },
        4149u => {
            Opcode.t2PKHTB
        },
        4150u => {
            Opcode.t2PLDWi12
        },
        4151u => {
            Opcode.t2PLDWi8
        },
        4152u => {
            Opcode.t2PLDWs
        },
        4153u => {
            Opcode.t2PLDi12
        },
        4154u => {
            Opcode.t2PLDi8
        },
        4155u => {
            Opcode.t2PLDpci
        },
        4156u => {
            Opcode.t2PLDs
        },
        4157u => {
            Opcode.t2PLIi12
        },
        4158u => {
            Opcode.t2PLIi8
        },
        4159u => {
            Opcode.t2PLIpci
        },
        4160u => {
            Opcode.t2PLIs
        },
        4161u => {
            Opcode.t2QADD
        },
        4162u => {
            Opcode.t2QADD16
        },
        4163u => {
            Opcode.t2QADD8
        },
        4164u => {
            Opcode.t2QASX
        },
        4165u => {
            Opcode.t2QDADD
        },
        4166u => {
            Opcode.t2QDSUB
        },
        4167u => {
            Opcode.t2QSAX
        },
        4168u => {
            Opcode.t2QSUB
        },
        4169u => {
            Opcode.t2QSUB16
        },
        4170u => {
            Opcode.t2QSUB8
        },
        4171u => {
            Opcode.t2RBIT
        },
        4172u => {
            Opcode.t2REV
        },
        4173u => {
            Opcode.t2REV16
        },
        4174u => {
            Opcode.t2REVSH
        },
        4175u => {
            Opcode.t2RFEDB
        },
        4176u => {
            Opcode.t2RFEDBW
        },
        4177u => {
            Opcode.t2RFEIA
        },
        4178u => {
            Opcode.t2RFEIAW
        },
        4179u => {
            Opcode.t2RORri
        },
        4180u => {
            Opcode.t2RORrr
        },
        4181u => {
            Opcode.t2RRX
        },
        4182u => {
            Opcode.t2RSBri
        },
        4183u => {
            Opcode.t2RSBrr
        },
        4184u => {
            Opcode.t2RSBrs
        },
        4185u => {
            Opcode.t2SADD16
        },
        4186u => {
            Opcode.t2SADD8
        },
        4187u => {
            Opcode.t2SASX
        },
        4188u => {
            Opcode.t2SB
        },
        4189u => {
            Opcode.t2SBCri
        },
        4190u => {
            Opcode.t2SBCrr
        },
        4191u => {
            Opcode.t2SBCrs
        },
        4192u => {
            Opcode.t2SBFX
        },
        4193u => {
            Opcode.t2SDIV
        },
        4194u => {
            Opcode.t2SEL
        },
        4195u => {
            Opcode.t2SETPAN
        },
        4196u => {
            Opcode.t2SG
        },
        4197u => {
            Opcode.t2SHADD16
        },
        4198u => {
            Opcode.t2SHADD8
        },
        4199u => {
            Opcode.t2SHASX
        },
        4200u => {
            Opcode.t2SHSAX
        },
        4201u => {
            Opcode.t2SHSUB16
        },
        4202u => {
            Opcode.t2SHSUB8
        },
        4203u => {
            Opcode.t2SMC
        },
        4204u => {
            Opcode.t2SMLABB
        },
        4205u => {
            Opcode.t2SMLABT
        },
        4206u => {
            Opcode.t2SMLAD
        },
        4207u => {
            Opcode.t2SMLADX
        },
        4208u => {
            Opcode.t2SMLAL
        },
        4209u => {
            Opcode.t2SMLALBB
        },
        4210u => {
            Opcode.t2SMLALBT
        },
        4211u => {
            Opcode.t2SMLALD
        },
        4212u => {
            Opcode.t2SMLALDX
        },
        4213u => {
            Opcode.t2SMLALTB
        },
        4214u => {
            Opcode.t2SMLALTT
        },
        4215u => {
            Opcode.t2SMLATB
        },
        4216u => {
            Opcode.t2SMLATT
        },
        4217u => {
            Opcode.t2SMLAWB
        },
        4218u => {
            Opcode.t2SMLAWT
        },
        4219u => {
            Opcode.t2SMLSD
        },
        4220u => {
            Opcode.t2SMLSDX
        },
        4221u => {
            Opcode.t2SMLSLD
        },
        4222u => {
            Opcode.t2SMLSLDX
        },
        4223u => {
            Opcode.t2SMMLA
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page33(value:USize):Opcode {
    match value do {
        4224u => {
            Opcode.t2SMMLAR
        },
        4225u => {
            Opcode.t2SMMLS
        },
        4226u => {
            Opcode.t2SMMLSR
        },
        4227u => {
            Opcode.t2SMMUL
        },
        4228u => {
            Opcode.t2SMMULR
        },
        4229u => {
            Opcode.t2SMUAD
        },
        4230u => {
            Opcode.t2SMUADX
        },
        4231u => {
            Opcode.t2SMULBB
        },
        4232u => {
            Opcode.t2SMULBT
        },
        4233u => {
            Opcode.t2SMULL
        },
        4234u => {
            Opcode.t2SMULTB
        },
        4235u => {
            Opcode.t2SMULTT
        },
        4236u => {
            Opcode.t2SMULWB
        },
        4237u => {
            Opcode.t2SMULWT
        },
        4238u => {
            Opcode.t2SMUSD
        },
        4239u => {
            Opcode.t2SMUSDX
        },
        4240u => {
            Opcode.t2SRSDB
        },
        4241u => {
            Opcode.t2SRSDB_UPD
        },
        4242u => {
            Opcode.t2SRSIA
        },
        4243u => {
            Opcode.t2SRSIA_UPD
        },
        4244u => {
            Opcode.t2SSAT
        },
        4245u => {
            Opcode.t2SSAT16
        },
        4246u => {
            Opcode.t2SSAX
        },
        4247u => {
            Opcode.t2SSUB16
        },
        4248u => {
            Opcode.t2SSUB8
        },
        4249u => {
            Opcode.t2STC2L_OFFSET
        },
        4250u => {
            Opcode.t2STC2L_OPTION
        },
        4251u => {
            Opcode.t2STC2L_POST
        },
        4252u => {
            Opcode.t2STC2L_PRE
        },
        4253u => {
            Opcode.t2STC2_OFFSET
        },
        4254u => {
            Opcode.t2STC2_OPTION
        },
        4255u => {
            Opcode.t2STC2_POST
        },
        4256u => {
            Opcode.t2STC2_PRE
        },
        4257u => {
            Opcode.t2STCL_OFFSET
        },
        4258u => {
            Opcode.t2STCL_OPTION
        },
        4259u => {
            Opcode.t2STCL_POST
        },
        4260u => {
            Opcode.t2STCL_PRE
        },
        4261u => {
            Opcode.t2STC_OFFSET
        },
        4262u => {
            Opcode.t2STC_OPTION
        },
        4263u => {
            Opcode.t2STC_POST
        },
        4264u => {
            Opcode.t2STC_PRE
        },
        4265u => {
            Opcode.t2STL
        },
        4266u => {
            Opcode.t2STLB
        },
        4267u => {
            Opcode.t2STLEX
        },
        4268u => {
            Opcode.t2STLEXB
        },
        4269u => {
            Opcode.t2STLEXD
        },
        4270u => {
            Opcode.t2STLEXH
        },
        4271u => {
            Opcode.t2STLH
        },
        4272u => {
            Opcode.t2STMDB
        },
        4273u => {
            Opcode.t2STMDB_UPD
        },
        4274u => {
            Opcode.t2STMIA
        },
        4275u => {
            Opcode.t2STMIA_UPD
        },
        4276u => {
            Opcode.t2STRBT
        },
        4277u => {
            Opcode.t2STRB_POST
        },
        4278u => {
            Opcode.t2STRB_PRE
        },
        4279u => {
            Opcode.t2STRBi12
        },
        4280u => {
            Opcode.t2STRBi8
        },
        4281u => {
            Opcode.t2STRBs
        },
        4282u => {
            Opcode.t2STRD_POST
        },
        4283u => {
            Opcode.t2STRD_PRE
        },
        4284u => {
            Opcode.t2STRDi8
        },
        4285u => {
            Opcode.t2STREX
        },
        4286u => {
            Opcode.t2STREXB
        },
        4287u => {
            Opcode.t2STREXD
        },
        4288u => {
            Opcode.t2STREXH
        },
        4289u => {
            Opcode.t2STRHT
        },
        4290u => {
            Opcode.t2STRH_POST
        },
        4291u => {
            Opcode.t2STRH_PRE
        },
        4292u => {
            Opcode.t2STRHi12
        },
        4293u => {
            Opcode.t2STRHi8
        },
        4294u => {
            Opcode.t2STRHs
        },
        4295u => {
            Opcode.t2STRT
        },
        4296u => {
            Opcode.t2STR_POST
        },
        4297u => {
            Opcode.t2STR_PRE
        },
        4298u => {
            Opcode.t2STRi12
        },
        4299u => {
            Opcode.t2STRi8
        },
        4300u => {
            Opcode.t2STRs
        },
        4301u => {
            Opcode.t2SUBS_PC_LR
        },
        4302u => {
            Opcode.t2SUBri
        },
        4303u => {
            Opcode.t2SUBri12
        },
        4304u => {
            Opcode.t2SUBrr
        },
        4305u => {
            Opcode.t2SUBrs
        },
        4306u => {
            Opcode.t2SUBspImm
        },
        4307u => {
            Opcode.t2SUBspImm12
        },
        4308u => {
            Opcode.t2SXTAB
        },
        4309u => {
            Opcode.t2SXTAB16
        },
        4310u => {
            Opcode.t2SXTAH
        },
        4311u => {
            Opcode.t2SXTB
        },
        4312u => {
            Opcode.t2SXTB16
        },
        4313u => {
            Opcode.t2SXTH
        },
        4314u => {
            Opcode.t2TBB
        },
        4315u => {
            Opcode.t2TBH
        },
        4316u => {
            Opcode.t2TEQri
        },
        4317u => {
            Opcode.t2TEQrr
        },
        4318u => {
            Opcode.t2TEQrs
        },
        4319u => {
            Opcode.t2TSB
        },
        4320u => {
            Opcode.t2TSTri
        },
        4321u => {
            Opcode.t2TSTrr
        },
        4322u => {
            Opcode.t2TSTrs
        },
        4323u => {
            Opcode.t2TT
        },
        4324u => {
            Opcode.t2TTA
        },
        4325u => {
            Opcode.t2TTAT
        },
        4326u => {
            Opcode.t2TTT
        },
        4327u => {
            Opcode.t2UADD16
        },
        4328u => {
            Opcode.t2UADD8
        },
        4329u => {
            Opcode.t2UASX
        },
        4330u => {
            Opcode.t2UBFX
        },
        4331u => {
            Opcode.t2UDF
        },
        4332u => {
            Opcode.t2UDIV
        },
        4333u => {
            Opcode.t2UHADD16
        },
        4334u => {
            Opcode.t2UHADD8
        },
        4335u => {
            Opcode.t2UHASX
        },
        4336u => {
            Opcode.t2UHSAX
        },
        4337u => {
            Opcode.t2UHSUB16
        },
        4338u => {
            Opcode.t2UHSUB8
        },
        4339u => {
            Opcode.t2UMAAL
        },
        4340u => {
            Opcode.t2UMLAL
        },
        4341u => {
            Opcode.t2UMULL
        },
        4342u => {
            Opcode.t2UQADD16
        },
        4343u => {
            Opcode.t2UQADD8
        },
        4344u => {
            Opcode.t2UQASX
        },
        4345u => {
            Opcode.t2UQSAX
        },
        4346u => {
            Opcode.t2UQSUB16
        },
        4347u => {
            Opcode.t2UQSUB8
        },
        4348u => {
            Opcode.t2USAD8
        },
        4349u => {
            Opcode.t2USADA8
        },
        4350u => {
            Opcode.t2USAT
        },
        4351u => {
            Opcode.t2USAT16
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id_page34(value:USize):Opcode {
    match value do {
        4352u => {
            Opcode.t2USAX
        },
        4353u => {
            Opcode.t2USUB16
        },
        4354u => {
            Opcode.t2USUB8
        },
        4355u => {
            Opcode.t2UXTAB
        },
        4356u => {
            Opcode.t2UXTAB16
        },
        4357u => {
            Opcode.t2UXTAH
        },
        4358u => {
            Opcode.t2UXTB
        },
        4359u => {
            Opcode.t2UXTB16
        },
        4360u => {
            Opcode.t2UXTH
        },
        4361u => {
            Opcode.t2WLS
        },
        4362u => {
            Opcode.tADC
        },
        4363u => {
            Opcode.tADDhirr
        },
        4364u => {
            Opcode.tADDi3
        },
        4365u => {
            Opcode.tADDi8
        },
        4366u => {
            Opcode.tADDrSP
        },
        4367u => {
            Opcode.tADDrSPi
        },
        4368u => {
            Opcode.tADDrr
        },
        4369u => {
            Opcode.tADDspi
        },
        4370u => {
            Opcode.tADDspr
        },
        4371u => {
            Opcode.tADR
        },
        4372u => {
            Opcode.tAND
        },
        4373u => {
            Opcode.tASRri
        },
        4374u => {
            Opcode.tASRrr
        },
        4375u => {
            Opcode.tB
        },
        4376u => {
            Opcode.tBIC
        },
        4377u => {
            Opcode.tBKPT
        },
        4378u => {
            Opcode.tBL
        },
        4379u => {
            Opcode.tBLXNSr
        },
        4380u => {
            Opcode.tBLXi
        },
        4381u => {
            Opcode.tBLXr
        },
        4382u => {
            Opcode.tBX
        },
        4383u => {
            Opcode.tBXNS
        },
        4384u => {
            Opcode.tBcc
        },
        4385u => {
            Opcode.tCBNZ
        },
        4386u => {
            Opcode.tCBZ
        },
        4387u => {
            Opcode.tCMNz
        },
        4388u => {
            Opcode.tCMPhir
        },
        4389u => {
            Opcode.tCMPi8
        },
        4390u => {
            Opcode.tCMPr
        },
        4391u => {
            Opcode.tCPS
        },
        4392u => {
            Opcode.tEOR
        },
        4393u => {
            Opcode.tHINT
        },
        4394u => {
            Opcode.tHLT
        },
        4395u => {
            Opcode.tInt_WIN_eh_sjlj_longjmp
        },
        4396u => {
            Opcode.tInt_eh_sjlj_longjmp
        },
        4397u => {
            Opcode.tInt_eh_sjlj_setjmp
        },
        4398u => {
            Opcode.tLDMIA
        },
        4399u => {
            Opcode.tLDRBi
        },
        4400u => {
            Opcode.tLDRBr
        },
        4401u => {
            Opcode.tLDRHi
        },
        4402u => {
            Opcode.tLDRHr
        },
        4403u => {
            Opcode.tLDRSB
        },
        4404u => {
            Opcode.tLDRSH
        },
        4405u => {
            Opcode.tLDRi
        },
        4406u => {
            Opcode.tLDRpci
        },
        4407u => {
            Opcode.tLDRr
        },
        4408u => {
            Opcode.tLDRspi
        },
        4409u => {
            Opcode.tLSLri
        },
        4410u => {
            Opcode.tLSLrr
        },
        4411u => {
            Opcode.tLSRri
        },
        4412u => {
            Opcode.tLSRrr
        },
        4413u => {
            Opcode.tMOVSr
        },
        4414u => {
            Opcode.tMOVi8
        },
        4415u => {
            Opcode.tMOVr
        },
        4416u => {
            Opcode.tMUL
        },
        4417u => {
            Opcode.tMVN
        },
        4418u => {
            Opcode.tORR
        },
        4419u => {
            Opcode.tPICADD
        },
        4420u => {
            Opcode.tPOP
        },
        4421u => {
            Opcode.tPUSH
        },
        4422u => {
            Opcode.tREV
        },
        4423u => {
            Opcode.tREV16
        },
        4424u => {
            Opcode.tREVSH
        },
        4425u => {
            Opcode.tROR
        },
        4426u => {
            Opcode.tRSB
        },
        4427u => {
            Opcode.tSBC
        },
        4428u => {
            Opcode.tSETEND
        },
        4429u => {
            Opcode.tSTMIA_UPD
        },
        4430u => {
            Opcode.tSTRBi
        },
        4431u => {
            Opcode.tSTRBr
        },
        4432u => {
            Opcode.tSTRHi
        },
        4433u => {
            Opcode.tSTRHr
        },
        4434u => {
            Opcode.tSTRi
        },
        4435u => {
            Opcode.tSTRr
        },
        4436u => {
            Opcode.tSTRspi
        },
        4437u => {
            Opcode.tSUBi3
        },
        4438u => {
            Opcode.tSUBi8
        },
        4439u => {
            Opcode.tSUBrr
        },
        4440u => {
            Opcode.tSUBspi
        },
        4441u => {
            Opcode.tSVC
        },
        4442u => {
            Opcode.tSXTB
        },
        4443u => {
            Opcode.tSXTH
        },
        4444u => {
            Opcode.tTRAP
        },
        4445u => {
            Opcode.tTST
        },
        4446u => {
            Opcode.tUDF
        },
        4447u => {
            Opcode.tUXTB
        },
        4448u => {
            Opcode.tUXTH
        },
        4449u => {
            Opcode.t__brkdiv0
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func opcode_from_id(value:USize):Opcode {
    match value / 128u do {
        0u => {
            opcode_from_id_page0(value)
        },
        1u => {
            opcode_from_id_page1(value)
        },
        2u => {
            opcode_from_id_page2(value)
        },
        3u => {
            opcode_from_id_page3(value)
        },
        4u => {
            opcode_from_id_page4(value)
        },
        5u => {
            opcode_from_id_page5(value)
        },
        6u => {
            opcode_from_id_page6(value)
        },
        7u => {
            opcode_from_id_page7(value)
        },
        8u => {
            opcode_from_id_page8(value)
        },
        9u => {
            opcode_from_id_page9(value)
        },
        10u => {
            opcode_from_id_page10(value)
        },
        11u => {
            opcode_from_id_page11(value)
        },
        12u => {
            opcode_from_id_page12(value)
        },
        13u => {
            opcode_from_id_page13(value)
        },
        14u => {
            opcode_from_id_page14(value)
        },
        15u => {
            opcode_from_id_page15(value)
        },
        16u => {
            opcode_from_id_page16(value)
        },
        17u => {
            opcode_from_id_page17(value)
        },
        18u => {
            opcode_from_id_page18(value)
        },
        19u => {
            opcode_from_id_page19(value)
        },
        20u => {
            opcode_from_id_page20(value)
        },
        21u => {
            opcode_from_id_page21(value)
        },
        22u => {
            opcode_from_id_page22(value)
        },
        23u => {
            opcode_from_id_page23(value)
        },
        24u => {
            opcode_from_id_page24(value)
        },
        25u => {
            opcode_from_id_page25(value)
        },
        26u => {
            opcode_from_id_page26(value)
        },
        27u => {
            opcode_from_id_page27(value)
        },
        28u => {
            opcode_from_id_page28(value)
        },
        29u => {
            opcode_from_id_page29(value)
        },
        30u => {
            opcode_from_id_page30(value)
        },
        31u => {
            opcode_from_id_page31(value)
        },
        32u => {
            opcode_from_id_page32(value)
        },
        33u => {
            opcode_from_id_page33(value)
        },
        34u => {
            opcode_from_id_page34(value)
        },
        _ => {
            Opcode.Unknown
        },
    }
};
func instruction_count():USize {
    4450u
};
export {
    opcode_from_id,
    instruction_count
};
