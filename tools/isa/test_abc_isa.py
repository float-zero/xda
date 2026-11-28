#!/usr/bin/env python3
"""Check all dynamic ABC forms against exact bytes assembled from official YAML."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess

import yaml

SHA256 = "690d960793e07d18c94d81a644e916592bb29962c48c7e2f5f48376989f530f9"
ROOT = Path(__file__).resolve().parents[2]


def records(document):
    prefixes = {str(entry["name"]): entry["opcode_idx"] for entry in document["prefixes"]}
    for group in document["groups"]:
        for instruction in group["instructions"]:
            name, _, operands = instruction["sig"].partition(" ")
            formal = dict(re.findall(r"(\w+)\s*:\s*(\w+)", operands))
            jump = "jump" in group.get("properties", ()) or "jump" in instruction.get("properties", ())
            for opcode, layout in zip(instruction["opcode_idx"], instruction["format"], strict=True):
                prefix = bytes((prefixes[instruction["prefix"]],)) if "prefix" in instruction else b""
                fields = []
                for label, width in re.findall(r"([a-z]+[0-9]*)_(\d+)", layout.removeprefix("pref_").removeprefix("op_")):
                    width = int(width)
                    if label.startswith("id"):
                        labels = re.findall(r"\b([a-z]+_id)\b", operands)
                        fields.append((labels[int(label[2:] or "1") - 1], width, False))
                    else:
                        fields.append((label, width, formal.get(label) in ("i16", "i32")))
                yield name, prefix + bytes((opcode,)), tuple(fields), jump


def pack(opcode, fields, values):
    result = 0
    bit_index = 0
    for (_, width, _), value in zip(fields, values, strict=True):
        result |= (value & ((1 << width) - 1)) << bit_index
        bit_index += width
    return opcode + result.to_bytes(bit_index // 8, "little")


def render(fields, values, jump, pc):
    operands = []
    imms = ids = 0
    for (label, _, _), value in zip(fields, values, strict=True):
        if label.startswith("v"):
            operands.append(f"v{value}")
        elif label.endswith("_id"):
            ids += 1
            operands.append(f"{label}{ids if ids > 1 else ''}={value}")
        else:
            imms += 1
            operands.append(f"imm{imms if imms > 1 else ''}={value}")
    if jump:
        delta, = [value for (label, _, signed), value in zip(fields, values, strict=True)
                  if label.startswith("imm") and signed]
        operands.append(f"target={pc + delta}")
    return ", ".join(operands)


def fits(candidate, fields, values, jump):
    _, _, alternative, alternative_jump = candidate
    if len(alternative) != len(fields) or alternative_jump != jump:
        return False
    for (label, width, signed), (old_label, _, old_signed), value in zip(alternative, fields, values, strict=True):
        if label != old_label or signed != old_signed:
            return False
        if signed:
            if not -(1 << (width - 1)) <= value < (1 << (width - 1)):
                return False
        elif not 0 <= value < (1 << width):
            return False
    return True


def corpus(forms):
    for name, opcode, fields, jump in forms:
        for high in (False, True):
            pc = 2
            values = []
            for index, (label, width, signed) in enumerate(fields):
                if jump and signed:
                    value = -2 if high else 0
                elif signed:
                    value = -(1 << (width - 1)) if high else (1 << (width - 1)) - 1
                elif high:
                    value = ((1 << width) - 1) ^ index
                else:
                    value = index + 1
                values.append(value)
            exact = pack(opcode, fields, values)
            alternatives = [pack(other_opcode, other_fields, values)
                            for candidate in forms
                            for other_name, other_opcode, other_fields, _ in (candidate,)
                            if other_name == name and fits(candidate, fields, values, jump)]
            shortest = min(alternatives, key=len)
            operands = render(fields, values, jump, pc).encode()
            mnemonic = name.encode()
            yield bytes((pc, len(exact), len(shortest), len(opcode), len(mnemonic), len(operands))) + exact + shortest + mnemonic + operands


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("isa", type=Path)
    parser.add_argument("--xs", type=Path, required=True)
    parser.add_argument("--interpreter", choices=("msami", "msamx"), default="msami")
    args = parser.parse_args()
    source = args.isa.read_bytes()
    if hashlib.sha256(source).hexdigest() != SHA256:
        raise SystemExit("Unexpected official ISA SHA-256")
    forms = list(records(yaml.safe_load(source)))
    if len(forms) != 332 or len({opcode for _, opcode, _, _ in forms}) != 332:
        raise SystemExit("Unexpected form inventory")
    rows = list(corpus(forms))
    command = [str(args.xs.resolve()), "--interpreter", args.interpreter, str(ROOT / "xs/tests/bytecode_abc_isa.xs")]
    subprocess.run(command, check=True, input=b"".join(rows), cwd=ROOT, timeout=180)


if __name__ == "__main__":
    main()
