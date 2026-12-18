; CharacterExpressionController::ResetExpression()
; RVA=0x5754f0 VA=0x1805754f0 file_offset=0x573ef0
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=36 extra_blocks=0 stop_reason=ret last_va=0x1805755a4

0x00000001805754f0:  4053                     push       rbx
0x00000001805754f2:  4883ec40                 sub        rsp, 0x40
0x00000001805754f6:  488bd9                   mov        rbx, rcx
0x00000001805754f9:  33d2                     xor        edx, edx
0x00000001805754fb:  488b89d8000000           mov        rcx, qword ptr [rcx + 0xd8]
0x0000000180575502:  e8690eb500               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x0000000180575507:  84c0                     test       al, al
0x0000000180575509:  7534                     jne        0x18057553f    ; jump target 0x18057553f (rva=0x57553f)
0x000000018057550b:  488d8bd8000000           lea        rcx, [rbx + 0xd8]
0x0000000180575512:  48c783d800000000000000   mov        qword ptr [rbx + 0xd8], 0
0x000000018057551d:  33d2                     xor        edx, edx
0x000000018057551f:  e8ac5bcdff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x0000000180575524:  c783e0000000000080ff     mov        dword ptr [rbx + 0xe0], 0xff800000
0x000000018057552e:  c78314010000000080bf     mov        dword ptr [rbx + 0x114], 0xbf800000
0x0000000180575538:  c6830d01000001           mov        byte ptr [rbx + 0x10d], 1
0x000000018057553f:  803d5394af0200           cmp        byte ptr [rip + 0x2af9453], 0    ; rip -> VA 0x18306e999 rva=0x306e999 off=0x306c599 sec=.data
0x0000000180575546:  7513                     jne        0x18057555b    ; jump target 0x18057555b (rva=0x57555b)
0x0000000180575548:  488d0d81848b02           lea        rcx, [rip + 0x28b8481]    ; rip -> VA 0x182e2d9d0 rva=0x2e2d9d0 off=0x2e2b5d0 sec=.data qword=0x000000002000b6d1
0x000000018057554f:  e84c68cdff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x0000000180575554:  c6053e94af0201           mov        byte ptr [rip + 0x2af943e], 1    ; rip -> VA 0x18306e999 rva=0x306e999 off=0x306c599 sec=.data
0x000000018057555b:  c783f800000000000000     mov        dword ptr [rbx + 0xf8], 0
0x0000000180575565:  488d4c2420               lea        rcx, [rsp + 0x20]
0x000000018057556a:  488b055f848b02           mov        rax, qword ptr [rip + 0x28b845f]    ; rip -> VA 0x182e2d9d0 rva=0x2e2d9d0 off=0x2e2b5d0 sec=.data qword=0x000000002000b6d1
0x0000000180575571:  33d2                     xor        edx, edx
0x0000000180575573:  4889442420               mov        qword ptr [rsp + 0x20], rax
0x0000000180575578:  48c7442428ffffffff       mov        qword ptr [rsp + 0x28], 0xffffffffffffffff
0x0000000180575581:  c744243000000000         mov        dword ptr [rsp + 0x30], 0
0x0000000180575589:  e8a2ecd300               call       0x1812b4230    ; -> 0x1812b4230 (rva=0x12b4230) System.Enum::ToString
0x000000018057558e:  4533c9                   xor        r9d, r9d
0x0000000180575591:  41b001                   mov        r8b, 1
0x0000000180575594:  488bd0                   mov        rdx, rax
0x0000000180575597:  488bcb                   mov        rcx, rbx
0x000000018057559a:  e801dcffff               call       0x1805731a0    ; -> 0x1805731a0 (rva=0x5731a0) DesktopCompanionMvp.CharacterExpressionController::ApplyBaseExpressionId
0x000000018057559f:  4883c440                 add        rsp, 0x40
0x00000001805755a3:  5b                       pop        rbx
0x00000001805755a4:  c3                       ret
