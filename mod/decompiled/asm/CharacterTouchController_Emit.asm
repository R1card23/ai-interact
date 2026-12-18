; CharacterTouchController::Emit
; RVA=0x607460 VA=0x180607460 file_offset=0x605e60
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=118 extra_blocks=0 stop_reason=ret last_va=0x180607651

0x0000000180607460:  4055                     push       rbp
0x0000000180607462:  53                       push       rbx
0x0000000180607463:  56                       push       rsi
0x0000000180607464:  57                       push       rdi
0x0000000180607465:  4157                     push       r15
0x0000000180607467:  488d6c24e9               lea        rbp, [rsp - 0x17]
0x000000018060746c:  4881ece0000000           sub        rsp, 0xe0
0x0000000180607473:  803df778a60200           cmp        byte ptr [rip + 0x2a678f7], 0    ; rip -> VA 0x18306ed71 rva=0x306ed71 off=0x306c971 sec=.data
0x000000018060747a:  458bf8                   mov        r15d, r8d
0x000000018060747d:  0f29b424d0000000         movaps     xmmword ptr [rsp + 0xd0], xmm6
0x0000000180607485:  488bf2                   mov        rsi, rdx
0x0000000180607488:  66490f6ef1               movq       xmm6, r9
0x000000018060748d:  488bd9                   mov        rbx, rcx
0x0000000180607490:  f20f11742438             movsd      qword ptr [rsp + 0x38], xmm6
0x0000000180607496:  7513                     jne        0x1806074ab    ; jump target 0x1806074ab (rva=0x6074ab)
0x0000000180607498:  488d0d39d58102           lea        rcx, [rip + 0x281d539]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018060749f:  e8fc48c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806074a4:  c605c678a60201           mov        byte ptr [rip + 0x2a678c6], 1    ; rip -> VA 0x18306ed71 rva=0x306ed71 off=0x306c971 sec=.data
0x00000001806074ab:  488b0d26d58102           mov        rcx, qword ptr [rip + 0x281d526]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806074b2:  33ff                     xor        edi, edi
0x00000001806074b4:  48897c2430               mov        qword ptr [rsp + 0x30], rdi
0x00000001806074b9:  39b9e4000000             cmp        dword ptr [rcx + 0xe4], edi
0x00000001806074bf:  7505                     jne        0x1806074c6    ; jump target 0x1806074c6 (rva=0x6074c6)
0x00000001806074c1:  e84a4cc4ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806074c6:  4533c0                   xor        r8d, r8d
0x00000001806074c9:  33d2                     xor        edx, edx
0x00000001806074cb:  488bce                   mov        rcx, rsi
0x00000001806074ce:  e85d34d001               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x00000001806074d3:  84c0                     test       al, al
0x00000001806074d5:  0f8561010000             jne        0x18060763c    ; jump target 0x18060763c (rva=0x60763c)
0x00000001806074db:  33d2                     xor        edx, edx
0x00000001806074dd:  488bcb                   mov        rcx, rbx
0x00000001806074e0:  e85b060000               call       0x180607b40    ; -> 0x180607b40 (rva=0x607b40) DesktopCompanionMvp.CharacterTouchController::IsTouchAllowed
0x00000001806074e5:  84c0                     test       al, al
0x00000001806074e7:  753d                     jne        0x180607526    ; jump target 0x180607526 (rva=0x607526)
0x00000001806074e9:  4839bbc0000000           cmp        qword ptr [rbx + 0xc0], rdi
0x00000001806074f0:  0f8446010000             je         0x18060763c    ; jump target 0x18060763c (rva=0x60763c)
0x00000001806074f6:  488b8bc0000000           mov        rcx, qword ptr [rbx + 0xc0]
0x00000001806074fd:  488d554f                 lea        rdx, [rbp + 0x4f]
0x0000000180607501:  488b4118                 mov        rax, qword ptr [rcx + 0x18]
0x0000000180607505:  4c8b4128                 mov        r8, qword ptr [rcx + 0x28]
0x0000000180607509:  488b4940                 mov        rcx, qword ptr [rcx + 0x40]
0x000000018060750d:  ffd0                     call       rax
0x000000018060750f:  40387d4f                 cmp        byte ptr [rbp + 0x4f], dil
0x0000000180607513:  0f8423010000             je         0x18060763c    ; jump target 0x18060763c (rva=0x60763c)
0x0000000180607519:  41f7c7fbffffff           test       r15d, 0xfffffffb
0x0000000180607520:  0f8516010000             jne        0x18060763c    ; jump target 0x18060763c (rva=0x60763c)
0x0000000180607526:  488d442430               lea        rax, [rsp + 0x30]
0x000000018060752b:  48897c2428               mov        qword ptr [rsp + 0x28], rdi
0x0000000180607530:  66490f7ef1               movq       r9, xmm6
0x0000000180607535:  4889442420               mov        qword ptr [rsp + 0x20], rax
0x000000018060753a:  4c8bc6                   mov        r8, rsi
0x000000018060753d:  4c89b42410010000         mov        qword ptr [rsp + 0x110], r14
0x0000000180607545:  488bd3                   mov        rdx, rbx
0x0000000180607548:  488d4df7                 lea        rcx, [rbp - 9]
0x000000018060754c:  e88f0c0000               call       0x1806081e0    ; -> 0x1806081e0 (rva=0x6081e0) DesktopCompanionMvp.CharacterTouchController::ResolveWorldPosition
0x0000000180607551:  4c8bb3c8000000           mov        r14, qword ptr [rbx + 0xc8]
0x0000000180607558:  4d85f6                   test       r14, r14
0x000000018060755b:  0f84d3000000             je         0x180607634    ; jump target 0x180607634 (rva=0x607634)
0x0000000180607561:  488b7c2430               mov        rdi, qword ptr [rsp + 0x30]
0x0000000180607566:  f20f1030                 movsd      xmm6, qword ptr [rax]
0x000000018060756a:  488d4c2440               lea        rcx, [rsp + 0x40]
0x000000018060756f:  8b5808                   mov        ebx, dword ptr [rax + 8]
0x0000000180607572:  0f57c0                   xorps      xmm0, xmm0
0x0000000180607575:  0f57c9                   xorps      xmm1, xmm1
0x0000000180607578:  4889742440               mov        qword ptr [rsp + 0x40], rsi
0x000000018060757d:  488bd6                   mov        rdx, rsi
0x0000000180607580:  f30f7f442448             movdqu     xmmword ptr [rsp + 0x48], xmm0
0x0000000180607586:  f30f7f4d8f               movdqu     xmmword ptr [rbp - 0x71], xmm1
0x000000018060758b:  f30f7f459f               movdqu     xmmword ptr [rbp - 0x61], xmm0
0x0000000180607590:  e83b3bc4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180607595:  f30f10442438             movss      xmm0, dword ptr [rsp + 0x38]
0x000000018060759b:  488d4d97                 lea        rcx, [rbp - 0x69]
0x000000018060759f:  f30f104c243c             movss      xmm1, dword ptr [rsp + 0x3c]
0x00000001806075a5:  488bd7                   mov        rdx, rdi
0x00000001806075a8:  f30f114583               movss      dword ptr [rbp - 0x7d], xmm0
0x00000001806075ad:  f30f114d87               movss      dword ptr [rbp - 0x79], xmm1
0x00000001806075b2:  44897c2448               mov        dword ptr [rsp + 0x48], r15d
0x00000001806075b7:  f20f11758b               movsd      qword ptr [rbp - 0x75], xmm6
0x00000001806075bc:  895d93                   mov        dword ptr [rbp - 0x6d], ebx
0x00000001806075bf:  48897d97                 mov        qword ptr [rbp - 0x69], rdi
0x00000001806075c3:  e8083bc4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x00000001806075c8:  0f10442440               movups     xmm0, xmmword ptr [rsp + 0x40]
0x00000001806075cd:  498b4618                 mov        rax, qword ptr [r14 + 0x18]
0x00000001806075d1:  b901000000               mov        ecx, 1
0x00000001806075d6:  394d77                   cmp        dword ptr [rbp + 0x77], ecx
0x00000001806075d9:  488d55b7                 lea        rdx, [rbp - 0x49]
0x00000001806075dd:  0f104d87                 movups     xmm1, xmmword ptr [rbp - 0x79]
0x00000001806075e1:  0f4d4d77                 cmovge     ecx, dword ptr [rbp + 0x77]
0x00000001806075e5:  4d8b4628                 mov        r8, qword ptr [r14 + 0x28]
0x00000001806075e9:  0f57d2                   xorps      xmm2, xmm2
0x00000001806075ec:  f30f5f5567               maxss      xmm2, dword ptr [rbp + 0x67]
0x00000001806075f1:  0f2945b7                 movaps     xmmword ptr [rbp - 0x49], xmm0
0x00000001806075f5:  0f57db                   xorps      xmm3, xmm3
0x00000001806075f8:  0f104597                 movups     xmm0, xmmword ptr [rbp - 0x69]
0x00000001806075fc:  894da7                   mov        dword ptr [rbp - 0x59], ecx
0x00000001806075ff:  f30f5f5d6f               maxss      xmm3, dword ptr [rbp + 0x6f]
0x0000000180607604:  498b4e40                 mov        rcx, qword ptr [r14 + 0x40]
0x0000000180607608:  0fc6c0d2                 shufps     xmm0, xmm0, 0xd2
0x000000018060760c:  f30f10c2                 movss      xmm0, xmm2
0x0000000180607610:  0f294dc7                 movaps     xmmword ptr [rbp - 0x39], xmm1
0x0000000180607614:  0fc6c027                 shufps     xmm0, xmm0, 0x27
0x0000000180607618:  f30f10c3                 movss      xmm0, xmm3
0x000000018060761c:  0fc6c039                 shufps     xmm0, xmm0, 0x39
0x0000000180607620:  0f114597                 movups     xmmword ptr [rbp - 0x69], xmm0
0x0000000180607624:  0f2945d7                 movaps     xmmword ptr [rbp - 0x29], xmm0
0x0000000180607628:  f20f1045a7               movsd      xmm0, qword ptr [rbp - 0x59]
0x000000018060762d:  f20f1145e7               movsd      qword ptr [rbp - 0x19], xmm0
0x0000000180607632:  ffd0                     call       rax
0x0000000180607634:  4c8bb42410010000         mov        r14, qword ptr [rsp + 0x110]
0x000000018060763c:  0f28b424d0000000         movaps     xmm6, xmmword ptr [rsp + 0xd0]
0x0000000180607644:  4881c4e0000000           add        rsp, 0xe0
0x000000018060764b:  415f                     pop        r15
0x000000018060764d:  5f                       pop        rdi
0x000000018060764e:  5e                       pop        rsi
0x000000018060764f:  5b                       pop        rbx
0x0000000180607650:  5d                       pop        rbp
0x0000000180607651:  c3                       ret
