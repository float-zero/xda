# Character utilities for user assembly input only.
import { USIZE_MAX } from "builtins";
func is_digit_byte(b:UByte):Bool { b >= 48ub and b <= 57ub };
func is_alpha_byte(b:UByte):Bool {
    (b >= 97ub and b <= 122ub) or (b >= 65ub and b <= 90ub)
};
func is_ident_byte(b:UByte):Bool { is_alpha_byte(b) or is_digit_byte(b) or b == 95ub };
func lower(b:UByte):UByte { if b >= 65ub and b <= 90ub then { b + 32ub } else { b } };
func index_of(source:StrView, needle:StrView, start:USize):USize {
    let i = start;
    while i + needle.len <= source.len do {
        if source[i..i + needle.len] == needle then { return i; };
        i = i + 1u;
    };
    USIZE_MAX
};
