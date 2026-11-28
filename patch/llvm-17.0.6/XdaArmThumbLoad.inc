// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Thumb load/preload operand routing from LLVM 17 ARMDisassembler.cpp.
namespace {
enum class XdaThumbLoadForm { Shifted, Offset8, Offset12, Indexed, Unprivileged, Literal };
std::optional<XdaThumbLoadForm> xdaThumbLoadForm(StringRef Helper) {
  if (Helper=="DecodeT2LoadShift") return XdaThumbLoadForm::Shifted;
  if (Helper=="DecodeT2LoadImm8") return XdaThumbLoadForm::Offset8;
  if (Helper=="DecodeT2LoadImm12") return XdaThumbLoadForm::Offset12;
  if (Helper=="DecodeT2LoadT") return XdaThumbLoadForm::Unprivileged;
  if (Helper=="DecodeT2LdStPre") return XdaThumbLoadForm::Indexed;
  if (Helper=="DecodeT2LoadLabel") return XdaThumbLoadForm::Literal;
  return {};
}

std::optional<XdaThumbLoadForm> xdaThumbLoadForm(const CodeGenInstruction &I) {
  if (!I.TheDef->getValue("DecoderMethod")) return {};
  return xdaThumbLoadForm(I.TheDef->getValueAsString("DecoderMethod"));
}

enum class XdaThumbLoadType { Byte, Half, Word, SignedByte, SignedHalf };
XdaThumbLoadType xdaThumbLoadType(const CodeGenInstruction &I) {
  const auto *Bits = I.TheDef->getValueAsBitsInit("Inst");
  auto Bit = [&](unsigned Index) {
    auto *Fixed = dyn_cast<BitInit>(Bits->getBit(Index));
    if (!Fixed) PrintFatalError(I.TheDef->getLoc(), "xda: variable Thumb load type");
    return Fixed->getValue();
  };
  const unsigned Width = (unsigned(Bit(22)) << 1) | unsigned(Bit(21));
  if (Bit(24)) {
    if (Width<2) return Width==0 ? XdaThumbLoadType::SignedByte : XdaThumbLoadType::SignedHalf;
  } else {
    if (Width<3) return static_cast<XdaThumbLoadType>(Width);
  }
  PrintFatalError(I.TheDef->getLoc(), "xda: unexpected Thumb load type");
}

bool xdaThumbLoadHasDestination(const CodeGenInstruction &I) {
  return I.TheDef->getValueAsDag("OutOperandList")->getNumArgs()!=0;
}

class XdaThumbLoadRecords {
  using Key = std::tuple<XdaThumbLoadForm, XdaThumbLoadType, bool>;
  std::map<Key,unsigned> IDs;
public:
  explicit XdaThumbLoadRecords(CodeGenTarget &Target) {
    for (auto [Id,I] : llvm::enumerate(Target.getInstructionsByEnumValue())) {
      auto Form = xdaThumbLoadForm(*I);
      if (!Form || *Form==XdaThumbLoadForm::Indexed) continue;
      Key Name{*Form,xdaThumbLoadType(*I),xdaThumbLoadHasDestination(*I)};
      if (!IDs.try_emplace(Name,Id).second)
        PrintFatalError(I->TheDef->getLoc(), "xda: duplicate Thumb load shape");
    }
  }
  unsigned lookup(XdaThumbLoadForm Form, XdaThumbLoadType Type, bool Dest) const {
    auto At = IDs.find({Form,Type,Dest});
    return At==IDs.end() ? 0 : At->second;
  }
};

void EmitArmThumbLoadSetup(raw_ostream &OS, const CodeGenInstruction &I,
                          const XdaThumbLoadRecords &Records) {
  auto MaybeForm = xdaThumbLoadForm(I);
  if (!MaybeForm) return;
  using Form = XdaThumbLoadForm;
  using Type = XdaThumbLoadType;
  const auto Mode = *MaybeForm;
  if (Mode==Form::Indexed) {
    auto *Inst=I.TheDef->getValueAsBitsInit("Inst");
    auto *Load=dyn_cast<BitInit>(Inst->getBit(20));
    if (!Load) PrintFatalError(I.TheDef->getLoc(),"xda Thumb indexed transfer must have fixed direction");
    if (!Load->getValue()) {
      OS << "ctx.load = no_thumb_load(); ";
      return;
    }
  }
  const auto Access = xdaThumbLoadType(I);
  const bool Destination = xdaThumbLoadHasDestination(I);
  const auto Literal = Records.lookup(Form::Literal,Access,Destination);
  unsigned PCResult = 0;
  const bool CheckPC = Destination && Mode!=Form::Unprivileged && Mode!=Form::Indexed;
  if (CheckPC) {
    if (Mode==Form::Literal && (Access==Type::Byte || Access==Type::Half))
      PCResult = Records.lookup(Mode,Type::Byte,false);
    else if (Access==Type::Half || Access==Type::SignedByte)
      PCResult = Records.lookup(Mode,Access,false);
  }
  unsigned LiteralPC = 0;
  if (Destination) {
    if (Access==Type::Byte || Access==Type::Half)
      LiteralPC = Records.lookup(Form::Literal,Type::Byte,false);
    else if (Access==Type::SignedByte)
      LiteralPC = Records.lookup(Form::Literal,Type::SignedByte,false);
  }
  OS << "ctx.load = ThumbLoad { has_destination = " << (Destination ? "true" : "false")
     << ", pc_invalid = " << (CheckPC && Access==Type::SignedHalf ? "true" : "false")
     << ", literal = " << Literal << "u, literal_pc = " << LiteralPC
     << "u, pc_result = " << PCResult
     << "u, preload_v7 = " << ((!Destination && Access!=Type::Byte) ? "true" : "false")
     << ", preload_mp = " << ((!Destination && Access==Type::Half) ? "true" : "false")
     << ", pc_result_mp = " << ((PCResult && Access==Type::Half && Mode!=Form::Literal) ? "true" : "false")
     << ", literal_invalid_pc = "
     << (Destination && Access==Type::SignedHalf ? "true" : "false")
     << ", literal_v7 = " << (Access==Type::SignedByte ? "true" : "false")
     << " }; ";
}

void EmitArmThumbLoadClass(raw_ostream &OS) {
  OS << "class ThumbLoad { has_destination:Bool, pc_invalid:Bool, literal:USize,"
        " literal_pc:USize, pc_result:USize, preload_v7:Bool, preload_mp:Bool,"
        " pc_result_mp:Bool, literal_invalid_pc:Bool, literal_v7:Bool };\n"
     << "func no_thumb_load():ThumbLoad { ThumbLoad { has_destination = false,"
        " pc_invalid = false, literal = 0u, literal_pc = 0u, pc_result = 0u,"
        " preload_v7 = false, preload_mp = false, pc_result_mp = false,"
        " literal_invalid_pc = false, literal_v7 = false } };\n";
}
} // namespace
