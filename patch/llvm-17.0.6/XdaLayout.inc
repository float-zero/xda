// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Layout generated XS tokens; literals and comments are copied verbatim.
namespace {
void formatXS(StringRef Source, raw_ostream &OS) {
  std::string Line;
  std::vector<char> Stack;
  unsigned Depth = 0;
  auto Flush = [&]() {
    StringRef Text = StringRef(Line).trim();
    if (!Text.empty()) OS.indent(Depth * 4) << Text << '\n';
    Line.clear();
  };
  for (size_t I = 0; I < Source.size(); ++I) {
    char C = Source[I];
    if (C == '"' || C == '\'') {
      char Quote = C; Line += C;
      while (++I < Source.size()) {
        C = Source[I]; Line += C;
        if (C == '\\' && I + 1 < Source.size()) Line += Source[++I];
        else if (C == Quote) break;
      }
    } else if (C == '#') {
      while (I < Source.size() && Source[I] != '\n') Line += Source[I++];
      Flush();
    } else if (C == '{') {
      Line += C; Flush(); Stack.push_back(C); ++Depth;
    } else if (C == '}') {
      Flush(); if (Depth) --Depth;
      if (!Stack.empty()) Stack.pop_back(); Line += C;
    } else if (C == '(' || C == '[') {
      Stack.push_back(C); Line += C;
    } else if (C == ')' || C == ']') {
      if (!Stack.empty()) Stack.pop_back(); Line += C;
    } else if (C == ';' && (Stack.empty() || Stack.back() != '[')) {
      Line += C; Flush();
    } else if (C == ',' && !Stack.empty() && Stack.back() == '{') {
      Line += C; Flush();
    } else if (C == '\n') Flush();
    else Line += C;
  }
  Flush();
}
template <void (*Emit)(RecordKeeper &, raw_ostream &)>
void EmitFormattedXS(RecordKeeper &RK, raw_ostream &OS) {
  std::string Source; raw_string_ostream Buffer(Source);
  Emit(RK, Buffer); Buffer.flush(); formatXS(Source, OS);
}
}
