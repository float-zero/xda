// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#ifndef LLVM_XDA_TABLEGEN_HOOKS_H
#define LLVM_XDA_TABLEGEN_HOOKS_H

#include "llvm/ADT/StringRef.h"
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

namespace llvm {
class Record;
class RecordKeeper;

namespace xda {

struct DecoderField {
  unsigned Base, Width, Offset;
};

struct DecoderOperand {
  std::string Helper;
  bool Complete;
  uint64_t InitialValue;
  std::vector<DecoderField> Fields;
};

struct DecoderTable {
  std::string Namespace;
  unsigned Width;
  std::vector<uint8_t> Bytes;
};

struct DecoderModel {
  std::vector<DecoderTable> Tables;
  std::vector<std::vector<DecoderOperand>> Programs;
  // LLVM RecordKeeper owns these predicate-bearing encoding records.
  std::vector<const Record *> PredicateEncodings;
};

DecoderModel collectDecoderModel(RecordKeeper &, StringRef PredicateNamespace);
enum class MatcherClassKind { Token, Register, Target };
struct MatcherClass {
  MatcherClassKind Kind;
  std::string Name, ClassName, ValueName;
  std::string Parser, Predicate, Render, Default;
  std::string DiagnosticType, Diagnostic;
  bool Optional;
  std::vector<unsigned> SuperClasses, Registers;
};
enum class MatcherConversionKind { Render, Tied, Immediate, Register };
struct MatcherTie {
  std::optional<unsigned> CopySource;
  unsigned FirstToken=0, SecondToken=0;

  bool checksEquality() const { return FirstToken != SecondToken; }
};
struct MatcherConversion {
  MatcherConversionKind Kind;
  unsigned Count;
  unsigned AsmIndex=0;
  MatcherTie Tie;
  int64_t Immediate=0;
  unsigned Register=0;
};
struct MatcherRow {
  const Record *Source, *Result;
  std::string Mnemonic, Asm, CustomConversion;
  unsigned Variant;
  std::vector<unsigned> Classes;
  std::vector<const Record *> Features;
  std::vector<MatcherConversion> Conversion;
};
struct MatcherParserRule {
  unsigned Row, Class, OperandMask;
};
struct MatcherModel {
  bool HasMnemonicFirst;
  std::vector<MatcherClass> Classes;
  std::vector<MatcherRow> Rows;
  std::vector<MatcherParserRule> ParserRules;
  std::vector<const Record *> MnemonicAliases;
};

MatcherModel collectMatcherModel(RecordKeeper &);
enum class AliasConditionKind { RegisterClass, TiedRegister, Immediate, Register, Target };
struct AliasCondition {
  AliasConditionKind Kind;
  unsigned Operand;
  const Record *Constraint=nullptr;
  int64_t Value=0;
};
enum class WriterCommandKind { Text, Operand, Statement };
struct WriterCommand {
  WriterCommandKind Kind;
  std::string Text, Helper;
  unsigned Operand=0;
  bool PCRel=false;
  std::string Modifier;
};
using AliasPrintKind = WriterCommandKind;
struct WriterAlias {
  const Record *Source, *Result;
  unsigned OperandCount;
  std::vector<AliasCondition> Conditions;
  std::vector<const Record *> Features;
  std::vector<WriterCommand> Program;
};
enum class WriterContents { AliasesOnly, Complete };

struct WriterModel {
  std::vector<std::vector<WriterCommand>> Canonical;
  std::vector<WriterAlias> Aliases;
};

WriterModel collectWriterModel(RecordKeeper &, WriterContents=WriterContents::AliasesOnly);
WriterModel collectWriterModel(RecordKeeper &, unsigned WriterIndex,
                               WriterContents=WriterContents::AliasesOnly);
} // namespace xda
} // namespace llvm
#endif
