#include "llvm/Support/Regex.h"
#include "llvm/Support/CommandLine.h"
#include "llvm/Support/MemoryBuffer.h"
#include "llvm/Support/Path.h"
#include "llvm/Support/JSON.h"
#include <set>
// Direct LLVM RecordKeeper/CodeGen export. No generated C++ is read or parsed.
#include "CodeGenTarget.h"
#include "CodeGenInstruction.h"
#include "AsmWriterInst.h"
#include "../../lib/Target/ARM/MCTargetDesc/ARMAddressingModes.h"
#include "CodeGenInstAlias.h"
#include "CodeGenRegisters.h"
#include "llvm/Support/raw_ostream.h"
#include "llvm/TableGen/Record.h"
#include "llvm/TableGen/Error.h"
#include "llvm/TableGen/TableGenBackend.h"
#include <algorithm>
#include <cstdint>
#include <deque>
#include <map>
#include <set>
#include <vector>
using namespace llvm;
namespace {
using Bytes = std::vector<uint8_t>;
uint32_t hash(ArrayRef<uint8_t> B) { uint32_t H=2166136261u; for(auto V:B) H=(H^V)*16777619u; return H; }
void u32(Bytes &B,uint32_t V) { for(unsigned I=0;I<4;++I) B.push_back(V>>(8*I)); }
void var(Bytes &B,uint64_t V) { do { auto X=V&127; V>>=7; B.push_back(X|(V?128:0)); } while(V); }
struct Section {
  uint32_t ID,Type,Count=0; Bytes Data;
  void number(uint64_t V) { var(Data,V); ++Count; }
  void text(StringRef S) { var(Data,S.size()); Data.insert(Data.end(),S.bytes_begin(),S.bytes_end()); ++Count; }
};
void EmitXda(RecordKeeper &RK,raw_ostream &OS) {
  CodeGenTarget T(RK);
  StringRef Name=T.getName();
  uint32_t Arch=Name=="AArch64"?1:Name=="X86"?2:Name=="ARM"?3:Name=="RISCV"?4:0;
  if(!Arch) PrintFatalError("xda: unsupported target");
  std::vector<Section> S;
  for(unsigned I=1;I<=23;++I) S.push_back({I,(I<=4||I==8||(I>=14&&I<=17)||I==22)?3u:2u});
  auto &Ins=S[0], &Features=S[1], &Regs=S[2], &Classes=S[3];
  for(auto *I:T.getInstructionsByEnumValue()) Ins.text(I->TheDef->getName());
  Ins.text("INSTRUCTION_LIST_END"); // Preserve existing enum sentinel ABI.
  auto F=RK.getAllDerivedDefinitions("SubtargetFeature");
  llvm::sort(F,LessRecord());
  for(auto *R:F) Features.text(R->getName());
  Features.text("NumSubtargetFeatures");
  auto &Bank=T.getRegBank();
  Regs.text("NoRegister"); S[6].number(0);
  for(const auto &R:Bank.getRegisters()) {
    if(R.EnumValue!=Regs.Count) PrintFatalError("xda: non-contiguous register enum");
    Regs.text(R.getName());
    auto *B=R.TheDef->getValueAsBitsInit("HWEncoding"); uint64_t E=0;
    if(B->getNumBits()>32) PrintFatalError("xda: register encoding too wide");
    for(unsigned I=0;I<B->getNumBits();++I) {
      auto *V=dyn_cast<BitInit>(B->getBit(I));
      if(!V) PrintFatalError("xda: unresolved register encoding");
      E|=uint64_t(V->getValue())<<I;
    }
    S[6].number(E);
  }
  Regs.text("NUM_TARGET_REGS");
  for(const auto &C:Bank.getRegClasses()) {
    auto Order=C.getOrder();
    if(Order.empty()) continue; // Match LLVM MC register-class enumeration.
    Classes.text(C.getName()); S[4].number(S[5].Count);
    for(auto *R:Order) S[5].number(Bank.getReg(R)->EnumValue);
  }
  for(auto *I:T.getInstructionsByEnumValue()) {
    Record *R=I->TheDef;
    S[7].text(R->getValueAsString("AsmString"));
    S[8].number(R->getValueAsInt("Size"));
    S[9].number(I->isPseudo?1:0);
    uint64_t Mask=0,Value=0;
    S[12].number(S[13].Count);
    for(const auto &O:I->Operands) {
      S[13].text(O.Name); S[14].text(O.Rec->getName());
      S[15].text(O.PrinterMethodName);
      // Per-suboperand methods remain structural data, not an executable ABI.
      std::string Enc;
      bool First=true;
      for(const auto &E:O.EncoderMethodNames) { if(!First) Enc+=';'; First=false; Enc+=E; }
      S[16].text(Enc); S[17].number(O.MIOperandNo); S[18].number(O.MINumOperands);
    }
    S[19].number(S[20].Count);
    if(auto *RV=R->getValue("Inst")) if(auto *B=dyn_cast<BitsInit>(RV->getValue())) {
      for(unsigned J=0;J<B->getNumBits();++J) {
        Init *V=B->getBit(J); unsigned Kind=0,Index=0; StringRef Variable;
        if(auto *Bv=dyn_cast<BitInit>(V)) {
          Kind=Bv->getValue()?2:1;
          if(J<64) { Mask|=uint64_t(1)<<J; Value|=uint64_t(Bv->getValue())<<J; }
        } else if(auto *VB=dyn_cast<VarBitInit>(V)) {
          if(auto *VI=dyn_cast<VarInit>(VB->getBitVar())) { Kind=3; Variable=VI->getName(); Index=VB->getBitNum(); }
          else Kind=4;
        } else if(auto *VI=dyn_cast<VarInit>(V)) { Kind=3; Variable=VI->getName(); }
        else if(!isa<UnsetInit>(V)) Kind=4;
        S[20].number(Kind); S[21].text(Variable); S[22].number(Index);
      }
    }
    S[10].number(Mask); S[11].number(Value);
  }
  S[12].number(S[13].Count); S[19].number(S[20].Count);
  // Fingerprint normalized record contents, not source paths or timestamps.
  std::string Source; raw_string_ostream RS(Source);
  for(const auto &D:RK.getDefs()) { RS<<*D.second; }
  RS.flush();
  uint32_t SourceHash=hash(ArrayRef<uint8_t>((const uint8_t*)Source.data(),Source.size()));
  Bytes Payload;
  for(const auto &X:S) Payload.insert(Payload.end(),X.Data.begin(),X.Data.end());
  Bytes Out={'X','D','A','P','A','C','K','1'};
  for(uint32_t V:{1u,0u,Arch,1u,0x110006u,7u,uint32_t(S.size()),uint32_t(48+24*S.size()+Payload.size()),hash(Payload),SourceHash}) u32(Out,V);
  uint32_t Offset=48+24*S.size();
  for(const auto &X:S) {
    for(uint32_t V:{X.ID,X.Type,X.Count,Offset,uint32_t(X.Data.size()),hash(X.Data)}) u32(Out,V);
    Offset+=X.Data.size();
  }
  Out.insert(Out.end(),Payload.begin(),Payload.end());
  OS.write((const char*)Out.data(),Out.size());
}
static TableGen::Emitter::Opt X("gen-xda-pack",EmitXda,
 "Generate XDA v1 names, registers and structural instruction pack");
}

#include "XdaLayout.inc"
#include "XdaMetadataEmitter.inc"
#include "XdaPrinterModel.inc"
#include "XdaFeatures.inc"
#include "XdaCoverage.inc"
#include "XdaRiscVObjectRecord.inc"
#include "XdaAcceptanceInventory.inc"
#include "XdaRuleInventory.inc"
#include "XdaFixedRuleAudit.inc"
#include "XdaExecEmitter.inc"
#include "XdaFixedNative.inc"
#include "XdaFixedWriter.inc"
#include "XdaFixedMatcher.inc"
#include "XdaFixedRecordEncoder.inc"
#include "XdaRiscVPseudo.inc"
#ifdef XDA_WITH_LLVM_COMPRESSION_MODEL
#include "XdaRiscVCompression.inc"
#endif

#include "XdaA64PrefetchModel.inc"
#include "XdaA64Helpers.inc"

#include "XdaA64DataEmitter.inc"
