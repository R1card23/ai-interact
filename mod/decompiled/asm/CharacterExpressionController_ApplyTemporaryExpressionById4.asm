; CharacterExpressionController::ApplyTemporaryExpressionById(string, float, float, float)
; RVA=0x573630 VA=0x180573630 file_offset=0x572030
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=37 extra_blocks=1 stop_reason=ret last_va=0x1805736cb

0x0000000180573630:  4053                     push       rbx
0x0000000180573632:  4883ec30                 sub        rsp, 0x30
0x0000000180573636:  0f29742420               movaps     xmmword ptr [rsp + 0x20], xmm6
0x000000018057363b:  4533c0                   xor        r8d, r8d
0x000000018057363e:  0f28f2                   movaps     xmm6, xmm2
0x0000000180573641:  488bd9                   mov        rbx, rcx
0x0000000180573644:  e897200000               call       0x1805756e0    ; -> 0x1805756e0 (rva=0x5756e0) DesktopCompanionMvp.CharacterExpressionController::ResolveEnabled
0x0000000180573649:  4885c0                   test       rax, rax
0x000000018057364c:  747e                     je         0x1805736cc    ; jump target 0x1805736cc (rva=0x5736cc)
0x000000018057364e:  33d2                     xor        edx, edx
0x0000000180573650:  488bc8                   mov        rcx, rax
0x0000000180573653:  e8084f0000               call       0x180578560    ; -> 0x180578560 (rva=0x578560) DesktopCompanionMvp.CharacterExpressionDefinition::get_ExpressionId
0x0000000180573658:  488d8bd8000000           lea        rcx, [rbx + 0xd8]
0x000000018057365f:  488983d8000000           mov        qword ptr [rbx + 0xd8], rax
0x0000000180573666:  488bd0                   mov        rdx, rax
0x0000000180573669:  e8627acdff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x000000018057366e:  33c9                     xor        ecx, ecx
0x0000000180573670:  e86bfdd901               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180573675:  f30f100db7f61802         movss      xmm1, dword ptr [rip + 0x218f6b7]    ; rip -> VA 0x182702d34 rva=0x2702d34 off=0x2700f34 sec=.rdata qword=0x3e75c2903d4ccccd
0x000000018057367d:  f30f10542460             movss      xmm2, dword ptr [rsp + 0x60]
0x0000000180573683:  f30f5fce                 maxss      xmm1, xmm6
0x0000000180573687:  f30f58c1                 addss      xmm0, xmm1
0x000000018057368b:  f30f1183e0000000         movss      dword ptr [rbx + 0xe0], xmm0
0x0000000180573693:  f30f10050df61802         movss      xmm0, dword ptr [rip + 0x218f60d]    ; rip -> VA 0x182702ca8 rva=0x2702ca8 off=0x2700ea8 sec=.rdata qword=0xc0000000bf800000
0x000000018057369b:  0f2fc2                   comiss     xmm0, xmm2
0x000000018057369e:  770d                     ja         0x1805736ad    ; jump target 0x1805736ad (rva=0x5736ad)
0x00000001805736a0:  f30f100570f51802         movss      xmm0, dword ptr [rip + 0x218f570]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x00000001805736a8:  0f2fd0                   comiss     xmm2, xmm0
0x00000001805736ab:  7603                     jbe        0x1805736b0    ; jump target 0x1805736b0 (rva=0x5736b0)
0x00000001805736ad:  0f28d0                   movaps     xmm2, xmm0
0x00000001805736b0:  f30f119314010000         movss      dword ptr [rbx + 0x114], xmm2
0x00000001805736b8:  b001                     mov        al, 1
0x00000001805736ba:  c6830d01000001           mov        byte ptr [rbx + 0x10d], 1
0x00000001805736c1:  0f28742420               movaps     xmm6, xmmword ptr [rsp + 0x20]
0x00000001805736c6:  4883c430                 add        rsp, 0x30
0x00000001805736ca:  5b                       pop        rbx
0x00000001805736cb:  c3                       ret

; --- out-of-line block at VA 0x00000001805736cc (rva=0x5736cc), independent linear run, stop=ret ---
0x00000001805736cc:  0f28742420               movaps     xmm6, xmmword ptr [rsp + 0x20]
0x00000001805736d1:  4883c430                 add        rsp, 0x30
0x00000001805736d5:  5b                       pop        rbx
0x00000001805736d6:  c3                       ret
