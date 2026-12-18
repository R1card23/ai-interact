; CharacterReactionAudioController::RequestVoice(AudioClip, VoiceCategory, float)
; RVA=0x5bdd60 VA=0x1805bdd60 file_offset=0x5bc760
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=44 extra_blocks=0 stop_reason=ret last_va=0x1805bde42

0x00000001805bdd60:  488bc4                   mov        rax, rsp
0x00000001805bdd63:  53                       push       rbx
0x00000001805bdd64:  4881ec00010000           sub        rsp, 0x100
0x00000001805bdd6b:  0f57c0                   xorps      xmm0, xmm0
0x00000001805bdd6e:  0f57c9                   xorps      xmm1, xmm1
0x00000001805bdd71:  0f1140b8                 movups     xmmword ptr [rax - 0x48], xmm0
0x00000001805bdd75:  488bd9                   mov        rbx, rcx
0x00000001805bdd78:  488d8c2480000000         lea        rcx, [rsp + 0x80]
0x00000001805bdd80:  0f1140c8                 movups     xmmword ptr [rax - 0x38], xmm0
0x00000001805bdd84:  0f1140d8                 movups     xmmword ptr [rax - 0x28], xmm0
0x00000001805bdd88:  0f1140e8                 movups     xmmword ptr [rax - 0x18], xmm0
0x00000001805bdd8c:  0f118878ffffff           movups     xmmword ptr [rax - 0x88], xmm1
0x00000001805bdd93:  0f114888                 movups     xmmword ptr [rax - 0x78], xmm1
0x00000001805bdd97:  0f114898                 movups     xmmword ptr [rax - 0x68], xmm1
0x00000001805bdd9b:  0f1148a8                 movups     xmmword ptr [rax - 0x58], xmm1
0x00000001805bdd9f:  33c0                     xor        eax, eax
0x00000001805bdda1:  4889442470               mov        qword ptr [rsp + 0x70], rax
0x00000001805bdda6:  88442468                 mov        byte ptr [rsp + 0x68], al
0x00000001805bddaa:  4889442460               mov        qword ptr [rsp + 0x60], rax
0x00000001805bddaf:  4889442458               mov        qword ptr [rsp + 0x58], rax
0x00000001805bddb4:  f30f11442450             movss      dword ptr [rsp + 0x50], xmm0
0x00000001805bddba:  f30f11442448             movss      dword ptr [rsp + 0x48], xmm0
0x00000001805bddc0:  f30f11442440             movss      dword ptr [rsp + 0x40], xmm0
0x00000001805bddc6:  f30f10054a4e1402         movss      xmm0, dword ptr [rip + 0x2144e4a]    ; rip -> VA 0x182702c18 rva=0x2702c18 off=0x2700e18 sec=.rdata qword=0x400000003f800000
0x00000001805bddce:  f30f11442438             movss      dword ptr [rsp + 0x38], xmm0
0x00000001805bddd4:  c644243001               mov        byte ptr [rsp + 0x30], 1
0x00000001805bddd9:  c644242801               mov        byte ptr [rsp + 0x28], 1
0x00000001805bddde:  89442420                 mov        dword ptr [rsp + 0x20], eax
0x00000001805bdde2:  e8f91de8ff               call       0x18043fbe0    ; -> 0x18043fbe0 (rva=0x43fbe0) DesktopCompanionMvp.VoiceRequest::.ctor
0x00000001805bdde7:  0f28842480000000         movaps     xmm0, xmmword ptr [rsp + 0x80]
0x00000001805bddef:  488d9424c0000000         lea        rdx, [rsp + 0xc0]
0x00000001805bddf7:  0f288c2490000000         movaps     xmm1, xmmword ptr [rsp + 0x90]
0x00000001805bddff:  4533c0                   xor        r8d, r8d
0x00000001805bde02:  0f298424c0000000         movaps     xmmword ptr [rsp + 0xc0], xmm0
0x00000001805bde0a:  488bcb                   mov        rcx, rbx
0x00000001805bde0d:  0f288424a0000000         movaps     xmm0, xmmword ptr [rsp + 0xa0]
0x00000001805bde15:  0f298c24d0000000         movaps     xmmword ptr [rsp + 0xd0], xmm1
0x00000001805bde1d:  0f288c24b0000000         movaps     xmm1, xmmword ptr [rsp + 0xb0]
0x00000001805bde25:  0f298424e0000000         movaps     xmmword ptr [rsp + 0xe0], xmm0
0x00000001805bde2d:  0f298c24f0000000         movaps     xmmword ptr [rsp + 0xf0], xmm1
0x00000001805bde35:  e8a6fdffff               call       0x1805bdbe0    ; -> 0x1805bdbe0 (rva=0x5bdbe0) DesktopCompanionMvp.CharacterReactionAudioController::RequestVoice
0x00000001805bde3a:  4881c400010000           add        rsp, 0x100
0x00000001805bde41:  5b                       pop        rbx
0x00000001805bde42:  c3                       ret
