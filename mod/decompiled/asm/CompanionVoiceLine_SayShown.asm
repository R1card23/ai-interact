; CompanionVoiceLine::SayShown
; RVA=0x40f130 VA=0x18040f130 file_offset=0x40db30
; binary=H:\F261216R3-verify\GameAssembly.dll sha256=dbd1511b8d0347fb07a4d0b7deec5af3935e59636c451a52fa46b96573a686d3
; linear disassembly from RVA; primary run stops at first ret/int3; out-of-line
; early-return blocks (direct jump targets past that ret) follow as separate runs; static only
; primary_instructions=188 extra_blocks=2 stop_reason=ret last_va=0x18040f45a

0x000000018040f130:  48896c2418               mov        qword ptr [rsp + 0x18], rbp
0x000000018040f135:  4889742420               mov        qword ptr [rsp + 0x20], rsi
0x000000018040f13a:  4156                     push       r14
0x000000018040f13c:  4883ec40                 sub        rsp, 0x40
0x000000018040f140:  803d8bf0c50200           cmp        byte ptr [rip + 0x2c5f08b], 0    ; rip -> VA 0x18306e1d2 rva=0x306e1d2 off=0x306bdd2 sec=.data
0x000000018040f147:  458bf0                   mov        r14d, r8d
0x000000018040f14a:  0f29742430               movaps     xmmword ptr [rsp + 0x30], xmm6
0x000000018040f14f:  488bea                   mov        rbp, rdx
0x000000018040f152:  0f28f3                   movaps     xmm6, xmm3
0x000000018040f155:  488bf1                   mov        rsi, rcx
0x000000018040f158:  752b                     jne        0x18040f185    ; jump target 0x18040f185 (rva=0x40f185)
0x000000018040f15a:  488d0d6f62a202           lea        rcx, [rip + 0x2a2626f]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f161:  e83acce3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f166:  488d0d6b58a102           lea        rcx, [rip + 0x2a1586b]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f16d:  e82ecce3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f172:  488d0dd7d7a202           lea        rcx, [rip + 0x2a2d7d7]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x000000018040f179:  e822cce3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f17e:  c6054df0c50201           mov        byte ptr [rip + 0x2c5f04d], 1    ; rip -> VA 0x18306e1d2 rva=0x306e1d2 off=0x306bdd2 sec=.data
0x000000018040f185:  33d2                     xor        edx, edx
0x000000018040f187:  488bcd                   mov        rcx, rbp
0x000000018040f18a:  e8e171cb00               call       0x1810c6370    ; -> 0x1810c6370 (rva=0x10c6370) System.String::IsNullOrWhiteSpace
0x000000018040f18f:  84c0                     test       al, al
0x000000018040f191:  0f85c4020000             jne        0x18040f45b    ; jump target 0x18040f45b (rva=0x40f45b)
0x000000018040f197:  48895c2450               mov        qword ptr [rsp + 0x50], rbx
0x000000018040f19c:  48897c2458               mov        qword ptr [rsp + 0x58], rdi
0x000000018040f1a1:  488b0d3058a102           mov        rcx, qword ptr [rip + 0x2a15830]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f1a8:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f1af:  7505                     jne        0x18040f1b6    ; jump target 0x18040f1b6 (rva=0x40f1b6)
0x000000018040f1b1:  e85acfe3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f1b6:  488b7c2478               mov        rdi, qword ptr [rsp + 0x78]
0x000000018040f1bb:  4533c0                   xor        r8d, r8d
0x000000018040f1be:  488bcf                   mov        rcx, rdi
0x000000018040f1c1:  33d2                     xor        edx, edx
0x000000018040f1c3:  e8f8b8ef01               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x000000018040f1c8:  84c0                     test       al, al
0x000000018040f1ca:  0f851e010000             jne        0x18040f2ee    ; jump target 0x18040f2ee (rva=0x40f2ee)
0x000000018040f1d0:  488b0df961a202           mov        rcx, qword ptr [rip + 0x2a261f9]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f1d7:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f1de:  7505                     jne        0x18040f1e5    ; jump target 0x18040f1e5 (rva=0x40f1e5)
0x000000018040f1e0:  e82bcfe3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f1e5:  803de9efc50200           cmp        byte ptr [rip + 0x2c5efe9], 0    ; rip -> VA 0x18306e1d5 rva=0x306e1d5 off=0x306bdd5 sec=.data
0x000000018040f1ec:  752b                     jne        0x18040f219    ; jump target 0x18040f219 (rva=0x40f219)
0x000000018040f1ee:  488d0ddb61a202           lea        rcx, [rip + 0x2a261db]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f1f5:  e8a6cbe3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f1fa:  488d0d6fcfa102           lea        rcx, [rip + 0x2a1cf6f]    ; rip -> VA 0x182e2c170 rva=0x2e2c170 off=0x2e29d70 sec=.data qword=0x00000000c0015443
0x000000018040f201:  e89acbe3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f206:  488d0dcb57a102           lea        rcx, [rip + 0x2a157cb]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f20d:  e88ecbe3ff               call       0x18024bda0    ; -> 0x18024bda0 (rva=0x24bda0)
0x000000018040f212:  c605bcefc50201           mov        byte ptr [rip + 0x2c5efbc], 1    ; rip -> VA 0x18306e1d5 rva=0x306e1d5 off=0x306bdd5 sec=.data
0x000000018040f219:  488b0db061a202           mov        rcx, qword ptr [rip + 0x2a261b0]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f220:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f227:  7505                     jne        0x18040f22e    ; jump target 0x18040f22e (rva=0x40f22e)
0x000000018040f229:  e8e2cee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f22e:  488b059b61a202           mov        rax, qword ptr [rip + 0x2a2619b]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f235:  488b88b8000000           mov        rcx, qword ptr [rax + 0xb8]
0x000000018040f23c:  488b19                   mov        rbx, qword ptr [rcx]
0x000000018040f23f:  488b0d9257a102           mov        rcx, qword ptr [rip + 0x2a15792]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f246:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f24d:  7505                     jne        0x18040f254    ; jump target 0x18040f254 (rva=0x40f254)
0x000000018040f24f:  e8bccee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f254:  4533c0                   xor        r8d, r8d
0x000000018040f257:  33d2                     xor        edx, edx
0x000000018040f259:  488bcb                   mov        rcx, rbx
0x000000018040f25c:  e8cfb6ef01               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x000000018040f261:  84c0                     test       al, al
0x000000018040f263:  7460                     je         0x18040f2c5    ; jump target 0x18040f2c5 (rva=0x40f2c5)
0x000000018040f265:  488b0d6c57a102           mov        rcx, qword ptr [rip + 0x2a1576c]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f26c:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f273:  7505                     jne        0x18040f27a    ; jump target 0x18040f27a (rva=0x40f27a)
0x000000018040f275:  e896cee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f27a:  488b0defcea102           mov        rcx, qword ptr [rip + 0x2a1ceef]    ; rip -> VA 0x182e2c170 rva=0x2e2c170 off=0x2e29d70 sec=.data qword=0x00000000c0015443
0x000000018040f281:  e8ea799500               call       0x180d66c70    ; -> 0x180d66c70 (rva=0xd66c70)
0x000000018040f286:  488b0d4361a202           mov        rcx, qword ptr [rip + 0x2a26143]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f28d:  488bd8                   mov        rbx, rax
0x000000018040f290:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f297:  750c                     jne        0x18040f2a5    ; jump target 0x18040f2a5 (rva=0x40f2a5)
0x000000018040f299:  e872cee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f29e:  488b0d2b61a202           mov        rcx, qword ptr [rip + 0x2a2612b]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f2a5:  488b89b8000000           mov        rcx, qword ptr [rcx + 0xb8]
0x000000018040f2ac:  488bd3                   mov        rdx, rbx
0x000000018040f2af:  488919                   mov        qword ptr [rcx], rbx
0x000000018040f2b2:  488b0d1761a202           mov        rcx, qword ptr [rip + 0x2a26117]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f2b9:  488b89b8000000           mov        rcx, qword ptr [rcx + 0xb8]
0x000000018040f2c0:  e80bbee3ff               call       0x18024b0d0    ; -> 0x18024b0d0 (rva=0x24b0d0)
0x000000018040f2c5:  488b050461a202           mov        rax, qword ptr [rip + 0x2a26104]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f2cc:  83b8e400000000           cmp        dword ptr [rax + 0xe4], 0
0x000000018040f2d3:  750f                     jne        0x18040f2e4    ; jump target 0x18040f2e4 (rva=0x40f2e4)
0x000000018040f2d5:  488bc8                   mov        rcx, rax
0x000000018040f2d8:  e833cee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f2dd:  488b05ec60a202           mov        rax, qword ptr [rip + 0x2a260ec]    ; rip -> VA 0x182e353d0 rva=0x2e353d0 off=0x2e32fd0 sec=.data qword=0x000000002000bae1
0x000000018040f2e4:  488b80b8000000           mov        rax, qword ptr [rax + 0xb8]
0x000000018040f2eb:  488b38                   mov        rdi, qword ptr [rax]
0x000000018040f2ee:  488b0de356a102           mov        rcx, qword ptr [rip + 0x2a156e3]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f2f5:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f2fc:  7505                     jne        0x18040f303    ; jump target 0x18040f303 (rva=0x40f303)
0x000000018040f2fe:  e80dcee3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f303:  488b5c2470               mov        rbx, qword ptr [rsp + 0x70]
0x000000018040f308:  4533c0                   xor        r8d, r8d
0x000000018040f30b:  488bcb                   mov        rcx, rbx
0x000000018040f30e:  33d2                     xor        edx, edx
0x000000018040f310:  e8abb7ef01               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x000000018040f315:  84c0                     test       al, al
0x000000018040f317:  751f                     jne        0x18040f338    ; jump target 0x18040f338 (rva=0x40f338)
0x000000018040f319:  488b0d30d6a202           mov        rcx, qword ptr [rip + 0x2a2d630]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x000000018040f320:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f327:  7505                     jne        0x18040f32e    ; jump target 0x18040f32e (rva=0x40f32e)
0x000000018040f329:  e8e2cde3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f32e:  33c9                     xor        ecx, ecx
0x000000018040f330:  e80bd00200               call       0x18043c340    ; -> 0x18043c340 (rva=0x43c340) DesktopCompanionMvp.RecordedVoiceLibrary::ResolveAudio
0x000000018040f335:  488bd8                   mov        rbx, rax
0x000000018040f338:  488b0d11d6a202           mov        rcx, qword ptr [rip + 0x2a2d611]    ; rip -> VA 0x182e3c950 rva=0x2e3c950 off=0x2e3a550 sec=.data qword=0x00000000200103eb
0x000000018040f33f:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f346:  7505                     jne        0x18040f34d    ; jump target 0x18040f34d (rva=0x40f34d)
0x000000018040f348:  e8c3cde3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f34d:  488b942480000000         mov        rdx, qword ptr [rsp + 0x80]
0x000000018040f355:  4533c0                   xor        r8d, r8d
0x000000018040f358:  488bce                   mov        rcx, rsi
0x000000018040f35b:  e800d10200               call       0x18043c460    ; -> 0x18043c460 (rva=0x43c460) DesktopCompanionMvp.RecordedVoiceLibrary::Resolve
0x000000018040f360:  488b0d7156a102           mov        rcx, qword ptr [rip + 0x2a15671]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f367:  488bf0                   mov        rsi, rax
0x000000018040f36a:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f371:  7505                     jne        0x18040f378    ; jump target 0x18040f378 (rva=0x40f378)
0x000000018040f373:  e898cde3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f378:  4533c0                   xor        r8d, r8d
0x000000018040f37b:  33d2                     xor        edx, edx
0x000000018040f37d:  488bcb                   mov        rcx, rbx
0x000000018040f380:  e8abb5ef01               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x000000018040f385:  84c0                     test       al, al
0x000000018040f387:  7565                     jne        0x18040f3ee    ; jump target 0x18040f3ee (rva=0x40f3ee)
0x000000018040f389:  488b0d4856a102           mov        rcx, qword ptr [rip + 0x2a15648]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f390:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f397:  7505                     jne        0x18040f39e    ; jump target 0x18040f39e (rva=0x40f39e)
0x000000018040f399:  e872cde3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f39e:  4533c0                   xor        r8d, r8d
0x000000018040f3a1:  33d2                     xor        edx, edx
0x000000018040f3a3:  488bce                   mov        rcx, rsi
0x000000018040f3a6:  e885b5ef01               call       0x18230a930    ; -> 0x18230a930 (rva=0x230a930) UnityEngine.Object::op_Equality
0x000000018040f3ab:  4885db                   test       rbx, rbx
0x000000018040f3ae:  0f84ae000000             je         0x18040f462    ; jump target 0x18040f462 (rva=0x40f462)
0x000000018040f3b4:  488bcb                   mov        rcx, rbx
0x000000018040f3b7:  84c0                     test       al, al
0x000000018040f3b9:  751b                     jne        0x18040f3d6    ; jump target 0x18040f3d6 (rva=0x40f3d6)
0x000000018040f3bb:  0f28de                   movaps     xmm3, xmm6
0x000000018040f3be:  48c744242000000000       mov        qword ptr [rsp + 0x20], 0
0x000000018040f3c7:  458bc6                   mov        r8d, r14d
0x000000018040f3ca:  488bd6                   mov        rdx, rsi
0x000000018040f3cd:  e88ee91a00               call       0x1805bdd60    ; -> 0x1805bdd60 (rva=0x5bdd60) DesktopCompanionMvp.CharacterReactionAudioController::RequestVoice
0x000000018040f3d2:  8bd8                     mov        ebx, eax
0x000000018040f3d4:  eb1d                     jmp        0x18040f3f3    ; jump target 0x18040f3f3 (rva=0x40f3f3)
0x000000018040f3d6:  4533c0                   xor        r8d, r8d
0x000000018040f3d9:  418bd6                   mov        edx, r14d
0x000000018040f3dc:  e89fd91a00               call       0x1805bcd80    ; -> 0x1805bcd80 (rva=0x5bcd80) DesktopCompanionMvp.CharacterReactionAudioController::PeekVoice
0x000000018040f3e1:  33d2                     xor        edx, edx
0x000000018040f3e3:  8bc8                     mov        ecx, eax
0x000000018040f3e5:  e8c6060300               call       0x18043fab0    ; -> 0x18043fab0 (rva=0x43fab0) DesktopCompanionMvp.VoiceArbiter::ToResult
0x000000018040f3ea:  8bd8                     mov        ebx, eax
0x000000018040f3ec:  eb05                     jmp        0x18040f3f3    ; jump target 0x18040f3f3 (rva=0x40f3f3)
0x000000018040f3ee:  bb03000000               mov        ebx, 3
0x000000018040f3f3:  33d2                     xor        edx, edx
0x000000018040f3f5:  8bcb                     mov        ecx, ebx
0x000000018040f3f7:  e8a4060300               call       0x18043faa0    ; -> 0x18043faa0 (rva=0x43faa0) DesktopCompanionMvp.VoiceArbiter::ShowsBubble
0x000000018040f3fc:  84c0                     test       al, al
0x000000018040f3fe:  7439                     je         0x18040f439    ; jump target 0x18040f439 (rva=0x40f439)
0x000000018040f400:  488b0dd155a102           mov        rcx, qword ptr [rip + 0x2a155d1]    ; rip -> VA 0x182e249d8 rva=0x2e249d8 off=0x2e225d8 sec=.data qword=0x000000002000f881
0x000000018040f407:  83b9e400000000           cmp        dword ptr [rcx + 0xe4], 0
0x000000018040f40e:  7505                     jne        0x18040f415    ; jump target 0x18040f415 (rva=0x40f415)
0x000000018040f410:  e8fbcce3ff               call       0x18024c110    ; -> 0x18024c110 (rva=0x24c110)
0x000000018040f415:  4533c0                   xor        r8d, r8d
0x000000018040f418:  33d2                     xor        edx, edx
0x000000018040f41a:  488bcf                   mov        rcx, rdi
0x000000018040f41d:  e89eb6ef01               call       0x18230aac0    ; -> 0x18230aac0 (rva=0x230aac0) UnityEngine.Object::op_Inequality
0x000000018040f422:  84c0                     test       al, al
0x000000018040f424:  7413                     je         0x18040f439    ; jump target 0x18040f439 (rva=0x40f439)
0x000000018040f426:  4885ff                   test       rdi, rdi
0x000000018040f429:  7437                     je         0x18040f462    ; jump target 0x18040f462 (rva=0x40f462)
0x000000018040f42b:  4533c0                   xor        r8d, r8d
0x000000018040f42e:  488bd5                   mov        rdx, rbp
0x000000018040f431:  488bcf                   mov        rcx, rdi
0x000000018040f434:  e877497400               call       0x180b53db0    ; -> 0x180b53db0 (rva=0xb53db0) DesktopCompanionMvp.DesktopCompanionPresentationController::ShowDialogue
0x000000018040f439:  488b7c2458               mov        rdi, qword ptr [rsp + 0x58]
0x000000018040f43e:  8bc3                     mov        eax, ebx
0x000000018040f440:  488b5c2450               mov        rbx, qword ptr [rsp + 0x50]
0x000000018040f445:  488b6c2460               mov        rbp, qword ptr [rsp + 0x60]
0x000000018040f44a:  488b742468               mov        rsi, qword ptr [rsp + 0x68]
0x000000018040f44f:  0f28742430               movaps     xmm6, xmmword ptr [rsp + 0x30]
0x000000018040f454:  4883c440                 add        rsp, 0x40
0x000000018040f458:  415e                     pop        r14
0x000000018040f45a:  c3                       ret

; --- out-of-line block at VA 0x000000018040f45b (rva=0x40f45b), independent linear run, stop=int3 ---
0x000000018040f45b:  b802000000               mov        eax, 2
0x000000018040f460:  ebe3                     jmp        0x18040f445    ; jump target 0x18040f445 (rva=0x40f445)
0x000000018040f462:  e819cce3ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x000000018040f467:  cc                       int3

; --- out-of-line block at VA 0x000000018040f462 (rva=0x40f462), independent linear run, stop=int3 ---
0x000000018040f462:  e819cce3ff               call       0x18024c080    ; -> 0x18024c080 (rva=0x24c080)
0x000000018040f467:  cc                       int3
