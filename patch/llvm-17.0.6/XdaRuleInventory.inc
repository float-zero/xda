// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Build-time rule use inventory. A rule disposition is narrower than the
// execution disposition of a record that uses it.
#ifndef XDA_RULE_INVENTORY_INC
#define XDA_RULE_INVENTORY_INC

#include <tuple>

enum class XdaRuleState { Implemented, Partial, Missing, OutOfScope };
const char *XdaRuleStateName(XdaRuleState State) {
  switch (State) {
  case XdaRuleState::Implemented: return "implemented";
  case XdaRuleState::Partial: return "partial";
  case XdaRuleState::Missing: return "missing";
  case XdaRuleState::OutOfScope: return "out-of-scope";
  }
  llvm_unreachable("invalid rule state");
}

class XdaRuleInventory {
  struct Disposition {
    std::set<unsigned> Records;
    std::set<std::string> Reasons;
  };
  struct Rule {
    std::map<XdaRuleState, Disposition> Uses;
  };
  // Different consumers of the same LLVM rule are separate obligations.
  using RuleKey = std::tuple<std::string, std::string, std::string, std::string, std::string>;
  std::map<RuleKey, Rule> Rules;
public:
  void use(unsigned UID, StringRef Category, StringRef Identity, StringRef Source,
           StringRef Lowering, StringRef Consumer, XdaRuleState State, StringRef Reason = {}) {
    if (Category.empty() || Identity.empty() || Source.empty())
      PrintFatalError("xda: rule inventory entry has no identity or source");
    if (State == XdaRuleState::Implemented && (Lowering.empty() || Consumer.empty()))
      PrintFatalError("xda: implemented rule requires a lowerer and consumer");
    if (State != XdaRuleState::Implemented && Reason.empty())
      PrintFatalError("xda: rule inventory entry is missing a reason");
    auto &Use = Rules[{Category.str(), Identity.str(), Source.str(), Lowering.str(),
                       Consumer.str()}].Uses[State];
    Use.Records.insert(UID);
    if (!Reason.empty()) Use.Reasons.insert(Reason.str());
  }

  void emit(StringRef Target, unsigned RecordCount, raw_ostream &OS) const {
    json::OStream J(OS, 2);
    J.object([&] {
      J.attribute("schema", 1);
      J.attribute("llvm", "17.0.6");
      J.attribute("target", Target);
      J.attribute("record_count", RecordCount);
      J.attributeArray("rules", [&] {
        for (const auto &[Key, Value] : Rules) {
          const auto &[Category, Identity, Source, Lowering, Consumer] = Key;
          std::set<unsigned> Records;
          std::set<std::string> Reasons;
          for (const auto &[State, Use] : Value.Uses) {
            for (unsigned UID : Use.Records) {
              if (UID >= RecordCount) PrintFatalError("xda: rule inventory record ID out of bounds");
              Records.insert(UID);
            }
            Reasons.insert(Use.Reasons.begin(), Use.Reasons.end());
          }
          const auto State = Value.Uses.size() == 1 ? Value.Uses.begin()->first : XdaRuleState::Partial;
          J.object([&] {
            J.attribute("category", Category);
            J.attribute("rule", Identity);
            J.attribute("source", Source);
            J.attribute("lowering", Lowering);
            J.attribute("consumer", Consumer);
            J.attribute("state", XdaRuleStateName(State));
            J.attributeArray("reason", [&] {
              for (const auto &Reason : Reasons) J.value(Reason);
            });
            J.attributeArray("records", [&] {
              for (unsigned UID : Records) J.value(UID);
            });
            J.attributeArray("uses", [&] {
              for (const auto &[State, Use] : Value.Uses) J.object([&] {
                J.attribute("state", XdaRuleStateName(State));
                J.attributeArray("records", [&] {
                  for (unsigned UID : Use.Records) J.value(UID);
                });
              });
            });
          });
        }
      });
    });
    OS << '\n';
  }
};

#endif
