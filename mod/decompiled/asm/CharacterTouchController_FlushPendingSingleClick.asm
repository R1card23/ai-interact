; CharacterTouchController::FlushPendingSingleClick(bool)
; RVA=0x607670 VA=0x180607670 file_offset=0x606070
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=55 extra_blocks=0 stop_reason=ret last_va=0x18060776b

0x0000000180607670:  48895c2408               mov        qword ptr [rsp + 8], rbx
0x0000000180607675:  4889742410               mov        qword ptr [rsp + 0x10], rsi
0x000000018060767a:  57                       push       rdi
0x000000018060767b:  4883ec40                 sub        rsp, 0x40
0x000000018060767f:  803de976a60200           cmp        byte ptr [rip + 0x2a676e9], 0    ; rip -> VA 0x18306ed6f rva=0x306ed6f off=0x306c96f sec=.data
0x0000000180607686:  0fb6da                   movzx      ebx, dl
0x0000000180607689:  488bf9                   mov        rdi, rcx
0x000000018060768c:  7513                     jne        0x1806076a1    ; jump target 0x1806076a1 (rva=0x6076a1)
0x000000018060768e:  488d0d43d38102           lea        rcx, [rip + 0x281d343]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180607695:  e80647c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018060769a:  c605ce76a60201           mov        byte ptr [rip + 0x2a676ce], 1    ; rip -> VA 0x18306ed6f rva=0x306ed6f off=0x306c96f sec=.data
0x00000001806076a1:  488b0d30d38102           mov        rcx, qword ptr [rip + 0x281d330]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806076a8:  488bb788000000           mov        rsi, qword ptr [rdi + 0x88]
0x00000001806076af:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806076b6:  7505                     jne        0x1806076bd    ; jump target 0x1806076bd (rva=0x6076bd)
0x00000001806076b8:  e8534ac4ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806076bd:  4533c0                   xor        r8d, r8d
0x00000001806076c0:  33d2                     xor        edx, edx
0x00000001806076c2:  488bce                   mov        rcx, rsi
0x00000001806076c5:  e86632d001               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x00000001806076ca:  84c0                     test       al, al
0x00000001806076cc:  0f858a000000             jne        0x18060775c    ; jump target 0x18060775c (rva=0x60775c)
0x00000001806076d2:  84db                     test       bl, bl
0x00000001806076d4:  7519                     jne        0x1806076ef    ; jump target 0x1806076ef (rva=0x6076ef)
0x00000001806076d6:  33c9                     xor        ecx, ecx
0x00000001806076d8:  e803bdd001               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x00000001806076dd:  f30f5c87ac000000         subss      xmm0, dword ptr [rdi + 0xac]
0x00000001806076e5:  f30f104f4c               movss      xmm1, dword ptr [rdi + 0x4c]
0x00000001806076ea:  0f2fc8                   comiss     xmm1, xmm0
0x00000001806076ed:  776d                     ja         0x18060775c    ; jump target 0x18060775c (rva=0x60775c)
0x00000001806076ef:  488b9f88000000           mov        rbx, qword ptr [rdi + 0x88]
0x00000001806076f6:  488d8f88000000           lea        rcx, [rdi + 0x88]
0x00000001806076fd:  33f6                     xor        esi, esi
0x00000001806076ff:  33d2                     xor        edx, edx
0x0000000180607701:  4889b788000000           mov        qword ptr [rdi + 0x88], rsi
0x0000000180607708:  e8c339c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x000000018060770d:  f30f1087b4000000         movss      xmm0, dword ptr [rdi + 0xb4]
0x0000000180607715:  4533c0                   xor        r8d, r8d
0x0000000180607718:  f30f1097a0000000         movss      xmm2, dword ptr [rdi + 0xa0]
0x0000000180607720:  488bd3                   mov        rdx, rbx
0x0000000180607723:  f30f108fb0000000         movss      xmm1, dword ptr [rdi + 0xb0]
0x000000018060772b:  488bcf                   mov        rcx, rdi
0x000000018060772e:  4889742438               mov        qword ptr [rsp + 0x38], rsi
0x0000000180607733:  c744243001000000         mov        dword ptr [rsp + 0x30], 1
0x000000018060773b:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x0000000180607741:  f30f10879c000000         movss      xmm0, dword ptr [rdi + 0x9c]
0x0000000180607749:  0f14c2                   unpcklps   xmm0, xmm2
0x000000018060774c:  66490f7ec1               movq       r9, xmm0
0x0000000180607751:  f30f114c2420             movss      dword ptr [rsp + 0x20], xmm1
0x0000000180607757:  e804fdffff               call       0x180607460    ; -> 0x180607460 (rva=0x607460) DesktopCompanionMvp.CharacterTouchController::Emit
0x000000018060775c:  488b5c2450               mov        rbx, qword ptr [rsp + 0x50]
0x0000000180607761:  488b742458               mov        rsi, qword ptr [rsp + 0x58]
0x0000000180607766:  4883c440                 add        rsp, 0x40
0x000000018060776a:  5f                       pop        rdi
0x000000018060776b:  c3                       ret
