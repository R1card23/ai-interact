; CharacterExpressionController::SetPriorityExpression(string, string)
; RVA=0x575f50 VA=0x180575f50 file_offset=0x574950
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=9 extra_blocks=0 stop_reason=ret last_va=0x180575f82

0x0000000180575f50:  4883ec48                 sub        rsp, 0x48
0x0000000180575f54:  f30f1005bccc1802         movss      xmm0, dword ptr [rip + 0x218ccbc]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x0000000180575f5c:  f30f101d44cd1802         movss      xmm3, dword ptr [rip + 0x218cd44]    ; rip -> VA 0x182702ca8 rva=0x2702ca8 off=0x2700ea8 sec=.rdata qword=0xc0000000bf800000
0x0000000180575f64:  48c744243000000000       mov        qword ptr [rsp + 0x30], 0
0x0000000180575f6d:  f30f11442428             movss      dword ptr [rsp + 0x28], xmm0
0x0000000180575f73:  f30f115c2420             movss      dword ptr [rsp + 0x20], xmm3
0x0000000180575f79:  e812000000               call       0x180575f90    ; -> 0x180575f90 (rva=0x575f90) DesktopCompanionMvp.CharacterExpressionController::SetPriorityExpression
0x0000000180575f7e:  4883c448                 add        rsp, 0x48
0x0000000180575f82:  c3                       ret
