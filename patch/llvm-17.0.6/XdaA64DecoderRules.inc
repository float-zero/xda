// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Runtime helper bindings from LLVM 17 AArch64Disassembler.cpp.
std::optional<std::string> lowerA64DecodeHelper(RecordKeeper &RK,StringRef Method) {
  struct WholeInstructionRule { StringLiteral Helper, Function; };
  const WholeInstructionRule Whole[]={
    {"DecodeFMOVLaneInstruction","fmov_lane"},
    {"DecodeThreeAddrSRegInstruction","three_addr_sreg"},
    {"DecodeMoveImmInstruction","move_imm"},
    {"DecodeUnsignedLdStInstruction","unsigned_ldst"},
    {"DecodeSignedLdStInstruction","signed_ldst"},
    {"DecodeExclusiveLdStInstruction","exclusive_ldst"},
    {"DecodePairLdStInstruction","pair_ldst"},
    {"DecodeAuthLoadInstruction","auth_load"},
    {"DecodeAddSubERegInstruction","addsub_erx"},
    {"DecodeLogicalImmInstruction","logical_imm"},
    {"DecodeModImmInstruction","mod_imm"},
    {"DecodeModImmTiedInstruction","mod_imm_tied"},
    {"DecodeAdrInstruction","adr"},
    {"DecodeAddSubImmShift","add_sub_imm_shift"},
    {"DecodeTestAndBranch","test_and_branch"},
    {"DecodeSyspXzrInstruction","sysp_xzr"},
    {"DecodeSVELogicalImmInstruction","sve_logical_imm"},
    {"DecodeCPYMemOpInstruction","cpy_memop"},
    {"DecodeSETMemOpInstruction","set_memop"},
    {"DecodePRFMRegInstruction","prfm_reg"},
  };
  for (const auto &R:Whole)
    if (Method==R.Helper) return ("engine."+R.Function+"(ctx, mi)").str();

  if (Method=="DecodeSystemPStateImm0_15Instruction" ||
      Method=="DecodeSystemPStateImm0_1Instruction")
    return Method.contains("0_15")?"engine.sys_pstate(ctx, mi, false)":
                                   "engine.sys_pstate(ctx, mi, true)";
  if (Method=="DecodeUnconditionalBranch") return "engine.push_signed(mi, ctx.insn & 67108863u, 26u)";
  if (Method=="DecodePCRelLabel19") return "engine.push_signed(mi, tmp, 19u)";
  if (Method=="DecodeMRSSystemRegister" || Method=="DecodeMSRSystemRegister")
    return "engine.push_decoded_immediate(mi, tmp)";
  if (Method=="DecodeMemExtend") return "engine.decode_mem_extend(mi, tmp)";
  if (Method=="DecodeMatrixTileListRegisterClass")
    return "engine.decode_matrix_tile_list(mi, tmp)";
  if (Method=="DecodeSVEIncDecImm") return "engine.push_decoded_immediate(mi, tmp + 1u)";
  if (Method=="DecodeFixedPointScaleImm32") return "engine.push_decoded_immediate(mi, 64u - (tmp | 32u))";
  if (Method=="DecodeFixedPointScaleImm64") return "engine.push_decoded_immediate(mi, 64u - tmp)";
  if (Method=="DecodeSVCROp") {
    std::string Expr;
    for (const auto *R:RK.getAllDerivedDefinitions("SVCR")) {
      auto *Bits=R->getValueAsBitsInit("Encoding");
      unsigned Value=0;
      for (unsigned I=0;I<Bits->getNumBits();++I) {
        auto *B=dyn_cast<BitInit>(Bits->getBit(I));
        if (!B || I>=3) PrintFatalError("xda: invalid SVCR encoding");
        if (B->getValue()) Value|=1u<<I;
      }
      if (!Expr.empty()) Expr+=" or ";
      Expr+="tmp == "+utostr(Value)+"u";
    }
    if (Expr.empty()) return std::nullopt;
    return "if "+Expr+" then { engine.push_decoded_immediate(mi, tmp) } else { engine.ST_FAIL }";
  }

  for (StringRef Prefix:{"DecodeSImm<","DecodeImm8OptLsl<","DecodeMatrixTile<"}) {
    if (!Method.starts_with(Prefix)) continue;
    StringRef Value=Method.drop_front(Prefix.size());
    unsigned Width=0;
    if (!Value.consume_back(">") || Value.getAsInteger(10,Width)) return std::nullopt;
    if (Prefix=="DecodeSImm<" && Width>0 && Width<32)
      return "engine.simm_dec(tmp, "+utostr(Width)+"u, mi)";
    if (Prefix=="DecodeImm8OptLsl<" && (Width==8||Width==16||Width==32||Width==64))
      return "engine.decode_imm8_lsl(mi, tmp, "+utostr(Width)+"u)";
    if (Prefix=="DecodeMatrixTile<" && Width<=4)
      return "engine.matrix_tile(ctx, "+utostr(Width)+"u, tmp, mi)";
    return std::nullopt;
  }

  for (StringRef Prefix:{"DecodeVecShiftL","DecodeVecShiftR"}) {
    if (!Method.starts_with(Prefix)) continue;
    StringRef WidthString=Method.drop_front(Prefix.size());
    const bool Narrow=WidthString.consume_back("ImmNarrow");
    if (!Narrow && !WidthString.consume_back("Imm")) return std::nullopt;
    unsigned Width=0;
    if (WidthString.getAsInteger(10,Width) || (Width!=8 && Width!=16 && Width!=32 && Width!=64))
      return std::nullopt;
    if (Prefix=="DecodeVecShiftL" && !Narrow)
      return "engine.push_decoded_immediate(mi, (tmp + "+utostr(Width)+"u) & "+utostr(Width-1)+"u)";
    if (Prefix=="DecodeVecShiftR")
      return "engine.push_decoded_immediate(mi, "+utostr(Width)+"u - (tmp | "+utostr(Narrow?Width/2:0)+"u))";
    return std::nullopt;
  }

  struct RegisterRule { StringLiteral HelperClass, RuntimeClass; unsigned Limit, Stride, Offset; };
  const RegisterRule Registers[]={
    {"FPR128","FPR128",31,1,0},{"FPR128_lo","FPR128",15,1,0},
    {"FPR64","FPR64",31,1,0},{"FPR32","FPR32",31,1,0},
    {"FPR16","FPR16",31,1,0},{"FPR8","FPR8",31,1,0},
    {"GPR64common","GPR64common",30,1,0},{"GPR64","GPR64",31,1,0},
    {"GPR64sp","GPR64sp",31,1,0},{"GPR32","GPR32",31,1,0},{"GPR32sp","GPR32sp",31,1,0},
    {"MatrixIndexGPR32_8_11","MatrixIndexGPR32_8_11",3,1,0},
    {"MatrixIndexGPR32_12_15","MatrixIndexGPR32_12_15",3,1,0},
    {"ZPR","ZPR",31,1,0},{"ZPR_4b","ZPR",15,1,0},{"ZPR_3b","ZPR",7,1,0},
    {"ZPR2","ZPR2",31,1,0},{"ZPR3","ZPR3",31,1,0},{"ZPR4","ZPR4",31,1,0},
    {"ZPR2Mul2","ZPR2",15,2,0},{"ZPR4Mul4","ZPR4",7,4,0},
    {"ZPR2Strided","ZPR2Strided",15,1,0},{"ZPR4Strided","ZPR4Strided",7,1,0},
    {"PPR","PPR",15,1,0},{"PPR_3b","PPR",7,1,0},{"PPR_p8to15","PPR",7,1,8},
    {"PPR2","PPR2",15,1,0},{"PPR2Mul2","PPR2",7,2,0},
    {"QQ","QQ",31,1,0},{"QQQ","QQQ",31,1,0},{"QQQQ","QQQQ",31,1,0},
    {"DD","DD",31,1,0},{"DDD","DDD",31,1,0},{"DDDD","DDDD",31,1,0},
  };
  if (Method.consume_front("Decode") && Method.consume_back("RegisterClass")) {
    if (Method=="GPR64x8Class") return "engine.decode_gpr64_x8(ctx, tmp, mi)";
    if (Method=="WSeqPairsClass" || Method=="XSeqPairsClass")
      return "engine.seq_pairs(ctx, lowered.RegisterClass."+Method.str()+", tmp, mi)";
    for (const auto &R:Registers)
      if (Method==R.HelperClass)
        return "engine.decode_register_run(ctx, lowered.RegisterClass."+R.RuntimeClass.str()+", tmp, "+
          utostr(R.Limit)+"u, "+utostr(R.Stride)+"u, "+utostr(R.Offset)+"u, mi)";
  }
  return std::nullopt;
}

std::string a64DecoderFeature(const Init *Value,const std::map<const Record *,unsigned> &Indices,
                              StringRef Bits="ctx.feats") {
  if (const auto *Def=dyn_cast<DefInit>(Value)) {
    auto Feature=Indices.find(Def->getDef());
    if (Feature==Indices.end()) PrintFatalError("xda: unknown decoder feature atom");
    auto ID=utostr(Feature->second)+"u";
    return "("+ID+" < "+Bits.str()+".len and "+Bits.str()+"["+ID+"] != 0ub)";
  }
  const auto *Dag=dyn_cast<DagInit>(Value);
  const auto *Op=Dag?dyn_cast<DefInit>(Dag->getOperator()):nullptr;
  if (!Op) PrintFatalError("xda: invalid decoder feature expression");
  auto Kind=Op->getDef()->getName();
  if (Kind=="not" && Dag->getNumArgs()==1)
    return "(not "+a64DecoderFeature(Dag->getArg(0),Indices,Bits)+")";
  if ((Kind!="all_of" && Kind!="any_of") || !Dag->getNumArgs())
    PrintFatalError("xda: unsupported decoder feature expression");
  std::string Result="(";
  for (const auto *Arg:Dag->getArgs()) {
    if (Result.size()>1u) Result+=Kind=="all_of"?" and ":" or ";
    Result+=a64DecoderFeature(Arg,Indices,Bits);
  }
  return Result+")";
}

void EmitA64DecodeFinalizers(CodeGenTarget &Target,raw_ostream &OS) {
  // AArch64Disassembler::getInstruction inserts semantic operands omitted
  // from encoding before returning the completed MC instruction.
  std::vector<unsigned> IDs;
  const auto &Instructions=Target.getInstructionsByEnumValue();
  for (unsigned ID=0;ID<Instructions.size();++ID) {
    const auto &I=*Instructions[ID];
    std::vector<std::string> Calls;
    for (const auto &Operand:I.Operands) {
      const Record *R=Operand.Rec;
      if (R->isSubClassOf("RegisterOperand")) R=R->getValueAsDef("RegClass");
      StringRef Implicit;
      if (R->isSubClassOf("RegisterClass")) {
        auto Name=R->getName();
        if (Name=="MPR") Implicit="ZA";
        if (Name=="MPR8") Implicit="ZAB0";
        if (Name=="ZTR") Implicit="ZT0";
      }
      auto Index=utostr(Operand.MIOperandNo)+"u";
      if (!Implicit.empty()) {
        auto Register=utostr(a64RegisterID(Target,Implicit))+"u";
        Calls.push_back("engine.insert_implicit_reg(mi, "+Index+", "+Register+")");
      } else if (R->getValue("OperandType") &&
                 R->getValueAsString("OperandType")=="OPERAND_IMPLICIT_IMM_0")
        Calls.push_back("engine.insert_implicit_zero(mi, "+Index+")");
    }
    if (I.TheDef->isSubClassOf("sme_spill_fill_base")) {
      unsigned Slice=0;
      if (!I.Operands.hasOperandNamed("imm4",Slice))
        PrintFatalError("xda: SME spill/fill lacks explicit slice operand");
      Calls.push_back("engine.repeat_decoded_imm(mi, "+
                      utostr(I.Operands[Slice].MIOperandNo)+"u)");
    }
    if (Calls.empty()) continue;
    IDs.push_back(ID);
    OS<<"func finalize_"<<ID<<"(mi:model.Mc, status:USize):USize {\n";
    for (StringRef Call:Calls)
      OS<<"if not "<<Call<<" then { return engine.ST_FAIL; };\n";
    OS<<"status };\n";
  }
  for (unsigned Start=0;Start<IDs.size();Start+=64) {
    OS<<"func finalize_page"<<Start<<"(mi:model.Mc, status:USize):USize { match mi.opcode do {\n";
    for (unsigned I=Start;I<IDs.size()&&I<Start+64;++I)
      OS<<IDs[I]<<"u => { finalize_"<<IDs[I]<<"(mi, status) },\n";
    OS<<"_ => { status }, } };\n";
  }
  OS<<"func finalize(ctx:engine.Ctx, mi:model.Mc, status:USize):USize {\n";
  for (unsigned Start=0;Start<IDs.size();Start+=64)
    OS<<"if mi.opcode <= "<<IDs[std::min<size_t>(Start+63,IDs.size()-1)]
      <<"u then { return finalize_page"<<Start<<"(mi, status); };\n";
  OS<<"status };\n";
}

void EmitA64RecordDecoder(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  if (T.getName()!="AArch64") PrintFatalError("xda: A64 record decoder requires AArch64");
  auto Model=llvm::xda::collectDecoderModel(RK,"AArch64");
  std::vector<std::vector<uint64_t>> Tables(2);
  for (const auto &Table:Model.Tables) {
    if (Table.Width!=32 || (!Table.Namespace.empty() && Table.Namespace!="Fallback"))
      PrintFatalError("xda: unexpected A64 decoder namespace or width");
    auto &TableBytes=Tables[Table.Namespace.empty()?0:1];
    if (!TableBytes.empty()) PrintFatalError("xda: duplicate A64 decoder namespace");
    TableBytes.assign(Table.Bytes.begin(),Table.Bytes.end());
  }
  if (Tables[0].empty() || Tables[1].empty()) PrintFatalError("xda: incomplete A64 decoder tables");
  OS<<"# GENERATED from LLVM 17.0.6 DecoderEmitter records.\n"
      "import { U64 } from \"builtins\";\n"
      "import engine from \"../../isa/aarch64/decode\";\n"
      "import model from \"../../core/mc\";\n"
      "import lowered from \"./helpers\";\n"
      "const retry_decode:USize = 3u;\n";
  auto Features=RK.getAllDerivedDefinitions("SubtargetFeature");
  llvm::sort(Features,LessRecord());
  std::map<const Record *,unsigned> FeatureIDs;
  for (unsigned I=0;I<Features.size();++I) FeatureIDs[Features[I]]=I;
  for (unsigned ID=0;ID<Model.PredicateEncodings.size();++ID) {
    std::string Expr;
    for (const auto *Pred:Model.PredicateEncodings[ID]->getValueAsListOfDefs("Predicates")) {
      if (!Pred->getValue("AssemblerMatcherPredicate")) continue;
      const auto *Value=Pred->getValue("AssemblerCondDag");
      if (!Value || !isa<DagInit>(Value->getValue())) continue;
      if (!Expr.empty()) Expr+=" and ";
      Expr+=a64DecoderFeature(Value->getValue(),FeatureIDs);
    }
    if (Expr.empty()) PrintFatalError("xda: unbound decoder predicate");
    OS<<"func predicate"<<ID<<"(ctx:engine.Ctx):Bool { "<<Expr<<" };\n";
  }
  for (unsigned ID=0;ID<Model.Programs.size();++ID) {
    OS<<"func operands"<<ID<<"(ctx:engine.Ctx, mi:model.Mc):USize {\n"
        "let status = engine.ST_SUCCESS; let tmp = 0u;\n";
    unsigned Serial=0;
    for (const auto &Op:Model.Programs[ID]) {
      bool Whole=Op.Fields.empty() && !Op.Helper.empty();
      if (!Whole) {
        OS<<"tmp = "<<Op.InitialValue<<"u;\n";
        for (const auto &Field:Op.Fields) {
          if (Field.Offset+Field.Width>64) PrintFatalError("xda: invalid A64 decoded operand projection");
          OS<<"tmp = tmp | ("<<a64Field(Field.Base,Field.Width)<<" << "<<Field.Offset<<"u);\n";
        }
      }
      if (Op.Helper.empty()) {
        OS<<"mi.push_imm(tmp as U64);\n";
      } else {
        auto Expr=lowerA64DecodeHelper(RK,Op.Helper);
        if (!Expr) PrintFatalError("xda: unlowered A64 decode helper "+Twine(Op.Helper));
        auto Result="decoded"+utostr(Serial++);
        OS<<"let "<<Result<<" = "<<*Expr<<";\n"
           <<"if "<<Result<<" == engine.ST_FAIL then { return "
           <<(Op.Complete?"engine.ST_FAIL":"retry_decode")<<"; };\n"
           <<"if "<<Result<<" == engine.ST_SOFT_FAIL then { status = "<<Result<<"; };\n";
      }
      if (Whole) break;
    }
    OS<<"status };\n";
  }
  EmitA64DecodeFinalizers(T,OS);
  EmitA64NativeTables(Tables,OS,Model.PredicateEncodings.size(),Model.Programs.size());
  errs()<<"xda: direct A64 decoder programs="<<Model.Programs.size()
        <<" predicates="<<Model.PredicateEncodings.size()<<"\n";
}

static TableGen::Emitter::Opt A64RecordDecoder(
    "gen-xda-a64-record-decoder",EmitFormattedXS<EmitA64RecordDecoder>,
    "Compile LLVM A64 decoder filters and operand bindings into direct XS");
