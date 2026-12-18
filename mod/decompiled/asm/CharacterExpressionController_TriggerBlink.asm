; CharacterExpressionController::TriggerBlink()
; RVA=0x576210 VA=0x180576210 file_offset=0x574c10
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=9 extra_blocks=0 stop_reason=ret last_va=0x18057622d

0x0000000180576210:  4053                     push       rbx
0x0000000180576212:  4883ec20                 sub        rsp, 0x20
0x0000000180576216:  488bd9                   mov        rbx, rcx
0x0000000180576219:  33c9                     xor        ecx, ecx
0x000000018057621b:  e8c0d1d901               call       0x1823133e0    ; -> 0x1823133e0 (rva=0x23133e0) UnityEngine.Time::get_unscaledTime
0x0000000180576220:  f30f118300010000         movss      dword ptr [rbx + 0x100], xmm0
0x0000000180576228:  4883c420                 add        rsp, 0x20
0x000000018057622c:  5b                       pop        rbx
0x000000018057622d:  c3                       ret
