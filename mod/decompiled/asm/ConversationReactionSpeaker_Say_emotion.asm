; ConversationReactionSpeaker::Say(..., ReactionEmotion, ...)
; RVA=0x6de5b0 VA=0x1806de5b0 file_offset=0x6dcfb0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=94 extra_blocks=0 stop_reason=ret last_va=0x1806de73b

0x00000001806de5b0:  488bc4                   mov        rax, rsp
0x00000001806de5b3:  48895818                 mov        qword ptr [rax + 0x18], rbx
0x00000001806de5b7:  55                       push       rbp
0x00000001806de5b8:  56                       push       rsi
0x00000001806de5b9:  57                       push       rdi
0x00000001806de5ba:  4156                     push       r14
0x00000001806de5bc:  4157                     push       r15
0x00000001806de5be:  488d68b8                 lea        rbp, [rax - 0x48]
0x00000001806de5c2:  4881ec20010000           sub        rsp, 0x120
0x00000001806de5c9:  803d6a0e990200           cmp        byte ptr [rip + 0x2990e6a], 0    ; rip -> VA 0x18306f43a rva=0x306f43a off=0x306d03a sec=.data
0x00000001806de5d0:  498bd9                   mov        rbx, r9
0x00000001806de5d3:  0f2970c8                 movaps     xmmword ptr [rax - 0x38], xmm6
0x00000001806de5d7:  458bf0                   mov        r14d, r8d
0x00000001806de5da:  0f2978b8                 movaps     xmmword ptr [rax - 0x48], xmm7
0x00000001806de5de:  8bfa                     mov        edi, edx
0x00000001806de5e0:  440f2940a8               movaps     xmmword ptr [rax - 0x58], xmm8
0x00000001806de5e5:  488bf1                   mov        rsi, rcx
0x00000001806de5e8:  7513                     jne        0x1806de5fd    ; jump target 0x1806de5fd (rva=0x6de5fd)
0x00000001806de5ea:  488d0d0fc37502           lea        rcx, [rip + 0x275c30f]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de5f1:  e8aad7b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de5f6:  c6053d0e990201           mov        byte ptr [rip + 0x2990e3d], 1    ; rip -> VA 0x18306f43a rva=0x306f43a off=0x306d03a sec=.data
0x00000001806de5fd:  4533ff                   xor        r15d, r15d
0x00000001806de600:  488d4c2458               lea        rcx, [rsp + 0x58]
0x00000001806de605:  0f57c0                   xorps      xmm0, xmm0
0x00000001806de608:  4c897c2442               mov        qword ptr [rsp + 0x42], r15
0x00000001806de60d:  33c0                     xor        eax, eax
0x00000001806de60f:  44897c2454               mov        dword ptr [rsp + 0x54], r15d
0x00000001806de614:  33d2                     xor        edx, edx
0x00000001806de616:  4889442444               mov        qword ptr [rsp + 0x44], rax
0x00000001806de61b:  0f11442478               movups     xmmword ptr [rsp + 0x78], xmm0
0x00000001806de620:  488945a8                 mov        qword ptr [rbp - 0x58], rax
0x00000001806de624:  0f114588                 movups     xmmword ptr [rbp - 0x78], xmm0
0x00000001806de628:  4c897c2470               mov        qword ptr [rsp + 0x70], r15
0x00000001806de62d:  0f114598                 movups     xmmword ptr [rbp - 0x68], xmm0
0x00000001806de631:  6689442440               mov        word ptr [rsp + 0x40], ax
0x00000001806de636:  f30f7f442460             movdqu     xmmword ptr [rsp + 0x60], xmm0
0x00000001806de63c:  4c897c244c               mov        qword ptr [rsp + 0x4c], r15
0x00000001806de641:  4c897c2458               mov        qword ptr [rsp + 0x58], r15
0x00000001806de646:  e885cab6ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x00000001806de64b:  33d2                     xor        edx, edx
0x00000001806de64d:  66c74424600001           mov        word ptr [rsp + 0x60], 0x100
0x00000001806de654:  488d4c2468               lea        rcx, [rsp + 0x68]
0x00000001806de659:  4c897c2468               mov        qword ptr [rsp + 0x68], r15
0x00000001806de65e:  e86dcab6ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x00000001806de663:  44383dc40d9902           cmp        byte ptr [rip + 0x2990dc4], r15b    ; rip -> VA 0x18306f42e rva=0x306f42e off=0x306d02e sec=.data
0x00000001806de66a:  6644897c2470             mov        word ptr [rsp + 0x70], r15w
0x00000001806de670:  7513                     jne        0x1806de685    ; jump target 0x1806de685 (rva=0x6de685)
0x00000001806de672:  488d0d077a7302           lea        rcx, [rip + 0x2737a07]    ; rip -> VA 0x182e16080 rva=0x2e16080 off=0x2e13c80 sec=.data qword=0x00000000c0011f6f
0x00000001806de679:  e822d7b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de67e:  c605a90d990201           mov        byte ptr [rip + 0x2990da9], 1    ; rip -> VA 0x18306f42e rva=0x306f42e off=0x306d02e sec=.data
0x00000001806de685:  0f10442440               movups     xmm0, xmmword ptr [rsp + 0x40]
0x00000001806de68a:  4c8b05ef797302           mov        r8, qword ptr [rip + 0x27379ef]    ; rip -> VA 0x182e16080 rva=0x2e16080 off=0x2e13c80 sec=.data qword=0x00000000c0011f6f
0x00000001806de691:  488d5558                 lea        rdx, [rbp + 0x58]
0x00000001806de695:  0f107c2450               movups     xmm7, xmmword ptr [rsp + 0x50]
0x00000001806de69a:  488d4d50                 lea        rcx, [rbp + 0x50]
0x00000001806de69e:  4c897d50                 mov        qword ptr [rbp + 0x50], r15
0x00000001806de6a2:  440f10442460             movups     xmm8, xmmword ptr [rsp + 0x60]
0x00000001806de6a8:  44897558                 mov        dword ptr [rbp + 0x58], r14d
0x00000001806de6ac:  f20f10742470             movsd      xmm6, qword ptr [rsp + 0x70]
0x00000001806de6b2:  0f1145b0                 movups     xmmword ptr [rbp - 0x50], xmm0
0x00000001806de6b6:  e8652f8500               call       0x180f31620    ; -> 0x180f31620 (rva=0xf31620)
0x00000001806de6bb:  488b4550                 mov        rax, qword ptr [rbp + 0x50]
0x00000001806de6bf:  488b0d3ac27502           mov        rcx, qword ptr [rip + 0x275c23a]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de6c6:  488945b4                 mov        qword ptr [rbp - 0x4c], rax
0x00000001806de6ca:  0f1045b0                 movups     xmm0, xmmword ptr [rbp - 0x50]
0x00000001806de6ce:  0f117d88                 movups     xmmword ptr [rbp - 0x78], xmm7
0x00000001806de6d2:  0f11442478               movups     xmmword ptr [rsp + 0x78], xmm0
0x00000001806de6d7:  440f114598               movups     xmmword ptr [rbp - 0x68], xmm8
0x00000001806de6dc:  f20f1175a8               movsd      qword ptr [rbp - 0x58], xmm6
0x00000001806de6e1:  4439b9e4000000           cmp        dword ptr [rcx + 0xe4], r15d
0x00000001806de6e8:  7505                     jne        0x1806de6ef    ; jump target 0x1806de6ef (rva=0x6de6ef)
0x00000001806de6ea:  e821dab6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de6ef:  488b4578                 mov        rax, qword ptr [rbp + 0x78]
0x00000001806de6f3:  4c8d442478               lea        r8, [rsp + 0x78]
0x00000001806de6f8:  4c897c2430               mov        qword ptr [rsp + 0x30], r15
0x00000001806de6fd:  4c8bcb                   mov        r9, rbx
0x00000001806de700:  4889442428               mov        qword ptr [rsp + 0x28], rax
0x00000001806de705:  8bd7                     mov        edx, edi
0x00000001806de707:  8b4570                   mov        eax, dword ptr [rbp + 0x70]
0x00000001806de70a:  488bce                   mov        rcx, rsi
0x00000001806de70d:  89442420                 mov        dword ptr [rsp + 0x20], eax
0x00000001806de711:  e82a000000               call       0x1806de740    ; -> 0x1806de740 (rva=0x6de740) DesktopCompanionMvp.ConversationReactionSpeaker::Say
0x00000001806de716:  4c8d9c2420010000         lea        r11, [rsp + 0x120]
0x00000001806de71e:  498b5b40                 mov        rbx, qword ptr [r11 + 0x40]
0x00000001806de722:  410f2873f0               movaps     xmm6, xmmword ptr [r11 - 0x10]
0x00000001806de727:  410f287be0               movaps     xmm7, xmmword ptr [r11 - 0x20]
0x00000001806de72c:  450f2843d0               movaps     xmm8, xmmword ptr [r11 - 0x30]
0x00000001806de731:  498be3                   mov        rsp, r11
0x00000001806de734:  415f                     pop        r15
0x00000001806de736:  415e                     pop        r14
0x00000001806de738:  5f                       pop        rdi
0x00000001806de739:  5e                       pop        rsi
0x00000001806de73a:  5d                       pop        rbp
0x00000001806de73b:  c3                       ret
