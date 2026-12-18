; DesktopCompanionPresentationController::ShowDialogueFor(string, float)
; RVA=0xb53ac0 VA=0x180b53ac0 file_offset=0xb524c0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=64 extra_blocks=1 stop_reason=ret last_va=0x180b53bb7

0x0000000180b53ac0:  48895c2408               mov        qword ptr [rsp + 8], rbx
0x0000000180b53ac5:  57                       push       rdi
0x0000000180b53ac6:  4883ec30                 sub        rsp, 0x30
0x0000000180b53aca:  488bfa                   mov        rdi, rdx
0x0000000180b53acd:  0f29742420               movaps     xmmword ptr [rsp + 0x20], xmm6
0x0000000180b53ad2:  488bd9                   mov        rbx, rcx
0x0000000180b53ad5:  33d2                     xor        edx, edx
0x0000000180b53ad7:  488bcf                   mov        rcx, rdi
0x0000000180b53ada:  0f28f2                   movaps     xmm6, xmm2
0x0000000180b53add:  e88e285700               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x0000000180b53ae2:  84c0                     test       al, al
0x0000000180b53ae4:  0f85be000000             jne        0x180b53ba8    ; jump target 0x180b53ba8 (rva=0xb53ba8)
0x0000000180b53aea:  3805beac5102             cmp        byte ptr [rip + 0x251acbe], al    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53af0:  7513                     jne        0x180b53b05    ; jump target 0x180b53b05 (rva=0xb53b05)
0x0000000180b53af2:  488d0d1f292902           lea        rcx, [rip + 0x229291f]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53af9:  e8a2826fff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180b53afe:  c605a9ac510201           mov        byte ptr [rip + 0x251aca9], 1    ; rip -> VA 0x18306e7ae rva=0x306e7ae off=0x306c3ae sec=.data
0x0000000180b53b05:  488b050c292902           mov        rax, qword ptr [rip + 0x229290c]    ; rip -> VA 0x182de6418 rva=0x2de6418 off=0x2de4018 sec=.data qword=0x0000000020012855
0x0000000180b53b0c:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x0000000180b53b13:  803900                   cmp        byte ptr [rcx], 0
0x0000000180b53b16:  0f858c000000             jne        0x180b53ba8    ; jump target 0x180b53ba8 (rva=0xb53ba8)
0x0000000180b53b1c:  4885ff                   test       rdi, rdi
0x0000000180b53b1f:  0f8493000000             je         0x180b53bb8    ; jump target 0x180b53bb8 (rva=0xb53bb8)
0x0000000180b53b25:  33d2                     xor        edx, edx
0x0000000180b53b27:  488bcf                   mov        rcx, rdi
0x0000000180b53b2a:  e8a17c5700               call       0x1810cb7d0    ; -> 0x1810cb7d0 (rva=0x10cb7d0) System.String::Trim
0x0000000180b53b2f:  488d4b48                 lea        rcx, [rbx + 0x48]
0x0000000180b53b33:  48894348                 mov        qword ptr [rbx + 0x48], rax
0x0000000180b53b37:  488bd0                   mov        rdx, rax
0x0000000180b53b3a:  e891756fff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180b53b3f:  33c9                     xor        ecx, ecx
0x0000000180b53b41:  e89af87b01               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180b53b46:  f30f105358               movss      xmm2, dword ptr [rbx + 0x58]
0x0000000180b53b4b:  0f57c9                   xorps      xmm1, xmm1
0x0000000180b53b4e:  0f2fd1                   comiss     xmm2, xmm1
0x0000000180b53b51:  772a                     ja         0x180b53b7d    ; jump target 0x180b53b7d (rva=0xb53b7d)
0x0000000180b53b53:  8b4330                   mov        eax, dword ptr [rbx + 0x30]
0x0000000180b53b56:  85c0                     test       eax, eax
0x0000000180b53b58:  750a                     jne        0x180b53b64    ; jump target 0x180b53b64 (rva=0xb53b64)
0x0000000180b53b5a:  f30f100dbef0ba01         movss      xmm1, dword ptr [rip + 0x1baf0be]    ; rip -> VA 0x182702c20 rva=0x2702c20 off=0x2700e20 sec=.rdata qword=0x40a0000040200000
0x0000000180b53b62:  eb1c                     jmp        0x180b53b80    ; jump target 0x180b53b80 (rva=0xb53b80)
0x0000000180b53b64:  83f802                   cmp        eax, 2
0x0000000180b53b67:  750a                     jne        0x180b53b73    ; jump target 0x180b53b73 (rva=0xb53b73)
0x0000000180b53b69:  f30f100debf1ba01         movss      xmm1, dword ptr [rip + 0x1baf1eb]    ; rip -> VA 0x182702d5c rva=0x2702d5c off=0x2700f5c sec=.rdata qword=0x41f0000040e00000
0x0000000180b53b71:  eb0d                     jmp        0x180b53b80    ; jump target 0x180b53b80 (rva=0xb53b80)
0x0000000180b53b73:  f30f100d450bbb01         movss      xmm1, dword ptr [rip + 0x1bb0b45]    ; rip -> VA 0x1827046c0 rva=0x27046c0 off=0x27028c0 sec=.rdata qword=0x40d0000040900000
0x0000000180b53b7b:  eb03                     jmp        0x180b53b80    ; jump target 0x180b53b80 (rva=0xb53b80)
0x0000000180b53b7d:  0f28ca                   movaps     xmm1, xmm2
0x0000000180b53b80:  488b4b68                 mov        rcx, qword ptr [rbx + 0x68]
0x0000000180b53b84:  f30f5ff1                 maxss      xmm6, xmm1
0x0000000180b53b88:  c6435000                 mov        byte ptr [rbx + 0x50], 0
0x0000000180b53b8c:  f30f58f0                 addss      xmm6, xmm0
0x0000000180b53b90:  f30f117354               movss      dword ptr [rbx + 0x54], xmm6
0x0000000180b53b95:  4885c9                   test       rcx, rcx
0x0000000180b53b98:  740e                     je         0x180b53ba8    ; jump target 0x180b53ba8 (rva=0xb53ba8)
0x0000000180b53b9a:  488b4118                 mov        rax, qword ptr [rcx + 0x18]
0x0000000180b53b9e:  488b5128                 mov        rdx, qword ptr [rcx + 0x28]
0x0000000180b53ba2:  488b4940                 mov        rcx, qword ptr [rcx + 0x40]
0x0000000180b53ba6:  ffd0                     call       rax
0x0000000180b53ba8:  488b5c2440               mov        rbx, qword ptr [rsp + 0x40]
0x0000000180b53bad:  0f28742420               movaps     xmm6, xmmword ptr [rsp + 0x20]
0x0000000180b53bb2:  4883c430                 add        rsp, 0x30
0x0000000180b53bb6:  5f                       pop        rdi
0x0000000180b53bb7:  c3                       ret

; --- out-of-line block at VA 0x0000000180b53bb8 (rva=0xb53bb8), independent linear run, stop=int3 ---
0x0000000180b53bb8:  e8c3846fff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x0000000180b53bbd:  cc                       int3
