; CharacterExpressionController::ApplyTemporaryExpressionById(string, float)
; RVA=0x5735a0 VA=0x1805735a0 file_offset=0x571fa0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=29 extra_blocks=1 stop_reason=ret last_va=0x18057361a

0x00000001805735a0:  4053                     push       rbx
0x00000001805735a2:  4883ec30                 sub        rsp, 0x30
0x00000001805735a6:  0f29742420               movaps     xmmword ptr [rsp + 0x20], xmm6
0x00000001805735ab:  4533c0                   xor        r8d, r8d
0x00000001805735ae:  0f28f2                   movaps     xmm6, xmm2
0x00000001805735b1:  488bd9                   mov        rbx, rcx
0x00000001805735b4:  e827210000               call       0x1805756e0    ; -> 0x1805756e0 (rva=0x5756e0) DesktopCompanionMvp.CharacterExpressionController::ResolveEnabled
0x00000001805735b9:  4885c0                   test       rax, rax
0x00000001805735bc:  745d                     je         0x18057361b    ; jump target 0x18057361b (rva=0x57361b)
0x00000001805735be:  33d2                     xor        edx, edx
0x00000001805735c0:  488bc8                   mov        rcx, rax
0x00000001805735c3:  e8984f0000               call       0x180578560    ; -> 0x180578560 (rva=0x578560) DesktopCompanionMvp.CharacterExpressionDefinition::get_ExpressionId
0x00000001805735c8:  488d8bd8000000           lea        rcx, [rbx + 0xd8]
0x00000001805735cf:  488983d8000000           mov        qword ptr [rbx + 0xd8], rax
0x00000001805735d6:  488bd0                   mov        rdx, rax
0x00000001805735d9:  e8f27acdff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x00000001805735de:  33c9                     xor        ecx, ecx
0x00000001805735e0:  e8fbfdd901               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x00000001805735e5:  f30f100d47f71802         movss      xmm1, dword ptr [rip + 0x218f747]    ; rip -> VA 0x182702d34 rva=0x2702d34 off=0x2700f34 sec=.rdata qword=0x3e75c2903d4ccccd
0x00000001805735ed:  f30f5fce                 maxss      xmm1, xmm6
0x00000001805735f1:  f30f58c1                 addss      xmm0, xmm1
0x00000001805735f5:  f30f1183e0000000         movss      dword ptr [rbx + 0xe0], xmm0
0x00000001805735fd:  c78314010000000080bf     mov        dword ptr [rbx + 0x114], 0xbf800000
0x0000000180573607:  b001                     mov        al, 1
0x0000000180573609:  c6830d01000001           mov        byte ptr [rbx + 0x10d], 1
0x0000000180573610:  0f28742420               movaps     xmm6, xmmword ptr [rsp + 0x20]
0x0000000180573615:  4883c430                 add        rsp, 0x30
0x0000000180573619:  5b                       pop        rbx
0x000000018057361a:  c3                       ret

; --- out-of-line block at VA 0x000000018057361b (rva=0x57361b), independent linear run, stop=ret ---
0x000000018057361b:  0f28742420               movaps     xmm6, xmmword ptr [rsp + 0x20]
0x0000000180573620:  4883c430                 add        rsp, 0x30
0x0000000180573624:  5b                       pop        rbx
0x0000000180573625:  c3                       ret
