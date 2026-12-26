.text
.global __blood_export_enter
__blood_export_enter:
    ret
.global __blood_export_leave
__blood_export_leave:
    ret
.global __blood_arena_foreign_exit
__blood_arena_foreign_exit:
    ret
.global __blood_arena_restore
__blood_arena_restore:
    ret
.global memcpy
memcpy:
    mov %rdi, %rax
    test %rdx, %rdx
    jz 2f
    xor %rcx, %rcx
1:
    mov (%rsi,%rcx), %r8b
    mov %r8b, (%rdi,%rcx)
    inc %rcx
    cmp %rdx, %rcx
    jb 1b
2:
    ret
.global memset
memset:
    mov %rdi, %rax
    test %rdx, %rdx
    jz 4f
    xor %rcx, %rcx
3:
    mov %sil, (%rdi,%rcx)
    inc %rcx
    cmp %rdx, %rcx
    jb 3b
4:
    ret
.global __blood_trap_assertion_failed
.global __blood_trap_bounds_check
.global __blood_trap_bounds
.global __blood_trap_integer_overflow
.global __blood_trap_arena_out_of_memory
.global __blood_trap_division_by_zero
.global __blood_trap_overflow_among
trap_common:
    lea trap_msg(%rip), %rsi
5:
    mov (%rsi), %al
    test %al, %al
    jz 7f
    mov %al, %ah
6:
    mov $0x3FD, %dx
    in %dx, %al
    test $0x20, %al
    jz 6b
    mov $0x3F8, %dx
    mov %ah, %al
    out %al, %dx
    inc %rsi
    jmp 5b
7:
    hlt
    jmp 7b
__blood_trap_assertion_failed:
    jmp trap_common
__blood_trap_bounds_check:
    jmp trap_common
__blood_trap_bounds:
    jmp trap_common
__blood_trap_integer_overflow:
    jmp trap_common
__blood_trap_arena_out_of_memory:
    jmp trap_common
__blood_trap_division_by_zero:
    jmp trap_common
__blood_trap_overflow_among:
    jmp trap_common
.global blood$std.rt.str_clone_val$8548db5de700d38fb14206914ccef549
blood$std.rt.str_clone_val$8548db5de700d38fb14206914ccef549:
    xor %eax, %eax
    ret
.global blood$std.rt.str_free_val$a33ad74bf3df0b1d99e95b1e8d6d1070
blood$std.rt.str_free_val$a33ad74bf3df0b1d99e95b1e8d6d1070:
    xor %eax, %eax
    ret
.section .rodata
trap_msg:
.asciz "Blood trap"
.section .blood_blame, "a"
.global .fn_011c9c50dcab23e3a82c1c641150e395
.fn_011c9c50dcab23e3a82c1c641150e395:
.byte 0
.global .fn_0228286c999cf06dc372a24bcf53abb1
.fn_0228286c999cf06dc372a24bcf53abb1:
.byte 0
.global .fn_02378f96eb4c2734d3d2d19e3b31fd60
.fn_02378f96eb4c2734d3d2d19e3b31fd60:
.byte 0
.global .fn_030f4de0393461589e2bff0b936aeb51
.fn_030f4de0393461589e2bff0b936aeb51:
.byte 0
.global .fn_05bbd263f27f42b305dfce454c6eadb9
.fn_05bbd263f27f42b305dfce454c6eadb9:
.byte 0
.global .fn_0a005c23e3aa85bae16c99d34b63be5d
.fn_0a005c23e3aa85bae16c99d34b63be5d:
.byte 0
.global .fn_0b857bad6dd7e5a5ad9f9b4e5d3df534
.fn_0b857bad6dd7e5a5ad9f9b4e5d3df534:
.byte 0
.global .fn_0d2f5100beb2982c5a52416ff7f6f4db
.fn_0d2f5100beb2982c5a52416ff7f6f4db:
.byte 0
.global .fn_0e6fcaf5544dadb2f099b10b2bea840c
.fn_0e6fcaf5544dadb2f099b10b2bea840c:
.byte 0
.global .fn_0f97990a7f6efacda2c09b48f40d7601
.fn_0f97990a7f6efacda2c09b48f40d7601:
.byte 0
.global .fn_1241eb218d3de469503bc455186207fc
.fn_1241eb218d3de469503bc455186207fc:
.byte 0
.global .fn_139077473aa86cf61142fa8ffa363546
.fn_139077473aa86cf61142fa8ffa363546:
.byte 0
.global .fn_1bf6bf5ecf5a7525da1a94ef86ce5969
.fn_1bf6bf5ecf5a7525da1a94ef86ce5969:
.byte 0
.global .fn_1d4b7b0b2f4da49dd0a74bcce34f7821
.fn_1d4b7b0b2f4da49dd0a74bcce34f7821:
.byte 0
.global .fn_1f04fb97887c75012454fd50e0e60631
.fn_1f04fb97887c75012454fd50e0e60631:
.byte 0
.global .fn_2150d6db0aaa1af09ffd055d599ac603
.fn_2150d6db0aaa1af09ffd055d599ac603:
.byte 0
.global .fn_2540d1b4695e7abe9c96ff7a0d84f222
.fn_2540d1b4695e7abe9c96ff7a0d84f222:
.byte 0
.global .fn_27e85b9c9254a4f394ec16612ef16e45
.fn_27e85b9c9254a4f394ec16612ef16e45:
.byte 0
.global .fn_27f0988f207e7f1834d7079443f82225
.fn_27f0988f207e7f1834d7079443f82225:
.byte 0
.global .fn_284958fe7b67ac0c7a88f0c18b1af287
.fn_284958fe7b67ac0c7a88f0c18b1af287:
.byte 0
.global .fn_28c9338d5e425811345961efb0bc8717
.fn_28c9338d5e425811345961efb0bc8717:
.byte 0
.global .fn_2a21e877915787b1fb6a019b92221539
.fn_2a21e877915787b1fb6a019b92221539:
.byte 0
.global .fn_2a2fad8d7fb10c044ae3ef9bf138163d
.fn_2a2fad8d7fb10c044ae3ef9bf138163d:
.byte 0
.global .fn_2b9a08912d4e4814208c5ecbd56234a2
.fn_2b9a08912d4e4814208c5ecbd56234a2:
.byte 0
.global .fn_2d5787904be276618c000614e7ecde89
.fn_2d5787904be276618c000614e7ecde89:
.byte 0
.global .fn_2f3fd62f6a0a89d27b6ac374a8b4ec87
.fn_2f3fd62f6a0a89d27b6ac374a8b4ec87:
.byte 0
.global .fn_30e7d70cca55cb4c7a009e0d957361b1
.fn_30e7d70cca55cb4c7a009e0d957361b1:
.byte 0
.global .fn_32d6dd5813b777c2754e57c217d47255
.fn_32d6dd5813b777c2754e57c217d47255:
.byte 0
.global .fn_3700c61780e54bea4c9b3efe6a58788b
.fn_3700c61780e54bea4c9b3efe6a58788b:
.byte 0
.global .fn_37a50e365d62108a1f91597f88cedc49
.fn_37a50e365d62108a1f91597f88cedc49:
.byte 0
.global .fn_38370f011071538980e8b1ef84033fb5
.fn_38370f011071538980e8b1ef84033fb5:
.byte 0
.global .fn_39ac1386f4b2e177b7919792ba930b02
.fn_39ac1386f4b2e177b7919792ba930b02:
.byte 0
.global .fn_3c020a43f9631895327e5ae83a00aeab
.fn_3c020a43f9631895327e5ae83a00aeab:
.byte 0
.global .fn_3eb36542600dd3c8fbc3fbf352c43ae5
.fn_3eb36542600dd3c8fbc3fbf352c43ae5:
.byte 0
.global .fn_3f012b3e1c078a9fe72c3d9e968fc730
.fn_3f012b3e1c078a9fe72c3d9e968fc730:
.byte 0
.global .fn_4226bd374922454596f044332b9cf06a
.fn_4226bd374922454596f044332b9cf06a:
.byte 0
.global .fn_426aa4ff6c13dcec0e2366cad3edc401
.fn_426aa4ff6c13dcec0e2366cad3edc401:
.byte 0
.global .fn_434f2fb9556c96673bb0ebfdab1de094
.fn_434f2fb9556c96673bb0ebfdab1de094:
.byte 0
.global .fn_4531d39bfe9fdf0740ea203843b081ea
.fn_4531d39bfe9fdf0740ea203843b081ea:
.byte 0
.global .fn_49a9f6134a0236b44bf22cf98cd57c3b
.fn_49a9f6134a0236b44bf22cf98cd57c3b:
.byte 0
.global .fn_4b5dd5d88bd82c959fc4270dba669472
.fn_4b5dd5d88bd82c959fc4270dba669472:
.byte 0
.global .fn_4c0ab0cf3c3af2bfebfc0aad79ab45e4
.fn_4c0ab0cf3c3af2bfebfc0aad79ab45e4:
.byte 0
.global .fn_5005c6e6706b1845493bcf43a4630c01
.fn_5005c6e6706b1845493bcf43a4630c01:
.byte 0
.global .fn_52f49419cca174a0512f5eeaca838985
.fn_52f49419cca174a0512f5eeaca838985:
.byte 0
.global .fn_530ced10d2128a4ea08afbb1c543cdee
.fn_530ced10d2128a4ea08afbb1c543cdee:
.byte 0
.global .fn_53d77347d8fd330d7f52eeb53d82451c
.fn_53d77347d8fd330d7f52eeb53d82451c:
.byte 0
.global .fn_56666b49ed671b60d4f5fc409da54313
.fn_56666b49ed671b60d4f5fc409da54313:
.byte 0
.global .fn_571fb1a899d197e5cdf2726e2185580c
.fn_571fb1a899d197e5cdf2726e2185580c:
.byte 0
.global .fn_58f74e55d13a5f65dedfbf059f93e7c3
.fn_58f74e55d13a5f65dedfbf059f93e7c3:
.byte 0
.global .fn_58fa555c48a256588a6fcc7da058a104
.fn_58fa555c48a256588a6fcc7da058a104:
.byte 0
.global .fn_5a082bf9112990813a5546571cc00c78
.fn_5a082bf9112990813a5546571cc00c78:
.byte 0
.global .fn_5b7c5c95ccf7a0a64dcf339b72088072
.fn_5b7c5c95ccf7a0a64dcf339b72088072:
.byte 0
.global .fn_5bd6e736e26e732ebec1ff7ca592eab2
.fn_5bd6e736e26e732ebec1ff7ca592eab2:
.byte 0
.global .fn_5fadd360fe7ec75db7c0536eefddd3db
.fn_5fadd360fe7ec75db7c0536eefddd3db:
.byte 0
.global .fn_617a384e0468746faa3462128b4894da
.fn_617a384e0468746faa3462128b4894da:
.byte 0
.global .fn_621a36e98db9a6c62ca8fc793038316f
.fn_621a36e98db9a6c62ca8fc793038316f:
.byte 0
.global .fn_63a128d96f9fd25ddf12a3c96b5c94eb
.fn_63a128d96f9fd25ddf12a3c96b5c94eb:
.byte 0
.global .fn_640f96531a33ad39d8ab301086b59333
.fn_640f96531a33ad39d8ab301086b59333:
.byte 0
.global .fn_64d854f9ac2082b01de42bb74f8a440f
.fn_64d854f9ac2082b01de42bb74f8a440f:
.byte 0
.global .fn_6588226600e59d25b732fd5f6f708acf
.fn_6588226600e59d25b732fd5f6f708acf:
.byte 0
.global .fn_6649e008f00b5ba0ec027e3ed1e06464
.fn_6649e008f00b5ba0ec027e3ed1e06464:
.byte 0
.global .fn_6897e310dbd756015eaf5a685287a6a7
.fn_6897e310dbd756015eaf5a685287a6a7:
.byte 0
.global .fn_6a6ded55ba4f0f3d80a7a273ee3c6284
.fn_6a6ded55ba4f0f3d80a7a273ee3c6284:
.byte 0
.global .fn_6fcbf5289e8769ee59b9087f9f09327f
.fn_6fcbf5289e8769ee59b9087f9f09327f:
.byte 0
.global .fn_7742d2d18d2814e0d0539b608bbdbb2f
.fn_7742d2d18d2814e0d0539b608bbdbb2f:
.byte 0
.global .fn_774dfeb2c3433780c05319aa5bae9a35
.fn_774dfeb2c3433780c05319aa5bae9a35:
.byte 0
.global .fn_779b8542d2448e9268ba98778df82071
.fn_779b8542d2448e9268ba98778df82071:
.byte 0
.global .fn_77c692980272c314bbd98cee485fe10d
.fn_77c692980272c314bbd98cee485fe10d:
.byte 0
.global .fn_77cd3f4da4dab10d0c4bdab78d411316
.fn_77cd3f4da4dab10d0c4bdab78d411316:
.byte 0
.global .fn_7a2dc9ced13c5ff706b0ac5c52b9ef6f
.fn_7a2dc9ced13c5ff706b0ac5c52b9ef6f:
.byte 0
.global .fn_7c30babadf12eb7c13419858e67f6761
.fn_7c30babadf12eb7c13419858e67f6761:
.byte 0
.global .fn_7d871d03c5842bef888710f6f3b8621b
.fn_7d871d03c5842bef888710f6f3b8621b:
.byte 0
.global .fn_80c598efa2288e91fb41191ec00c8a8c
.fn_80c598efa2288e91fb41191ec00c8a8c:
.byte 0
.global .fn_833433acc4a99cd985bbae606cad34a7
.fn_833433acc4a99cd985bbae606cad34a7:
.byte 0
.global .fn_83c3795ce40eab77861298f0fdcd5570
.fn_83c3795ce40eab77861298f0fdcd5570:
.byte 0
.global .fn_86c0523e972475c06ded5c2db7922255
.fn_86c0523e972475c06ded5c2db7922255:
.byte 0
.global .fn_86e5053f8ec1e676b05923a917c18586
.fn_86e5053f8ec1e676b05923a917c18586:
.byte 0
.global .fn_895854c55e07d3515765dbd1fa0b5ac7
.fn_895854c55e07d3515765dbd1fa0b5ac7:
.byte 0
.global .fn_8ae26c5db8b43b6b13cfb023159eafd6
.fn_8ae26c5db8b43b6b13cfb023159eafd6:
.byte 0
.global .fn_91f5859310d1d89f069b293e82c67f14
.fn_91f5859310d1d89f069b293e82c67f14:
.byte 0
.global .fn_9202f366165ddd2950efeda6ca605b82
.fn_9202f366165ddd2950efeda6ca605b82:
.byte 0
.global .fn_928812b24c7433adf63af1ddf358a87a
.fn_928812b24c7433adf63af1ddf358a87a:
.byte 0
.global .fn_96fc4de541d4676d6c80df06629494e3
.fn_96fc4de541d4676d6c80df06629494e3:
.byte 0
.global .fn_9735c8d92e6eaabb633bf939a99d3ec4
.fn_9735c8d92e6eaabb633bf939a99d3ec4:
.byte 0
.global .fn_9a1e7d6a4f2c8310fec0890f88ed36dc
.fn_9a1e7d6a4f2c8310fec0890f88ed36dc:
.byte 0
.global .fn_9a9afa2f24284493dfad1bbe7ea6282d
.fn_9a9afa2f24284493dfad1bbe7ea6282d:
.byte 0
.global .fn_9d59bb8dde0d2ce70c1c288c74072acb
.fn_9d59bb8dde0d2ce70c1c288c74072acb:
.byte 0
.global .fn_a1ae06b70a30643efb26b96f4b5e8d20
.fn_a1ae06b70a30643efb26b96f4b5e8d20:
.byte 0
.global .fn_a2ea1c643f60184d5bda81407074ff1e
.fn_a2ea1c643f60184d5bda81407074ff1e:
.byte 0
.global .fn_a3cc6349bfd9849412bed7f4fbb674fe
.fn_a3cc6349bfd9849412bed7f4fbb674fe:
.byte 0
.global .fn_aa7c397d235b61894c44392fc5a0c472
.fn_aa7c397d235b61894c44392fc5a0c472:
.byte 0
.global .fn_aac5d01a1a24dd81a9084b6c45393376
.fn_aac5d01a1a24dd81a9084b6c45393376:
.byte 0
.global .fn_abb5677b61ffdc4f634ffcb92d95487c
.fn_abb5677b61ffdc4f634ffcb92d95487c:
.byte 0
.global .fn_ac370585d2a544bbe84d28f8746e6b47
.fn_ac370585d2a544bbe84d28f8746e6b47:
.byte 0
.global .fn_ada08d3d56bbd37d442735fcc72024f2
.fn_ada08d3d56bbd37d442735fcc72024f2:
.byte 0
.global .fn_adefa5c52fc0bdfe079fbc3b5d534ea2
.fn_adefa5c52fc0bdfe079fbc3b5d534ea2:
.byte 0
.global .fn_ae8d52163d872e4b2fc1edfd0f27d849
.fn_ae8d52163d872e4b2fc1edfd0f27d849:
.byte 0
.global .fn_b27d9d32de82fb0f7bdaa52fe9e1b09c
.fn_b27d9d32de82fb0f7bdaa52fe9e1b09c:
.byte 0
.global .fn_b2e6888b1fb956177998b6a5cad347fe
.fn_b2e6888b1fb956177998b6a5cad347fe:
.byte 0
.global .fn_b37deff8974b4c6e38fdae2f248488b4
.fn_b37deff8974b4c6e38fdae2f248488b4:
.byte 0
.global .fn_b805847a474fea9c95f02af72bf42770
.fn_b805847a474fea9c95f02af72bf42770:
.byte 0
.global .fn_bbda94dd1472b37e22b54153d53a5eb7
.fn_bbda94dd1472b37e22b54153d53a5eb7:
.byte 0
.global .fn_bd04b9e5b05e61798c9d462ca60a4131
.fn_bd04b9e5b05e61798c9d462ca60a4131:
.byte 0
.global .fn_bdef37d535a796dc14a05eca156d3e06
.fn_bdef37d535a796dc14a05eca156d3e06:
.byte 0
.global .fn_c230c3d41080151100dbac5616daef29
.fn_c230c3d41080151100dbac5616daef29:
.byte 0
.global .fn_c5d63df89461b6893252ab5a0fbd7ff6
.fn_c5d63df89461b6893252ab5a0fbd7ff6:
.byte 0
.global .fn_c6127928facfedb840229799c4e3204b
.fn_c6127928facfedb840229799c4e3204b:
.byte 0
.global .fn_c6c5c7f1a232af9fec19b358c69bc520
.fn_c6c5c7f1a232af9fec19b358c69bc520:
.byte 0
.global .fn_c76cc321a9474465e6b2806b8a4d49f3
.fn_c76cc321a9474465e6b2806b8a4d49f3:
.byte 0
.global .fn_c9c3abab87057e9b02659742919d1861
.fn_c9c3abab87057e9b02659742919d1861:
.byte 0
.global .fn_ca3bf39c7b931be5fbccd2db75dedfeb
.fn_ca3bf39c7b931be5fbccd2db75dedfeb:
.byte 0
.global .fn_cff5d596959137e83845d82e53d53d24
.fn_cff5d596959137e83845d82e53d53d24:
.byte 0
.global .fn_d13ceed37fc8436d56ea90b5579067a1
.fn_d13ceed37fc8436d56ea90b5579067a1:
.byte 0
.global .fn_d2658cc84a0527f1a0d5506d83b484bb
.fn_d2658cc84a0527f1a0d5506d83b484bb:
.byte 0
.global .fn_d2fb7867607c5abe55964e39ccbe8b35
.fn_d2fb7867607c5abe55964e39ccbe8b35:
.byte 0
.global .fn_d4f732597b4a52e0e8eac02582a7f8c8
.fn_d4f732597b4a52e0e8eac02582a7f8c8:
.byte 0
.global .fn_d7475efc6232074415dd025aa520c6d3
.fn_d7475efc6232074415dd025aa520c6d3:
.byte 0
.global .fn_d8914b018468969456b2c239ca264a75
.fn_d8914b018468969456b2c239ca264a75:
.byte 0
.global .fn_e934482f8023107b3657f210f009acc7
.fn_e934482f8023107b3657f210f009acc7:
.byte 0
.global .fn_ef425bbcf066f16703eb9263d80b1d24
.fn_ef425bbcf066f16703eb9263d80b1d24:
.byte 0
.global .fn_f3bf258adc1b50a93b51845f1a97e824
.fn_f3bf258adc1b50a93b51845f1a97e824:
.byte 0
.global .fn_f43df1c06519cdb1ebd4df24d2123f71
.fn_f43df1c06519cdb1ebd4df24d2123f71:
.byte 0
.global .fn_f4d92c7acc9d2a0b58755c054bec320e
.fn_f4d92c7acc9d2a0b58755c054bec320e:
.byte 0
.global .fn_f63113c555e04e8e292a54e9ce6b4bc5
.fn_f63113c555e04e8e292a54e9ce6b4bc5:
.byte 0
.global .fn_fba8fbcba1c3780d9faddf2ee0b4bb46
.fn_fba8fbcba1c3780d9faddf2ee0b4bb46:
.byte 0
.global .fn_fbab627111d66efbb94dcf85b2eadfe1
.fn_fbab627111d66efbb94dcf85b2eadfe1:
.byte 0
.global .fn_fc1ab8be9daf6c884a814241de936515
.fn_fc1ab8be9daf6c884a814241de936515:
.byte 0
.global .fn_fc41c8fa5133363ad8a5d7e9cbdb0fae
.fn_fc41c8fa5133363ad8a5d7e9cbdb0fae:
.byte 0
.global .fn_fc9cd5ba774ac535eec1d2910d9e5164
.fn_fc9cd5ba774ac535eec1d2910d9e5164:
.byte 0
.section .tbss, "awT", @nobits
.align 16
.global __blood_rt_tls
__blood_rt_tls:
.skip 512
.section .rodata
.align 8
.global __blood_arena_cap
__blood_arena_cap:
.quad 0
.global __blood_buf_empty
__blood_buf_empty:
.quad 0
