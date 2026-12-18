; ReactionMonologueController::TrySpeak()
; RVA=0x704db0 VA=0x180704db0 file_offset=0x7037b0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=44 extra_blocks=1 stop_reason=ret last_va=0x180704e3b

0x0000000180704db0:  4053                     push       rbx
0x0000000180704db2:  4883ec20                 sub        rsp, 0x20
0x0000000180704db6:  33d2                     xor        edx, edx
0x0000000180704db8:  488bd9                   mov        rbx, rcx
0x0000000180704dbb:  e8e0ecffff               call       0x180703aa0    ; -> 0x180703aa0 (rva=0x703aa0) DesktopCompanionMvp.ReactionMonologueController::ResolveReferences
0x0000000180704dc0:  33c9                     xor        ecx, ecx
0x0000000180704dc2:  e8b97cc001               call       0x18230ca80    ; -> 0x18230ca80 (rva=0x230ca80) UnityEngine.Random::get_value
0x0000000180704dc7:  f30f108bbc000000         movss      xmm1, dword ptr [rbx + 0xbc]
0x0000000180704dcf:  0f2fc8                   comiss     xmm1, xmm0
0x0000000180704dd2:  760e                     jbe        0x180704de2    ; jump target 0x180704de2 (rva=0x704de2)
0x0000000180704dd4:  33d2                     xor        edx, edx
0x0000000180704dd6:  488bcb                   mov        rcx, rbx
0x0000000180704dd9:  e8f2faffff               call       0x1807048d0    ; -> 0x1807048d0 (rva=0x7048d0) DesktopCompanionMvp.ReactionMonologueController::TrySpeakVoiceOnly
0x0000000180704dde:  84c0                     test       al, al
0x0000000180704de0:  7552                     jne        0x180704e34    ; jump target 0x180704e34 (rva=0x704e34)
0x0000000180704de2:  33c9                     xor        ecx, ecx
0x0000000180704de4:  e8977cc001               call       0x18230ca80    ; -> 0x18230ca80 (rva=0x230ca80) UnityEngine.Random::get_value
0x0000000180704de9:  f30f108bb0000000         movss      xmm1, dword ptr [rbx + 0xb0]
0x0000000180704df1:  0f2fc8                   comiss     xmm1, xmm0
0x0000000180704df4:  760e                     jbe        0x180704e04    ; jump target 0x180704e04 (rva=0x704e04)
0x0000000180704df6:  33d2                     xor        edx, edx
0x0000000180704df8:  488bcb                   mov        rcx, rbx
0x0000000180704dfb:  e8b0f8ffff               call       0x1807046b0    ; -> 0x1807046b0 (rva=0x7046b0) DesktopCompanionMvp.ReactionMonologueController::TrySpeakStageLine
0x0000000180704e00:  84c0                     test       al, al
0x0000000180704e02:  7530                     jne        0x180704e34    ; jump target 0x180704e34 (rva=0x704e34)
0x0000000180704e04:  33c9                     xor        ecx, ecx
0x0000000180704e06:  e8757cc001               call       0x18230ca80    ; -> 0x18230ca80 (rva=0x230ca80) UnityEngine.Random::get_value
0x0000000180704e0b:  f30f108ba0000000         movss      xmm1, dword ptr [rbx + 0xa0]
0x0000000180704e13:  0f2fc8                   comiss     xmm1, xmm0
0x0000000180704e16:  760e                     jbe        0x180704e26    ; jump target 0x180704e26 (rva=0x704e26)
0x0000000180704e18:  33d2                     xor        edx, edx
0x0000000180704e1a:  488bcb                   mov        rcx, rbx
0x0000000180704e1d:  e8bef3ffff               call       0x1807041e0    ; -> 0x1807041e0 (rva=0x7041e0) DesktopCompanionMvp.ReactionMonologueController::TrySpeakRecordedLine
0x0000000180704e22:  84c0                     test       al, al
0x0000000180704e24:  750e                     jne        0x180704e34    ; jump target 0x180704e34 (rva=0x704e34)
0x0000000180704e26:  33d2                     xor        edx, edx
0x0000000180704e28:  488bcb                   mov        rcx, rbx
0x0000000180704e2b:  e8c0efffff               call       0x180703df0    ; -> 0x180703df0 (rva=0x703df0) DesktopCompanionMvp.ReactionMonologueController::TrySpeakReactionMonologue
0x0000000180704e30:  84c0                     test       al, al
0x0000000180704e32:  7408                     je         0x180704e3c    ; jump target 0x180704e3c (rva=0x704e3c)
0x0000000180704e34:  b001                     mov        al, 1
0x0000000180704e36:  4883c420                 add        rsp, 0x20
0x0000000180704e3a:  5b                       pop        rbx
0x0000000180704e3b:  c3                       ret

; --- out-of-line block at VA 0x0000000180704e3c (rva=0x704e3c), independent linear run, stop=int3 ---
0x0000000180704e3c:  33d2                     xor        edx, edx
0x0000000180704e3e:  488bcb                   mov        rcx, rbx
0x0000000180704e41:  4883c420                 add        rsp, 0x20
0x0000000180704e45:  5b                       pop        rbx
0x0000000180704e46:  e965f8ffff               jmp        0x1807046b0    ; jump target 0x1807046b0 (rva=0x7046b0) DesktopCompanionMvp.ReactionMonologueController::TrySpeakStageLine
0x0000000180704e4b:  cc                       int3
