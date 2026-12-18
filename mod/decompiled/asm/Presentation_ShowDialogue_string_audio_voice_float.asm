; DesktopCompanionPresentationController::ShowDialogue(string, AudioClip, VoiceCategory, float)
; RVA=0xb53bc0 VA=0x180b53bc0 file_offset=0xb525c0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=122 extra_blocks=1 stop_reason=ret last_va=0x180b53d9b

0x0000000180b53bc0:  48895c2408               mov        qword ptr [rsp + 8], rbx
0x0000000180b53bc5:  48896c2410               mov        qword ptr [rsp + 0x10], rbp
0x0000000180b53bca:  4889742418               mov        qword ptr [rsp + 0x18], rsi
0x0000000180b53bcf:  48897c2420               mov        qword ptr [rsp + 0x20], rdi
0x0000000180b53bd4:  4156                     push       r14
0x0000000180b53bd6:  4883ec30                 sub        rsp, 0x30
0x0000000180b53bda:  803d9bdd510200           cmp        byte ptr [rip + 0x251dd9b], 0    ; rip -> VA 0x18307197c rva=0x307197c off=0x306f57c sec=.data
0x0000000180b53be1:  458bf1                   mov        r14d, r9d
0x0000000180b53be4:  498be8                   mov        rbp, r8
0x0000000180b53be7:  488bf2                   mov        rsi, rdx
0x0000000180b53bea:  488bd9                   mov        rbx, rcx
0x0000000180b53bed:  7513                     jne        0x180b53c02    ; jump target 0x180b53c02 (rva=0xb53c02)
0x0000000180b53bef:  488d0de20d2d02           lea        rcx, [rip + 0x22d0de2]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180b53bf6:  e8a5816fff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180b53bfb:  c6057add510201           mov        byte ptr [rip + 0x251dd7a], 1    ; rip -> VA 0x18307197c rva=0x307197c off=0x306f57c sec=.data
0x0000000180b53c02:  33d2                     xor        edx, edx
0x0000000180b53c04:  488bcb                   mov        rcx, rbx
0x0000000180b53c07:  e8c4fdffff               call       0x180b539d0    ; -> 0x180b539d0 (rva=0xb539d0) DesktopCompanionMvp.DesktopCompanionPresentationController::ResolveCharacterAudio
0x0000000180b53c0c:  488b0dc50d2d02           mov        rcx, qword ptr [rip + 0x22d0dc5]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180b53c13:  488bf8                   mov        rdi, rax
0x0000000180b53c16:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x0000000180b53c1d:  7505                     jne        0x180b53c24    ; jump target 0x180b53c24 (rva=0xb53c24)
0x0000000180b53c1f:  e8ec846fff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x0000000180b53c24:  4533c0                   xor        r8d, r8d
0x0000000180b53c27:  33d2                     xor        edx, edx
0x0000000180b53c29:  488bcf                   mov        rcx, rdi
0x0000000180b53c2c:  e8ff6c7b01               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x0000000180b53c31:  84c0                     test       al, al
0x0000000180b53c33:  7568                     jne        0x180b53c9d    ; jump target 0x180b53c9d (rva=0xb53c9d)
0x0000000180b53c35:  488b0d9c0d2d02           mov        rcx, qword ptr [rip + 0x22d0d9c]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180b53c3c:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x0000000180b53c43:  7505                     jne        0x180b53c4a    ; jump target 0x180b53c4a (rva=0xb53c4a)
0x0000000180b53c45:  e8c6846fff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x0000000180b53c4a:  4533c0                   xor        r8d, r8d
0x0000000180b53c4d:  33d2                     xor        edx, edx
0x0000000180b53c4f:  488bcd                   mov        rcx, rbp
0x0000000180b53c52:  e8d96c7b01               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x0000000180b53c57:  4885ff                   test       rdi, rdi
0x0000000180b53c5a:  0f843c010000             je         0x180b53d9c    ; jump target 0x180b53d9c (rva=0xb53d9c)
0x0000000180b53c60:  488bcf                   mov        rcx, rdi
0x0000000180b53c63:  84c0                     test       al, al
0x0000000180b53c65:  751e                     jne        0x180b53c85    ; jump target 0x180b53c85 (rva=0xb53c85)
0x0000000180b53c67:  f30f105c2460             movss      xmm3, dword ptr [rsp + 0x60]
0x0000000180b53c6d:  458bc6                   mov        r8d, r14d
0x0000000180b53c70:  488bd5                   mov        rdx, rbp
0x0000000180b53c73:  48c744242000000000       mov        qword ptr [rsp + 0x20], 0
0x0000000180b53c7c:  e8dfa0a6ff               call       0x1805bdd60    ; -> 0x1805bdd60 (rva=0x5bdd60) DesktopCompanionMvp.CharacterReactionAudioController::RequestVoice
0x0000000180b53c81:  8bf8                     mov        edi, eax
0x0000000180b53c83:  eb1d                     jmp        0x180b53ca2    ; jump target 0x180b53ca2 (rva=0xb53ca2)
0x0000000180b53c85:  4533c0                   xor        r8d, r8d
0x0000000180b53c88:  418bd6                   mov        edx, r14d
0x0000000180b53c8b:  e8f090a6ff               call       0x1805bcd80    ; -> 0x1805bcd80 (rva=0x5bcd80) DesktopCompanionMvp.CharacterReactionAudioController::PeekVoice
0x0000000180b53c90:  33d2                     xor        edx, edx
0x0000000180b53c92:  8bc8                     mov        ecx, eax
0x0000000180b53c94:  e817be8eff               call       0x18043fab0    ; -> 0x18043fab0 (rva=0x43fab0) DesktopCompanionMvp.VoiceArbiter::ToResult
0x0000000180b53c99:  8bf8                     mov        edi, eax
0x0000000180b53c9b:  eb05                     jmp        0x180b53ca2    ; jump target 0x180b53ca2 (rva=0xb53ca2)
0x0000000180b53c9d:  bf03000000               mov        edi, 3
0x0000000180b53ca2:  33d2                     xor        edx, edx
0x0000000180b53ca4:  8bcf                     mov        ecx, edi
0x0000000180b53ca6:  e8f5bd8eff               call       0x18043faa0    ; -> 0x18043faa0 (rva=0x43faa0) DesktopCompanionMvp.VoiceArbiter::ShowsBubble
0x0000000180b53cab:  84c0                     test       al, al
0x0000000180b53cad:  0f84cc000000             je         0x180b53d7f    ; jump target 0x180b53d7f (rva=0xb53d7f)
0x0000000180b53cb3:  33d2                     xor        edx, edx
0x0000000180b53cb5:  488bce                   mov        rcx, rsi
0x0000000180b53cb8:  e8b3265700               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x0000000180b53cbd:  84c0                     test       al, al
0x0000000180b53cbf:  0f85ba000000             jne        0x180b53d7f    ; jump target 0x180b53d7f (rva=0xb53d7f)
0x0000000180b53cc5:  3805e3aa5102             cmp        byte ptr [rip + 0x251aae3], al    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53ccb:  7513                     jne        0x180b53ce0    ; jump target 0x180b53ce0 (rva=0xb53ce0)
0x0000000180b53ccd:  488d0d44272902           lea        rcx, [rip + 0x2292744]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53cd4:  e8c7806fff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180b53cd9:  c605ceaa510201           mov        byte ptr [rip + 0x251aace], 1    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53ce0:  488b0531272902           mov        rax, qword ptr [rip + 0x2292731]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53ce7:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x0000000180b53cee:  803900                   cmp        byte ptr [rcx], 0
0x0000000180b53cf1:  0f8588000000             jne        0x180b53d7f    ; jump target 0x180b53d7f (rva=0xb53d7f)
0x0000000180b53cf7:  4885f6                   test       rsi, rsi
0x0000000180b53cfa:  0f849c000000             je         0x180b53d9c    ; jump target 0x180b53d9c (rva=0xb53d9c)
0x0000000180b53d00:  33d2                     xor        edx, edx
0x0000000180b53d02:  488bce                   mov        rcx, rsi
0x0000000180b53d05:  e8c67a5700               call       0x1810cb7d0    ; -> 0x1810cb7d0 (rva=0x10cb7d0) System.String::Trim
0x0000000180b53d0a:  488d4b48                 lea        rcx, [rbx + 0x48]
0x0000000180b53d0e:  48894348                 mov        qword ptr [rbx + 0x48], rax
0x0000000180b53d12:  488bd0                   mov        rdx, rax
0x0000000180b53d15:  e8b6736fff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180b53d1a:  33c9                     xor        ecx, ecx
0x0000000180b53d1c:  e8bff67b01               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180b53d21:  f30f105358               movss      xmm2, dword ptr [rbx + 0x58]
0x0000000180b53d26:  0f57c9                   xorps      xmm1, xmm1
0x0000000180b53d29:  0f2fd1                   comiss     xmm2, xmm1
0x0000000180b53d2c:  772a                     ja         0x180b53d58    ; jump target 0x180b53d58 (rva=0xb53d58)
0x0000000180b53d2e:  8b4330                   mov        eax, dword ptr [rbx + 0x30]
0x0000000180b53d31:  85c0                     test       eax, eax
0x0000000180b53d33:  750a                     jne        0x180b53d3f    ; jump target 0x180b53d3f (rva=0xb53d3f)
0x0000000180b53d35:  f30f100de3eeba01         movss      xmm1, dword ptr [rip + 0x1baeee3]    ; rip -> VA 0x182702c20 rva=0x2702c20 off=0x2700e20 sec=.rdata qword=0x40a0000040200000
0x0000000180b53d3d:  eb1c                     jmp        0x180b53d5b    ; jump target 0x180b53d5b (rva=0xb53d5b)
0x0000000180b53d3f:  83f802                   cmp        eax, 2
0x0000000180b53d42:  750a                     jne        0x180b53d4e    ; jump target 0x180b53d4e (rva=0xb53d4e)
0x0000000180b53d44:  f30f100d10f0ba01         movss      xmm1, dword ptr [rip + 0x1baf010]    ; rip -> VA 0x182702d5c rva=0x2702d5c off=0x2700f5c sec=.rdata qword=0x41f0000040e00000
0x0000000180b53d4c:  eb0d                     jmp        0x180b53d5b    ; jump target 0x180b53d5b (rva=0xb53d5b)
0x0000000180b53d4e:  f30f100d6a09bb01         movss      xmm1, dword ptr [rip + 0x1bb096a]    ; rip -> VA 0x1827046c0 rva=0x27046c0 off=0x27028c0 sec=.rdata qword=0x40d0000040900000
0x0000000180b53d56:  eb03                     jmp        0x180b53d5b    ; jump target 0x180b53d5b (rva=0xb53d5b)
0x0000000180b53d58:  0f28ca                   movaps     xmm1, xmm2
0x0000000180b53d5b:  488b4b68                 mov        rcx, qword ptr [rbx + 0x68]
0x0000000180b53d5f:  f30f58c8                 addss      xmm1, xmm0
0x0000000180b53d63:  c6435000                 mov        byte ptr [rbx + 0x50], 0
0x0000000180b53d67:  f30f114b54               movss      dword ptr [rbx + 0x54], xmm1
0x0000000180b53d6c:  4885c9                   test       rcx, rcx
0x0000000180b53d6f:  740e                     je         0x180b53d7f    ; jump target 0x180b53d7f (rva=0xb53d7f)
0x0000000180b53d71:  488b4118                 mov        rax, qword ptr [rcx + 0x18]
0x0000000180b53d75:  488b5128                 mov        rdx, qword ptr [rcx + 0x28]
0x0000000180b53d79:  488b4940                 mov        rcx, qword ptr [rcx + 0x40]
0x0000000180b53d7d:  ffd0                     call       rax
0x0000000180b53d7f:  488b5c2440               mov        rbx, qword ptr [rsp + 0x40]
0x0000000180b53d84:  8bc7                     mov        eax, edi
0x0000000180b53d86:  488b7c2458               mov        rdi, qword ptr [rsp + 0x58]
0x0000000180b53d8b:  488b6c2448               mov        rbp, qword ptr [rsp + 0x48]
0x0000000180b53d90:  488b742450               mov        rsi, qword ptr [rsp + 0x50]
0x0000000180b53d95:  4883c430                 add        rsp, 0x30
0x0000000180b53d99:  415e                     pop        r14
0x0000000180b53d9b:  c3                       ret

; --- out-of-line block at VA 0x0000000180b53d9c (rva=0xb53d9c), independent linear run, stop=int3 ---
0x0000000180b53d9c:  e8df826fff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x0000000180b53da1:  cc                       int3
