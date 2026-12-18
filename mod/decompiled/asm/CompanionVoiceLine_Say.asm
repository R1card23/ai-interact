; CompanionVoiceLine::Say
; RVA=0x40f470 VA=0x18040f470 file_offset=0x40de70
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=48 extra_blocks=0 stop_reason=ret last_va=0x18040f539

0x000000018040f470:  48895c2410               mov        qword ptr [rsp + 0x10], rbx
0x000000018040f475:  48896c2418               mov        qword ptr [rsp + 0x18], rbp
0x000000018040f47a:  56                       push       rsi
0x000000018040f47b:  4883ec50                 sub        rsp, 0x50
0x000000018040f47f:  803d4bedc50200           cmp        byte ptr [rip + 0x2c5ed4b], 0    ; rip -> VA 0x18306e1d1 rva=0x306e1d1 off=0x306bdd1 sec=.data
0x000000018040f486:  498bf1                   mov        rsi, r9
0x000000018040f489:  0f29742440               movaps     xmmword ptr [rsp + 0x40], xmm6
0x000000018040f48e:  8bea                     mov        ebp, edx
0x000000018040f490:  0f28f2                   movaps     xmm6, xmm2
0x000000018040f493:  488bd9                   mov        rbx, rcx
0x000000018040f496:  7513                     jne        0x18040f4ab    ; jump target 0x18040f4ab (rva=0x40f4ab)
0x000000018040f498:  488d0d315fa202           lea        rcx, [rip + 0x2a25f31]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f49f:  e8fcc8e3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f4a4:  c60526edc50201           mov        byte ptr [rip + 0x2c5ed26], 1    ; rip -> VA 0x18306e1d1 rva=0x306e1d1 off=0x306bdd1 sec=.data
0x000000018040f4ab:  33d2                     xor        edx, edx
0x000000018040f4ad:  488bcb                   mov        rcx, rbx
0x000000018040f4b0:  e8bb6ecb00               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x000000018040f4b5:  84c0                     test       al, al
0x000000018040f4b7:  7567                     jne        0x18040f520    ; jump target 0x18040f520 (rva=0x40f520)
0x000000018040f4b9:  48897c2460               mov        qword ptr [rsp + 0x60], rdi
0x000000018040f4be:  33d2                     xor        edx, edx
0x000000018040f4c0:  488bcb                   mov        rcx, rbx
0x000000018040f4c3:  e868a87400               call       0x180b59d30    ; -> 0x180b59d30 (rva=0xb59d30) DesktopCompanionMvp.LocBakedLine::T
0x000000018040f4c8:  488b0d015fa202           mov        rcx, qword ptr [rip + 0x2a25f01]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f4cf:  488bf8                   mov        rdi, rax
0x000000018040f4d2:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f4d9:  7505                     jne        0x18040f4e0    ; jump target 0x18040f4e0 (rva=0x40f4e0)
0x000000018040f4db:  e830cce3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f4e0:  488b8c2488000000         mov        rcx, qword ptr [rsp + 0x88]
0x000000018040f4e8:  0f28de                   movaps     xmm3, xmm6
0x000000018040f4eb:  48c744243800000000       mov        qword ptr [rsp + 0x38], 0
0x000000018040f4f4:  448bc5                   mov        r8d, ebp
0x000000018040f4f7:  48894c2430               mov        qword ptr [rsp + 0x30], rcx
0x000000018040f4fc:  488bd7                   mov        rdx, rdi
0x000000018040f4ff:  488b8c2480000000         mov        rcx, qword ptr [rsp + 0x80]
0x000000018040f507:  48894c2428               mov        qword ptr [rsp + 0x28], rcx
0x000000018040f50c:  488bcb                   mov        rcx, rbx
0x000000018040f50f:  4889742420               mov        qword ptr [rsp + 0x20], rsi
0x000000018040f514:  e817fcffff               call       0x18040f130    ; -> 0x18040f130 (rva=0x40f130) DesktopCompanionMvp.CompanionVoiceLine::SayShown
0x000000018040f519:  488b7c2460               mov        rdi, qword ptr [rsp + 0x60]
0x000000018040f51e:  eb05                     jmp        0x18040f525    ; jump target 0x18040f525 (rva=0x40f525)
0x000000018040f520:  b802000000               mov        eax, 2
0x000000018040f525:  488b5c2468               mov        rbx, qword ptr [rsp + 0x68]
0x000000018040f52a:  488b6c2470               mov        rbp, qword ptr [rsp + 0x70]
0x000000018040f52f:  0f28742440               movaps     xmm6, xmmword ptr [rsp + 0x40]
0x000000018040f534:  4883c450                 add        rsp, 0x50
0x000000018040f538:  5e                       pop        rsi
0x000000018040f539:  c3                       ret
