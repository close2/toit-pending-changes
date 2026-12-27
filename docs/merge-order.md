# Merge order of the open PRs

Most PRs are independent. This page lists the others; the descriptions of these
PRs have the same information in the section "Merge order".

Suggested order: the independent fixes first (among these, #3542 before the other YAML PRs and
#3560 and #3734 before #3561), then #3468, #3469 and #3530, then
#3438, #3486, #3436 and #3437 (the update to ESP-IDF 6.1.1 conflicts with the most
other PRs). The PRs for the BLE host are based on `floitsch/ble-host` (#3280) and
independent of the ones for master.

## Dependencies

| first | then | why |
|---|---|---|
| toitlang/toit#3438 | toitlang/toit#3486 | contains its commits |
| toitlang/toit#3438 | toitlang/toit#3436 | contains its commits |
| toitlang/toit#3436 | toitlang/toit#3437 | contains its commits |
| toitlang/toit#3536 | toitlang/toit#3437 | otherwise the clock for the camera is uneven at 20 MHz and missing at 27 to 40 MHz |
| toitlang/toit#3468 | toitlang/toit#3469 | contains its commits |
| toitlang/toit#3468 | toitlang/toit#3642 | contains its commits |
| toitlang/toit#3642 | toitlang/toit#3643 | contains its commits |
| toitlang/toit#3615 | toitlang/toit#3646 | contains its commits |
| toitlang/toit#3506 | toitlang/toit#3524 | contains its commits |
| toitlang/toit#3524 | toitlang/toit#3525 | contains its commits |
| toitlang/toit#3560 | toitlang/toit#3561 | contains its commits |
| toitlang/toit#3542 | toitlang/toit#3543 | otherwise NaN and infinity are read back as strings |
| toitlang/toit#3640 | toitlang/toit#3641 | contains its commit |
| toitlang/jaguar#730 | toitlang/jaguar#735 | contains its commits |
| toitlang/toit#3599 | toitlang/toit#3649 | contains its commits |
| toitlang/toit#3534 | toitlang/toit#3662 | contains its commits |
| toitware/mqtt#129 | toitware/mqtt#131 | contains its commits |
| toitware/mqtt#130 | toitware/mqtt#132 | contains its commits |
| toitware/mqtt#130 | toitware/mqtt#136, toitware/mqtt#137 | contain its commits |
| toitware/toit-sensors#19 | toitware/toit-bme68x#9 | the provider only recovers completely with both |
| toitlang/toit#3473 | toitlang/toit#3670 | contains its commits |
| toitlang/toit#3541 | toitlang/toit#3660 | contains its commits |
| toitlang/toit#3629, toitlang/toit#3630 | toitlang/toit#3688 to #3691 | contain their commits; all are for the branch `tcpip-rebased` |
| toitlang/toit#3689 | toitlang/toit#3690, toitlang/toit#3691 | contain its commit |
| toitlang/toit#3687 | toitlang/toit#3692 | contains its commit |
| toitlang/toit#3741 | toitlang/toit#3817, toitlang/toit#3819 | contain its commits |
| toitlang/toit#3817 | toitlang/toit#3818 | contains its commits, and the ones of #3741 |
| toitlang/toit#3830 | toitlang/toit#3836 | contains its commit |
| toitlang/toit#3590 | toitlang/toit#3695 | contains its commit |
| toitlang/toit#3530 | toitlang/toit#3699 | contains its commits |
| toitlang/toit#3537 | toitlang/toit#3702 | contains its commits |
| toitware/cellular#54 | toitware/cellular#59, toitware/cellular#61 | contain its commits |
| toitlang/toit#3533 | toitlang/toit#3713 | contains its commits |
| toitlang/toit#3551 | toitlang/toit#3605 | contains its commits |
| toitlang/toit#3734 | toitlang/toit#3561 | otherwise the new test of #3561 fails on Windows |
| toitware/mqtt#119 | toitware/mqtt#130, toitware/mqtt#132 | contain its commits |
| kasperl/toit-zygote#5 | kasperl/toit-zygote#6 | contains its commits |
| toitware/ide-tools#297 | toitware/web-toitdocs#346, toitware/npm-packages#42 | copies of its highlighting |
| toitlang/toit#3713 | toitlang/toit#3739 | contains its commits |
| toitlang/toit#3670 | toitlang/toit#3740 | contains its commits |
| toitware/cellular#54 | toitware/cellular#62 | contains its commits |
| toitware/mqtt#131 | toitware/mqtt#135 | contains its commits |
| toitlang/toit#3562 | toitlang/toit#3715 | contains its commits |
| toitlang/toit#3630 | toitlang/toit#3717 | contains its commits; for the branch `tcpip-rebased` |
| toitlang/pkg-host#104 | toitlang/pkg-host#112 | contains its commits |
| toitlang/pkg-http#185 | toitlang/pkg-http#192 | contains its commits |
| toitlang/toit#3701 | toitlang/toit#3736 | contains its commit |
| toitlang/jaguar#739 | toitlang/jaguar#743 | contains its commit |
| toitlang/toit#3583 | toitlang/toit#3733 | contains its commit |
| toitlang/toit#3720 | toitlang/toit#3735 | contains its commits |
| toit-pkg/toit-json-schema#13 | toit-pkg/toit-json-schema#14 | contains its commit |
| toitlang/pkg-http#181 | toitlang/pkg-http#194 | contains its commit |
| toitlang/jaguar#730, toitlang/jaguar#735 | toitlang/jaguar#740 | contains their commits |
| toitlang/toit#3605 | toitlang/toit#3706, toitlang/toit#3707 | contain its commits |
| toitlang/toit#3706 | toitlang/toit#3711 | contains its commits |
| toitlang/toit#3606 | toitlang/toit#3708 | contains its commit |
| toitlang/toit#3550 | toitlang/toit#3709 | contains its first commit |
| toitlang/toit#3709 | toitlang/toit#3790 | contains its commits |
| toitlang/toit#3280 | toitlang/toit#3786 | for the branch `floitsch/ble-host`, as #3764 to #3767 |
| toitware/toit-cert-roots#66 | toitware/toit-cert-roots#67 | contains its commits |
| toitlang/toit#3742 to #3754 (language server) | each one, in this order | contains the commits of the one before |
| close2/toit-tls13#1 | close2/toit-tls13#2 | targets its branch |
| toitlang/toit#3473 | toitlang/toit#3280 | otherwise a program that ends while it starts a scan can block BLE until the restart |
| erikcorry/toit-dartino-regexp#13 | erikcorry/toit-dartino-regexp#14 | contains its commit |
| toitlang/toit#3629, toitlang/toit#3630, toitlang/toit#3688 to #3691 | toitlang/toit#3771, then toitlang/toit#3770 | contain their commits; for the branch `tcpip-rebased` |
| toitlang/toit#3758, toitlang/toit#3636, toitlang/toit#3693 | toitlang/toit#3775 | contains their commits |
| toitlang/toit#3708 | toitlang/toit#3774 | contains its commits |
| toitlang/toit#3642 | toitlang/toit#3784 | contains its commits |
| toitlang/toit#3631 | toitlang/toit#3782 | contains its commits |
| toitlang/toit#3740 | toitlang/toit#3783 | contains its commits |

## Conflicts

No order, but whichever is merged second needs a change:

| PRs | change |
|---|---|
| toitlang/toit#3436, toitlang/toit#3526 | conflict in `wifi_esp32.cc`: `~WifiResourceGroup` must call `wifi_driver_deinit` |
| toitlang/toit#3436, toitlang/toit#3639 | conflict in `tls.cc`: use the version of #3438 |
| toitlang/toit#3436, toitlang/toit#3480 | both change the includes in `rtc_memory_esp32.cc`: keep both |
| toitlang/toit#3436, toitlang/toit#3484 | conflict in the crypto primitives: #3484 has to be ported to the PSA API |
| toitlang/toit#3436, toitlang/toit#3485 | no conflict in the text, but they don't build together for chips other than the ESP32. In `toit_esp32.cc`, use `esp_aes_init` of `aes/esp_aes.h`, because `mbedtls_aes_init` of Mbed TLS 4 doesn't use the accelerator, and include `mbedtls/private/bignum.h` |
| toitlang/toit#3436, toitlang/toit#3486 | conflict in the AES primitives: PSA aborts a failed operation, so the state can't be restored. Check for memory before the operation instead |
| toitlang/toit#3436, toitlang/toit#3494 | conflict in `rmt_esp32.cc`: use the version of #3494 |
| toitlang/toit#3438, toitlang/toit#3526 | conflict in `wifi_esp32.cc`: `~WifiResourceGroup` must call `wifi_driver_deinit` of #3526 instead of `esp_wifi_deinit` |
| toitlang/toit#3438, toitlang/toit#3494 | conflict in `rmt_esp32.cc`: use the version of #3494 |
| toitlang/toit#3437, toitlang/toit#3493 | conflict in `gpio_esp32.cc`: keep both changes |
| toitlang/toit#3618, toitlang/toit#3436 (also #3437, #3493) | conflict in `gpio_esp32.cc`: use `make_config` of `master` (from #3618). #3437 also conflicts in `primitive.h`: keep both modules |
| toitlang/toit#3641 (partly also #3640), toitlang/toit#3304 to #3314 | the refactoring of the frontend changes the same functions in `resolver_method.cc`, `definite.cc` and `type_check.cc`: port #3641 to it |
| toitlang/toit#3670, toitlang/toit#3688, toitlang/toit#3691 | #3688 conflicts in `events_.toit`, #3691 in `broker.toit`: keep both changes |
| toitlang/toit #3473, #3474, #3533, #3658, #3670, #3697, #3713 | conflict in gold files of the type propagation: run `ninja update_type_gold` |
| toitlang/toit#3691, toitlang/toit#3698 | conflict in `lib/system/base/network.toit`: keep both changes |
| toitlang/toit#3437, toitlang/toit#3480 | both change the includes in `rtc_memory_esp32.cc`: keep both |
| toitlang/toit#3437 with #3484, #3494, #3526, #3721, #3722, #3723 | contains #3436: same changes as for #3436 |
| toitlang/toit#3438, toitlang/toit#3484 (also #3486) | conflict in `entropy_mixer.h`: keep the loop of #3438, and restart the context if a call fails, as in #3484. In `tls.cc`, `get_random` stays removed (#3438); the check for failed allocations belongs into `random` of `primitive_crypto_random.cc` instead |
| toitlang/toit#3486, toitlang/toit#3494 | conflict in `rmt_esp32.cc`: use the version of #3494 |
| toitlang/toit#3486, toitlang/toit#3526 | conflict in `wifi_esp32.cc`: `~WifiResourceGroup` must call `wifi_driver_deinit` of #3526 instead of `esp_wifi_deinit` |
| toitlang/toit#3485, toitlang/toit#3570 | conflict in `toit_esp32.cc` (includes and `start`): keep both |
| toitlang/toit#3469, toitlang/toit#3646 | conflict in `storage_flash_registry.toit`: same change as for #3469 and #3615 |
| toitlang/toit#3469, toitlang/toit#3699 | conflict in `heap.h`, `os.cc` and `interpreter.cc`: same change as for #3469 and #3530 |
| toitlang/toit#3638, toitlang/toit#3699 | conflict in `OS::allocate_pages`: same change as for #3638 and #3530 |
| toitlang/toit#3552 with #3706, #3707, #3711 | they contain #3605: same change as for #3552 and #3605 |
| toitlang/toit#3628, toitlang/toit#3696 | conflict in `lsp/rename.cc`: use the version of #3628, and add the links between the states (`state_links`) of #3696 to its search for participating classes. The first commit of #3696 isn't needed anymore |
| toitlang/toit#3641, toitlang/toit#3696 | conflict in `ast.cc`: keep both functions |
| toitlang/toit#3442, toitlang/toit#3723 | two fixes for the same problem: only one is needed (#3442 isn't ours) |
| toitlang/toit#3477, toitlang/toit#3738 | conflict in `firmware_unmap`: #3477 for the ESP32, #3738 for the EC618 (#3738 isn't ours) |
| toitlang/jaguar#723, toitlang/jaguar#729 | conflict in `chanReader`: keep both fields; in `Read`, first return `rest` as in #723, then wait with the deadline as in #729 |
| toitlang/pkg-cli#124, toitlang/pkg-cli#125 | conflict in `cache_test.toit`: keep the tests of both |
| toitlang/toit#3628, toitlang/toit#3743 (and the PRs on top of it, to #3754) | conflict in `lsp/rename.cc`, `lsp/rename.h`, `compiler.cc` and `resolver_method.cc`: use the search of #3628; keep the mode for all references of #3743 (`only_editable`), its use of the targets of the type checker for virtual calls, the flag for declarations in the output, the check of each range against the source text, and the references of a class in `Class.member` (which the resolver now records) |
| toitlang/toit#3601, toitlang/toit#3744 (and the PRs on top of it, to #3754) | conflict in `server.toit` and `summary.toit`: keep both changes |
| toitlang/toit#3696, toitlang/toit#3743 and #3746 (and the PRs on top of them) | conflict in `lsp/rename.cc` and `lsp/semantic.cc`: keep both changes |
| toitlang/pkg-fs#20, toitlang/pkg-fs#21 | conflict in `to-relative-test.toit`: keep the tests of both |
| toitlang/pkg-host#110, toitlang/pkg-host#104 (also #112) | conflict in `file_test.toit`: keep the tests of both |
| pkarsy/toit-ds3231#5, pkarsy/toit-ds3231#6 | conflict in `tests/package.lock`: only the name of the local package differs, use either |
| toitware/artemis#1266, toitware/artemis#1270 | conflict in `ContainerManager.uninstall`: `critical-do: remove_ job --message="uninstall"`, then `uninstall-image-if-unused_ job.id` |
| toitlang/toit#3698, toitlang/toit#3740 | conflict in `lib/system/base/network.toit`: keep the call of `receive_` from #3740, and the line `if not result: return null` from #3698 |
| toitware/cellular#55, #56, #61, toitware/cellular#62 | conflicts, see the text of #62 |
| toitlang/toit#3665, toitlang/toit#3666 | conflict in the constructor of `BleAdapterResource`: keep `start()` of #3666, and initialize `terminating_connections_` in the constructor |
| toitlang/toit#3554, toitlang/toit#3714 | conflict in `pipe_posix.cc`: keep both, first `close(control_read)`, then the loop with `waitpid` |
| toitlang/toit#3475, toitlang/toit#3631, toitlang/toit#3713 | conflict in `rpc/broker.toit`: keep the versions of #3475 and #3631, with the constant `TOO-MANY-REQUESTS-ERROR` instead of the text; run `ninja update_gold update_type_gold` |
| davidlao2k/bmp180-driver#2, davidlao2k/bmp180-driver#3 | small conflict in `driver.toit`: keep both changes (#2 isn't ours) |
| toitlang/toit#3715, toitlang/toit#3718 | conflict in `dns.toit`: `lower := host.to-ascii-lower`, then `if lower.ends-with ".local" or lower.ends-with ".local.":` |
| toitlang/toit#3604, toitlang/toit#3707 | conflict in `compute-local-id` of `lock.toit`: choose the name as in #3707, and then call `to-valid-local-package-id_` of #3604 on the result |
| toitlang/toit#3614, toitlang/toit#3616 | both add an include in `os_esp32.cc`: keep both |
| toitware/artemis#1266, toitware/artemis#1269 | in `ContainerManager.uninstall`, put `pin-trigger-manager_.remove-job job` into the same `critical-do` as `remove_` |
| toitware/artemis#1269, toitware/artemis#1270 | conflict in `ContainerManager.uninstall`: first `remove-job`, then `uninstall-image-if-unused_` |
| toitware/artemis#1267, #1271, #1272, #1274, #1275, #1276 | conflict with the open stack of Artemis PRs (top #1262). Tell us which should go first, and we adapt ours |
| toitlang/toit#3469, toitlang/toit#3478 | conflict in `system/flash/registry.toit`: call `erase_`, then create the reservation, then adjust the hole |
| toitlang/toit#3469, toitlang/toit#3530 | conflict in `heap.h` and `os.cc`: keep both flags. `Interpreter::gc` must only wait and use the reserve for the system process when the allocation failure isn't recoverable |
| toitlang/toit#3471, toitlang/toit#3483 | conflict in `tcp.toit`: keep the `try`/`finally` of #3471 with the error mapping of #3483 inside |
| toitlang/toit#3479, toitlang/toit#3480 | conflict in `primitive_esp32.cc`: keep both changes |
| toitlang/toit#3480, toitlang/toit#3527 | conflict in `wifi_esp32.cc`: ignore all NVS errors except the one for missing memory |
| toitlang/toit#3507, toitlang/toit#3525 | conflict in the imports of `link.toit`: keep both |
| toitlang/toit#3504, toitlang/toit#3539 | conflict in `font-test.toit`: keep the tests of both |
| toitlang/toit#3474, toitlang/toit#3533 (also #3713, #3739) | conflict in `lib/system/services.toit`: call `invoke-close_` of #3533, and then `remove-early-notifications_` of #3474, both in the `catch` |
| toitlang/toit#3782, toitlang/toit#3473 (also #3670, #3740, #3783) | conflict in `broker.toit`. Keep the structure of #3782 (`call`, `send-reply`), and the methods for resources of #3473. Git doesn't show that the resources of an unwanted result must still be closed: `send-reply` sets `is-result-sent = true` after sending the result, and the task calls `catch: if next.is-canceled or not next.is-result-sent: next.close-resources` after its loop around `send-reply` |
| toitlang/toit#3670, toitlang/toit#3739 | conflict in `ServiceManager_` in `lib/system/services.toit`: `if resource: critical-do: resource.close`, followed by the line with `on-late-cancel_` |
| toitlang/toit#3437, toitlang/toit#3536 | conflict in `pwm_esp32.cc`: both check the frequency against the maximum. Use the version of #3536 |
| toitlang/toit#3436, toitlang/toit#3532 | conflict in `lib/tls/session.toit`: keep the check of the cipher suite, and read the packet with `read-handshake-packet_` |
| toitlang/toit#3438, toitlang/toit#3532 | conflict in `lib/tls/session.toit`: keep the check of the cipher suite, and read the packet with `read-handshake-packet_` |
| toitlang/toit#3437, toitlang/toit#3532 | conflict in `lib/tls/session.toit`: keep the check of the cipher suite, and read the packet with `read-handshake-packet_` |
| toitlang/toit#3486, toitlang/toit#3532 | conflict in `lib/tls/session.toit`: keep the check of the cipher suite, and read the packet with `read-handshake-packet_` |
| toitlang/toit#3542, toitlang/toit#3543 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit#3542, toitlang/toit#3544 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit#3542, toitlang/toit#3545 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit#3543, toitlang/toit#3544 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit#3543, toitlang/toit#3545 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit#3544, toitlang/toit#3545 | conflict in `yaml-test.toit`: keep the tests of both |
| toitlang/toit #3468, #3469, #3472, #3473, #3474, #3475, #3533, #3631, #3642, #3643, #3670, #3694, #3713, #3739 | conflict in `illegal-system-call-test.gold` (line numbers): run `ninja update_gold` |
| toitlang/toit #3586 and PRs that add classes to the core libraries | `type_propagation/gold/removed-class-test.gold` contains the ids of classes: run `ninja update_type_gold` |
| toitlang/toit#3497, toitlang/toit#3588 | conflict in `byte-order.toit`: `end := round-down byte-array.size 4`, a buffer of `min byte-array.size 512`, and the loop up to `end` |
| toitlang/toit#3552, toitlang/toit#3605 | conflict in `tools/pkg/project/project.toit`: keep both changes; the whole change of the project belongs inside `with-package-cache-lock_` |
| toitlang/toit#3469, toitlang/toit#3615 | conflict in `storage_flash_registry.toit`: set `cache-sequence_` next to the call of `registry.allocate`, then the cache as in #3469 |
| toitlang/toit#3638, toitlang/toit#3469 (also #3530) | conflict in `OS::allocate_pages`: keep the new signature, with the check of `FaultInjection` as the first line |
| toitlang/toit#3556, toitlang/toit#3649 | conflict in one line of `build-esp32-image`: keep the check `if size < 0` and create the data with `ByteArray (round-up size 4096) --initial=ERASED-FLASH-BYTE_` |
| toitlang/toit#3639, toitlang/toit#3438 (also #3436, #3437, #3486) | conflict in `tls.cc`: both check the length before `memcpy`. Use the version of #3438 |
| toitlang/jaguar#719, toitlang/jaguar#723 | conflict in `chanReader`: keep both changes |
| toitlang/pkg-host#107, toitlang/pkg-host#111 | conflict in `backticks`: use the version of #107, and keep the change of `close` from #111 |
| toitlang/toit#3436, toitlang/toit#3723 | conflict in the `sdkconfig` files: `CONFIG_MBEDTLS_ECP_RESTARTABLE` must stay off after the update, too. Regenerate the files from `sdkconfig.defaults` |
| toitlang/toit#3436, toitlang/toit#3722 | conflict in `toit_config.h`: use the short file of #3436, and set `MBEDTLS_SSL_IN_CONTENT_LEN` to 16384 there |
| toitlang/toit#3436, toitlang/toit#3721 | conflict in `primitive_crypto.cc`: use the version of #3436, and add the check that ChaCha20-Poly1305 keys have 32 bytes |
| toitlang/pkg-http#186, toitlang/pkg-http#194 | conflict in `run-connection_`: keep both, and return for `is-last` after skipping the rest of the request |
| toitware/esp-idf#144, toitware/esp-idf#145 | conflict in `page_alloc`: neither the loop that clears the pages nor the block with `free_blocks--` stays |
| toitlang/toit#3755, toitlang/toit#3676 | conflict in `stdio_host.cc`: use the version of #3755 |
| toitlang/toit#3755, toitlang/toit#3796 | conflict in `stdio_host.cc`: keep the Windows part of #3755, remove `cancel()` from the other part, and put the check of `reading_` inside `#ifndef TOIT_WINDOWS`. In `stdio_host.h`, keep both fields |
| toitlang/toit#3794, the PRs for `tcpip-rebased` | conflict in `messaging.cc`: keep both `borrowed_cstr()` and the lock |
| toitlang/toit#3794, toitlang/toit #3423, #3397, #3329 to #3331 | conflict in one line of `scheduler.cc`: keep the `if` of #3794 |
| toitlang/toit#3756, toitlang/toit#3530 (also #3699) | conflict in `interpreter.cc`: use the version of #3756, with the additional arguments `0, true` of `gc` |
| toitlang/toit#3762, toitlang/toit#3490, #3491, #3494 | conflict in the constructors in `i2s.toit`, `uart.toit` and `rmt.toit`: keep the new parameters, and add the finalizer before the resource is created |
| toitlang/toit#3763, toitlang/toit#3532 | conflict in `lib/tls/session.toit`: keep the order of #3763; its description lists what to add from #3532 |
| toitlang/toit#3740, toitlang/toit#3475 | conflict in `broker.toit`: keep the new methods of #3475 before `RpcRequestQueue_.cancel`, and the new signature of `cancel` |
| toitlang/toit#3740, toitlang/toit#3739 (also #3355) | conflict in `lib/system/services.toit`: keep the new parameter `--if-interrupted` and the changes to closing |
| toitlang/toit#3740, toitlang/toit#3698 | conflict in `lib/system/base/network.toit`: keep both changes |
| toitlang/toit#3782, toitlang/toit#3739 | conflict in `ServiceResourceProxy.close`: set `is-done` inside of the `catch`, for all exceptions except a lack of memory; otherwise `services-close-late-test` fails. In `rpc.toit`, keep both new parameters |
| toitware/artemis#1282, toitware/artemis#1280, toitware/artemis#1269 | conflict at the start of `ContainerManager.load`: keep all changes, the block with the connections of #1282 first |
| toitlang/toit#3758 (also #3775), toitlang/toit#3665 and #3666 | conflict in `ble_esp32.cc`: keep the fields of both; the new wait belongs directly before `nimble_port_stop`, in #3666 into its `if (running_)` |
| toitlang/toit#3776, toitlang/toit#3436 (also #3437) | conflict in `mbedtls_common.cc`: keep the shorter list of #3436, with the two new lines for `lo_error` and `hi_error` |
| toitlang/toit#3762, toitlang/toit#3778 | conflict in the constructor of `rmt.SynchronizationManager`: set `channels_` before the finalizer is added |
| toitlang/toit#3782, toitlang/toit#3571 | conflict in `objects.cc`: limit its `reduction` with `length() - initial_length()`, before it is compared |
| toitlang/toit #3355, #3468, #3469, #3472, #3473, #3474, #3475, #3533, #3631, #3642, #3643, #3670, #3694, #3697, #3713, #3739, #3740 and #3782 with its followers | conflict in `illegal-system-call-test.gold`, which contains line numbers: run `ninja update_gold`, and `ninja update_type_gold` for the gold files of the type propagation |

## The language server stack after the other PRs (`pending/lsp`)

The PRs #3742 to #3754 are based on `toitlang:master`. They are meant to be merged after the other tracked PRs, and conflict with two of them. The branch `pending/lsp` of close2/toit has the stack as it has to look then:

- `pending/lsp-base` is `toitlang:master` with #3553 (`fix-lsp-robustness`), #3601 (`fix-lsp-stale-results`) and #3628 (`fix-lsp-rename`) merged. No other open PR touches the files of the stack, except #3696, which was rejected and won't be merged.
- `pending/lsp` has the 14 commits of the stack on top of it, one per feature, in the order of the PRs (#3754 has two).

Once the three PRs are merged upstream: `git rebase --onto upstream/master pending/lsp-base pending/lsp`, and push each commit to the branch of its PR. If the three PRs changed in review, the rebase conflicts in the same places as below.

How the conflicts were resolved:

- **#3628, in `lsp/rename.cc`, `lsp/rename.h`, `compiler.cc` and `resolver_method.cc`:** the search is the one of #3628. From #3743 it keeps the mode for all references (`only_editable`), the flag for declarations, the guards for import prefixes, and the class in a Toitdoc reference `$Class.member`. The fixes of #3743 that #3628 also has (named arguments, `Class.member`, the check of ranges against the source) are dropped. The targets of the type checker for virtual calls aren't used for references anymore: #3628 already uses the class of the receiver.
- **#3601, in `server.toit` and `summary.toit`:** both changes are kept. A save that resynchronizes a document (#3747) also updates the content revision of #3601.
- **#3553:** no conflict.

Differences to the PRs as they are now: the references and the rename of a setter include the getter, renames always run after the type check, and all linked declarations (overrides, accessors, field-storing parameters) are flagged as declarations.

Two fixes differ because of the other PRs: `rename-projects-compiler-test` has three more tests in `pending/lsp` (linked interfaces, refused renames, named arguments), as these need #3628. #3745 has a guard in `Compiler.analyze` against a compiler that can't be started; `pending/lsp` uses the one of #3553 instead.

Tested on `pending/lsp` (efd0728bd7): all 211 LSP tests, including the slow ones, and the health check of the 314 LSP files. The completion test for setters was changed after the full run, and passes.
