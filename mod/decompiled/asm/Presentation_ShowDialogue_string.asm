; DesktopCompanionPresentationController::ShowDialogue(string)
; RVA=0xb53db0 VA=0x180b53db0 file_offset=0xb527b0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=60 extra_blocks=1 stop_reason=ret last_va=0x180b53e96

0x0000000180b53db0:  48895c2408               mov        qword ptr [rsp + 8], rbx
0x0000000180b53db5:  57                       push       rdi
0x0000000180b53db6:  4883ec20                 sub        rsp, 0x20
0x0000000180b53dba:  488bfa                   mov        rdi, rdx
0x0000000180b53dbd:  488bd9                   mov        rbx, rcx
0x0000000180b53dc0:  488bcf                   mov        rcx, rdi
0x0000000180b53dc3:  33d2                     xor        edx, edx
0x0000000180b53dc5:  e8a6255700               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x0000000180b53dca:  84c0                     test       al, al
0x0000000180b53dcc:  0f85ba000000             jne        0x180b53e8c    ; jump target 0x180b53e8c (rva=0xb53e8c)
0x0000000180b53dd2:  3805d6a95102             cmp        byte ptr [rip + 0x251a9d6], al    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53dd8:  7513                     jne        0x180b53ded    ; jump target 0x180b53ded (rva=0xb53ded)
0x0000000180b53dda:  488d0d37262902           lea        rcx, [rip + 0x2292637]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53de1:  e8ba7f6fff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180b53de6:  c605c1a9510201           mov        byte ptr [rip + 0x251a9c1], 1    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53ded:  488b0524262902           mov        rax, qword ptr [rip + 0x2292624]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53df4:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x0000000180b53dfb:  803900                   cmp        byte ptr [rcx], 0
0x0000000180b53dfe:  0f8588000000             jne        0x180b53e8c    ; jump target 0x180b53e8c (rva=0xb53e8c)
0x0000000180b53e04:  4885ff                   test       rdi, rdi
0x0000000180b53e07:  0f848a000000             je         0x180b53e97    ; jump target 0x180b53e97 (rva=0xb53e97)
0x0000000180b53e0d:  33d2                     xor        edx, edx
0x0000000180b53e0f:  488bcf                   mov        rcx, rdi
0x0000000180b53e12:  e8b9795700               call       0x1810cb7d0    ; -> 0x1810cb7d0 (rva=0x10cb7d0) System.String::Trim
0x0000000180b53e17:  488d4b48                 lea        rcx, [rbx + 0x48]
0x0000000180b53e1b:  48894348                 mov        qword ptr [rbx + 0x48], rax
0x0000000180b53e1f:  488bd0                   mov        rdx, rax
0x0000000180b53e22:  e8a9726fff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180b53e27:  33c9                     xor        ecx, ecx
0x0000000180b53e29:  e8b2f57b01               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180b53e2e:  f30f105358               movss      xmm2, dword ptr [rbx + 0x58]
0x0000000180b53e33:  0f57c9                   xorps      xmm1, xmm1
0x0000000180b53e36:  0f2fd1                   comiss     xmm2, xmm1
0x0000000180b53e39:  772a                     ja         0x180b53e65    ; jump target 0x180b53e65 (rva=0xb53e65)
0x0000000180b53e3b:  8b4330                   mov        eax, dword ptr [rbx + 0x30]
0x0000000180b53e3e:  85c0                     test       eax, eax
0x0000000180b53e40:  750a                     jne        0x180b53e4c    ; jump target 0x180b53e4c (rva=0xb53e4c)
0x0000000180b53e42:  f30f100dd6edba01         movss      xmm1, dword ptr [rip + 0x1baedd6]    ; rip -> VA 0x182702c20 rva=0x2702c20 off=0x2700e20 sec=.rdata qword=0x40a0000040200000
0x0000000180b53e4a:  eb1c                     jmp        0x180b53e68    ; jump target 0x180b53e68 (rva=0xb53e68)
0x0000000180b53e4c:  83f802                   cmp        eax, 2
0x0000000180b53e4f:  750a                     jne        0x180b53e5b    ; jump target 0x180b53e5b (rva=0xb53e5b)
0x0000000180b53e51:  f30f100d03efba01         movss      xmm1, dword ptr [rip + 0x1baef03]    ; rip -> VA 0x182702d5c rva=0x2702d5c off=0x2700f5c sec=.rdata qword=0x41f0000040e00000
0x0000000180b53e59:  eb0d                     jmp        0x180b53e68    ; jump target 0x180b53e68 (rva=0xb53e68)
0x0000000180b53e5b:  f30f100d5d08bb01         movss      xmm1, dword ptr [rip + 0x1bb085d]    ; rip -> VA 0x1827046c0 rva=0x27046c0 off=0x27028c0 sec=.rdata qword=0x40d0000040900000
0x0000000180b53e63:  eb03                     jmp        0x180b53e68    ; jump target 0x180b53e68 (rva=0xb53e68)
0x0000000180b53e65:  0f28ca                   movaps     xmm1, xmm2
0x0000000180b53e68:  488b4b68                 mov        rcx, qword ptr [rbx + 0x68]
0x0000000180b53e6c:  f30f58c8                 addss      xmm1, xmm0
0x0000000180b53e70:  c6435000                 mov        byte ptr [rbx + 0x50], 0
0x0000000180b53e74:  f30f114b54               movss      dword ptr [rbx + 0x54], xmm1
0x0000000180b53e79:  4885c9                   test       rcx, rcx
0x0000000180b53e7c:  740e                     je         0x180b53e8c    ; jump target 0x180b53e8c (rva=0xb53e8c)
0x0000000180b53e7e:  488b4118                 mov        rax, qword ptr [rcx + 0x18]
0x0000000180b53e82:  488b5128                 mov        rdx, qword ptr [rcx + 0x28]
0x0000000180b53e86:  488b4940                 mov        rcx, qword ptr [rcx + 0x40]
0x0000000180b53e8a:  ffd0                     call       rax
0x0000000180b53e8c:  488b5c2430               mov        rbx, qword ptr [rsp + 0x30]
0x0000000180b53e91:  4883c420                 add        rsp, 0x20
0x0000000180b53e95:  5f                       pop        rdi
0x0000000180b53e96:  c3                       ret

; --- out-of-line block at VA 0x0000000180b53e97 (rva=0xb53e97), independent linear run, stop=int3 ---
0x0000000180b53e97:  e8e4816fff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x0000000180b53e9c:  cc                       int3
