#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Static linear disassembler for selected DesktopHeart IL2CPP methods.

- Reads GameAssembly.dll with pefile, uses IMAGE_BASE 0x180000000.
- Maps method RVA -> file offset via PE sections, disassembles linearly with
  capstone (x86-64, Intel syntax), and stops at the first ret/int3.
- Annotates direct call/jump targets with Type::Method names parsed from
  metadata/dump_skeleton.cs and annotates RIP-relative operand targets.
- Static only: no game process is launched and no runtime state is observed.

Usage:
    python disasm_key_functions.py [--binary PATH] [--skeleton PATH] [--out DIR]
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import pefile
from capstone import CS_ARCH_X86, CS_MODE_64, CS_OPT_SYNTAX_INTEL, Cs

IMAGE_BASE = 0x180000000
DEFAULT_BINARY = r"H:\F261216R3-verify\GameAssembly.dll"
DEFAULT_SKELETON = r"H:\F261216R3-rework\metadata\dump_skeleton.cs"
DEFAULT_OUT = r"H:\F261216R3-rework\ai_emotion\decompiled\asm"

# (file_stem, RVA, expected owner/method description)
TARGETS = [
    ("CharacterTouchController_Emit", 0x607460, "CharacterTouchController::Emit"),
    ("CharacterTouchController_RegisterClick", 0x607ce0, "CharacterTouchController::RegisterClick"),
    ("CharacterTouchController_FlushPendingSingleClick", 0x607670, "CharacterTouchController::FlushPendingSingleClick(bool)"),
    ("CompanionVoiceLine_Say", 0x40f470, "CompanionVoiceLine::Say"),
    ("CompanionVoiceLine_SayShown", 0x40f130, "CompanionVoiceLine::SayShown"),
    ("CompanionVoiceLine_SayOneOf", 0x40ef10, "CompanionVoiceLine::SayOneOf"),
    ("Presentation_ShowDialogue_string", 0xB53DB0, "DesktopCompanionPresentationController::ShowDialogue(string)"),
    ("Presentation_ShowDialogue_string_audio_voice_float", 0xB53BC0, "DesktopCompanionPresentationController::ShowDialogue(string, AudioClip, VoiceCategory, float)"),
    ("Presentation_ShowDialogueFor", 0xB53AC0, "DesktopCompanionPresentationController::ShowDialogueFor(string, float)"),
    ("ConversationReactionSpeaker_Say_filter", 0x6DE740, "ConversationReactionSpeaker::Say(..., ConversationReactionFilter&, ...)"),
    ("ConversationReactionSpeaker_Say_emotion", 0x6DE5B0, "ConversationReactionSpeaker::Say(..., ReactionEmotion, ...)"),
    ("CharacterReactionAudioController_RequestVoice", 0x5BDD60, "CharacterReactionAudioController::RequestVoice(AudioClip, VoiceCategory, float)"),
    ("CharacterReactionAudioController_RequestVoice_struct", 0x5BDBE0, "CharacterReactionAudioController::RequestVoice(VoiceRequest&)"),
    ("CharacterExpressionController_ApplyTemporaryExpressionById", 0x5735A0, "CharacterExpressionController::ApplyTemporaryExpressionById(string, float)"),
    ("CharacterExpressionController_ApplyTemporaryExpressionById4", 0x573630, "CharacterExpressionController::ApplyTemporaryExpressionById(string, float, float, float)"),
    ("CharacterExpressionController_SetPriorityExpression", 0x575F50, "CharacterExpressionController::SetPriorityExpression(string, string)"),
    ("CharacterExpressionController_ClearPriorityExpression", 0x573AE0, "CharacterExpressionController::ClearPriorityExpression(string)"),
    ("CharacterExpressionController_TriggerBlink", 0x576210, "CharacterExpressionController::TriggerBlink()"),
    ("CharacterExpressionController_ResetExpression", 0x5754F0, "CharacterExpressionController::ResetExpression()"),
    ("ReactionMonologueController_TrySpeak", 0x704DB0, "ReactionMonologueController::TrySpeak()"),
]

CLASS_RE = re.compile(r"^public (?:static |abstract |sealed |readonly )*(?:class|struct|enum) (.+?) \{ // ns=(.*)$")
METHOD_RE = re.compile(r"^\s*(.+?); // rva=0x([0-9a-fA-F]+)\s*$")
DIRECT_CALL_RE = re.compile(r"^0x([0-9a-fA-F]+)$")
RIP_RE = re.compile(r"\[rip\s*([+-])\s*(0x[0-9a-fA-F]+)\]", re.IGNORECASE)


def parse_skeleton(path: Path) -> tuple[dict[int, list[str]], dict[str, int]]:
    """Return rva -> [Type::Method...] and Type::Method -> rva (first seen)."""
    names_by_rva: dict[int, list[str]] = {}
    rva_by_name: dict[str, int] = {}
    namespace = ""
    class_name = ""
    with path.open("r", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            m = CLASS_RE.match(line.rstrip("\r\n"))
            if m:
                class_name = m.group(1).strip()
                namespace = m.group(2).strip()
                continue
            m = METHOD_RE.match(line.rstrip("\r\n"))
            if not m or not class_name:
                continue
            signature, rva_text = m.group(1).strip(), m.group(2)
            prefix = signature.split("(", 1)[0].rstrip()
            token = prefix.split()[-1] if prefix.split() else prefix
            if token.endswith(".ctor") or token.endswith(".cctor"):
                member = ".ctor" if token.endswith(".ctor") else ".cctor"
            else:
                member = token.split(".")[-1]
                member = member.split("::")[-1]
            full_class = (namespace + "." + class_name) if namespace else class_name
            full = full_class + "::" + member
            rva = int(rva_text, 16)
            lst = names_by_rva.setdefault(rva, [])
            if full not in lst:
                lst.append(full)
            rva_by_name.setdefault(full, rva)
    return names_by_rva, rva_by_name


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--binary", default=DEFAULT_BINARY)
    ap.add_argument("--skeleton", default=DEFAULT_SKELETON)
    ap.add_argument("--out", default=DEFAULT_OUT)
    args = ap.parse_args()

    binary = Path(args.binary)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    pe = pefile.PE(str(binary), fast_load=True)
    actual_base = int(pe.OPTIONAL_HEADER.ImageBase)
    size_of_image = int(pe.OPTIONAL_HEADER.SizeOfImage)
    print(f"PE imagebase=0x{actual_base:x} requested_base=0x{IMAGE_BASE:x} SizeOfImage=0x{size_of_image:x}")
    if actual_base != IMAGE_BASE:
        print(f"WARNING: PE ImageBase differs from 0x{IMAGE_BASE:x}; annotations use requested base", file=sys.stderr)
    print(f"parsing {args.skeleton} ...")
    names_by_rva, _ = parse_skeleton(Path(args.skeleton))
    print(f"loaded {len(names_by_rva)} distinct RVAs from skeleton")

    md = Cs(CS_ARCH_X86, CS_MODE_64)
    md.syntax = CS_OPT_SYNTAX_INTEL

    def rva_name(rva: int) -> str | None:
        ns = names_by_rva.get(rva)
        if not ns:
            return None
        if len(ns) == 1:
            return ns[0]
        return ns[0] + f" (+{len(ns) - 1} shared)"

    def describe_va(va: int) -> str:
        if va < IMAGE_BASE or va >= IMAGE_BASE + size_of_image:
            return f"VA 0x{va:x} (outside image)"
        rva = va - IMAGE_BASE
        sec = pe.get_section_by_rva(rva)
        sec_name = sec.Name.rstrip(b"\x00").decode("ascii", "replace") if sec else "?"
        off_text = "?"
        try:
            off_text = f"0x{pe.get_offset_from_rva(rva):x}"
        except Exception:
            pass
        extra = ""
        try:
            data = pe.get_data(rva, 8)
            if len(data) == 8:
                q = int.from_bytes(data, "little")
                extra = f" qword=0x{q:016x}"
                if IMAGE_BASE <= q < IMAGE_BASE + size_of_image:
                    extra += f"(rva=0x{q - IMAGE_BASE:x})"
        except Exception:
            pass
        label = rva_name(rva)
        suffix = f" [{label}]" if label else ""
        return (f"VA 0x{va:x} rva=0x{rva:x} off={off_text} sec={sec_name}{extra}{suffix}")

    def disassemble_from(start_va: int, max_bytes: int) -> tuple[list[tuple[object, str, int | None]], str]:
        rva = start_va - IMAGE_BASE
        try:
            file_offset = pe.get_offset_from_rva(rva)
        except Exception as exc:
            raise RuntimeError(f"RVA 0x{rva:x} (VA 0x{start_va:x}) does not map to a file offset: {exc}") from exc
        code = pe.get_data(rva, max_bytes)
        rows: list[tuple[object, str, int | None]] = []
        stop_reason = "max_bytes"
        for ins in md.disasm(code, start_va):
            comment = ""
            jump_target: int | None = None
            m = DIRECT_CALL_RE.match(ins.op_str.strip())
            if m:
                target = int(m.group(1), 16)
                trva = target - IMAGE_BASE
                tname = rva_name(trva) if 0 <= trva < size_of_image else None
                if ins.mnemonic == "call":
                    comment = f"-> 0x{target:x} (rva=0x{trva:x})" + (f" {tname}" if tname else "")
                elif ins.mnemonic.startswith("j"):
                    jump_target = target
                    comment = f"jump target 0x{target:x} (rva=0x{trva:x})" + (f" {tname}" if tname else "")
                else:
                    comment = f"target 0x{target:x} (rva=0x{trva:x})"
            if not comment:
                rm = RIP_RE.search(ins.op_str)
                if rm:
                    disp = int(rm.group(2), 16)
                    if rm.group(1) == "-":
                        disp = -disp
                    target = ins.address + ins.size + disp
                    comment = "rip -> " + describe_va(target)
            rows.append((ins, comment, jump_target))
            if ins.mnemonic in ("ret", "retf", "iret", "iretd", "iretq"):
                stop_reason = "ret"
                break
            if ins.mnemonic == "int3":
                stop_reason = "int3"
                break
        if not rows:
            stop_reason = "no-instructions"
        return rows, stop_reason

    def disassemble(rva: int) -> tuple[list[tuple[object, str, int | None]], list[tuple[int, list[tuple[object, str, int | None]], str]], str]:
        max_bytes = min(0x8000, size_of_image - rva)
        rows, stop_reason = disassemble_from(IMAGE_BASE + rva, max_bytes)
        # Compilers place early-return blocks after the primary ret. Follow direct
        # jump targets beyond that ret as separate linear runs, each still stopping
        # at ret/int3, so the listing also shows the alternate epilogues.
        main_last = rows[-1][0].address if rows else IMAGE_BASE + rva
        queue = sorted({jt for _, _, jt in rows if jt is not None and main_last < jt < main_last + 0x800})
        extra: list[tuple[int, list[tuple[object, str, int | None]], str]] = []
        visited: set[int] = set()
        while queue and len(extra) < 8:
            target = queue.pop(0)
            if target in visited:
                continue
            visited.add(target)
            erows, estop = disassemble_from(target, min(0x1000, IMAGE_BASE + size_of_image - target))
            extra.append((target, erows, estop))
            elast = erows[-1][0].address if erows else target
            for _, _, jt in erows:
                if jt is not None and elast < jt < elast + 0x800 and jt not in visited:
                    queue.append(jt)
        return rows, extra, stop_reason

    index_lines = [
        f"# binary={binary} sha256_pending imagebase=0x{IMAGE_BASE:x}",
        "# linear disassembly, stop at first ret/int3; static only, not runtime-verified",
        "file\trequested_rva\tdescription\tfile_offset\tfirst_va\tlast_va\tinstructions\textra_blocks\tstop_reason",
    ]
    sha256 = __import__("hashlib").sha256(binary.read_bytes()).hexdigest()
    index_lines[0] = f"# binary={binary} sha256={sha256} imagebase=0x{IMAGE_BASE:x}"

    seen_rvas: set[int] = set()
    for stem, rva, description in TARGETS:
        if rva in seen_rvas:
            continue
        seen_rvas.add(rva)
        rows, extra_blocks, stop_reason = disassemble(rva)
        file_offset = pe.get_offset_from_rva(rva)
        first_va = rows[0][0].address if rows else IMAGE_BASE + rva
        last_va = rows[-1][0].address if rows else IMAGE_BASE + rva
        out_path = out_dir / (stem + ".asm")
        header = [
            f"; {description}",
            f"; RVA=0x{rva:x} VA=0x{IMAGE_BASE + rva:x} file_offset=0x{file_offset:x}",
            f"; binary={binary} sha256={sha256}",
            f"; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line",
            f"; early-return blocks (direct jump targets past that ret) follow as separate runs; static only",
            f"; primary_instructions={len(rows)} extra_blocks={len(extra_blocks)} stop_reason={stop_reason} last_va=0x{last_va:x}",
            "",
        ]
        body = []
        for ins, comment, _ in rows:
            raw = ins.bytes.hex()
            line = f"0x{ins.address:016x}:  {raw:<24s} {ins.mnemonic:<10s} {ins.op_str}"
            if comment:
                line += "    ; " + comment
            body.append(line.rstrip())
        for block_va, brows, bstop in extra_blocks:
            body.append("")
            body.append(f"; --- out-of-line block at VA 0x{block_va:016x} (rva=0x{block_va - IMAGE_BASE:x}), independent linear run, stop={bstop} ---")
            for ins, comment, _ in brows:
                raw = ins.bytes.hex()
                line = f"0x{ins.address:016x}:  {raw:<24s} {ins.mnemonic:<10s} {ins.op_str}"
                if comment:
                    line += "    ; " + comment
                body.append(line.rstrip())
        out_path.write_text("\n".join(header + body) + "\n", encoding="utf-8")
        index_lines.append(
            f"{out_path.name}\t0x{rva:x}\t{description}\t0x{file_offset:x}\t0x{first_va:x}\t0x{last_va:x}\t{len(rows)}\t{len(extra_blocks)}\t{stop_reason}"
        )
        print(f"{out_path.name}: rva=0x{rva:x} primary_insns={len(rows)} extra_blocks={len(extra_blocks)} stop={stop_reason} last=0x{last_va:x}")

    index_path = out_dir / "_index.tsv"
    index_path.write_text("\n".join(index_lines) + "\n", encoding="utf-8")
    print(f"wrote {index_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
