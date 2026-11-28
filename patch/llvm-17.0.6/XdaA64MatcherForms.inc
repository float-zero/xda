// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
struct A64MatcherFormAudit {
  const llvm::xda::MatcherRow *Row;
  unsigned Opcode, Shape, Predicate;
  bool FrontendRewrite, UnsupportedShape, MoveWideFixup, EmptyAlternative;
};

void EmitA64MatcherForms(raw_ostream &OS, const llvm::xda::MatcherModel &Model,
                         ArrayRef<A64MatcherFormAudit> Forms,
                         ArrayRef<std::string> ClassLowering,
                         const std::map<std::string,unsigned> &Shapes,
                         const std::map<std::string,unsigned> &Predicates) {
  using llvm::xda::MatcherClassKind;
  using llvm::xda::MatcherConversionKind;
  json::OStream JSON(OS, 2);
  JSON.object([&] {
    JSON.attribute("schema", 1);
    JSON.attribute("llvm", "17.0.6");
    JSON.attribute("target", "AArch64");
    JSON.attributeArray("classes", [&] {
      for (unsigned ID = 0; ID < Model.Classes.size(); ++ID) JSON.object([&] {
        const auto &Class = Model.Classes[ID];
        StringRef Kind;
        switch (Class.Kind) {
        case MatcherClassKind::Token: Kind = "token"; break;
        case MatcherClassKind::Register: Kind = "register"; break;
        case MatcherClassKind::Target: Kind = "target"; break;
        }
        JSON.attribute("kind", Kind);
        JSON.attribute("name", Class.Name);
        JSON.attribute("class", Class.ClassName);
        JSON.attribute("value", Class.ValueName);
        JSON.attribute("parser", Class.Parser);
        JSON.attribute("predicate", Class.Predicate);
        JSON.attribute("lowering", ClassLowering[ID]);
        JSON.attribute("render", Class.Render);
        JSON.attribute("default", Class.Default);
        JSON.attribute("optional", Class.Optional);
        JSON.attribute("diagnostic_type", Class.DiagnosticType);
        JSON.attribute("diagnostic", Class.Diagnostic);
        JSON.attributeArray("superclasses", [&] {
          for (unsigned Superclass : Class.SuperClasses) JSON.value(Superclass);
        });
        JSON.attributeArray("registers", [&] {
          for (unsigned Register : Class.Registers) JSON.value(Register);
        });
      });
    });
    auto EmitGenerated = [&](StringRef Key, const auto &Lookup) {
      std::vector<StringRef> Ordered(Lookup.size());
      for (const auto &[Expression, ID] : Lookup) Ordered.at(ID) = Expression;
      JSON.attributeArray(Key, [&] {
        for (StringRef Expression : Ordered) JSON.value(Expression);
      });
    };
    EmitGenerated("generated_shapes", Shapes);
    EmitGenerated("generated_predicates", Predicates);
    JSON.attributeArray("forms", [&] {
      for (const auto &Form : Forms) JSON.object([&] {
        const auto &Row = *Form.Row;
        JSON.attribute("source", Row.Source->getName());
        JSON.attribute("result", Row.Result->getName());
        JSON.attribute("opcode", Form.Opcode);
        JSON.attribute("source_kind", Row.Source->isSubClassOf("InstAlias") ? "alias" :
                       (Row.Result->getValueAsBit("isPseudo") ? "pseudo" : "instruction"));
        JSON.attribute("variant", Row.Variant);
        JSON.attribute("mnemonic", Row.Mnemonic);
        JSON.attribute("syntax", Row.Asm);
        JSON.attribute("custom_conversion", Row.CustomConversion);
        JSON.attribute("frontend_rewrite", Form.FrontendRewrite);
        JSON.attribute("move_wide_fixup", Form.MoveWideFixup);
        JSON.attribute("empty_alternative", Form.EmptyAlternative);
        if (!Form.FrontendRewrite && !Form.MoveWideFixup && !Form.EmptyAlternative) {
          JSON.attribute("shape", Form.Shape);
          JSON.attribute("unsupported_shape", Form.UnsupportedShape);
          JSON.attribute("predicate", Form.Predicate);
        }
        JSON.attributeArray("classes", [&] {
          for (unsigned Class : Row.Classes) JSON.value(Class);
        });
        JSON.attributeArray("features", [&] {
          for (const Record *Feature : Row.Features) JSON.object([&] {
            JSON.attribute("name", Feature->getName());
            if (Feature->getValue("AssemblerCondDag"))
              JSON.attribute("condition", Feature->getValueInit("AssemblerCondDag")->getAsString());
          });
        });
        JSON.attributeArray("conversions", [&] {
          for (const auto &Conversion : Row.Conversion) JSON.object([&] {
            using Kind = MatcherConversionKind;
            JSON.attribute("count", Conversion.Count);
            switch (Conversion.Kind) {
            case Kind::Render:
              JSON.attribute("kind", "render");
              JSON.attribute("operand", Conversion.AsmIndex);
              break;
            case Kind::Tied:
              JSON.attribute("kind", "tied");
              JSON.attribute("copy", Conversion.Tie.CopySource.value_or(~0u));
              JSON.attribute("first", Conversion.Tie.FirstToken);
              JSON.attribute("second", Conversion.Tie.SecondToken);
              break;
            case Kind::Immediate:
              JSON.attribute("kind", "immediate");
              JSON.attribute("value", itostr(Conversion.Immediate));
              break;
            case Kind::Register:
              JSON.attribute("kind", "register");
              JSON.attribute("value", Conversion.Register);
              break;
            }
          });
        });
      });
    });
    JSON.attributeArray("parser_rules", [&] {
      for (const auto &Rule : Model.ParserRules) JSON.object([&] {
        JSON.attribute("form", Rule.Row);
        JSON.attribute("class", Rule.Class);
        JSON.attribute("operand_mask", Rule.OperandMask);
      });
    });
  });
  OS << '\n';
}
