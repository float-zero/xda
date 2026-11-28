// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Executable integer decoder descriptors, derived directly from LLVM records.
// Included by XdaEmitter.cpp; shares the pack primitives in that translation unit.
#include "X86RecognizableInstr.h"
#include "X86DisassemblerTables.h"
#include <cctype>
#include <limits>
#include "XdaX86DecodeModel.inc"
#include "XdaX86PredicateModel.inc"
#include "XdaX86SelectorEmitter.inc"
#include "XdaX86WriterEmitter.inc"
namespace {
enum class RunSource : unsigned { FixedBits=0, ModRMReg=1, ModRMRM=2, OpcodeRegister=3,
  Immediate=4, Tied=5, XLenImmediate=6, Condition=7, Fence=8, Rounding=9, Constant=10, CompressedLui=11, IndirectRegister=12,
  ArmModifiedImmediate=13, ThumbModifiedImmediate=14,
  ArmBranch=15, ThumbBranch=16, ThumbLongBranch=17, ThumbExchangeBranch=18,
  ArmMemoryImmediate=19, ThumbMemoryImmediate=20, ThumbMemoryScaled=21, ThumbMemoryStack=22,
  ArmShiftImmediate=23, ArmShiftRegister=24, ThumbShiftImmediate=25, CompressedLuiHint=26 };
const char *runSourceName(RunSource Source) {
  constexpr const char *Names[]={
    "FixedBits","ModRMReg","ModRMRM","OpcodeRegister","Immediate","Tied","XLenImmediate",
    "Condition","Fence","Rounding","Constant","CompressedLui","IndirectRegister",
    "ArmModifiedImmediate","ThumbModifiedImmediate","ArmBranch","ThumbBranch","ThumbLongBranch",
    "ThumbExchangeBranch","ArmMemoryImmediate","ThumbMemoryImmediate","ThumbMemoryScaled","ThumbMemoryStack",
    "ArmShiftImmediate","ArmShiftRegister","ThumbShiftImmediate","CompressedLuiHint",
  };
  return Names[static_cast<unsigned>(Source)];
}
enum class RunKind : unsigned { Invalid=0, Register=1, Immediate=2, Memory=3, Tied=4, ShiftedRegister=5 };
struct RunOp {
  RunSource Source=RunSource::FixedBits;
  RunKind Kind=RunKind::Invalid;
  unsigned Width=0, Signed=0, Shift=0, Relative=0, Bank=5, Bias=0, NonZero=0;
  uint32_t Allowed=0xffffffffu;
  std::vector<std::pair<unsigned,unsigned>> Bits;
};
struct RunSyntax { bool IsOperand=false; unsigned Index=0; std::string Literal; };
enum class RunX86Prefix : unsigned {
  None=0, Operand=1, Repeat=2, RepeatNotEqual=3, NoMandatory=4,
  NoMandatoryWordFamily=5,
};
struct RunInst {
  unsigned UID=0, Modes=3, Predicate=0, Size=0, Form=0, Opcode=0, Map=0, Rex=0, OpSize=0;
  RunX86Prefix Prefix=RunX86Prefix::None;
  uint64_t Mask=0, Value=0;
  std::vector<RunSyntax> Syntax;
  std::vector<RunOp> Ops;
};
uint64_t runBits(Record *R,StringRef Field) {
  auto *B=R->getValueAsBitsInit(Field); uint64_t V=0;
  for(unsigned J=0;J<B->getNumBits();++J) {
    auto *I=dyn_cast<BitInit>(B->getBit(J));
    if(!I) PrintFatalError("xda execution: nonconstant field");
    if(I->getValue()) V|=uint64_t(1)<<J;
  } return V;
}
void runText(Bytes &B,StringRef S) { var(B,S.size()); B.insert(B.end(),S.bytes_begin(),S.bytes_end()); }
#include "XdaX86OperandEmitter.inc"
#include "XdaX86MatcherEmitter.inc"
#include "XdaX86EncoderEmitter.inc"
#include "XdaX86BundlePack.inc"
#include "XdaExecPrinterModel.inc"
void runMnemonic(std::vector<RunSyntax> &Syntax,StringRef Name) {
  std::vector<RunSyntax> Out; bool Found=false;
  for(const auto &S:Syntax) {
    if(Found) { Out.push_back(S); continue; }
    if(S.IsOperand) continue;
    size_t Space=S.Literal.find_first_of(" \t");
    if(Space!=std::string::npos) { Out.push_back({false,0,Name.str()+S.Literal.substr(Space)}); Found=true; }
  }
  if(!Found) Out.push_back({false,0,Name.str()}); Syntax=std::move(Out);
}
#include "XdaNativeEmitter.inc"
#include "XdaFixedDirectEncoder.inc"
#include "XdaExecDataEmitter.inc"
#include "XdaFixedFields.inc"
#include "XdaRiscVExec.inc"
#include "XdaArmExec.inc"
bool x86IntegerOperand(const CGIOperandList::OperandInfo &Operand,RunKind Kind,unsigned Width) {
  auto *R=Operand.Rec;
  if (Kind==RunKind::Memory)
    return R->isSubClassOf("X86MemOperand") && X86Disassembler::getMemOperandSize(R)==Width;
  if (Kind!=RunKind::Register) return false;
  if (R->isSubClassOf("RegisterOperand")) R=R->getValueAsDef("RegClass");
  return R==R->getRecords().getDef(Width==16?"GR16":"GR64");
}
bool x86WordFamily(const RunInst &Wide,const RunInst &Word,CodeGenTarget &Target) {
  if (Word.Prefix!=RunX86Prefix::NoMandatory || Word.OpSize!=X86Local::OpSize16 || Word.Rex ||
      !(Wide.Modes&Word.Modes&2) || Wide.Map!=Word.Map || Wide.Opcode!=Word.Opcode ||
      Wide.Form!=Word.Form || Wide.Predicate!=Word.Predicate || Wide.Ops.size()!=Word.Ops.size())
    return false;
  const auto &Instructions=Target.getInstructionsByEnumValue();
  const auto &WideOperands=Instructions[Wide.UID]->Operands;
  const auto &WordOperands=Instructions[Word.UID]->Operands;
  bool Narrowed=false;
  for (unsigned I=0;I<Wide.Ops.size();++I) {
    const auto &WideOperand=WideOperands[I], &WordOperand=WordOperands[I];
    if (WideOperand.MINumOperands!=WordOperand.MINumOperands ||
        WideOperand.getTiedRegister()!=WordOperand.getTiedRegister() ||
        WideOperand.DoNotEncode!=WordOperand.DoNotEncode) return false;
    const auto &W=Wide.Ops[I], &N=Word.Ops[I];
    if (W.Kind!=N.Kind || W.Source!=N.Source || W.Relative!=N.Relative ||
        W.Signed!=N.Signed || W.Shift!=N.Shift || W.Bank!=N.Bank ||
        W.Bias!=N.Bias || W.NonZero!=N.NonZero || W.Allowed!=N.Allowed ||
        W.Bits!=N.Bits) return false;
    const auto WideWidth=W.Kind==RunKind::Register && !W.Width ? 64u : W.Width;
    const auto WordWidth=N.Kind==RunKind::Register && !N.Width ? 16u : N.Width;
    if ((W.Kind==RunKind::Register || W.Kind==RunKind::Memory) && WideWidth==64 && WordWidth==16) {
      if (!x86IntegerOperand(WideOperand,W.Kind,64) || !x86IntegerOperand(WordOperand,N.Kind,16))
        return false;
      Narrowed=true;
    } else if (WideWidth!=WordWidth || WideOperand.Rec!=WordOperand.Rec) return false;
  }
  return Narrowed;
}
void lowerX86PrefixPolicies(std::vector<RunInst> &Rows,CodeGenTarget &Target) {
  // A PS row can inherit ordinary operand-size handling only when the
  // records establish an integer width family. Other mandatory-prefix
  // variants (including ones we do not export) never fall back to PS.
  for (auto &Row:Rows) {
    if (Row.Prefix!=RunX86Prefix::NoMandatory || !Row.Rex || Row.OpSize!=0) continue;
    if (!llvm::any_of(Rows,[&](const RunInst &Peer) { return x86WordFamily(Row,Peer,Target); })) continue;
    Row.Prefix=RunX86Prefix::NoMandatoryWordFamily;
    Row.Modes=2;
  }
}
bool lowerArmExecutionPredicate(const Record *P,RecordKeeper &RK,RunInst &D,
                                XdaFeatures &Features,std::vector<unsigned> &Requirements) {
  auto Name=P->getName();
  StringRef Condition;
  if (Name=="IsARM") Condition="!Subtarget->isThumb()";
  else if (Name=="IsThumb") Condition="Subtarget->isThumb()";
  else if (Name=="IsThumb2") Condition="Subtarget->isThumb2()";
  else if (Name=="IsThumb1Only") Condition="Subtarget->isThumb1Only()";
  else if (Name=="IsNotMClass") Condition="!Subtarget->isMClass()";
  else return false;
  if (P->getValueAsString("CondString")!=Condition)
    PrintFatalError("xda: stale LLVM ARM mode predicate: "+Name);
  if (Name=="IsARM") D.Modes&=1;
  // Narrow encodings remain available with Thumb-2. IsThumb1Only is a
  // compiler selection preference and does not exclude wide-capable profiles.
  else if (Name!="IsNotMClass") D.Modes&=2;
  if (Name=="IsThumb2")
    Requirements=Features.conjunction(Requirements,Features.require(RK.getDef("FeatureThumb2")));
  // Every supported ARM profile is A-profile or its earlier equivalent.
  return true;
}
#include "XdaX86RuleInventory.inc"

struct RunRegisterCatalog {
  std::vector<std::string> Names={""}, Symbols={"NoRegister"};
  std::vector<uint64_t> Registers;
  std::vector<std::pair<std::string,unsigned>> Aliases;
};

RunRegisterCatalog collectRunRegisterCatalog(CodeGenTarget &T, bool FullArm=false) {
  RunRegisterCatalog Catalog;
  const bool X86=T.getName()=="X86", RV=T.getName()=="RISCV", ARM=T.getName()=="ARM";
  auto &Bank=T.getRegBank();
  for(const auto &R:Bank.getRegisters()) {
    std::string N=R.getName().str(); Catalog.Symbols.push_back(N);
    if(ARM && R.TheDef->getValue("AsmName") && !R.TheDef->getValueAsString("AsmName").empty()) N=R.TheDef->getValueAsString("AsmName").str();
    if(RV&&StringRef(N).starts_with("F")&&(StringRef(N).ends_with("_F")||StringRef(N).ends_with("_D"))) N="f"+std::to_string(runBits(R.TheDef,"HWEncoding"));
    for(char &C:N) C=tolower(C); Catalog.Names.push_back(N);
  }
  // 6 maps: byte(no REX), byte(REX), word, dword, qword, RV integer.
  for(unsigned K=0;K<9;++K) {
    std::vector<unsigned> Map(32,0);
    StringRef Class=K<2?"GR8":K==2?"GR16":K==3?"GR32":K==4?"GR64":K==5?"GPR":K==6?"FPR32":K==7?"FPR64":"VR128";
    if(ARM&&FullArm&&K>5)
      Class=K==6?"SPR":K==7?"DPR":"QPR";
    if((X86&&(K<5||K==8))||(RV&&K>=5&&K<=7)||(ARM&&(K==5||(FullArm&&K>5)))) for(const auto &C:Bank.getRegClasses()) if(C.getName()==Class)
      for(auto *RR:C.getOrder()) {
        const auto *R=Bank.getReg(RR); unsigned E=runBits(RR,"HWEncoding");
        StringRef N=R->getName();
        // LLVM GR64 includes RIP for addressing, but ModRM.reg cannot select it.
        if(X86&&N=="RIP") continue;
        if(K<2) {
          // LLVM X86 byte-register helper ABI (high-byte regs are unavailable with REX).
          bool High=N=="AH"||N=="CH"||N=="DH"||N=="BH";
          if((K==1&&High)||(K==0&&!High&&E>=4)) continue;
        }
        if(E<32) Map[E]=R->EnumValue;
      }
    for(auto V:Map) Catalog.Registers.push_back(V);
  }
  for(const auto &R:Bank.getRegisters()) if(R.TheDef->getValue("AltNames"))
    for(const auto &Name:R.TheDef->getValueAsListOfStrings("AltNames")) if(!Name.empty()) Catalog.Aliases.push_back({Name.str(),R.EnumValue});
  return Catalog;
}

void EmitFixedCatalog(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget Target(RK);
  const bool ARM=Target.getName()=="ARM";
  if(!ARM&&Target.getName()!="RISCV")
    PrintFatalError("xda: fixed register catalog requires ARM or RISC-V records");
  const auto Catalog=collectRunRegisterCatalog(Target,true);
  OS<<"# GENERATED directly by LLVM 17.0.6 -gen-xda-fixed-catalog.\n"
      "import tables from \"../../core/exec\";\n"
      "import names from \"../../core/names\";\n"
      "import regs from \"../../core/regs\";\n";
  EmitRunRegisterCatalog(Catalog.Names,Catalog.Symbols,Catalog.Registers,Catalog.Aliases,OS);
  OS<<"func build():tables.Tables {\n"
      "tables.Tables { arch = "<<(ARM?3:4)<<"u, names = register_catalog(), registers = register_map().data, "
      "aliases = alias_catalog(), alias_regs = alias_regs().data, rows = Dsa[tables.Instruction; 0u] }\n"
      "};\nexport { build, Register, RegisterAlias, register_from_id, registeralias_from_id };\n";
}
static TableGen::Emitter::Opt FixedCatalogAction(
  "gen-xda-fixed-catalog",EmitFormattedXS<EmitFixedCatalog>,"Generate ARM or RISC-V register catalog only");

void EmitXdaExecImpl(RecordKeeper &RK,raw_ostream &OS,bool Native,bool Direct=false,bool Audit=false,
                    bool X86Rules=false) {
  CodeGenTarget T(RK); bool X86=T.getName()=="X86", RV=T.getName()=="RISCV", ARM=T.getName()=="ARM";
  if(!X86&&!RV&&!ARM) PrintFatalError("xda execution: target must be X86, RISCV or ARM");
  XdaFeatures Features(RK,T.getName());
  std::vector<RunInst> Rows, AliasRows;
  XdaCoverage Coverage(T.getInstructionsByEnumValue().size());
  std::unique_ptr<X86Disassembler::DisassemblerTables> XT;
  if(X86) XT=std::make_unique<X86Disassembler::DisassemblerTables>();
  unsigned UID=0;
  for(auto *IP:T.getInstructionsByEnumValue()) {
    const auto &I=*IP; Record *R=I.TheDef; RunInst D; D.UID=UID++;
    auto &C = Coverage[D.UID];
    C.Stage = XdaCoverageStage::Pseudo; if(I.isPseudo) continue;
    C.Stage = XdaCoverageStage::ParserOnly; if(R->getValueAsBit("isAsmParserOnly")) continue;
    C.Stage = XdaCoverageStage::OperandCount; if(I.Operands.size()>6) continue;
    C.Stage = XdaCoverageStage::Predicate;
    bool OK=true;
    std::vector<unsigned> Requirements{0};
    for(auto *P:R->getValueAsListOfDefs("Predicates")) {
      StringRef N=P->getName();
      if(ARM && lowerArmExecutionPredicate(P,RK,D,Features,Requirements)) {}
      else if(N=="IsRV64"||N=="In64BitMode") D.Modes&=2;
      else if(N=="IsRV32"||N=="Not64BitMode"||N=="In32BitMode") D.Modes&=1;
      // These select compiler lowering strategies, not instruction availability.
      // Explicit assembly/disassembly must retain ordinary indirect CALL forms.
      else if(X86&&(N=="NotUseIndirectThunkCalls"||N=="FavorMemIndirectCall")) {
        StringRef Expected=N=="NotUseIndirectThunkCalls" ?
          "!Subtarget->useIndirectThunkCalls()" : "!Subtarget->slowTwoMemOps()";
        if (P->getValueAsString("CondString")!=Expected)
          PrintFatalError("xda: stale LLVM X86 indirect call selection predicate: "+N);
      }
      else {
        auto Predicates = Features.lower(P);
        if (Predicates.empty()) { OK=false; C.UnknownPredicates.push_back(N.str()); }
        else Requirements = Features.conjunction(Requirements, Predicates);
      }
    }
    if(!OK) continue;
    C.Stage = XdaCoverageStage::Mode; if(!D.Modes) continue;
    if(ARM) {
      C.Stage=XdaCoverageStage::OperandLowering;
      std::vector<unsigned> Conditions,Flags;
      bool ExcludeAL=false;
      if(!LowerArmOperands(I,D,T,Conditions,Flags,ExcludeAL)) continue;
      // The historical two-halfword Thumb-1 branch encodings require a
      // distinct encoding model. Every wide row here uses Thumb-2 semantics.
      if (D.Modes==2 && D.Size==4)
        Requirements=Features.conjunction(Requirements,Features.require(RK.getDef("FeatureThumb2")));
      C.Stage=XdaCoverageStage::Printer;
      auto WidthAliasRequirements=armWidthAliasRequirements(I,Features);
      size_t Before=Rows.size();
      ExpandArm(I,D,Conditions,Flags,ExcludeAL,Requirements,WidthAliasRequirements,Features,Rows,AliasRows);
      C.Rows=Rows.size()-Before; if(C.Rows) C.Stage=XdaCoverageStage::Exported;
      continue;
    }
    if(X86) {
      using namespace X86Disassembler;
      C.Stage = XdaCoverageStage::RecordKind;
      if(!R->isSubClassOf("X86Inst")) continue;
      C.Stage = XdaCoverageStage::Encoding;
      RecognizableInstrBase B(I); if(!B.shouldBeEmitted()||B.Encoding||B.OpMap>3||B.OpPrefix>X86Local::PS||B.AdSize) continue;
      C.Stage = XdaCoverageStage::Form;
      unsigned F=B.Form;
      if(!(F==X86Local::RawFrm||F==X86Local::AddRegFrm||F==X86Local::AddCCFrm||F==X86Local::MRMXrCC||F==X86Local::MRMXmCC||F==X86Local::MRMDestMem||F==X86Local::MRMSrcMem||F==X86Local::MRMSrcRegCC||F==X86Local::MRMSrcMemCC||F==X86Local::MRMXm||(F>=X86Local::MRM0m&&F<=X86Local::MRMSrcReg)||F==X86Local::MRMXr||(F>=X86Local::MRM0r&&F<=X86Local::MRM7r)||(F>=X86Local::MRM_C0))) continue;
      C.Stage = XdaCoverageStage::Prefix;
      if(R->getValueAsBit("hasLockPrefix")||R->getValueAsBit("hasREPPrefix")) continue;
      C.Stage = XdaCoverageStage::OperandLowering;
      RecognizableInstr::processInstr(*XT,I,D.UID);
      auto &Spec=XT->specForUID(D.UID);
      D.Form=F; D.Opcode=B.Opcode; D.Map=B.OpMap; D.Rex=B.HasREX_W; D.OpSize=B.OpSize; D.Prefix=static_cast<RunX86Prefix>(B.OpPrefix);
      for(unsigned J=0;J<I.Operands.size();++J) {
        auto S=Spec.operands[J]; RunOp O;
        switch(S.encoding) {
        case ENCODING_CC: O.Source=RunSource::Condition; O.Kind=RunKind::Immediate; break;
        case ENCODING_REG: O.Source=RunSource::ModRMReg; break;
        case ENCODING_RM: O.Source=RunSource::ModRMRM; break;
        case ENCODING_RB: case ENCODING_RW: case ENCODING_RD: case ENCODING_RO: case ENCODING_Rv: O.Source=RunSource::OpcodeRegister; break;
        case ENCODING_IB: O.Source=RunSource::Immediate; O.Width=8; break;
        case ENCODING_IW: O.Source=RunSource::Immediate; O.Width=16; break;
        case ENCODING_ID: O.Source=RunSource::Immediate; O.Width=32; break;
        case ENCODING_IO: O.Source=RunSource::Immediate; O.Width=64; break;
        case ENCODING_Iv: O.Source=RunSource::Immediate; break;
        case ENCODING_DUP: O.Source=RunSource::Tied; O.Width=S.type-TYPE_DUP0; break;
        default: OK=false; break;
        }
        if(O.Source==RunSource::Tied) O.Kind=RunKind::Tied;
        else switch(S.type) {
        case TYPE_XMM: O.Kind=RunKind::Register; O.Width=128; O.Bank=8; break;
        case TYPE_R8: O.Kind=RunKind::Register; O.Width=8; break;
        case TYPE_R16: O.Kind=RunKind::Register; O.Width=16; break;
        case TYPE_R32: O.Kind=RunKind::Register; O.Width=32; break;
        case TYPE_R64: O.Kind=RunKind::Register; O.Width=64; break;
        case TYPE_Rv: O.Kind=RunKind::Register; break;
        case TYPE_M: O.Kind=RunKind::Memory;
          if(I.Operands[J].Rec->isSubClassOf("X86MemOperand")) O.Width=getMemOperandSize(I.Operands[J].Rec);
          if(O.Width>128) OK=false; break;
        case TYPE_REL: case TYPE_RELv: O.Relative=1; [[fallthrough]];
        case TYPE_IMM: O.Kind=RunKind::Immediate; O.Signed=1; break;
        case TYPE_UIMM8: O.Kind=RunKind::Immediate; break;
        default: OK=false; break;
        }
        D.Ops.push_back(O);
      }
    } else {
      C.Stage = XdaCoverageStage::Encoding;
      if(R->getValueAsBit("isCodeGenOnly")) continue;
      D.Size=R->getValueAsInt("Size"); if(D.Size!=4&&D.Size!=2) continue;
      C.Stage = XdaCoverageStage::OperandLowering;
      OK=LowerRiscVOperands(I,D,T);
    }
    if(!OK) continue;
    C.Stage = XdaCoverageStage::Printer; if(!LowerExecPrinter(I,D,X86)) continue;
    C.Stage = XdaCoverageStage::Exported;
    size_t RowStart = Rows.size();
    auto AddRow = [&](const RunInst &Row) {
      for (auto Predicate : Requirements) { auto E=Row; E.Predicate=Predicate; Rows.push_back(std::move(E)); }
    };
    bool CC=false; for(auto &O:D.Ops) if(O.Source==RunSource::Condition) CC=true;
    if(CC) {
      // Obtain condition mnemonics from LLVM InstAlias DAGs, not a handwritten map.
      for(unsigned C=0;C<16;++C) {
        std::string Mnemonic;
        for(auto *A:RK.getAllDerivedDefinitions("InstAlias")) {
          auto *Dag=A->getValueAsDag("ResultInst"); auto *DI=dyn_cast<DefInit>(Dag->getOperator());
          if(!DI||!Dag->getNumArgs()) continue;
          auto *AliasInst=DI->getDef();
          if(AliasInst!=R&&(!AliasInst->getValue("AsmString")||AliasInst->getValueAsString("AsmString")!=I.AsmString)) continue;
          auto *V=dyn_cast<IntInit>(Dag->getArg(Dag->getNumArgs()-1));
          if(!V||V->getValue()!=C) continue;
          std::string AS=CodeGenInstruction::FlattenAsmStringVariants(A->getValueAsString("AsmString"),1);
          std::string M=StringRef(AS).split('\t').first.split(' ').first.str();
          if(M.find('$')!=std::string::npos) continue;
          if(Mnemonic.empty()||M.size()<Mnemonic.size()||(M.size()==Mnemonic.size()&&M<Mnemonic)) Mnemonic=M;
        }
        if(Mnemonic.empty()) PrintFatalError("xda: missing condition alias");
        RunInst E=D; E.Opcode+=C;
        E.Form=D.Form==X86Local::AddCCFrm?X86Local::RawFrm:D.Form==X86Local::MRMXrCC?X86Local::MRMXr:D.Form==X86Local::MRMXmCC?X86Local::MRMXm:D.Form==X86Local::MRMSrcRegCC?X86Local::MRMSrcReg:D.Form==X86Local::MRMSrcMemCC?X86Local::MRMSrcMem:D.Form;
        runMnemonic(E.Syntax,Mnemonic);
        for(auto &O:E.Ops) if(O.Source==RunSource::Condition) O.Width=C;
        AddRow(E);
      }
    } else AddRow(D);
    C.Rows = Rows.size() - RowStart;
  }
  if(X86) lowerX86PrefixPolicies(Rows,T);
  if(X86Rules) {
    if(!X86) PrintFatalError("xda: X86 rule audit requires X86 records");
    EmitXdaX86Rules(T,Coverage,OS);
    return;
  }
  if(Audit) {
    for (const auto &Alias:AliasRows) ++Coverage[Alias.UID].Rows;
    EmitCoverage(RK,T,Coverage,OS);
    return;
  }
  if(Native) { EmitNativeDecoder(Rows,X86,T,OS); return; }
  Rows.insert(Rows.end(),std::make_move_iterator(AliasRows.begin()),std::make_move_iterator(AliasRows.end()));
  const auto Catalog=collectRunRegisterCatalog(T);
  if(Direct) {
    EmitExecData(Rows,X86?2:ARM?3:4,Catalog.Names,Catalog.Symbols,Catalog.Registers,Catalog.Aliases,Features,OS);
    return;
  }
  Bytes Payload;
  Features.emitWire(Payload);
  var(Payload,Catalog.Names.size());
  for(const auto &Name:Catalog.Names) runText(Payload,Name);
  for(auto ID:Catalog.Registers) var(Payload,ID);
  var(Payload,Catalog.Aliases.size());
  for(const auto &Alias:Catalog.Aliases) {
    runText(Payload,Alias.first);
    var(Payload,Alias.second);
  }
  for(const auto &D:Rows) {
    for(uint64_t V:{uint64_t(D.UID),uint64_t(D.Modes),uint64_t(D.Predicate),uint64_t(D.Size),uint64_t(D.Form),D.Mask,D.Value,uint64_t(D.Opcode),uint64_t(D.Map),uint64_t(D.Prefix),uint64_t(D.Rex),uint64_t(D.OpSize)}) var(Payload,V);
    var(Payload,D.Syntax.size());
    for(const auto &Command:D.Syntax) { var(Payload,Command.IsOperand?1:0); if(Command.IsOperand) var(Payload,Command.Index); else runText(Payload,Command.Literal); }
    var(Payload,D.Ops.size());
    for(const auto &O:D.Ops) {
      for(unsigned V:{unsigned(O.Source),O.Width,O.Signed,O.Shift,O.Relative,unsigned(O.Kind),O.Bank,O.Bias,O.Allowed,O.NonZero,unsigned(O.Bits.size())}) var(Payload,V);
      for(auto V:O.Bits) { var(Payload,V.first); var(Payload,V.second); }
    }
  }
  std::string Source; raw_string_ostream SS(Source);
  for(const auto &Entry:RK.getDefs()) SS<<*Entry.second; SS.flush();
  uint32_t SourceHash=hash(ArrayRef<uint8_t>((const uint8_t*)Source.data(),Source.size()));
  Bytes Out={'X','D','A','E','X','E','C','2'};
  for(uint32_t V:{2u,1u,X86?2u:ARM?3u:4u,0x110006u,8u,3u,uint32_t(Rows.size()),uint32_t(Payload.size()),hash(Payload),SourceHash}) u32(Out,V);
  Out.insert(Out.end(),Payload.begin(),Payload.end()); OS.write((const char*)Out.data(),Out.size());
}
void EmitXdaExec(RecordKeeper &RK,raw_ostream &OS) { EmitXdaExecImpl(RK,OS,false); }
void EmitXdaExecXS(RecordKeeper &RK,raw_ostream &OS) { EmitXdaExecImpl(RK,OS,false,true); }
static TableGen::Emitter::Opt DirectRun("gen-xda-exec-xs",EmitFormattedXS<EmitXdaExecXS>,"Generate direct typed XS instruction data");
void EmitXdaNative(RecordKeeper &RK,raw_ostream &OS) { EmitXdaExecImpl(RK,OS,true); }
static TableGen::Emitter::Opt NativeRun("gen-xda-native",EmitFormattedXS<EmitXdaNative>,"Generate specialized XS decoder code");
static TableGen::Emitter::Opt Run("gen-xda-exec-pack",EmitXdaExec,"Generate XDA integer execution descriptors");
void EmitXdaCoverage(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  if(T.getName()=="X86"||T.getName()=="RISCV"||T.getName()=="ARM") {
    EmitXdaExecImpl(RK,OS,false,false,true); return;
  }
  if(T.getName()!="AArch64"&&T.getName()!="ARM") PrintFatalError("xda: unsupported coverage target");
  XdaCoverage Entries;
  for(auto *I:T.getInstructionsByEnumValue()) {
    auto Stage = T.getName()=="AArch64" ? XdaCoverageStage::LegacyBridge : XdaCoverageStage::NoRuntime;
    if(I->isPseudo) Stage=XdaCoverageStage::Pseudo;
    else if(I->TheDef->getValueAsBit("isAsmParserOnly")) Stage=XdaCoverageStage::ParserOnly;
    Entries.push_back({Stage,0});
  }
  EmitCoverage(RK,T,Entries,OS);
}
static TableGen::Emitter::Opt CoverageRun("gen-xda-coverage",EmitXdaCoverage,
  "Audit all instruction records against current lowering stages (not ISA validation)");
void EmitXdaX86RuleInventory(RecordKeeper &RK, raw_ostream &OS) {
  EmitXdaExecImpl(RK, OS, false, false, false, true);
}
static TableGen::Emitter::Opt X86RuleRun("gen-xda-x86-rule-inventory", EmitXdaX86RuleInventory,
  "Audit X86 records and canonical LLVM rule uses against current execution lowering");

}
