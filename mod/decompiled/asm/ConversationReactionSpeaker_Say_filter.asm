; ConversationReactionSpeaker::Say(..., ConversationReactionFilter&, ...)
; RVA=0x6de740 VA=0x1806de740 file_offset=0x6dd140
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=349 extra_blocks=1 stop_reason=ret last_va=0x1806ded2f

0x00000001806de740:  4c89442418               mov        qword ptr [rsp + 0x18], r8
0x00000001806de745:  55                       push       rbp
0x00000001806de746:  56                       push       rsi
0x00000001806de747:  57                       push       rdi
0x00000001806de748:  4154                     push       r12
0x00000001806de74a:  4155                     push       r13
0x00000001806de74c:  4156                     push       r14
0x00000001806de74e:  4157                     push       r15
0x00000001806de750:  4883ec50                 sub        rsp, 0x50
0x00000001806de754:  488d6c2440               lea        rbp, [rsp + 0x40]
0x00000001806de759:  803dd90c990200           cmp        byte ptr [rip + 0x2990cd9], 0    ; rip -> VA 0x18306f439 rva=0x306f439 off=0x306d039 sec=.data
0x00000001806de760:  4d8be9                   mov        r13, r9
0x00000001806de763:  48895d50                 mov        qword ptr [rbp + 0x50], rbx
0x00000001806de767:  448be2                   mov        r12d, edx
0x00000001806de76a:  488bf1                   mov        rsi, rcx
0x00000001806de76d:  7543                     jne        0x1806de7b2    ; jump target 0x1806de7b2 (rva=0x6de7b2)
0x00000001806de76f:  488d0d8ac17502           lea        rcx, [rip + 0x275c18a]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de776:  e825d6b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de77b:  488d0d2ecf7302           lea        rcx, [rip + 0x273cf2e]    ; rip -> VA 0x182e1b6b0 rva=0x2e1b6b0 off=0x2e192b0 sec=.data qword=0x00000000c0012021
0x00000001806de782:  e819d6b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de787:  488d0d1ad07302           lea        rcx, [rip + 0x273d01a]    ; rip -> VA 0x182e1b7a8 rva=0x2e1b7a8 off=0x2e193a8 sec=.data qword=0x00000000c0012023
0x00000001806de78e:  e80dd6b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de793:  488d0d3e627402           lea        rcx, [rip + 0x274623e]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806de79a:  e801d6b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de79f:  488d0daae17502           lea        rcx, [rip + 0x275e1aa]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806de7a6:  e8f5d5b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de7ab:  c605870c990201           mov        byte ptr [rip + 0x2990c87], 1    ; rip -> VA 0x18306f439 rva=0x306f439 off=0x306d039 sec=.data
0x00000001806de7b2:  488b0d47c17502           mov        rcx, qword ptr [rip + 0x275c147]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de7b9:  33c0                     xor        eax, eax
0x00000001806de7bb:  48894508                 mov        qword ptr [rbp + 8], rax
0x00000001806de7bf:  48894500                 mov        qword ptr [rbp], rax
0x00000001806de7c3:  3981e4000000             cmp        dword ptr [rcx + 0xe4], eax
0x00000001806de7c9:  7505                     jne        0x1806de7d0    ; jump target 0x1806de7d0 (rva=0x6de7d0)
0x00000001806de7cb:  e840d9b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de7d0:  33d2                     xor        edx, edx
0x00000001806de7d2:  418bcc                   mov        ecx, r12d
0x00000001806de7d5:  e866faffff               call       0x1806de240    ; -> 0x1806de240 (rva=0x6de240) DesktopCompanionMvp.ConversationReactionSpeaker::CanSpeak
0x00000001806de7da:  84c0                     test       al, al
0x00000001806de7dc:  0f849d040000             je         0x1806dec7f    ; jump target 0x1806dec7f (rva=0x6dec7f)
0x00000001806de7e2:  488b4578                 mov        rax, qword ptr [rbp + 0x78]
0x00000001806de7e6:  48894500                 mov        qword ptr [rbp], rax
0x00000001806de7ea:  488b05b7cf7302           mov        rax, qword ptr [rip + 0x273cfb7]    ; rip -> VA 0x182e1b7a8 rva=0x2e1b7a8 off=0x2e193a8 sec=.data qword=0x00000000c0012023
0x00000001806de7f1:  488b4020                 mov        rax, qword ptr [rax + 0x20]
0x00000001806de7f5:  f6803501000001           test       byte ptr [rax + 0x135], 1
0x00000001806de7fc:  7508                     jne        0x1806de806    ; jump target 0x1806de806 (rva=0x6de806)
0x00000001806de7fe:  488bc8                   mov        rcx, rax
0x00000001806de801:  e82aadb6ff               call       0x180249530    ; -> 0x180249530 (rva=0x249530)
0x00000001806de806:  488b80c0000000           mov        rax, qword ptr [rax + 0xc0]
0x00000001806de80d:  488d4d00                 lea        rcx, [rbp]
0x00000001806de811:  488b5008                 mov        rdx, qword ptr [rax + 8]
0x00000001806de815:  488b9280000000           mov        rdx, qword ptr [rdx + 0x80]
0x00000001806de81c:  e8cfd1b6ff               call       0x18024b9f0    ; -> 0x18024b9f0 (rva=0x24b9f0)
0x00000001806de821:  803800                   cmp        byte ptr [rax], 0
0x00000001806de824:  0f84a6000000             je         0x1806de8d0    ; jump target 0x1806de8d0 (rva=0x6de8d0)
0x00000001806de82a:  488b1d7fce7302           mov        rbx, qword ptr [rip + 0x273ce7f]    ; rip -> VA 0x182e1b6b0 rva=0x2e1b6b0 off=0x2e192b0 sec=.data qword=0x00000000c0012021
0x00000001806de831:  488b4320                 mov        rax, qword ptr [rbx + 0x20]
0x00000001806de835:  f6803501000001           test       byte ptr [rax + 0x135], 1
0x00000001806de83c:  7508                     jne        0x1806de846    ; jump target 0x1806de846 (rva=0x6de846)
0x00000001806de83e:  488bc8                   mov        rcx, rax
0x00000001806de841:  e8eaacb6ff               call       0x180249530    ; -> 0x180249530 (rva=0x249530)
0x00000001806de846:  488b80c0000000           mov        rax, qword ptr [rax + 0xc0]
0x00000001806de84d:  488b08                   mov        rcx, qword ptr [rax]
0x00000001806de850:  8bb9fc000000             mov        edi, dword ptr [rcx + 0xfc]
0x00000001806de856:  488d470f                 lea        rax, [rdi + 0xf]
0x00000001806de85a:  483bc7                   cmp        rax, rdi
0x00000001806de85d:  770a                     ja         0x1806de869    ; jump target 0x1806de869 (rva=0x6de869)
0x00000001806de85f:  48b8f0ffffffffffff0f     movabs     rax, 0xffffffffffffff0
0x00000001806de869:  4883e0f0                 and        rax, 0xfffffffffffffff0
0x00000001806de86d:  e8cecabfff               call       0x1802db340    ; -> 0x1802db340 (rva=0x2db340)
0x00000001806de872:  482be0                   sub        rsp, rax
0x00000001806de875:  488b4320                 mov        rax, qword ptr [rbx + 0x20]
0x00000001806de879:  f6803501000001           test       byte ptr [rax + 0x135], 1
0x00000001806de880:  4c8d742440               lea        r14, [rsp + 0x40]
0x00000001806de885:  7508                     jne        0x1806de88f    ; jump target 0x1806de88f (rva=0x6de88f)
0x00000001806de887:  488bc8                   mov        rcx, rax
0x00000001806de88a:  e8a1acb6ff               call       0x180249530    ; -> 0x180249530 (rva=0x249530)
0x00000001806de88f:  488b80c0000000           mov        rax, qword ptr [rax + 0xc0]
0x00000001806de896:  488b4808                 mov        rcx, qword ptr [rax + 8]
0x00000001806de89a:  488b9180000000           mov        rdx, qword ptr [rcx + 0x80]
0x00000001806de8a1:  488d4d00                 lea        rcx, [rbp]
0x00000001806de8a5:  4883c220                 add        rdx, 0x20
0x00000001806de8a9:  e842d1b6ff               call       0x18024b9f0    ; -> 0x18024b9f0 (rva=0x24b9f0)
0x00000001806de8ae:  4c8bc7                   mov        r8, rdi
0x00000001806de8b1:  488bd0                   mov        rdx, rax
0x00000001806de8b4:  498bce                   mov        rcx, r14
0x00000001806de8b7:  e8b40fc3ff               call       0x18030f870    ; -> 0x18030f870 (rva=0x30f870)
0x00000001806de8bc:  4c8bc7                   mov        r8, rdi
0x00000001806de8bf:  488d4d58                 lea        rcx, [rbp + 0x58]
0x00000001806de8c3:  498bd6                   mov        rdx, r14
0x00000001806de8c6:  e8a50fc3ff               call       0x18030f870    ; -> 0x18030f870 (rva=0x30f870)
0x00000001806de8cb:  8b7d58                   mov        edi, dword ptr [rbp + 0x58]
0x00000001806de8ce:  eb26                     jmp        0x1806de8f6    ; jump target 0x1806de8f6 (rva=0x6de8f6)
0x00000001806de8d0:  488b0d29c07502           mov        rcx, qword ptr [rip + 0x275c029]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de8d7:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de8de:  7505                     jne        0x1806de8e5    ; jump target 0x1806de8e5 (rva=0x6de8e5)
0x00000001806de8e0:  e82bd8b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de8e5:  4183fc03                 cmp        r12d, 3
0x00000001806de8e9:  bf90010000               mov        edi, 0x190
0x00000001806de8ee:  b864000000               mov        eax, 0x64
0x00000001806de8f3:  0f4cf8                   cmovl      edi, eax
0x00000001806de8f6:  488b0d53e07502           mov        rcx, qword ptr [rip + 0x275e053]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806de8fd:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de904:  7505                     jne        0x1806de90b    ; jump target 0x1806de90b (rva=0x6de90b)
0x00000001806de906:  e805d8b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de90b:  33c9                     xor        ecx, ecx
0x00000001806de90d:  e82edad5ff               call       0x18043c340    ; -> 0x18043c340 (rva=0x43c340) DesktopCompanionMvp.RecordedVoiceLibrary::ResolveAudio
0x00000001806de912:  488b0dbf607402           mov        rcx, qword ptr [rip + 0x27460bf]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806de919:  488bd8                   mov        rbx, rax
0x00000001806de91c:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de923:  7505                     jne        0x1806de92a    ; jump target 0x1806de92a (rva=0x6de92a)
0x00000001806de925:  e8e6d7b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de92a:  4533c0                   xor        r8d, r8d
0x00000001806de92d:  33d2                     xor        edx, edx
0x00000001806de92f:  488bcb                   mov        rcx, rbx
0x00000001806de932:  e889c1c201               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x00000001806de937:  84c0                     test       al, al
0x00000001806de939:  7446                     je         0x1806de981    ; jump target 0x1806de981 (rva=0x6de981)
0x00000001806de93b:  4885db                   test       rbx, rbx
0x00000001806de93e:  0f84ec030000             je         0x1806ded30    ; jump target 0x1806ded30 (rva=0x6ded30)
0x00000001806de944:  4533c0                   xor        r8d, r8d
0x00000001806de947:  8bd7                     mov        edx, edi
0x00000001806de949:  488bcb                   mov        rcx, rbx
0x00000001806de94c:  e82fe4edff               call       0x1805bcd80    ; -> 0x1805bcd80 (rva=0x5bcd80) DesktopCompanionMvp.CharacterReactionAudioController::PeekVoice
0x00000001806de951:  83f801                   cmp        eax, 1
0x00000001806de954:  752b                     jne        0x1806de981    ; jump target 0x1806de981 (rva=0x6de981)
0x00000001806de956:  488b0da3bf7502           mov        rcx, qword ptr [rip + 0x275bfa3]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de95d:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de964:  7505                     jne        0x1806de96b    ; jump target 0x1806de96b (rva=0x6de96b)
0x00000001806de966:  e8a5d7b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de96b:  33c9                     xor        ecx, ecx
0x00000001806de96d:  e84ee4ffff               call       0x1806dcdc0    ; -> 0x1806dcdc0 (rva=0x6dcdc0)
0x00000001806de972:  33d2                     xor        edx, edx
0x00000001806de974:  8d4801                   lea        ecx, [rax + 1]
0x00000001806de977:  e864e5ffff               call       0x1806dcee0    ; -> 0x1806dcee0 (rva=0x6dcee0)
0x00000001806de97c:  e999030000               jmp        0x1806ded1a    ; jump target 0x1806ded1a (rva=0x6ded1a)
0x00000001806de981:  488b0d78bf7502           mov        rcx, qword ptr [rip + 0x275bf78]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de988:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de98f:  7505                     jne        0x1806de996    ; jump target 0x1806de996 (rva=0x6de996)
0x00000001806de991:  e87ad7b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de996:  803d420b990200           cmp        byte ptr [rip + 0x2990b42], 0    ; rip -> VA 0x18306f4df rva=0x306f4df off=0x306d0df sec=.data
0x00000001806de99d:  7513                     jne        0x1806de9b2    ; jump target 0x1806de9b2 (rva=0x6de9b2)
0x00000001806de99f:  488d0d5abf7502           lea        rcx, [rip + 0x275bf5a]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de9a6:  e8f5d3b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de9ab:  c6052d0b990201           mov        byte ptr [rip + 0x2990b2d], 1    ; rip -> VA 0x18306f4df rva=0x306f4df off=0x306d0df sec=.data
0x00000001806de9b2:  488b0d47bf7502           mov        rcx, qword ptr [rip + 0x275bf47]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de9b9:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806de9c0:  7505                     jne        0x1806de9c7    ; jump target 0x1806de9c7 (rva=0x6de9c7)
0x00000001806de9c2:  e849d7b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806de9c7:  488b0532bf7502           mov        rax, qword ptr [rip + 0x275bf32]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de9ce:  488b90b8000000           mov        rdx, qword ptr [rax + 0xb8]
0x00000001806de9d5:  c6421000                 mov        byte ptr [rdx + 0x10], 0
0x00000001806de9d9:  803dfe0a990200           cmp        byte ptr [rip + 0x2990afe], 0    ; rip -> VA 0x18306f4de rva=0x306f4de off=0x306d0de sec=.data
0x00000001806de9e0:  488b05d94d9a02           mov        rax, qword ptr [rip + 0x29a4dd9]    ; rip -> VA 0x1830837c0 rva=0x30837c0 off=0x30813c0 sec=.data
0x00000001806de9e7:  488b90b8000000           mov        rdx, qword ptr [rax + 0xb8]
0x00000001806de9ee:  488b1a                   mov        rbx, qword ptr [rdx]
0x00000001806de9f1:  7513                     jne        0x1806dea06    ; jump target 0x1806dea06 (rva=0x6dea06)
0x00000001806de9f3:  488d0d06bf7502           lea        rcx, [rip + 0x275bf06]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806de9fa:  e8a1d3b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806de9ff:  c605d80a990201           mov        byte ptr [rip + 0x2990ad8], 1    ; rip -> VA 0x18306f4de rva=0x306f4de off=0x306d0de sec=.data
0x00000001806dea06:  488b05f3be7502           mov        rax, qword ptr [rip + 0x275bef3]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dea0d:  83b8e400000000           cmp        dword ptr [rax + 0xe4], 0
0x00000001806dea14:  750f                     jne        0x1806dea25    ; jump target 0x1806dea25 (rva=0x6dea25)
0x00000001806dea16:  488bc8                   mov        rcx, rax
0x00000001806dea19:  e8f2d6b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dea1e:  488b05dbbe7502           mov        rax, qword ptr [rip + 0x275bedb]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dea25:  488b80b8000000           mov        rax, qword ptr [rax + 0xb8]
0x00000001806dea2c:  488bd3                   mov        rdx, rbx
0x00000001806dea2f:  48895808                 mov        qword ptr [rax + 8], rbx
0x00000001806dea33:  488b05c6be7502           mov        rax, qword ptr [rip + 0x275bec6]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dea3a:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x00000001806dea41:  4883c108                 add        rcx, 8
0x00000001806dea45:  e886c6b6ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x00000001806dea4a:  448b7d70                 mov        r15d, dword ptr [rbp + 0x70]
0x00000001806dea4e:  41f6c704                 test       r15b, 4
0x00000001806dea52:  7432                     je         0x1806dea86    ; jump target 0x1806dea86 (rva=0x6dea86)
0x00000001806dea54:  33d2                     xor        edx, edx
0x00000001806dea56:  488bce                   mov        rcx, rsi
0x00000001806dea59:  e812799e00               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x00000001806dea5e:  84c0                     test       al, al
0x00000001806dea60:  7524                     jne        0x1806dea86    ; jump target 0x1806dea86 (rva=0x6dea86)
0x00000001806dea62:  488b0de7de7502           mov        rcx, qword ptr [rip + 0x275dee7]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806dea69:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806dea70:  7505                     jne        0x1806dea77    ; jump target 0x1806dea77 (rva=0x6dea77)
0x00000001806dea72:  e899d6b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dea77:  33d2                     xor        edx, edx
0x00000001806dea79:  488bce                   mov        rcx, rsi
0x00000001806dea7c:  e8dfd3d5ff               call       0x18043be60    ; -> 0x18043be60 (rva=0x43be60) DesktopCompanionMvp.RecordedVoiceLibrary::HasRecording
0x00000001806dea81:  0fb6d8                   movzx      ebx, al
0x00000001806dea84:  eb02                     jmp        0x1806dea88    ; jump target 0x1806dea88 (rva=0x6dea88)
0x00000001806dea86:  32db                     xor        bl, bl
0x00000001806dea88:  458bf7                   mov        r14d, r15d
0x00000001806dea8b:  4183e6fb                 and        r14d, 0xfffffffb
0x00000001806dea8f:  84db                     test       bl, bl
0x00000001806dea91:  450f44f7                 cmove      r14d, r15d
0x00000001806dea95:  803df7f5980200           cmp        byte ptr [rip + 0x298f5f7], 0    ; rip -> VA 0x18306e093 rva=0x306e093 off=0x306bc93 sec=.data
0x00000001806dea9c:  7513                     jne        0x1806deab1    ; jump target 0x1806deab1 (rva=0x6deab1)
0x00000001806dea9e:  488d0d7bbb7502           lea        rcx, [rip + 0x275bb7b]    ; rip -> VA 0x182e3a620 rva=0x2e3a620 off=0x2e38220 sec=.data qword=0x000000002000bd57
0x00000001806deaa5:  e8f6d2b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806deaaa:  c605e2f5980201           mov        byte ptr [rip + 0x298f5e2], 1    ; rip -> VA 0x18306e093 rva=0x306e093 off=0x306bc93 sec=.data
0x00000001806deab1:  488b0568bb7502           mov        rax, qword ptr [rip + 0x275bb68]    ; rip -> VA 0x182e3a620 rva=0x2e3a620 off=0x2e38220 sec=.data qword=0x000000002000bd57
0x00000001806deab8:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x00000001806deabf:  4c8b39                   mov        r15, qword ptr [rcx]
0x00000001806deac2:  488b0d0f5f7402           mov        rcx, qword ptr [rip + 0x2745f0f]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806deac9:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806dead0:  7505                     jne        0x1806dead7    ; jump target 0x1806dead7 (rva=0x6dead7)
0x00000001806dead2:  e839d6b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dead7:  4533c0                   xor        r8d, r8d
0x00000001806deada:  33d2                     xor        edx, edx
0x00000001806deadc:  498bcf                   mov        rcx, r15
0x00000001806deadf:  e8dcbfc201               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x00000001806deae4:  84c0                     test       al, al
0x00000001806deae6:  0f84a6000000             je         0x1806deb92    ; jump target 0x1806deb92 (rva=0x6deb92)
0x00000001806deaec:  4d85ff                   test       r15, r15
0x00000001806deaef:  0f843b020000             je         0x1806ded30    ; jump target 0x1806ded30 (rva=0x6ded30)
0x00000001806deaf5:  488b5560                 mov        rdx, qword ptr [rbp + 0x60]
0x00000001806deaf9:  488d4508                 lea        rax, [rbp + 8]
0x00000001806deafd:  48c744243000000000       mov        qword ptr [rsp + 0x30], 0
0x00000001806deb06:  458bce                   mov        r9d, r14d
0x00000001806deb09:  897c2428                 mov        dword ptr [rsp + 0x28], edi
0x00000001806deb0d:  4c8bc6                   mov        r8, rsi
0x00000001806deb10:  498bcf                   mov        rcx, r15
0x00000001806deb13:  4889442420               mov        qword ptr [rsp + 0x20], rax
0x00000001806deb18:  e89380ffff               call       0x1806d6bb0    ; -> 0x1806d6bb0 (rva=0x6d6bb0) DesktopCompanionMvp.ConversationReactionController::TryPlayRandom
0x00000001806deb1d:  84c0                     test       al, al
0x00000001806deb1f:  7471                     je         0x1806deb92    ; jump target 0x1806deb92 (rva=0x6deb92)
0x00000001806deb21:  84db                     test       bl, bl
0x00000001806deb23:  7433                     je         0x1806deb58    ; jump target 0x1806deb58 (rva=0x6deb58)
0x00000001806deb25:  488b0d24de7502           mov        rcx, qword ptr [rip + 0x275de24]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806deb2c:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806deb33:  7505                     jne        0x1806deb3a    ; jump target 0x1806deb3a (rva=0x6deb3a)
0x00000001806deb35:  e8d6d5b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806deb3a:  f30f1015d6400202         movss      xmm2, dword ptr [rip + 0x20240d6]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x00000001806deb42:  4533c9                   xor        r9d, r9d
0x00000001806deb45:  8bd7                     mov        edx, edi
0x00000001806deb47:  48c744242000000000       mov        qword ptr [rsp + 0x20], 0
0x00000001806deb50:  488bce                   mov        rcx, rsi
0x00000001806deb53:  e8d8d9d5ff               call       0x18043c530    ; -> 0x18043c530 (rva=0x43c530) DesktopCompanionMvp.RecordedVoiceLibrary::TryPlayLine
0x00000001806deb58:  488b0da1bd7502           mov        rcx, qword ptr [rip + 0x275bda1]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806deb5f:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806deb66:  7505                     jne        0x1806deb6d    ; jump target 0x1806deb6d (rva=0x6deb6d)
0x00000001806deb68:  e8a3d5b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806deb6d:  33d2                     xor        edx, edx
0x00000001806deb6f:  b101                     mov        cl, 1
0x00000001806deb71:  e80ae3ffff               call       0x1806dce80    ; -> 0x1806dce80 (rva=0x6dce80)
0x00000001806deb76:  488b4d08                 mov        rcx, qword ptr [rbp + 8]
0x00000001806deb7a:  33d2                     xor        edx, edx
0x00000001806deb7c:  e88fe2ffff               call       0x1806dce10    ; -> 0x1806dce10 (rva=0x6dce10)
0x00000001806deb81:  33d2                     xor        edx, edx
0x00000001806deb83:  418bcc                   mov        ecx, r12d
0x00000001806deb86:  e835f8ffff               call       0x1806de3c0    ; -> 0x1806de3c0 (rva=0x6de3c0) DesktopCompanionMvp.ConversationReactionSpeaker::Mark
0x00000001806deb8b:  b001                     mov        al, 1
0x00000001806deb8d:  e98a010000               jmp        0x1806ded1c    ; jump target 0x1806ded1c (rva=0x6ded1c)
0x00000001806deb92:  488b0d3f5e7402           mov        rcx, qword ptr [rip + 0x2745e3f]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001806deb99:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806deba0:  7505                     jne        0x1806deba7    ; jump target 0x1806deba7 (rva=0x6deba7)
0x00000001806deba2:  e869d5b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806deba7:  4533c0                   xor        r8d, r8d
0x00000001806debaa:  33d2                     xor        edx, edx
0x00000001806debac:  498bcd                   mov        rcx, r13
0x00000001806debaf:  e80cbfc201               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x00000001806debb4:  84c0                     test       al, al
0x00000001806debb6:  745e                     je         0x1806dec16    ; jump target 0x1806dec16 (rva=0x6dec16)
0x00000001806debb8:  33d2                     xor        edx, edx
0x00000001806debba:  488bce                   mov        rcx, rsi
0x00000001806debbd:  e8ae779e00               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x00000001806debc2:  84c0                     test       al, al
0x00000001806debc4:  7550                     jne        0x1806dec16    ; jump target 0x1806dec16 (rva=0x6dec16)
0x00000001806debc6:  4d85ed                   test       r13, r13
0x00000001806debc9:  0f8461010000             je         0x1806ded30    ; jump target 0x1806ded30 (rva=0x6ded30)
0x00000001806debcf:  4533c0                   xor        r8d, r8d
0x00000001806debd2:  488bd6                   mov        rdx, rsi
0x00000001806debd5:  498bcd                   mov        rcx, r13
0x00000001806debd8:  e8d3514700               call       0x180b53db0    ; -> 0x180b53db0 (rva=0xb53db0) DesktopCompanionMvp.DesktopCompanionPresentationController::ShowDialogue
0x00000001806debdd:  84db                     test       bl, bl
0x00000001806debdf:  7478                     je         0x1806dec59    ; jump target 0x1806dec59 (rva=0x6dec59)
0x00000001806debe1:  488b0d68dd7502           mov        rcx, qword ptr [rip + 0x275dd68]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806debe8:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806debef:  7505                     jne        0x1806debf6    ; jump target 0x1806debf6 (rva=0x6debf6)
0x00000001806debf1:  e81ad5b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806debf6:  f30f10151a400202         movss      xmm2, dword ptr [rip + 0x202401a]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x00000001806debfe:  4533c9                   xor        r9d, r9d
0x00000001806dec01:  8bd7                     mov        edx, edi
0x00000001806dec03:  48c744242000000000       mov        qword ptr [rsp + 0x20], 0
0x00000001806dec0c:  488bce                   mov        rcx, rsi
0x00000001806dec0f:  e81cd9d5ff               call       0x18043c530    ; -> 0x18043c530 (rva=0x43c530) DesktopCompanionMvp.RecordedVoiceLibrary::TryPlayLine
0x00000001806dec14:  eb43                     jmp        0x1806dec59    ; jump target 0x1806dec59 (rva=0x6dec59)
0x00000001806dec16:  84db                     test       bl, bl
0x00000001806dec18:  0f84fc000000             je         0x1806ded1a    ; jump target 0x1806ded1a (rva=0x6ded1a)
0x00000001806dec1e:  488b0d2bdd7502           mov        rcx, qword ptr [rip + 0x275dd2b]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x00000001806dec25:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806dec2c:  7505                     jne        0x1806dec33    ; jump target 0x1806dec33 (rva=0x6dec33)
0x00000001806dec2e:  e8ddd4b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dec33:  f30f1015dd3f0202         movss      xmm2, dword ptr [rip + 0x2023fdd]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x00000001806dec3b:  4533c9                   xor        r9d, r9d
0x00000001806dec3e:  8bd7                     mov        edx, edi
0x00000001806dec40:  48c744242000000000       mov        qword ptr [rsp + 0x20], 0
0x00000001806dec49:  488bce                   mov        rcx, rsi
0x00000001806dec4c:  e8dfd8d5ff               call       0x18043c530    ; -> 0x18043c530 (rva=0x43c530) DesktopCompanionMvp.RecordedVoiceLibrary::TryPlayLine
0x00000001806dec51:  84c0                     test       al, al
0x00000001806dec53:  0f84c1000000             je         0x1806ded1a    ; jump target 0x1806ded1a (rva=0x6ded1a)
0x00000001806dec59:  488b0da0bc7502           mov        rcx, qword ptr [rip + 0x275bca0]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dec60:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806dec67:  7505                     jne        0x1806dec6e    ; jump target 0x1806dec6e (rva=0x6dec6e)
0x00000001806dec69:  e8a2d4b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dec6e:  33d2                     xor        edx, edx
0x00000001806dec70:  418bcc                   mov        ecx, r12d
0x00000001806dec73:  e848f7ffff               call       0x1806de3c0    ; -> 0x1806de3c0 (rva=0x6de3c0) DesktopCompanionMvp.ConversationReactionSpeaker::Mark
0x00000001806dec78:  b001                     mov        al, 1
0x00000001806dec7a:  e99d000000               jmp        0x1806ded1c    ; jump target 0x1806ded1c (rva=0x6ded1c)
0x00000001806dec7f:  488b0d7abc7502           mov        rcx, qword ptr [rip + 0x275bc7a]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dec86:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806dec8d:  7505                     jne        0x1806dec94    ; jump target 0x1806dec94 (rva=0x6dec94)
0x00000001806dec8f:  e87cd4b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806dec94:  803d4608990200           cmp        byte ptr [rip + 0x2990846], 0    ; rip -> VA 0x18306f4e1 rva=0x306f4e1 off=0x306d0e1 sec=.data
0x00000001806dec9b:  7513                     jne        0x1806decb0    ; jump target 0x1806decb0 (rva=0x6decb0)
0x00000001806dec9d:  488d0d5cbc7502           lea        rcx, [rip + 0x275bc5c]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806deca4:  e8f7d0b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806deca9:  c6053108990201           mov        byte ptr [rip + 0x2990831], 1    ; rip -> VA 0x18306f4e1 rva=0x306f4e1 off=0x306d0e1 sec=.data
0x00000001806decb0:  488b0d49bc7502           mov        rcx, qword ptr [rip + 0x275bc49]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806decb7:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806decbe:  7505                     jne        0x1806decc5    ; jump target 0x1806decc5 (rva=0x6decc5)
0x00000001806decc0:  e84bd4b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806decc5:  488b0534bc7502           mov        rax, qword ptr [rip + 0x275bc34]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806deccc:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x00000001806decd3:  8b5914                   mov        ebx, dword ptr [rcx + 0x14]
0x00000001806decd6:  ffc3                     inc        ebx
0x00000001806decd8:  803d0108990200           cmp        byte ptr [rip + 0x2990801], 0    ; rip -> VA 0x18306f4e0 rva=0x306f4e0 off=0x306d0e0 sec=.data
0x00000001806decdf:  7513                     jne        0x1806decf4    ; jump target 0x1806decf4 (rva=0x6decf4)
0x00000001806dece1:  488d0d18bc7502           lea        rcx, [rip + 0x275bc18]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806dece8:  e8b3d0b6ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001806deced:  c605ec07990201           mov        byte ptr [rip + 0x29907ec], 1    ; rip -> VA 0x18306f4e0 rva=0x306f4e0 off=0x306d0e0 sec=.data
0x00000001806decf4:  488b0d05bc7502           mov        rcx, qword ptr [rip + 0x275bc05]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806decfb:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001806ded02:  7505                     jne        0x1806ded09    ; jump target 0x1806ded09 (rva=0x6ded09)
0x00000001806ded04:  e807d4b6ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001806ded09:  488b05f0bb7502           mov        rax, qword ptr [rip + 0x275bbf0]    ; rip -> VA 0x182e3a900 rva=0x2e3a900 off=0x2e38500 sec=.data qword=0x000000002000bd79
0x00000001806ded10:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x00000001806ded17:  895914                   mov        dword ptr [rcx + 0x14], ebx
0x00000001806ded1a:  32c0                     xor        al, al
0x00000001806ded1c:  488b5d50                 mov        rbx, qword ptr [rbp + 0x50]
0x00000001806ded20:  488d6510                 lea        rsp, [rbp + 0x10]
0x00000001806ded24:  415f                     pop        r15
0x00000001806ded26:  415e                     pop        r14
0x00000001806ded28:  415d                     pop        r13
0x00000001806ded2a:  415c                     pop        r12
0x00000001806ded2c:  5f                       pop        rdi
0x00000001806ded2d:  5e                       pop        rsi
0x00000001806ded2e:  5d                       pop        rbp
0x00000001806ded2f:  c3                       ret

; --- out-of-line block at VA 0x00000001806ded30 (rva=0x6ded30), independent linear run, stop=int3 ---
0x00000001806ded30:  e84bd3b6ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x00000001806ded35:  cc                       int3
