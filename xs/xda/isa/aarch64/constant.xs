import { U64 } from "builtins";
import exec from "../../core/exec";
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# LLVM 17 MCParser GNU constant-expression precedence and MCExpr evaluation.
# The numeric instruction API has no symbol, relocation, or location state.

enum Binary {
    End, Add, Subtract, Multiply, Divide, Remainder, Left, Right,
    Or, OrNot, And, Xor, LogicalAnd, LogicalOr,
    Equal, NotEqual, Less, LessEqual, Greater, GreaterEqual,
};
impl Binary {
    func width(self):USize {
        match self do {
            Binary.End => { 0u },
            Binary.Left => { 2u }, Binary.Right => { 2u },
            Binary.LogicalAnd => { 2u }, Binary.LogicalOr => { 2u },
            Binary.Equal => { 2u }, Binary.NotEqual => { 2u },
            Binary.LessEqual => { 2u }, Binary.GreaterEqual => { 2u },
            _ => { 1u },
        }
    };
    func precedence(self):USize {
        match self do {
            Binary.End => { 0u },
            Binary.LogicalOr => { 1u },
            Binary.LogicalAnd => { 2u },
            Binary.Equal => { 3u }, Binary.NotEqual => { 3u },
            Binary.Less => { 3u }, Binary.LessEqual => { 3u },
            Binary.Greater => { 3u }, Binary.GreaterEqual => { 3u },
            Binary.Add => { 4u }, Binary.Subtract => { 4u },
            Binary.Or => { 5u }, Binary.OrNot => { 5u },
            Binary.And => { 5u }, Binary.Xor => { 5u },
            _ => { 6u },
        }
    };
};
class Folded { used:USize, value:U64 };
union Result { Invalid, Success(Folded) };
class Parser { source:Str, pos:USize, failed:Bool };
const MAX_DEPTH:USize = 64u;

impl Parser {
    func fail(self):U64 { self.failed = true; 0u64 };
    func at(self, p:USize):UByte {
        if p < self.source.len then { self.source[..][p] } else { 0ub }
    };
    func skip_spaces(self) {
        while self.pos < self.source.len do {
            let b = self.source[..][self.pos];
            if b != 32ub and b != 9ub then { break; };
            self.pos = self.pos + 1u;
        };
    };
    func binary(self):Binary {
        let a = self.at(self.pos);
        let b = self.at(self.pos + 1u);
        match a do {
            43ub => { Binary.Add }, 45ub => { Binary.Subtract },
            42ub => { Binary.Multiply }, 37ub => { Binary.Remainder },
            47ub => { if b == 47ub then { Binary.End } else { Binary.Divide } },
            124ub => { if b == 124ub then { Binary.LogicalOr } else { Binary.Or } },
            38ub => { if b == 38ub then { Binary.LogicalAnd } else { Binary.And } },
            94ub => { Binary.Xor },
            33ub => { if b == 61ub then { Binary.NotEqual } else { Binary.OrNot } },
            61ub => { if b == 61ub then { Binary.Equal } else { Binary.End } },
            60ub => {
                if b == 60ub then { Binary.Left } else {
                    if b == 61ub then { Binary.LessEqual } else {
                        if b == 62ub then { Binary.NotEqual } else { Binary.Less }
                    }
                }
            },
            62ub => {
                if b == 62ub then { Binary.Right } else {
                    if b == 61ub then { Binary.GreaterEqual } else { Binary.Greater }
                }
            },
            _ => { Binary.End },
        }
    };
    func primary(self, depth:USize):U64 {
        if depth >= MAX_DEPTH then { return self.fail(); };
        self.skip_spaces();
        let first = self.at(self.pos);
        if first == 40ub then {
            self.pos = self.pos + 1u;
            let value = self.read_binary(1u, depth + 1u);
            self.skip_spaces();
            if self.at(self.pos) != 41ub then { return self.fail(); };
            self.pos = self.pos + 1u;
            return value;
        };
        if first == 43ub or first == 45ub or first == 126ub then {
            self.pos = self.pos + 1u;
            let value = self.primary(depth + 1u);
            if first == 45ub then { return 0u64 - value; };
            if first == 126ub then { return value ^ 0xffffffffffffffffu64; };
            return value;
        };
        self.integer()
    };
    func integer(self):U64 {
        let base = 10u64;
        if self.at(self.pos) == 48ub then {
            let prefix = self.at(self.pos + 1u);
            if prefix == 120ub or prefix == 88ub then {
                base = 16u64;
                self.pos = self.pos + 2u;
            } else {
                if prefix == 98ub or prefix == 66ub then {
                    base = 2u64;
                    self.pos = self.pos + 2u;
                } else { base = 8u64; };
            };
        };
        let start = self.pos;
        let value = 0u64;
        while self.pos < self.source.len do {
            let b = self.source[..][self.pos] as U64;
            let digit = if b >= 48u64 and b <= 57u64 then { b - 48u64 } else {
                if b >= 97u64 and b <= 102u64 then { b - 87u64 } else {
                    if b >= 65u64 and b <= 70u64 then { b - 55u64 } else { 16u64 }
                }
            };
            if digit >= base then { break; };
            if value > (0xffffffffffffffffu64 - digit) / base then { return self.fail(); };
            value = value * base + digit;
            self.pos = self.pos + 1u;
        };
        if self.pos == start then { self.fail() } else { value }
    };
    func read_binary(self, min:USize, depth:USize):U64 {
        let current = self.primary(depth);
        while not self.failed do {
            let end = self.pos;
            self.skip_spaces();
            let op = self.binary();
            let precedence = op.precedence();
            if precedence < min then { self.pos = end; return current; };
            self.pos = self.pos + op.width();
            let rhs = self.read_binary(precedence + 1u, depth + 1u);
            if self.failed then { return 0u64; };
            current = self.evaluate(op, current, rhs);
        };
        current
    };
    func divide(self, left:U64, right:U64, remainder:Bool):U64 {
        if right == 0u64 or (left == 0x8000000000000000u64 and right == 0xffffffffffffffffu64) then {
            return self.fail();
        };
        let left_negative = left >> 63u64 != 0u64;
        let right_negative = right >> 63u64 != 0u64;
        let lhs = if left_negative then { 0u64 - left } else { left };
        let rhs = if right_negative then { 0u64 - right } else { right };
        if remainder then {
            let magnitude = exec.remainder(lhs, rhs);
            return if left_negative then { 0u64 - magnitude } else { magnitude };
        };
        let magnitude = lhs / rhs;
        if left_negative != right_negative then { 0u64 - magnitude } else { magnitude }
    };
    func evaluate(self, op:Binary, left:U64, right:U64):U64 {
        let lhs = left ^ 0x8000000000000000u64;
        let rhs = right ^ 0x8000000000000000u64;
        let value = match op do {
            Binary.End => { return self.fail(); },
            Binary.Add => { left + right },
            Binary.Subtract => { left - right },
            Binary.Multiply => { left * right },
            Binary.Divide => { self.divide(left, right, false) },
            Binary.Remainder => { self.divide(left, right, true) },
            Binary.Left => { if right >= 64u64 then { return self.fail(); }; left << right },
            Binary.Right => { if right >= 64u64 then { return self.fail(); }; left >> right },
            Binary.Or => { left | right },
            Binary.OrNot => { left | (right ^ 0xffffffffffffffffu64) },
            Binary.And => { left & right },
            Binary.Xor => { left ^ right },
            Binary.LogicalAnd => { if left != 0u64 and right != 0u64 then { 1u64 } else { 0u64 } },
            Binary.LogicalOr => { if left != 0u64 or right != 0u64 then { 1u64 } else { 0u64 } },
            Binary.Equal => { if lhs == rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
            Binary.NotEqual => { if lhs != rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
            Binary.Less => { if lhs < rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
            Binary.LessEqual => { if lhs <= rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
            Binary.Greater => { if lhs > rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
            Binary.GreaterEqual => { if lhs >= rhs then { 0xffffffffffffffffu64 } else { 0u64 } },
        };
        value
    };
};

func fold(input:Str, start:USize):Result {
    let parser = Parser { source = input, pos = start, failed = false };
    let value = parser.read_binary(1u, 0u);
    if parser.failed then { return Result.Invalid; };
    Result.Success(Folded { used = parser.pos - start, value = value })
};

export { Result, Folded, fold };
