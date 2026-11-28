// Test oracle only: compile against the pinned LLVM 17.0.6 headers.
#include "MCTargetDesc/AArch64AddressingModes.h"
#include <cstdint>
#include <iostream>
int main() {
  for(unsigned width : {32u,64u}) for(unsigned bits=0;bits<8192;++bits) {
    bool valid=llvm::AArch64_AM::isValidDecodeLogicalImmediate(bits,width);
    uint64_t value=0,encoded=~uint64_t(0);
    if(valid) {
      value=llvm::AArch64_AM::decodeLogicalImmediate(bits,width);
      if(!llvm::AArch64_AM::processLogicalImmediate(value,width,encoded)) return 1;
    }
    std::cout<<width<<' '<<bits<<' '<<valid<<' '<<value<<' '<<encoded<<'\n';
  }
}
