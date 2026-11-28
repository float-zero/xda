// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Direct A64 record lowering and LLVM model capture.
#include "XdaTableGenHooks.h"
namespace {
#include "XdaA64NativeEmitter.inc"
#include "XdaA64DecoderRules.inc"
#include "XdaA64SystemAliases.inc"
#include "XdaA64BitfieldAliases.inc"
#include "XdaA64LiteralPseudo.inc"
#include "XdaA64MatcherValidation.inc"
#include "XdaA64MatcherForms.inc"
#include "XdaA64RecordMatcher.inc"
#include "XdaA64RecordEmitter.inc"
#include "XdaA64RuleInventory.inc"
#include "XdaA64ModelDump.inc"
#include "XdaA64RecordWriter.inc"
} // namespace
