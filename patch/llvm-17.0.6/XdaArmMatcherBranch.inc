// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Numeric standalone ARMAsmParser::cvtThumbBranches normalization.
namespace {
void EmitArmMatcherWidth(raw_ostream &OS) {
  // ARMAsmParser consumes .n in Thumb and .w in ARM before TableGen matching.
  OS << R"xs(
func apply_width_qualifier(line:operand_tokens.TextLine, thumb:Bool):Bool {
    let count = 0u;
    let i = 0u;
    while i < line.types.len do {
        let suffix = line.types[i][..];
        if asm.equal(suffix, ".n"[..]) then {
            if not thumb then { return false; };
            count = count + 1u;
        } else if not thumb and asm.equal(suffix, ".w"[..]) then {
            count = count + 1u;
        };
        i = i + 1u;
    };
    if count == 0u then { return true; };
    let ignored = if thumb then { ".n" } else { ".w" };
    let mnemonic = width_text.StrBuf.create(line.mnemonic.len);
    mnemonic.push_str(line.base[..]);
    i = 0u;
    while i < line.types.len do {
        if not asm.equal(line.types[i][..], ignored[..]) then { mnemonic.push_str(line.types[i][..]); };
        i = i + 1u;
    };
    operand_tokens.set_mnemonic(line, mnemonic.to_str()[..])
};
)xs";
}

struct XdaThumbBranchForm {
  unsigned Opcode, Predicate, Width;
};

void EmitArmThumbBranchMatcher(CodeGenTarget &Target,XdaFeatures &Features,
                              unsigned CPSR,raw_ostream &OS,std::set<unsigned> &Lowered) {
  std::map<std::pair<unsigned,bool>,XdaThumbBranchForm> Forms;
  std::set<std::string> Names;
  for (auto [ID,I]:llvm::enumerate(Target.getInstructionsByEnumValue())) {
    const auto &R=*I->TheDef;
    if (!R.getValue("AsmMatchConverter") ||
        R.getValueAsString("AsmMatchConverter")!="cvtThumbBranches" ||
        I->Operands.size()!=2 || I->Operands[0].EncoderMethodNames.empty())
      continue;
    const StringRef Method=I->Operands[0].EncoderMethodNames.front();
    unsigned Width=0;
    bool Conditional=false;
    if (Method=="getThumbBRTargetOpValue") Width=12;
    if (Method=="getThumbBCCTargetOpValue") { Width=9; Conditional=true; }
    if (Method=="getThumbBranchTargetOpValue") Width=25;
    if (Method=="getBranchTargetOpValue") { Width=21; Conditional=true; }
    const auto Size=R.getValueAsInt("Size");
    if (!Width || (Size!=2 && Size!=4))
      PrintFatalError(R.getLoc(),"xda ARM: unknown Thumb branch converter operand schema");
    auto Mnemonic=StringRef(I->AsmString).split('\t').first;
    Mnemonic=Mnemonic.split('$').first;
    if (Mnemonic.ends_with(".w")) Mnemonic=Mnemonic.drop_back(2);
    Names.insert(Mnemonic.str());
    std::vector<unsigned> Required{0};
    for (const auto *P:R.getValueAsListOfDefs("Predicates")) {
      // MatchableInfo only admits predicates recognized by
      // SubtargetFeatureInfo::getAll. Thumb1 narrow records also carry
      // a CodeGen-only Thumb1 predicate, even when accepted by Thumb-2.
      if (!P->getValueAsBit("AssemblerMatcherPredicate")) continue;
      const auto Gate=Features.lower(P);
      if (Gate.empty())
        PrintFatalError(P->getLoc(),"xda ARM: unsupported Thumb branch matcher predicate");
      Required=Features.conjunction(Required,Gate);
    }
    if (Required.size()!=1 ||
        !Forms.try_emplace({unsigned(Size),Conditional},XdaThumbBranchForm{unsigned(ID),Required.front(),Width}).second)
      PrintFatalError(R.getLoc(),"xda ARM: ambiguous Thumb branch converter form");
  }
  if (Forms.size()!=4 || Names.size()!=1)
    PrintFatalError("xda ARM: incomplete Thumb branch converter model");
  const auto &Name=*Names.begin();
  OS << "func match_thumb_branch(mi:model.Mc, line:operand_tokens.TextLine, "
     << "predicates:features.PredicateCache, options:branch.MatchOptions):MatchStatus {\n"
     << "if line.base.len < " << Name.size() << "u or not asm.equal(line.base[0u.." << Name.size() << "u], ";
  xsText(OS,Name);
  OS << "[..]) then { return MatchStatus.Unimplemented; };\n"
     << "let suffix = line.base[" << Name.size() << "u..line.base.len];\n"
     << "if suffix.len != 0u and suffix.len != 2u then { return MatchStatus.Unimplemented; };\n"
     << "let cond = arm_condition_token(suffix);\n"
     << "if not cond.ok then { return MatchStatus.Unimplemented; };\n"
     << "if line.operands.len != 1u or line.types.len > 1u then { return MatchStatus.OperandMismatch; };\n"
     << "let use_narrow = line.types.len == 0u;\nlet use_wide = use_narrow;\n"
     << "if line.types.len == 1u then {\n"
     << "use_narrow = false;\n"
     << "use_wide = asm.equal(line.types[0u][..], \".w\"[..]);\n};\n"
     << "let token = line.operands[0u][..];\n"
     << "let parsed_offset = operand_tokens.immediate(token);\n"
     << "if not parsed_offset.ok then { return MatchStatus.OperandMismatch; };\n"
     << "let target_offset = operand_tokens.match_offset(options, token, parsed_offset.value, op.Source.ThumbBranch, 1u);\n"
     << "if not target_offset.ok or (target_offset.value & 1u64) != 0u64 then { return MatchStatus.OperandMismatch; };\n"
     << "let conditional = cond.value != " << unsigned(ArmCondition::AL) << "u64;\n"
     << "let disabled = false;\n";
  for (const auto &[Key,Form]:Forms) {
    Lowered.insert(Form.Opcode);
    const auto [Size,Conditional]=Key;
    OS << "if " << (Size==2?"use_narrow":"use_wide") << " and " << (Conditional?"":"not ")
       << "conditional and asm.fits(target_offset.value, " << Form.Width << "u, true) then {\n"
       << "if predicates.enabled(" << Form.Predicate << "u) then {\n"
       << "mi.opcode = " << Form.Opcode << "u;\n"
       << "mi.push_imm(target_offset.value); mi.push_imm(cond.value);\n"
       << "mi.push_reg(if conditional then { " << CPSR << "u } else { 0u });\n"
       << "return MatchStatus.Matched;\n};\ndisabled = true;\n};\n";
  }
  OS << "if disabled then { return MatchStatus.Unsupported; };\n"
     << "if use_narrow or use_wide then { options.range_error = true; };\n"
     << "MatchStatus.OperandMismatch\n};\n";
}
} // namespace
