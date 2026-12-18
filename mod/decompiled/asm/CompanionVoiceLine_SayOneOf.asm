; CompanionVoiceLine::SayOneOf
; RVA=0x40ef10 VA=0x18040ef10 file_offset=0x40d910
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=130 extra_blocks=0 stop_reason=ret last_va=0x18040f126

0x000000018040ef10:  48895c2410               mov        qword ptr [rsp + 0x10], rbx
0x000000018040ef15:  48896c2418               mov        qword ptr [rsp + 0x18], rbp
0x000000018040ef1a:  57                       push       rdi
0x000000018040ef1b:  4883ec50                 sub        rsp, 0x50
0x000000018040ef1f:  803daaf2c50200           cmp        byte ptr [rip + 0x2c5f2aa], 0    ; rip -> VA 0x18306e1d0 rva=0x306e1d0 off=0x306bdd0 sec=.data
0x000000018040ef26:  418be8                   mov        ebp, r8d
0x000000018040ef29:  0f29742440               movaps     xmmword ptr [rsp + 0x40], xmm6
0x000000018040ef2e:  488bda                   mov        rbx, rdx
0x000000018040ef31:  0f28f3                   movaps     xmm6, xmm3
0x000000018040ef34:  488bf9                   mov        rdi, rcx
0x000000018040ef37:  7513                     jne        0x18040ef4c    ; jump target 0x18040ef4c (rva=0x40ef4c)
0x000000018040ef39:  488d0d9064a202           lea        rcx, [rip + 0x2a26490]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040ef40:  e85bcee3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040ef45:  c60584f2c50201           mov        byte ptr [rip + 0x2c5f284], 1    ; rip -> VA 0x18306e1d0 rva=0x306e1d0 off=0x306bdd0 sec=.data
0x000000018040ef4c:  488b0d7d64a202           mov        rcx, qword ptr [rip + 0x2a2647d]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040ef53:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040ef5a:  7505                     jne        0x18040ef61    ; jump target 0x18040ef61 (rva=0x40ef61)
0x000000018040ef5c:  e8afd1e3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040ef61:  803d67f2c50200           cmp        byte ptr [rip + 0x2c5f267], 0    ; rip -> VA 0x18306e1cf rva=0x306e1cf off=0x306bdcf sec=.data
0x000000018040ef68:  751f                     jne        0x18040ef89    ; jump target 0x18040ef89 (rva=0x40ef89)
0x000000018040ef6a:  488d0d6764a102           lea        rcx, [rip + 0x2a16467]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040ef71:  e82acee3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040ef76:  488d0dbbb5a102           lea        rcx, [rip + 0x2a1b5bb]    ; rip -> VA 0x182e2a538 rva=0x2e2a538 off=0x2e28138 sec=.data qword=0x0000000020005a65
0x000000018040ef7d:  e81ecee3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040ef82:  c60546f2c50201           mov        byte ptr [rip + 0x2c5f246], 1    ; rip -> VA 0x18306e1cf rva=0x306e1cf off=0x306bdcf sec=.data
0x000000018040ef89:  4885ff                   test       rdi, rdi
0x000000018040ef8c:  0f84f2000000             je         0x18040f084    ; jump target 0x18040f084 (rva=0x40f084)
0x000000018040ef92:  488b153f64a102           mov        rdx, qword ptr [rip + 0x2a1643f]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040ef99:  33c9                     xor        ecx, ecx
0x000000018040ef9b:  4c8bc7                   mov        r8, rdi
0x000000018040ef9e:  e8cd36bfff               call       0x180002670    ; -> 0x180002670 (rva=0x2670)
0x000000018040efa3:  85c0                     test       eax, eax
0x000000018040efa5:  0f84d9000000             je         0x18040f084    ; jump target 0x18040f084 (rva=0x40f084)
0x000000018040efab:  488b152664a102           mov        rdx, qword ptr [rip + 0x2a16426]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040efb2:  33c9                     xor        ecx, ecx
0x000000018040efb4:  4c8bc7                   mov        r8, rdi
0x000000018040efb7:  e8b436bfff               call       0x180002670    ; -> 0x180002670 (rva=0x2670)
0x000000018040efbc:  33c9                     xor        ecx, ecx
0x000000018040efbe:  4c8bc7                   mov        r8, rdi
0x000000018040efc1:  83f801                   cmp        eax, 1
0x000000018040efc4:  0f84a6000000             je         0x18040f070    ; jump target 0x18040f070 (rva=0x40f070)
0x000000018040efca:  488b150764a102           mov        rdx, qword ptr [rip + 0x2a16407]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040efd1:  4889742460               mov        qword ptr [rsp + 0x60], rsi
0x000000018040efd6:  e89536bfff               call       0x180002670    ; -> 0x180002670 (rva=0x2670)
0x000000018040efdb:  4533c0                   xor        r8d, r8d
0x000000018040efde:  8bd0                     mov        edx, eax
0x000000018040efe0:  33c9                     xor        ecx, ecx
0x000000018040efe2:  e889d8ef01               call       0x18230c870    ; -> 0x18230c870 (rva=0x230c870) UnityEngine.Random::Range (+1 shared)
0x000000018040efe7:  488b154ab5a102           mov        rdx, qword ptr [rip + 0x2a1b54a]    ; rip -> VA 0x182e2a538 rva=0x2e2a538 off=0x2e28138 sec=.data qword=0x0000000020005a65
0x000000018040efee:  33c9                     xor        ecx, ecx
0x000000018040eff0:  448bc8                   mov        r9d, eax
0x000000018040eff3:  4c8bc7                   mov        r8, rdi
0x000000018040eff6:  8bf0                     mov        esi, eax
0x000000018040eff8:  e85341bfff               call       0x180003150    ; -> 0x180003150 (rva=0x3150)
0x000000018040effd:  4533c9                   xor        r9d, r9d
0x000000018040f000:  41b804000000             mov        r8d, 4
0x000000018040f006:  488bd3                   mov        rdx, rbx
0x000000018040f009:  488bc8                   mov        rcx, rax
0x000000018040f00c:  e8bf50cb00               call       0x1810c40d0    ; -> 0x1810c40d0 (rva=0x10c40d0) System.String::Equals
0x000000018040f011:  84c0                     test       al, al
0x000000018040f013:  743d                     je         0x18040f052    ; jump target 0x18040f052 (rva=0x40f052)
0x000000018040f015:  488b15bc63a102           mov        rdx, qword ptr [rip + 0x2a163bc]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040f01c:  33c9                     xor        ecx, ecx
0x000000018040f01e:  4c8bc7                   mov        r8, rdi
0x000000018040f021:  e84a36bfff               call       0x180002670    ; -> 0x180002670 (rva=0x2670)
0x000000018040f026:  4533c0                   xor        r8d, r8d
0x000000018040f029:  33c9                     xor        ecx, ecx
0x000000018040f02b:  8d50ff                   lea        edx, [rax - 1]
0x000000018040f02e:  e83dd8ef01               call       0x18230c870    ; -> 0x18230c870 (rva=0x230c870) UnityEngine.Random::Range (+1 shared)
0x000000018040f033:  488b159e63a102           mov        rdx, qword ptr [rip + 0x2a1639e]    ; rip -> VA 0x182e253d8 rva=0x2e253d8 off=0x2e22fd8 sec=.data qword=0x000000002000593f
0x000000018040f03a:  33c9                     xor        ecx, ecx
0x000000018040f03c:  4c8bc7                   mov        r8, rdi
0x000000018040f03f:  8bd8                     mov        ebx, eax
0x000000018040f041:  e82a36bfff               call       0x180002670    ; -> 0x180002670 (rva=0x2670)
0x000000018040f046:  8bc8                     mov        ecx, eax
0x000000018040f048:  8d4601                   lea        eax, [rsi + 1]
0x000000018040f04b:  03c3                     add        eax, ebx
0x000000018040f04d:  99                       cdq
0x000000018040f04e:  f7f9                     idiv       ecx
0x000000018040f050:  8bf2                     mov        esi, edx
0x000000018040f052:  488b15dfb4a102           mov        rdx, qword ptr [rip + 0x2a1b4df]    ; rip -> VA 0x182e2a538 rva=0x2e2a538 off=0x2e28138 sec=.data qword=0x0000000020005a65
0x000000018040f059:  33c9                     xor        ecx, ecx
0x000000018040f05b:  448bce                   mov        r9d, esi
0x000000018040f05e:  4c8bc7                   mov        r8, rdi
0x000000018040f061:  e8ea40bfff               call       0x180003150    ; -> 0x180003150 (rva=0x3150)
0x000000018040f066:  488b742460               mov        rsi, qword ptr [rsp + 0x60]
0x000000018040f06b:  488bd8                   mov        rbx, rax
0x000000018040f06e:  eb16                     jmp        0x18040f086    ; jump target 0x18040f086 (rva=0x40f086)
0x000000018040f070:  488b15c1b4a102           mov        rdx, qword ptr [rip + 0x2a1b4c1]    ; rip -> VA 0x182e2a538 rva=0x2e2a538 off=0x2e28138 sec=.data qword=0x0000000020005a65
0x000000018040f077:  4533c9                   xor        r9d, r9d
0x000000018040f07a:  e8d140bfff               call       0x180003150    ; -> 0x180003150 (rva=0x3150)
0x000000018040f07f:  488bd8                   mov        rbx, rax
0x000000018040f082:  eb02                     jmp        0x18040f086    ; jump target 0x18040f086 (rva=0x40f086)
0x000000018040f084:  33db                     xor        ebx, ebx
0x000000018040f086:  803d44f1c50200           cmp        byte ptr [rip + 0x2c5f144], 0    ; rip -> VA 0x18306e1d1 rva=0x306e1d1 off=0x306bdd1 sec=.data
0x000000018040f08d:  7513                     jne        0x18040f0a2    ; jump target 0x18040f0a2 (rva=0x40f0a2)
0x000000018040f08f:  488d0d3a63a202           lea        rcx, [rip + 0x2a2633a]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f096:  e805cde3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f09b:  c6052ff1c50201           mov        byte ptr [rip + 0x2c5f12f], 1    ; rip -> VA 0x18306e1d1 rva=0x306e1d1 off=0x306bdd1 sec=.data
0x000000018040f0a2:  33d2                     xor        edx, edx
0x000000018040f0a4:  488bcb                   mov        rcx, rbx
0x000000018040f0a7:  e8c472cb00               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x000000018040f0ac:  84c0                     test       al, al
0x000000018040f0ae:  755f                     jne        0x18040f10f    ; jump target 0x18040f10f (rva=0x40f10f)
0x000000018040f0b0:  33d2                     xor        edx, edx
0x000000018040f0b2:  488bcb                   mov        rcx, rbx
0x000000018040f0b5:  e876ac7400               call       0x180b59d30    ; -> 0x180b59d30 (rva=0xb59d30) DesktopCompanionMvp.LocBakedLine::T
0x000000018040f0ba:  488b0d0f63a202           mov        rcx, qword ptr [rip + 0x2a2630f]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f0c1:  488bf8                   mov        rdi, rax
0x000000018040f0c4:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f0cb:  7505                     jne        0x18040f0d2    ; jump target 0x18040f0d2 (rva=0x40f0d2)
0x000000018040f0cd:  e83ed0e3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f0d2:  488b8c2488000000         mov        rcx, qword ptr [rsp + 0x88]
0x000000018040f0da:  0f28de                   movaps     xmm3, xmm6
0x000000018040f0dd:  48c744243800000000       mov        qword ptr [rsp + 0x38], 0
0x000000018040f0e6:  448bc5                   mov        r8d, ebp
0x000000018040f0e9:  48c744243000000000       mov        qword ptr [rsp + 0x30], 0
0x000000018040f0f2:  488bd7                   mov        rdx, rdi
0x000000018040f0f5:  48894c2428               mov        qword ptr [rsp + 0x28], rcx
0x000000018040f0fa:  488b8c2480000000         mov        rcx, qword ptr [rsp + 0x80]
0x000000018040f102:  48894c2420               mov        qword ptr [rsp + 0x20], rcx
0x000000018040f107:  488bcb                   mov        rcx, rbx
0x000000018040f10a:  e821000000               call       0x18040f130    ; -> 0x18040f130 (rva=0x40f130) DesktopCompanionMvp.CompanionVoiceLine::SayShown
0x000000018040f10f:  488b6c2470               mov        rbp, qword ptr [rsp + 0x70]
0x000000018040f114:  488bc3                   mov        rax, rbx
0x000000018040f117:  488b5c2468               mov        rbx, qword ptr [rsp + 0x68]
0x000000018040f11c:  0f28742440               movaps     xmm6, xmmword ptr [rsp + 0x40]
0x000000018040f121:  4883c450                 add        rsp, 0x50
0x000000018040f125:  5f                       pop        rdi
0x000000018040f126:  c3                       ret
