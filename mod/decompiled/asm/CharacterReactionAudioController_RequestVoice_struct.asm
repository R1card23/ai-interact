; CharacterReactionAudioController::RequestVoice(VoiceRequest&)
; RVA=0x5bdbe0 VA=0x1805bdbe0 file_offset=0x5bc5e0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=73 extra_blocks=3 stop_reason=ret last_va=0x1805bdcf8

0x00000001805bdbe0:  48895c2410               mov        qword ptr [rsp + 0x10], rbx
0x00000001805bdbe5:  57                       push       rdi
0x00000001805bdbe6:  4883ec40                 sub        rsp, 0x40
0x00000001805bdbea:  803dc60fab0200           cmp        byte ptr [rip + 0x2ab0fc6], 0    ; rip -> VA 0x18306ebb7 rva=0x306ebb7 off=0x306c7b7 sec=.data
0x00000001805bdbf1:  488bfa                   mov        rdi, rdx
0x00000001805bdbf4:  488bd9                   mov        rbx, rcx
0x00000001805bdbf7:  7513                     jne        0x1805bdc0c    ; jump target 0x1805bdc0c (rva=0x5bdc0c)
0x00000001805bdbf9:  488d0dd86d8602           lea        rcx, [rip + 0x2866dd8]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001805bdc00:  e89be1c8ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x00000001805bdc05:  c605ab0fab0201           mov        byte ptr [rip + 0x2ab0fab], 1    ; rip -> VA 0x18306ebb7 rva=0x306ebb7 off=0x306c7b7 sec=.data
0x00000001805bdc0c:  488b0dc56d8602           mov        rcx, qword ptr [rip + 0x2866dc5]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001805bdc13:  0f57c0                   xorps      xmm0, xmm0
0x00000001805bdc16:  0f11442420               movups     xmmword ptr [rsp + 0x20], xmm0
0x00000001805bdc1b:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001805bdc22:  7505                     jne        0x1805bdc29    ; jump target 0x1805bdc29 (rva=0x5bdc29)
0x00000001805bdc24:  e8e7e4c8ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001805bdc29:  4533c0                   xor        r8d, r8d
0x00000001805bdc2c:  4889742450               mov        qword ptr [rsp + 0x50], rsi
0x00000001805bdc31:  33d2                     xor        edx, edx
0x00000001805bdc33:  488bcb                   mov        rcx, rbx
0x00000001805bdc36:  e8f5ccd401               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x00000001805bdc3b:  84c0                     test       al, al
0x00000001805bdc3d:  0f85fb000000             jne        0x1805bdd3e    ; jump target 0x1805bdd3e (rva=0x5bdd3e)
0x00000001805bdc43:  488b0d8e6d8602           mov        rcx, qword ptr [rip + 0x2866d8e]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001805bdc4a:  488b37                   mov        rsi, qword ptr [rdi]
0x00000001805bdc4d:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001805bdc54:  7505                     jne        0x1805bdc5b    ; jump target 0x1805bdc5b (rva=0x5bdc5b)
0x00000001805bdc56:  e8b5e4c8ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001805bdc5b:  4533c0                   xor        r8d, r8d
0x00000001805bdc5e:  33d2                     xor        edx, edx
0x00000001805bdc60:  488bce                   mov        rcx, rsi
0x00000001805bdc63:  e8c8ccd401               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x00000001805bdc68:  84c0                     test       al, al
0x00000001805bdc6a:  0f85ce000000             jne        0x1805bdd3e    ; jump target 0x1805bdd3e (rva=0x5bdd3e)
0x00000001805bdc70:  488b0d616d8602           mov        rcx, qword ptr [rip + 0x2866d61]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x00000001805bdc77:  488b7328                 mov        rsi, qword ptr [rbx + 0x28]
0x00000001805bdc7b:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x00000001805bdc82:  7505                     jne        0x1805bdc89    ; jump target 0x1805bdc89 (rva=0x5bdc89)
0x00000001805bdc84:  e887e4c8ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x00000001805bdc89:  4533c0                   xor        r8d, r8d
0x00000001805bdc8c:  33d2                     xor        edx, edx
0x00000001805bdc8e:  488bce                   mov        rcx, rsi
0x00000001805bdc91:  e89accd401               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x00000001805bdc96:  4533c0                   xor        r8d, r8d
0x00000001805bdc99:  488bd3                   mov        rdx, rbx
0x00000001805bdc9c:  84c0                     test       al, al
0x00000001805bdc9e:  753b                     jne        0x1805bdcdb    ; jump target 0x1805bdcdb (rva=0x5bdcdb)
0x00000001805bdca0:  488d4c2430               lea        rcx, [rsp + 0x30]
0x00000001805bdca5:  e806e4ffff               call       0x1805bc0b0    ; -> 0x1805bc0b0 (rva=0x5bc0b0) DesktopCompanionMvp.CharacterReactionAudioController::CaptureVoiceState
0x00000001805bdcaa:  4533c0                   xor        r8d, r8d
0x00000001805bdcad:  488d4c2420               lea        rcx, [rsp + 0x20]
0x00000001805bdcb2:  488bd7                   mov        rdx, rdi
0x00000001805bdcb5:  0f1000                   movups     xmm0, xmmword ptr [rax]
0x00000001805bdcb8:  0f11442420               movups     xmmword ptr [rsp + 0x20], xmm0
0x00000001805bdcbd:  e88e1ce8ff               call       0x18043f950    ; -> 0x18043f950 (rva=0x43f950) DesktopCompanionMvp.VoiceArbiter::Decide
0x00000001805bdcc2:  85c0                     test       eax, eax
0x00000001805bdcc4:  7458                     je         0x1805bdd1e    ; jump target 0x1805bdd1e (rva=0x5bdd1e)
0x00000001805bdcc6:  83e801                   sub        eax, 1
0x00000001805bdcc9:  7473                     je         0x1805bdd3e    ; jump target 0x1805bdd3e (rva=0x5bdd3e)
0x00000001805bdccb:  83e801                   sub        eax, 1
0x00000001805bdcce:  7429                     je         0x1805bdcf9    ; jump target 0x1805bdcf9 (rva=0x5bdcf9)
0x00000001805bdcd0:  83f801                   cmp        eax, 1
0x00000001805bdcd3:  7569                     jne        0x1805bdd3e    ; jump target 0x1805bdd3e (rva=0x5bdd3e)
0x00000001805bdcd5:  4533c0                   xor        r8d, r8d
0x00000001805bdcd8:  488bd3                   mov        rdx, rbx
0x00000001805bdcdb:  488b4f30                 mov        rcx, qword ptr [rdi + 0x30]
0x00000001805bdcdf:  e8dcebffff               call       0x1805bc8c0    ; -> 0x1805bc8c0 (rva=0x5bc8c0) DesktopCompanionMvp.CharacterReactionAudioController::InvokeOnStartSafely
0x00000001805bdce4:  b803000000               mov        eax, 3
0x00000001805bdce9:  488b742450               mov        rsi, qword ptr [rsp + 0x50]
0x00000001805bdcee:  488b5c2458               mov        rbx, qword ptr [rsp + 0x58]
0x00000001805bdcf3:  4883c440                 add        rsp, 0x40
0x00000001805bdcf7:  5f                       pop        rdi
0x00000001805bdcf8:  c3                       ret

; --- out-of-line block at VA 0x00000001805bdcf9 (rva=0x5bdcf9), independent linear run, stop=ret ---
0x00000001805bdcf9:  4533c0                   xor        r8d, r8d
0x00000001805bdcfc:  488bd7                   mov        rdx, rdi
0x00000001805bdcff:  488bcb                   mov        rcx, rbx
0x00000001805bdd02:  e8d9e7ffff               call       0x1805bc4e0    ; -> 0x1805bc4e0 (rva=0x5bc4e0) DesktopCompanionMvp.CharacterReactionAudioController::EnqueueVoice
0x00000001805bdd07:  f6d8                     neg        al
0x00000001805bdd09:  1bc0                     sbb        eax, eax
0x00000001805bdd0b:  83c002                   add        eax, 2
0x00000001805bdd0e:  488b742450               mov        rsi, qword ptr [rsp + 0x50]
0x00000001805bdd13:  488b5c2458               mov        rbx, qword ptr [rsp + 0x58]
0x00000001805bdd18:  4883c440                 add        rsp, 0x40
0x00000001805bdd1c:  5f                       pop        rdi
0x00000001805bdd1d:  c3                       ret

; --- out-of-line block at VA 0x00000001805bdd1e (rva=0x5bdd1e), independent linear run, stop=ret ---
0x00000001805bdd1e:  4533c0                   xor        r8d, r8d
0x00000001805bdd21:  488bd7                   mov        rdx, rdi
0x00000001805bdd24:  488bcb                   mov        rcx, rbx
0x00000001805bdd27:  e814e0ffff               call       0x1805bbd40    ; -> 0x1805bbd40 (rva=0x5bbd40) DesktopCompanionMvp.CharacterReactionAudioController::BeginVoice
0x00000001805bdd2c:  33c0                     xor        eax, eax
0x00000001805bdd2e:  488b742450               mov        rsi, qword ptr [rsp + 0x50]
0x00000001805bdd33:  488b5c2458               mov        rbx, qword ptr [rsp + 0x58]
0x00000001805bdd38:  4883c440                 add        rsp, 0x40
0x00000001805bdd3c:  5f                       pop        rdi
0x00000001805bdd3d:  c3                       ret

; --- out-of-line block at VA 0x00000001805bdd3e (rva=0x5bdd3e), independent linear run, stop=ret ---
0x00000001805bdd3e:  488b742450               mov        rsi, qword ptr [rsp + 0x50]
0x00000001805bdd43:  b802000000               mov        eax, 2
0x00000001805bdd48:  488b5c2458               mov        rbx, qword ptr [rsp + 0x58]
0x00000001805bdd4d:  4883c440                 add        rsp, 0x40
0x00000001805bdd51:  5f                       pop        rdi
0x00000001805bdd52:  c3                       ret
