// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include "XdaRiscVObjectSource.inc"
namespace {
template <typename Lookup>
void emitRiscVObjectLowering(RecordKeeper &RK, CodeGenTarget &Target, Lookup Opcode,
                             raw_ostream &OS) {
  const auto Parser = rvObjectSource(RK, "AsmParser", "RISCVAsmParser.cpp");
  const auto Encoder = rvObjectSource(RK, "MCTargetDesc", "RISCVMCCodeEmitter.cpp");
  const auto ELF = rvObjectSource(RK, "MCTargetDesc", "RISCVELFObjectWriter.cpp");
  const auto ParserDispatch =
      rvObjectSwitch(rvObjectBody(Parser, "boolRISCVAsmParser::processInstruction("),
                     "switch(Inst.getOpcode())", "Inst.setLoc(IDLoc);switch(Inst.getOpcode())",
                     "emitToStreamer(Out,Inst);returnfalse;");
  const auto ParserCases = rvObjectCases(ParserDispatch, "caseRISCV::", true);
  const auto EncodeCases = rvObjectCases(
      rvObjectSwitch(rvObjectBody(Encoder, "voidRISCVMCCodeEmitter::encodeInstruction("),
                     "switch(MI.getOpcode())",
                     "constMCInstrDesc&Desc=MCII.get(MI.getOpcode());unsignedSize=Desc.getSize();switch(MI.getOpcode())",
                     "switch(Size){default:llvm_unreachable(\"Unhandled encodeInstruction length!\");"
                     "case2:{uint16_tBits=getBinaryCodeForInstr(MI,Fixups,STI);"
                     "support::endian::write<uint16_t>(CB,Bits,support::little);break;}"
                     "case4:{uint32_tBits=getBinaryCodeForInstr(MI,Fixups,STI);"
                     "support::endian::write(CB,Bits,support::little);break;}}++MCNumEmitted;"), "caseRISCV::");
  // Check the path into the target expression switch and the fixup emission
  // after it. A valid case alone cannot rule out an overwrite outside the switch.
  const auto Fixups = rvObjectCases(
      rvObjectSwitch(rvObjectBody(Encoder, "unsignedRISCVMCCodeEmitter::getImmOpValue("),
                     "switch(RVExpr->getKind())",
                     "boolEnableRelax=STI.hasFeature(RISCV::FeatureRelax);constMCOperand&MO=MI.getOperand(OpNo);"
                     "MCInstrDescconst&Desc=MCII.get(MI.getOpcode());unsignedMIFrm=RISCVII::getFormat(Desc.TSFlags);"
                     "if(MO.isImm())returnMO.getImm();assert(MO.isExpr()&&"
                     "\"getImmOpValue expects only expressions or immediates\");constMCExpr*Expr=MO.getExpr();"
                     "MCExpr::ExprKindKind=Expr->getKind();RISCV::FixupsFixupKind=RISCV::fixup_riscv_invalid;"
                     "boolRelaxCandidate=false;if(Kind==MCExpr::Target){"
                     "constRISCVMCExpr*RVExpr=cast<RISCVMCExpr>(Expr);switch(RVExpr->getKind())",
                     "}elseif(Kind==MCExpr::SymbolRef&&cast<MCSymbolRefExpr>(Expr)->getKind()==MCSymbolRefExpr::VK_None){"
                     "if(MIFrm==RISCVII::InstFormatJ){FixupKind=RISCV::fixup_riscv_jal;}"
                     "elseif(MIFrm==RISCVII::InstFormatB){FixupKind=RISCV::fixup_riscv_branch;}"
                     "elseif(MIFrm==RISCVII::InstFormatCJ){FixupKind=RISCV::fixup_riscv_rvc_jump;}"
                     "elseif(MIFrm==RISCVII::InstFormatCB){FixupKind=RISCV::fixup_riscv_rvc_branch;}"
                     "elseif(MIFrm==RISCVII::InstFormatI){FixupKind=RISCV::fixup_riscv_12_i;}}"
                     "assert(FixupKind!=RISCV::fixup_riscv_invalid&&\"Unhandled expression!\");"
                     "Fixups.push_back(MCFixup::create(0,Expr,MCFixupKind(FixupKind),MI.getLoc()));"
                     "++MCNumFixups;if(EnableRelax&&RelaxCandidate){constMCConstantExpr*Dummy=MCConstantExpr::create(0,Ctx);"
                     "Fixups.push_back(MCFixup::create(0,Dummy,MCFixupKind(RISCV::fixup_riscv_relax),MI.getLoc()));"
                     "++MCNumFixups;}return0;"), "caseRISCVMCExpr::");
  const auto ELFBody = rvObjectBody(ELF, "unsignedRISCVELFObjectWriter::getRelocType(");
  // Ordinary fixups reach the switch selected by their PC-relative flag.
  constexpr StringLiteral ELFPrelude =
      "constMCExpr*Expr=Fixup.getValue();unsignedKind=Fixup.getTargetKind();"
      "if(Kind>=FirstLiteralRelocationKind)returnKind-FirstLiteralRelocationKind;";
  if (!ELFBody.starts_with(ELFPrelude) ||
      !ELFBody.drop_front(ELFPrelude.size()).starts_with("if(IsPCRel){"))
    rvObjectError("getRelocType fixup dispatch");
  const auto PCRelativeBody = rvObjectBody(ELFBody, "if(IsPCRel)");
  const auto AbsoluteBody = ELFBody.drop_front(
      PCRelativeBody.data() - ELFBody.data() + PCRelativeBody.size() + 1);
  const auto PCRelativeRelocs = rvObjectCases(
      rvObjectSwitch(PCRelativeBody, "switch(Kind)", "switch(Kind)", ""), "caseRISCV::");
  const auto AbsoluteRelocs = rvObjectCases(
      rvObjectSwitch(AbsoluteBody, "switch(Kind)", "switch(Kind)", ""), "caseRISCV::");
  const auto Relocation = [&](StringRef Fixup, bool PCRelative) {
    const auto Name = ("fixup_riscv_" + Fixup).str();
    return rvObjectMatch(rvObjectCase(PCRelative ? PCRelativeRelocs : AbsoluteRelocs, Name),
                         "^returnELF::(R_RISCV_[A-Z0-9_]+);$", Name)[1];
  };
  const auto Variant = [&](StringRef Kind) {
    return Relocation(rvObjectMatch(rvObjectCase(Fixups, Kind),
        R"(^FixupKind=RISCV::fixup_riscv_([a-z0-9_]+);(RelaxCandidate=true;)?break;$)",
        Kind)[1], true);
  };
  const auto Pair = rvObjectBody(Parser, "voidRISCVAsmParser::emitAuipcInstPair(");
  const auto AddressPair = rvObjectMatch(Pair,
      R"(^MCContext&Ctx=getContext\(\);MCSymbol\*TmpLabel=Ctx\.createNamedTempSymbol\("pcrel_hi"\);)"
      R"(Out\.emitLabel\(TmpLabel\);constRISCVMCExpr\*SymbolHi=RISCVMCExpr::create\(Symbol,VKHi,Ctx\);)"
      R"(emitToStreamer\(Out,MCInstBuilder\(RISCV::([A-Za-z0-9_]+)\)\.addOperand\(TmpReg\)\.addExpr\(SymbolHi\)\);)"
      R"(constMCExpr\*RefToLinkTmpLabel=RISCVMCExpr::create\(MCSymbolRefExpr::create\(TmpLabel,Ctx\),)"
      R"(RISCVMCExpr::(VK_RISCV_[A-Z_]+),Ctx\);emitToStreamer\(Out,MCInstBuilder\(SecondOpcode\))"
      R"(\.addOperand\(DestReg\)\.addOperand\(TmpReg\)\.addExpr\(RefToLinkTmpLabel\)\);$)",
      "emitAuipcInstPair anchor or operand binding");
  const auto High = AddressPair[1], LoVariant = AddressPair[2];
  const auto Call = rvObjectBody(Encoder, "voidRISCVMCCodeEmitter::expandFunctionCall(");
  const auto CallPair = rvObjectMatch(Call,
      R"(^MCInstTmpInst;MCOperandFunc;MCRegisterRa;if)"
      R"((\(MI\.getOpcode\(\)==RISCV::[A-Za-z0-9_]+\)\{Func=MI\.getOperand\([0-9]\);)"
      R"(Ra=(RISCV::[A-Za-z0-9_]+|MI\.getOperand\([0-9]\)\.getReg\(\));\}(elseif)?)+)"
      R"(uint32_tBinary;assert\(Func\.isExpr\(\)&&"Expected expression"\);constMCExpr\*CallExpr=Func\.getExpr\(\);)"
      R"(TmpInst=MCInstBuilder\(RISCV::([A-Za-z0-9_]+)\)\.addReg\(Ra\)\.addExpr\(CallExpr\);)"
      R"(Binary=getBinaryCodeForInstr\(TmpInst,Fixups,STI\);support::endian::write\(CB,Binary,support::little\);)"
      R"(if\((MI\.getOpcode\(\)==RISCV::[A-Za-z0-9_]+(\|\|MI\.getOpcode\(\)==RISCV::[A-Za-z0-9_]+)*)\))"
      R"(TmpInst=MCInstBuilder\(RISCV::([A-Za-z0-9_]+)\)\.addReg\(RISCV::([A-Za-z0-9_]+)\)\.addReg\(Ra\)\.addImm\(0\);)"
      R"(elseTmpInst=MCInstBuilder\(RISCV::([A-Za-z0-9_]+)\)\.addReg\(Ra\)\.addReg\(Ra\)\.addImm\(0\);)"
      R"(Binary=getBinaryCodeForInstr\(TmpInst,Fixups,STI\);support::endian::write\(CB,Binary,support::little\);$)",
      "expandFunctionCall instruction or link branch binding");
  const auto CallHigh = CallPair[4], CallLow = CallPair[9], UnlinkedReg = CallPair[8];
  SmallVector<StringRef> LinkTests;
  CallPair[5].split(LinkTests, "||");
  if (CallPair[7] != CallLow || Variant("VK_RISCV_CALL") != "R_RISCV_CALL_PLT" ||
      Variant("VK_RISCV_CALL_PLT") != "R_RISCV_CALL_PLT")
    rvObjectError("call relocation or link encoder");
  const auto Thread = rvObjectBody(Encoder, "voidRISCVMCCodeEmitter::expandAddTPRel(");
  const auto ThreadAdd = rvObjectMatch(Thread,
      R"(^MCOperandDestReg=MI\.getOperand\(0\);MCOperandSrcReg=MI\.getOperand\(1\);MCOperandTPReg=MI\.getOperand\(2\);)"
      R"(assert\(TPReg\.isReg\(\)&&TPReg\.getReg\(\)==RISCV::X4&&"Expected thread pointer as second input to TP-relative add"\);)"
      R"(MCOperandSrcSymbol=MI\.getOperand\(3\);assert\(SrcSymbol\.isExpr\(\)&&"Expected expression as third input to TP-relative add"\);)"
      R"(constRISCVMCExpr\*Expr=dyn_cast<RISCVMCExpr>\(SrcSymbol\.getExpr\(\)\);)"
      R"(assert\(Expr&&Expr->getKind\(\)==RISCVMCExpr::VK_RISCV_TPREL_ADD&&"Expected tprel_add relocation on TP-relative symbol"\);)"
      R"(Fixups\.push_back\(MCFixup::create\(0,Expr,MCFixupKind\(RISCV::fixup_riscv_([a-z0-9_]+)\),MI\.getLoc\(\)\)\);)"
      R"(if\(STI\.hasFeature\(RISCV::FeatureRelax\)\)\{constMCConstantExpr\*Dummy=MCConstantExpr::create\(0,Ctx\);)"
      R"(Fixups\.push_back\(MCFixup::create\(0,Dummy,MCFixupKind\(RISCV::fixup_riscv_relax\),MI\.getLoc\(\)\)\);\})"
      R"(MCInstTmpInst=MCInstBuilder\(RISCV::([A-Za-z0-9_]+)\)\.addOperand\(DestReg\)\.addOperand\(SrcReg\)\.addOperand\(TPReg\);)"
      R"(uint32_tBinary=getBinaryCodeForInstr\(TmpInst,Fixups,STI\);support::endian::write\(CB,Binary,support::little\);$)",
      "expandAddTPRel relocation or operand encoding");
  const auto ThreadOp = ThreadAdd[2];
  if (Relocation(ThreadAdd[1], false) != "R_RISCV_TPREL_ADD")
    rvObjectError("thread-add relocation or operand encoding");

  const auto Op = [&](StringRef Name) { return utostr(Opcode(Name)) + "u"; };
  const auto Reg = [&](StringRef Name) {
    const auto *R = fixedRegisterRecord(Target, Name);
    if (!R) rvObjectError(Name);
    return utostr(R->EnumValue) + "u";
  };
  const auto MCReg = [](unsigned Index) { return "inst.reg(" + utostr(Index) + "u)"; };
  const auto LowRelocation = [&](StringRef Name) {
    const auto *Def = Target.getInstructionsByEnumValue()[Opcode(Name)]->TheDef;
    const auto *Flags = Def->getValueAsBitsInit("TSFlags");
    // RISCVInst encodes the LLVM InstFormat.Value field in TSFlags at bit zero.
    const auto Match = rvObjectMatch(rvObjectCase(Fixups, LoVariant),
        R"(^if\(MIFrm==RISCVII::([A-Za-z0-9_]+)\)FixupKind=RISCV::fixup_riscv_([a-z0-9_]+);)"
        R"(elseif\(MIFrm==RISCVII::([A-Za-z0-9_]+)\)FixupKind=RISCV::fixup_riscv_([a-z0-9_]+);)"
        R"(elsellvm_unreachable\("[^"]*"\);(RelaxCandidate=true;)?break;$)", LoVariant);
    for (unsigned Index : {1u, 3u}) {
      const auto *Record = RK.getDef(Match[Index]);
      if (!Record || !Record->isSubClassOf("InstFormat")) rvObjectError(Match[Index]);
      const auto *Format = Record->getValueAsBitsInit("Value");
      if (Format->getNumBits() > Flags->getNumBits()) rvObjectError(Match[Index]);
      bool Same = true;
      for (unsigned I = 0; I < Format->getNumBits(); ++I)
        Same &= Flags->getBit(I) == Format->getBit(I);
      if (Same) return Relocation(Match[Index + 1], true);
    }
    rvObjectError(Name);
  };

  OS << "func expand_object(inst:mc.Mc, symbol:Str, addend:U64, rv64:Bool):obj.Fragment {\n"
     << "match inst.opcode do {\n";
  for (const auto [ID, Instruction] : llvm::enumerate(Target.getInstructionsByEnumValue())) {
    const auto Class = riscvObjectOperand(*Instruction);
    if (Class.empty()) continue;
    const auto Name = Instruction->TheDef->getName();
    OS << ID << "u => { ";
    if (Class == "bare_symbol") {
      const auto A = rvObjectAddress(Parser, rvObjectCase(ParserCases, Name));
      if (A.Symbol + 1 != Instruction->Operands.size() || A.Data >= A.Symbol || A.Scratch >= A.Symbol)
        rvObjectError(Name);
      const auto LowKind = LowRelocation(A.Low64);
      if (LowKind != LowRelocation(A.Low32)) rvObjectError(Name);
      const auto Low = A.Low64 == A.Low32 ? Op(A.Low64) :
          "(if rv64 then { " + Op(A.Low64) + " } else { " + Op(A.Low32) + " })";
      OS << "rvobj.address_pair(" << Op(High) << ", " << Low << ", " << MCReg(A.Data)
         << ", " << MCReg(A.Scratch) << ", obj.RelocationKind." << Variant(A.Variant)
         << ", obj.RelocationKind." << LowKind << ", symbol, addend)";
    } else if (rvObjectCase(EncodeCases, Name) == "expandFunctionCall(MI,CB,Fixups,STI);MCNumEmitted+=2;return;") {
      const auto ParserCase = ParserCases.find(Name);
      if ((ParserCase == ParserCases.end() ? rvObjectCase(ParserCases, "default")
                                          : ParserCase->second) != "break;")
        rvObjectError("processInstruction call dispatch for " + Name);
      auto Selector = "MI.getOpcode()==RISCV::" + Name;
      auto Body = rvObjectBody(Call, ("if(" + Selector + ")").str());
      auto Source = rvObjectMatch(Body, "^Func=MI.getOperand[(]([0-9])[)];Ra=(RISCV::([A-Za-z0-9_]+)|MI.getOperand[(]([0-9])[)].getReg[(][)]);$");
      const unsigned SymbolIndex = Source[1].front() - '0';
      if (SymbolIndex + 1 != Instruction->Operands.size() ||
          (!Source[4].empty() && unsigned(Source[4].front() - '0') >= SymbolIndex))
        rvObjectError(Name);
      const auto Scratch = Source[3].empty() ? MCReg(Source[4].front() - '0') : Reg(Source[3]);
      const auto LinkReg = llvm::is_contained(LinkTests, Selector.str()) ? Reg(UnlinkedReg) : Scratch;
      OS << "rvobj.call_pair(" << Op(CallHigh) << ", " << Op(CallLow) << ", " << Scratch
         << ", " << LinkReg << ", symbol, addend)";
    } else if (rvObjectCase(EncodeCases, Name) == "expandAddTPRel(MI,CB,Fixups,STI);MCNumEmitted+=1;return;" &&
               Instruction->Operands.size() == 4) {
      if (rvObjectCase(ParserCases, Name) !=
          "if(checkPseudoAddTPRel(Inst,Operands))returntrue;break;")
        rvObjectError("processInstruction thread-add dispatch for " + Name);
      OS << "rvobj.thread_add(" << Op(ThreadOp) << ", inst, symbol, addend)";
    } else {
      rvObjectError("encodeInstruction pseudo expansion for " + Name);
    }
    OS << " },\n";
  }
  OS << "_ => { rvobj.unsupported() },\n}\n};\n";
}
}
