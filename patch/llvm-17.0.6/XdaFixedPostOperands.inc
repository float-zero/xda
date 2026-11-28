// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Supply operands that LLVM's standalone decoder adds after the table.
namespace {
void EmitFixedOperandInsertion(raw_ostream &OS) {
  OS << "func insert_operand(mi:model.Mc, position:USize, value:op.Value) {\n"
     << "let slot = if position < mi.used then { position } else { mi.used };\n"
     << "mi.ensure(mi.used + 1u);\nlet current = mi.used;\n"
     << "while current > slot do { mi.operands[current] = mi.operands[current - 1u]; current = current - 1u; };\n"
     << "mi.operands[slot] = value;\nmi.used = mi.used + 1u;\n};\n";
}

void EmitRiscVPostOperands(CodeGenTarget &Target, const CodeGenInstruction &I,
                          const xda::DecoderTable &Table, ArrayRef<xda::DecoderOperand> Program,
                          raw_ostream &OS) {
  const auto &Record = *I.TheDef;
  if (Program.size()==1 && Program.front().Helper=="decodeXTHeadMemPair") {
    // The pair's access scale is the low bit of the encoding's funct5. This
    // includes the zero-extending word load without comparing instruction IDs.
    if (!Record.isSubClassOf("THLoadPair") && !Record.isSubClassOf("THStorePair"))
      PrintFatalError(Record.getLoc(), "xda: unrecognized THead memory pair format");
    const auto *Inst = Record.getValueAsBitsInit("Inst");
    const auto *Width = dyn_cast<BitInit>(Inst->getBit(27));
    if (!Width || I.Operands.size()!=5 || I.Operands.back().Name!="const3or4")
      PrintFatalError(Record.getLoc(), "xda: THead pair scale is not a known constant");
    OS << "mi.push_unsigned_field(" << (Width->getValue() ? 4 : 3) << "u); ";
  }
  if (Table.Width!=16 || (!Table.Namespace.empty() && Table.Namespace!="RISCV32Only_")) return;
  const auto *SP = I.TheDef->getRecords().getDef("SP");
  for (const auto &Operand : I.Operands) {
    auto *R = Operand.Rec;
    if (R->isSubClassOf("RegisterOperand")) R = R->getValueAsDef("RegClass");
    if (R!=SP) continue;
    auto *X2 = fixedRegisterRecord(Target,"X2");
    if (!X2) PrintFatalError("xda RISC-V decoder: missing stack pointer");
    OS << "insert_operand(mi, " << Operand.MIOperandNo << "u, op.Value.Register("
       << X2->EnumValue << "u)); ";
  }
}

void EmitArmPostOperands(CodeGenTarget &Target, const CodeGenInstruction &I,
                        const xda::DecoderTable &Table, ArrayRef<xda::DecoderOperand> Program,
                        raw_ostream &Out) {
  const StringRef NS = Table.Namespace;
  const bool Neon = NS=="NEONData" || NS=="NEONLoadStore" || NS=="NEONDup";
  if (Neon)
    Out << "if not ctx.thumb then { mi.push_unsigned_field(14u); mi.push_reg(0u); }; ";
  const bool ThumbPredicate = Neon || NS=="Thumb" || NS=="Thumb2" || NS=="ThumbSBit" ||
                              NS=="MVE" ||
                              NS=="Thumb2CDE" || NS=="Thumb2CoProc";
  const bool RewriteVFP = NS=="VFP";
  if (!ThumbPredicate && !RewriteVFP) return;
  const bool ExplicitPredicate = llvm::any_of(Program, [](const xda::DecoderOperand &Op) {
    return Op.Helper=="DecodePredicateOperand" || Op.Helper=="DecodeThumb2BCCInstruction";
  });
  const bool Thumb1Flags = NS=="ThumbSBit" || (NS=="Thumb" && Table.Width==32);
  const auto *CCR = I.TheDef->getRecords().getDef("CCR");
  std::optional<unsigned> Predicate, Status, Vector, Inactive;
  std::optional<unsigned> ITStart, VPTStart;
  unsigned Count = 0;
  for (const auto &Operand : I.Operands) {
    Count = Operand.MIOperandNo + Operand.MINumOperands;
    if (!Predicate && Operand.Rec->isSubClassOf("PredicateOperand"))
      Predicate = Operand.MIOperandNo;
    if (Operand.Rec->getName()=="it_mask") ITStart=Operand.MIOperandNo;
    if (Operand.Rec->getName()=="vpt_mask") VPTStart=Operand.MIOperandNo;
    if (Operand.Rec->getValue("OperandType")) {
      auto Type=Operand.Rec->getValueAsString("OperandType");
      if (Type=="OPERAND_VPRED_N" || Type=="OPERAND_VPRED_R") {
        Vector=Operand.MIOperandNo;
        if (Type=="OPERAND_VPRED_R") {
          if (Operand.Constraints.size()<4 || !Operand.Constraints[3].isTied())
            PrintFatalError(I.TheDef->getLoc(),"xda ARM stream: missing inactive vector tie");
          Inactive=Operand.Constraints[3].getTiedOperand();
        }
      }
    }
    if (Operand.Rec->isSubClassOf("OptionalDefOperand") && Operand.MIOperandInfo &&
        Operand.MIOperandInfo->getNumArgs()==1) {
      auto *Def = dyn_cast<DefInit>(Operand.MIOperandInfo->getArg(0));
      if (Def && Def->getDef()==CCR && (!Predicate || Operand.MIOperandNo!=*Predicate+2))
        Status = Operand.MIOperandNo;
    }
  }
  auto *CPSR = fixedRegisterRecord(Target,"CPSR");
  if (!CPSR) PrintFatalError("xda ARM decoder: missing CPSR");
  if (RewriteVFP) {
    Out << "if ctx.thumb then { "
        << "let condition = match ctx.stream.next() do { "
        << "thumb_stream.Predicate.Scalar(cc) => { if cc == 15u then { 14u } else { cc } }, "
        << "thumb_stream.Predicate.Vector(vcc) => { match vcc do { "
        << "thumb_stream.VectorPredicate.Then => { 1u }, thumb_stream.VectorPredicate.Else => { 2u }, } }, "
        << "thumb_stream.Predicate.Unconditional => { 14u }, }; ";
    if (Predicate) {
      if (!I.isPredicable) Out << "if condition != 14u then { attempt = Outcome.SoftFail; }; ";
      Out << "mi.operands[" << *Predicate << "u] = op.immediate(condition as U64); "
          << "mi.operands[" << *Predicate+1 << "u] = op.Value.Register(if condition == 14u "
          << "then { 0u } else { " << CPSR->EnumValue << "u }); ";
    }
    Out << "}; ";
    return;
  }

  auto *P0=fixedRegisterRecord(Target,"P0");
  if (!P0) PrintFatalError("xda ARM decoder: missing vector predicate register");
  // The current instruction reads the old stream state. An IT/VPT starter
  // installs its own mask after the current predication has been processed.
  Out << "if ctx.thumb then { let in_it = ctx.stream.scalar_left != 0u; "
      << "let in_vpt = ctx.stream.vector_left != 0u; ";
  const bool VectorPredicate=bool(Vector);
  const bool EncodedPredicate=ExplicitPredicate || llvm::any_of(Program, [](const auto &Op) {
    return Op.Helper=="DecodeThumbCmpBROperand" || Op.Helper=="DecodeThumbCPS";
  });
  if (EncodedPredicate) {
    Out << "if in_it then { attempt = Outcome.SoftFail; }; ";
  } else {
    if (ITStart) Out << "if in_it then { attempt = Outcome.SoftFail; }; ";
    if (VPTStart) Out << "if in_vpt then { attempt = Outcome.SoftFail; }; ";
    if (I.isBranch && Predicate && !I.isIndirectBranch)
      Out << "if ctx.stream.scalar_left > 1u then { attempt = Outcome.SoftFail; }; ";
    Out << "if " << (VectorPredicate ? "in_it" : "in_vpt")
        << " then { attempt = Outcome.SoftFail; }; "
        << "let prior = ctx.stream.next(); "
        << "let scalar = match prior do { thumb_stream.Predicate.Scalar(value) => { value },"
        << " _ => { 14u }, }; ";
    if (I.isPredicable) {
      unsigned Slot=Predicate.value_or(Count);
      // A subtract-zero ADR remap has the extra PC operand of SUBW.
      const bool Adr=Program.size()==1 && Program.front().Helper=="DecodeT2Adr";
      Out << "insert_operand(mi, " << (Adr?"mi.used":utostr(Slot)+"u") << ", op.immediate(scalar as U64)); "
          << "insert_operand(mi, " << (Adr?"mi.used":utostr(Slot+1)+"u") << ", op.Value.Register(if scalar == 14u then { 0u } "
          << "else { " << CPSR->EnumValue << "u })); ";
    } else {
      const bool Loop = Program.size()==1 && Program.front().Helper=="DecodeLOLoop";
      if (Loop)
        Out << "if ctx.loop == LoopForm.Counter then { mi.push_unsigned_field(scalar); "
            << "mi.push_reg(if scalar == 14u then { 0u } else { " << CPSR->EnumValue << "u }); } else { ";
      Out << "if scalar != 14u then { attempt = Outcome.SoftFail; }; ";
      if (Loop) Out << "}; ";
    }
    if (Vector) {
      Out << "let vector = match prior do { thumb_stream.Predicate.Vector(vcc) => { match vcc do {"
          << " thumb_stream.VectorPredicate.Then => { 1u }, thumb_stream.VectorPredicate.Else => { 2u }, } },"
          << " _ => { 0u }, }; ";
      Out << "insert_operand(mi, " << *Vector << "u, op.immediate(vector as U64)); "
          << "insert_operand(mi, " << *Vector+1 << "u, op.Value.Register(if vector == 0u then { 0u } else { "
          << P0->EnumValue << "u })); "
          << "insert_operand(mi, " << *Vector+2 << "u, op.Value.Register(0u)); ";
      if (Inactive)
        Out << "insert_operand(mi, " << *Vector+3 << "u, mi.operands[" << *Inactive << "u]); ";
    }
  }
  if (ITStart)
    Out << "ctx.stream.start_scalar(mi.val(" << *ITStart-1 << "u) as USize, mi.val(" << *ITStart << "u) as USize); ";
  if (VPTStart)
    Out << "ctx.stream.start_vector(mi.val(" << *VPTStart << "u) as USize); ";

  if (Thumb1Flags) {
    Out << "insert_operand(mi, " << Status.value_or(Count)
       << "u, op.Value.Register(if in_it then { 0u } else { " << CPSR->EnumValue << "u })); ";
  }
  Out << "}; ";
}
} // namespace
