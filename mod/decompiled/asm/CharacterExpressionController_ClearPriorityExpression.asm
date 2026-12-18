; CharacterExpressionController::ClearPriorityExpression(string)
; RVA=0x573ae0 VA=0x180573ae0 file_offset=0x5724e0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=28 extra_blocks=1 stop_reason=ret last_va=0x180573b4a

0x0000000180573ae0:  48895c2408               mov        qword ptr [rsp + 8], rbx
0x0000000180573ae5:  57                       push       rdi
0x0000000180573ae6:  4883ec20                 sub        rsp, 0x20
0x0000000180573aea:  803dacaeaf0200           cmp        byte ptr [rip + 0x2afaeac], 0    ; rip -> VA 0x18306e99d rva=0x306e99d off=0x306c59d sec=.data
0x0000000180573af1:  488bfa                   mov        rdi, rdx
0x0000000180573af4:  488bd9                   mov        rbx, rcx
0x0000000180573af7:  7513                     jne        0x180573b0c    ; jump target 0x180573b0c (rva=0x573b0c)
0x0000000180573af9:  488d0de8338802           lea        rcx, [rip + 0x28833e8]    ; rip -> VA 0x182df6ee8 rva=0x2df6ee8 off=0x2df4ae8 sec=.data qword=0x00000000c000dbad
0x0000000180573b00:  e89b82cdff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180573b05:  c60591aeaf0201           mov        byte ptr [rip + 0x2afae91], 1    ; rip -> VA 0x18306e99d rva=0x306e99d off=0x306c59d sec=.data
0x0000000180573b0c:  33d2                     xor        edx, edx
0x0000000180573b0e:  488bcf                   mov        rcx, rdi
0x0000000180573b11:  e85a28b500               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x0000000180573b16:  84c0                     test       al, al
0x0000000180573b18:  7526                     jne        0x180573b40    ; jump target 0x180573b40 (rva=0x573b40)
0x0000000180573b1a:  488b8bb8000000           mov        rcx, qword ptr [rbx + 0xb8]
0x0000000180573b21:  4885c9                   test       rcx, rcx
0x0000000180573b24:  7425                     je         0x180573b4b    ; jump target 0x180573b4b (rva=0x573b4b)
0x0000000180573b26:  4c8b05bb338802           mov        r8, qword ptr [rip + 0x28833bb]    ; rip -> VA 0x182df6ee8 rva=0x2df6ee8 off=0x2df4ae8 sec=.data qword=0x00000000c000dbad
0x0000000180573b2d:  488bd7                   mov        rdx, rdi
0x0000000180573b30:  e86bc59000               call       0x180e800a0    ; -> 0x180e800a0 (rva=0xe800a0)
0x0000000180573b35:  84c0                     test       al, al
0x0000000180573b37:  7407                     je         0x180573b40    ; jump target 0x180573b40 (rva=0x573b40)
0x0000000180573b39:  c6830d01000001           mov        byte ptr [rbx + 0x10d], 1
0x0000000180573b40:  488b5c2430               mov        rbx, qword ptr [rsp + 0x30]
0x0000000180573b45:  4883c420                 add        rsp, 0x20
0x0000000180573b49:  5f                       pop        rdi
0x0000000180573b4a:  c3                       ret

; --- out-of-line block at VA 0x0000000180573b4b (rva=0x573b4b), independent linear run, stop=int3 ---
0x0000000180573b4b:  e83085cdff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x0000000180573b50:  cc                       int3
