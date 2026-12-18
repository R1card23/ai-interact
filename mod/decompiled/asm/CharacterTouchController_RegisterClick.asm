; CharacterTouchController::RegisterClick
; RVA=0x607ce0 VA=0x180607ce0 file_offset=0x6066e0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=144 extra_blocks=4 stop_reason=ret last_va=0x180607f86

0x0000000180607ce0:  4053                     push       rbx
0x0000000180607ce2:  55                       push       rbp
0x0000000180607ce3:  4883ec78                 sub        rsp, 0x78
0x0000000180607ce7:  803d8070a60200           cmp        byte ptr [rip + 0x2a67080], 0    ; rip -> VA 0x18306ed6e rva=0x306ed6e off=0x306c96e sec=.data
0x0000000180607cee:  488bea                   mov        rbp, rdx
0x0000000180607cf1:  0f297c2450               movaps     xmmword ptr [rsp + 0x50], xmm7
0x0000000180607cf6:  488bd9                   mov        rbx, rcx
0x0000000180607cf9:  440f29442440             movaps     xmmword ptr [rsp + 0x40], xmm8
0x0000000180607cff:  0f28fb                   movaps     xmm7, xmm3
0x0000000180607d02:  664d0f6ec0               movq       xmm8, r8
0x0000000180607d07:  754f                     jne        0x180607d58    ; jump target 0x180607d58 (rva=0x607d58)
0x0000000180607d09:  488d0db8788002           lea        rcx, [rip + 0x28078b8]    ; rip -> VA 0x182e0f5c8 rva=0x2e0f5c8 off=0x2e0d1c8 sec=.data qword=0x00000000c0010961
0x0000000180607d10:  e88b40c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d15:  488d0d9c798002           lea        rcx, [rip + 0x280799c]    ; rip -> VA 0x182e0f6b8 rva=0x2e0f6b8 off=0x2e0d2b8 sec=.data qword=0x00000000c0010963
0x0000000180607d1c:  e87f40c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d21:  488d0d807b8002           lea        rcx, [rip + 0x2807b80]    ; rip -> VA 0x182e0f8a8 rva=0x2e0f8a8 off=0x2e0d4a8 sec=.data qword=0x00000000c0010967
0x0000000180607d28:  e87340c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d2d:  488d0d5c7e8002           lea        rcx, [rip + 0x2807e5c]    ; rip -> VA 0x182e0fb90 rva=0x2e0fb90 off=0x2e0d790 sec=.data qword=0x00000000c001096d
0x0000000180607d34:  e86740c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d39:  488d0d487f8002           lea        rcx, [rip + 0x2807f48]    ; rip -> VA 0x182e0fc88 rva=0x2e0fc88 off=0x2e0d888 sec=.data qword=0x00000000c001096f
0x0000000180607d40:  e85b40c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d45:  488d0d8ccc8102           lea        rcx, [rip + 0x281cc8c]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180607d4c:  e84f40c4ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180607d51:  c6051670a60201           mov        byte ptr [rip + 0x2a67016], 1    ; rip -> VA 0x18306ed6e rva=0x306ed6e off=0x306c96e sec=.data
0x0000000180607d58:  488b0d79cc8102           mov        rcx, qword ptr [rip + 0x281cc79]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180607d5f:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x0000000180607d66:  7505                     jne        0x180607d6d    ; jump target 0x180607d6d (rva=0x607d6d)
0x0000000180607d68:  e8a343c4ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x0000000180607d6d:  4533c0                   xor        r8d, r8d
0x0000000180607d70:  33d2                     xor        edx, edx
0x0000000180607d72:  488bcd                   mov        rcx, rbp
0x0000000180607d75:  e8b62bd001               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x0000000180607d7a:  84c0                     test       al, al
0x0000000180607d7c:  0f85f3010000             jne        0x180607f75    ; jump target 0x180607f75 (rva=0x607f75)
0x0000000180607d82:  0f29742460               movaps     xmmword ptr [rsp + 0x60], xmm6
0x0000000180607d87:  4889b42490000000         mov        qword ptr [rsp + 0x90], rsi
0x0000000180607d8f:  4889bc24a0000000         mov        qword ptr [rsp + 0xa0], rdi
0x0000000180607d97:  33c9                     xor        ecx, ecx
0x0000000180607d99:  e842b6d001               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180607d9e:  0f28f0                   movaps     xmm6, xmm0
0x0000000180607da1:  4885ed                   test       rbp, rbp
0x0000000180607da4:  0f8417030000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607daa:  80bbbf00000000           cmp        byte ptr [rbx + 0xbf], 0
0x0000000180607db1:  8b7520                   mov        esi, dword ptr [rbp + 0x20]
0x0000000180607db4:  7408                     je         0x180607dbe    ; jump target 0x180607dbe (rva=0x607dbe)
0x0000000180607db6:  39b390000000             cmp        dword ptr [rbx + 0x90], esi
0x0000000180607dbc:  7433                     je         0x180607df1    ; jump target 0x180607df1 (rva=0x607df1)
0x0000000180607dbe:  4533c0                   xor        r8d, r8d
0x0000000180607dc1:  b201                     mov        dl, 1
0x0000000180607dc3:  488bcb                   mov        rcx, rbx
0x0000000180607dc6:  e8a5f8ffff               call       0x180607670    ; -> 0x180607670 (rva=0x607670) DesktopCompanionMvp.CharacterTouchController::FlushPendingSingleClick
0x0000000180607dcb:  488b4b70                 mov        rcx, qword ptr [rbx + 0x70]
0x0000000180607dcf:  4885c9                   test       rcx, rcx
0x0000000180607dd2:  0f84e9020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607dd8:  488b15d9788002           mov        rdx, qword ptr [rip + 0x28078d9]    ; rip -> VA 0x182e0f6b8 rva=0x2e0f6b8 off=0x2e0d2b8 sec=.data qword=0x00000000c0010963
0x0000000180607ddf:  e86cb49fff               call       0x180003250    ; -> 0x180003250 (rva=0x3250)
0x0000000180607de4:  89b390000000             mov        dword ptr [rbx + 0x90], esi
0x0000000180607dea:  c683bf00000001           mov        byte ptr [rbx + 0xbf], 1
0x0000000180607df1:  488b7b70                 mov        rdi, qword ptr [rbx + 0x70]
0x0000000180607df5:  4885ff                   test       rdi, rdi
0x0000000180607df8:  0f84c3020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607dfe:  8b7f18                   mov        edi, dword ptr [rdi + 0x18]
0x0000000180607e01:  83ef01                   sub        edi, 1
0x0000000180607e04:  785f                     js         0x180607e65    ; jump target 0x180607e65 (rva=0x607e65)
0x0000000180607e06:  66660f1f840000000000     nop        word ptr [rax + rax]
0x0000000180607e10:  488b4b70                 mov        rcx, qword ptr [rbx + 0x70]
0x0000000180607e14:  4885c9                   test       rcx, rcx
0x0000000180607e17:  0f84a4020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607e1d:  4c8b0d647e8002           mov        r9, qword ptr [rip + 0x2807e64]    ; rip -> VA 0x182e0fc88 rva=0x2e0fc88 off=0x2e0d888 sec=.data qword=0x00000000c001096f
0x0000000180607e24:  4c8d842498000000         lea        r8, [rsp + 0x98]
0x0000000180607e2c:  8bd7                     mov        edx, edi
0x0000000180607e2e:  e81d739000               call       0x180f0f150    ; -> 0x180f0f150 (rva=0xf0f150)
0x0000000180607e33:  0f28c6                   movaps     xmm0, xmm6
0x0000000180607e36:  f30f5c842498000000       subss      xmm0, dword ptr [rsp + 0x98]
0x0000000180607e3f:  0f2f4354                 comiss     xmm0, dword ptr [rbx + 0x54]
0x0000000180607e43:  761b                     jbe        0x180607e60    ; jump target 0x180607e60 (rva=0x607e60)
0x0000000180607e45:  488b4b70                 mov        rcx, qword ptr [rbx + 0x70]
0x0000000180607e49:  4885c9                   test       rcx, rcx
0x0000000180607e4c:  0f846f020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607e52:  4c8b054f7a8002           mov        r8, qword ptr [rip + 0x2807a4f]    ; rip -> VA 0x182e0f8a8 rva=0x2e0f8a8 off=0x2e0d4a8 sec=.data qword=0x00000000c0010967
0x0000000180607e59:  8bd7                     mov        edx, edi
0x0000000180607e5b:  e8005b9000               call       0x180f0d960    ; -> 0x180f0d960 (rva=0xf0d960)
0x0000000180607e60:  83ef01                   sub        edi, 1
0x0000000180607e63:  79ab                     jns        0x180607e10    ; jump target 0x180607e10 (rva=0x607e10)
0x0000000180607e65:  488b4b70                 mov        rcx, qword ptr [rbx + 0x70]
0x0000000180607e69:  4885c9                   test       rcx, rcx
0x0000000180607e6c:  0f844f020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607e72:  4c8b054f778002           mov        r8, qword ptr [rip + 0x280774f]    ; rip -> VA 0x182e0f5c8 rva=0x2e0f5c8 off=0x2e0d1c8 sec=.data qword=0x00000000c0010961
0x0000000180607e79:  488d942498000000         lea        rdx, [rsp + 0x98]
0x0000000180607e81:  f30f11b42498000000       movss      dword ptr [rsp + 0x98], xmm6
0x0000000180607e8a:  e8d1d7d0ff               call       0x180315660    ; -> 0x180315660 (rva=0x315660)
0x0000000180607e8f:  488b4b70                 mov        rcx, qword ptr [rbx + 0x70]
0x0000000180607e93:  4885c9                   test       rcx, rcx
0x0000000180607e96:  0f8425020000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607e9c:  8b4358                   mov        eax, dword ptr [rbx + 0x58]
0x0000000180607e9f:  394118                   cmp        dword ptr [rcx + 0x18], eax
0x0000000180607ea2:  0f8d67010000             jge        0x18060800f    ; jump target 0x18060800f (rva=0x60800f)
0x0000000180607ea8:  807b4800                 cmp        byte ptr [rbx + 0x48], 0
0x0000000180607eac:  0f8417010000             je         0x180607fc9    ; jump target 0x180607fc9 (rva=0x607fc9)
0x0000000180607eb2:  488b0d1fcb8102           mov        rcx, qword ptr [rip + 0x281cb1f]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x0000000180607eb9:  488bbb88000000           mov        rdi, qword ptr [rbx + 0x88]
0x0000000180607ec0:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x0000000180607ec7:  7505                     jne        0x180607ece    ; jump target 0x180607ece (rva=0x607ece)
0x0000000180607ec9:  e84242c4ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x0000000180607ece:  4533c0                   xor        r8d, r8d
0x0000000180607ed1:  33d2                     xor        edx, edx
0x0000000180607ed3:  488bcf                   mov        rcx, rdi
0x0000000180607ed6:  e8e52bd001               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x0000000180607edb:  84c0                     test       al, al
0x0000000180607edd:  0f84a4000000             je         0x180607f87    ; jump target 0x180607f87 (rva=0x607f87)
0x0000000180607ee3:  488b8388000000           mov        rax, qword ptr [rbx + 0x88]
0x0000000180607eea:  4885c0                   test       rax, rax
0x0000000180607eed:  0f84ce010000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x0000000180607ef3:  397020                   cmp        dword ptr [rax + 0x20], esi
0x0000000180607ef6:  0f858b000000             jne        0x180607f87    ; jump target 0x180607f87 (rva=0x607f87)
0x0000000180607efc:  f30f10434c               movss      xmm0, dword ptr [rbx + 0x4c]
0x0000000180607f01:  0f28ce                   movaps     xmm1, xmm6
0x0000000180607f04:  f30f5c8bac000000         subss      xmm1, dword ptr [rbx + 0xac]
0x0000000180607f0c:  0f2fc1                   comiss     xmm0, xmm1
0x0000000180607f0f:  7276                     jb         0x180607f87    ; jump target 0x180607f87 (rva=0x607f87)
0x0000000180607f11:  33ff                     xor        edi, edi
0x0000000180607f13:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180607f1a:  33d2                     xor        edx, edx
0x0000000180607f1c:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x0000000180607f23:  e8a831c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180607f28:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x0000000180607f31:  664d0f7ec1               movq       r9, xmm8
0x0000000180607f36:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180607f3b:  41b801000000             mov        r8d, 1
0x0000000180607f41:  c744243002000000         mov        dword ptr [rsp + 0x30], 2
0x0000000180607f49:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x0000000180607f4f:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x0000000180607f55:  488bd5                   mov        rdx, rbp
0x0000000180607f58:  488bcb                   mov        rcx, rbx
0x0000000180607f5b:  e800f5ffff               call       0x180607460    ; -> 0x180607460 (rva=0x607460) DesktopCompanionMvp.CharacterTouchController::Emit
0x0000000180607f60:  488bbc24a0000000         mov        rdi, qword ptr [rsp + 0xa0]
0x0000000180607f68:  488bb42490000000         mov        rsi, qword ptr [rsp + 0x90]
0x0000000180607f70:  0f28742460               movaps     xmm6, xmmword ptr [rsp + 0x60]
0x0000000180607f75:  0f287c2450               movaps     xmm7, xmmword ptr [rsp + 0x50]
0x0000000180607f7a:  440f28442440             movaps     xmm8, xmmword ptr [rsp + 0x40]
0x0000000180607f80:  4883c478                 add        rsp, 0x78
0x0000000180607f84:  5d                       pop        rbp
0x0000000180607f85:  5b                       pop        rbx
0x0000000180607f86:  c3                       ret

; --- out-of-line block at VA 0x0000000180607f87 (rva=0x607f87), independent linear run, stop=int3 ---
0x0000000180607f87:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180607f8e:  4889ab88000000           mov        qword ptr [rbx + 0x88], rbp
0x0000000180607f95:  488bd5                   mov        rdx, rbp
0x0000000180607f98:  e83331c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180607f9d:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x0000000180607fa6:  f30f1183b4000000         movss      dword ptr [rbx + 0xb4], xmm0
0x0000000180607fae:  f30f11b3ac000000         movss      dword ptr [rbx + 0xac], xmm6
0x0000000180607fb6:  f30f11bbb0000000         movss      dword ptr [rbx + 0xb0], xmm7
0x0000000180607fbe:  f2440f11839c000000       movsd      qword ptr [rbx + 0x9c], xmm8
0x0000000180607fc7:  eb97                     jmp        0x180607f60    ; jump target 0x180607f60 (rva=0x607f60)
0x0000000180607fc9:  33ff                     xor        edi, edi
0x0000000180607fcb:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180607fd2:  33d2                     xor        edx, edx
0x0000000180607fd4:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x0000000180607fdb:  e8f030c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180607fe0:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x0000000180607fe9:  664d0f7ec1               movq       r9, xmm8
0x0000000180607fee:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180607ff3:  4533c0                   xor        r8d, r8d
0x0000000180607ff6:  c744243001000000         mov        dword ptr [rsp + 0x30], 1
0x0000000180607ffe:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x0000000180608004:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x000000018060800a:  e946ffffff               jmp        0x180607f55    ; jump target 0x180607f55 (rva=0x607f55)
0x000000018060800f:  488bc1                   mov        rax, rcx
0x0000000180608012:  4885c9                   test       rcx, rcx
0x0000000180608015:  0f84a6000000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x000000018060801b:  488bf1                   mov        rsi, rcx
0x000000018060801e:  4c89742470               mov        qword ptr [rsp + 0x70], r14
0x0000000180608023:  448b7118                 mov        r14d, dword ptr [rcx + 0x18]
0x0000000180608027:  488b0d8a768002           mov        rcx, qword ptr [rip + 0x280768a]    ; rip -> VA 0x182e0f6b8 rva=0x2e0f6b8 off=0x2e0d2b8 sec=.data qword=0x00000000c0010963
0x000000018060802e:  ff401c                   inc        dword ptr [rax + 0x1c]
0x0000000180608031:  488b4120                 mov        rax, qword ptr [rcx + 0x20]
0x0000000180608035:  488b88c0000000           mov        rcx, qword ptr [rax + 0xc0]
0x000000018060803c:  488b89c8000000           mov        rcx, qword ptr [rcx + 0xc8]
0x0000000180608043:  e8883dc4ff               call       0x18024bdd0    ; -> 0x18024bdd0 (rva=0x24bdd0)
0x0000000180608048:  33ff                     xor        edi, edi
0x000000018060804a:  84c0                     test       al, al
0x000000018060804c:  7505                     jne        0x180608053    ; jump target 0x180608053 (rva=0x608053)
0x000000018060804e:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x0000000180608051:  eb1a                     jmp        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x0000000180608053:  448b4618                 mov        r8d, dword ptr [rsi + 0x18]
0x0000000180608057:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x000000018060805a:  4585c0                   test       r8d, r8d
0x000000018060805d:  7e0e                     jle        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x000000018060805f:  488b4e10                 mov        rcx, qword ptr [rsi + 0x10]
0x0000000180608063:  4533c9                   xor        r9d, r9d
0x0000000180608066:  33d2                     xor        edx, edx
0x0000000180608068:  e85315c800               call       0x1812895c0    ; -> 0x1812895c0 (rva=0x12895c0) System.Array::Clear
0x000000018060806d:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180608074:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x000000018060807b:  33d2                     xor        edx, edx
0x000000018060807d:  e84e30c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180608082:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x000000018060808b:  664d0f7ec1               movq       r9, xmm8
0x0000000180608090:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180608095:  41b804000000             mov        r8d, 4
0x000000018060809b:  4489742430               mov        dword ptr [rsp + 0x30], r14d
0x00000001806080a0:  488bd5                   mov        rdx, rbp
0x00000001806080a3:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x00000001806080a9:  488bcb                   mov        rcx, rbx
0x00000001806080ac:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x00000001806080b2:  e8a9f3ffff               call       0x180607460    ; -> 0x180607460 (rva=0x607460) DesktopCompanionMvp.CharacterTouchController::Emit
0x00000001806080b7:  4c8b742470               mov        r14, qword ptr [rsp + 0x70]
0x00000001806080bc:  e99ffeffff               jmp        0x180607f60    ; jump target 0x180607f60 (rva=0x607f60)
0x00000001806080c1:  e8ba3fc4ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x00000001806080c6:  cc                       int3

; --- out-of-line block at VA 0x0000000180607fc9 (rva=0x607fc9), independent linear run, stop=int3 ---
0x0000000180607fc9:  33ff                     xor        edi, edi
0x0000000180607fcb:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180607fd2:  33d2                     xor        edx, edx
0x0000000180607fd4:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x0000000180607fdb:  e8f030c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180607fe0:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x0000000180607fe9:  664d0f7ec1               movq       r9, xmm8
0x0000000180607fee:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180607ff3:  4533c0                   xor        r8d, r8d
0x0000000180607ff6:  c744243001000000         mov        dword ptr [rsp + 0x30], 1
0x0000000180607ffe:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x0000000180608004:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x000000018060800a:  e946ffffff               jmp        0x180607f55    ; jump target 0x180607f55 (rva=0x607f55)
0x000000018060800f:  488bc1                   mov        rax, rcx
0x0000000180608012:  4885c9                   test       rcx, rcx
0x0000000180608015:  0f84a6000000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x000000018060801b:  488bf1                   mov        rsi, rcx
0x000000018060801e:  4c89742470               mov        qword ptr [rsp + 0x70], r14
0x0000000180608023:  448b7118                 mov        r14d, dword ptr [rcx + 0x18]
0x0000000180608027:  488b0d8a768002           mov        rcx, qword ptr [rip + 0x280768a]    ; rip -> VA 0x182e0f6b8 rva=0x2e0f6b8 off=0x2e0d2b8 sec=.data qword=0x00000000c0010963
0x000000018060802e:  ff401c                   inc        dword ptr [rax + 0x1c]
0x0000000180608031:  488b4120                 mov        rax, qword ptr [rcx + 0x20]
0x0000000180608035:  488b88c0000000           mov        rcx, qword ptr [rax + 0xc0]
0x000000018060803c:  488b89c8000000           mov        rcx, qword ptr [rcx + 0xc8]
0x0000000180608043:  e8883dc4ff               call       0x18024bdd0    ; -> 0x18024bdd0 (rva=0x24bdd0)
0x0000000180608048:  33ff                     xor        edi, edi
0x000000018060804a:  84c0                     test       al, al
0x000000018060804c:  7505                     jne        0x180608053    ; jump target 0x180608053 (rva=0x608053)
0x000000018060804e:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x0000000180608051:  eb1a                     jmp        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x0000000180608053:  448b4618                 mov        r8d, dword ptr [rsi + 0x18]
0x0000000180608057:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x000000018060805a:  4585c0                   test       r8d, r8d
0x000000018060805d:  7e0e                     jle        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x000000018060805f:  488b4e10                 mov        rcx, qword ptr [rsi + 0x10]
0x0000000180608063:  4533c9                   xor        r9d, r9d
0x0000000180608066:  33d2                     xor        edx, edx
0x0000000180608068:  e85315c800               call       0x1812895c0    ; -> 0x1812895c0 (rva=0x12895c0) System.Array::Clear
0x000000018060806d:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180608074:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x000000018060807b:  33d2                     xor        edx, edx
0x000000018060807d:  e84e30c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180608082:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x000000018060808b:  664d0f7ec1               movq       r9, xmm8
0x0000000180608090:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180608095:  41b804000000             mov        r8d, 4
0x000000018060809b:  4489742430               mov        dword ptr [rsp + 0x30], r14d
0x00000001806080a0:  488bd5                   mov        rdx, rbp
0x00000001806080a3:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x00000001806080a9:  488bcb                   mov        rcx, rbx
0x00000001806080ac:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x00000001806080b2:  e8a9f3ffff               call       0x180607460    ; -> 0x180607460 (rva=0x607460) DesktopCompanionMvp.CharacterTouchController::Emit
0x00000001806080b7:  4c8b742470               mov        r14, qword ptr [rsp + 0x70]
0x00000001806080bc:  e99ffeffff               jmp        0x180607f60    ; jump target 0x180607f60 (rva=0x607f60)
0x00000001806080c1:  e8ba3fc4ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x00000001806080c6:  cc                       int3

; --- out-of-line block at VA 0x000000018060800f (rva=0x60800f), independent linear run, stop=int3 ---
0x000000018060800f:  488bc1                   mov        rax, rcx
0x0000000180608012:  4885c9                   test       rcx, rcx
0x0000000180608015:  0f84a6000000             je         0x1806080c1    ; jump target 0x1806080c1 (rva=0x6080c1)
0x000000018060801b:  488bf1                   mov        rsi, rcx
0x000000018060801e:  4c89742470               mov        qword ptr [rsp + 0x70], r14
0x0000000180608023:  448b7118                 mov        r14d, dword ptr [rcx + 0x18]
0x0000000180608027:  488b0d8a768002           mov        rcx, qword ptr [rip + 0x280768a]    ; rip -> VA 0x182e0f6b8 rva=0x2e0f6b8 off=0x2e0d2b8 sec=.data qword=0x00000000c0010963
0x000000018060802e:  ff401c                   inc        dword ptr [rax + 0x1c]
0x0000000180608031:  488b4120                 mov        rax, qword ptr [rcx + 0x20]
0x0000000180608035:  488b88c0000000           mov        rcx, qword ptr [rax + 0xc0]
0x000000018060803c:  488b89c8000000           mov        rcx, qword ptr [rcx + 0xc8]
0x0000000180608043:  e8883dc4ff               call       0x18024bdd0    ; -> 0x18024bdd0 (rva=0x24bdd0)
0x0000000180608048:  33ff                     xor        edi, edi
0x000000018060804a:  84c0                     test       al, al
0x000000018060804c:  7505                     jne        0x180608053    ; jump target 0x180608053 (rva=0x608053)
0x000000018060804e:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x0000000180608051:  eb1a                     jmp        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x0000000180608053:  448b4618                 mov        r8d, dword ptr [rsi + 0x18]
0x0000000180608057:  897e18                   mov        dword ptr [rsi + 0x18], edi
0x000000018060805a:  4585c0                   test       r8d, r8d
0x000000018060805d:  7e0e                     jle        0x18060806d    ; jump target 0x18060806d (rva=0x60806d)
0x000000018060805f:  488b4e10                 mov        rcx, qword ptr [rsi + 0x10]
0x0000000180608063:  4533c9                   xor        r9d, r9d
0x0000000180608066:  33d2                     xor        edx, edx
0x0000000180608068:  e85315c800               call       0x1812895c0    ; -> 0x1812895c0 (rva=0x12895c0) System.Array::Clear
0x000000018060806d:  488d8b88000000           lea        rcx, [rbx + 0x88]
0x0000000180608074:  4889bb88000000           mov        qword ptr [rbx + 0x88], rdi
0x000000018060807b:  33d2                     xor        edx, edx
0x000000018060807d:  e84e30c4ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180608082:  f30f108424b0000000       movss      xmm0, dword ptr [rsp + 0xb0]
0x000000018060808b:  664d0f7ec1               movq       r9, xmm8
0x0000000180608090:  48897c2438               mov        qword ptr [rsp + 0x38], rdi
0x0000000180608095:  41b804000000             mov        r8d, 4
0x000000018060809b:  4489742430               mov        dword ptr [rsp + 0x30], r14d
0x00000001806080a0:  488bd5                   mov        rdx, rbp
0x00000001806080a3:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x00000001806080a9:  488bcb                   mov        rcx, rbx
0x00000001806080ac:  f30f117c2420             movss      dword ptr [rsp + 0x20], xmm7
0x00000001806080b2:  e8a9f3ffff               call       0x180607460    ; -> 0x180607460 (rva=0x607460) DesktopCompanionMvp.CharacterTouchController::Emit
0x00000001806080b7:  4c8b742470               mov        r14, qword ptr [rsp + 0x70]
0x00000001806080bc:  e99ffeffff               jmp        0x180607f60    ; jump target 0x180607f60 (rva=0x607f60)
0x00000001806080c1:  e8ba3fc4ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x00000001806080c6:  cc                       int3

; --- out-of-line block at VA 0x00000001806080c1 (rva=0x6080c1), independent linear run, stop=int3 ---
0x00000001806080c1:  e8ba3fc4ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x00000001806080c6:  cc                       int3
