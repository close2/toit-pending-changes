# Merge order of the open PRs

Most PRs are independent. This page lists the others; the descriptions of these
PRs have the same information in the section "Merge order".

Suggested order: the independent fixes first (among these, #3542 before the other YAML PRs and
#3560 before #3561), then #3468, #3469 and #3530, then
#3438, #3486, #3436 and #3437 (the update to ESP-IDF 6.1.1 conflicts with the most
other PRs). The PRs for the BLE host are based on `floitsch/ble-host` (#3280) and
independent of the ones for master; #3531 makes the Windows CI of the others green.

## Dependencies

| first | then | why |
|---|---|---|
| toitlang/toit#3438 | toitlang/toit#3486 | contains its commits |
| toitlang/toit#3438 | toitlang/toit#3436 | contains its commits |
| toitlang/toit#3436 | toitlang/toit#3437 | contains its commits |
| toitlang/toit#3436 | close2/toit#1 | targets its branch |
| close2/esp-idf#1 | toitlang/toit#3436 | the ESP-IDF branch that toitlang/toit#3436 uses should get this fix |
| toitlang/toit#3468 | toitlang/toit#3469 | contains its commits |
| toitlang/toit#3506 | toitlang/toit#3524 | contains its commits |
| toitlang/toit#3524 | toitlang/toit#3525 | contains its commits |
| toitlang/toit#3560 | toitlang/toit#3561 | contains its commits |
| toitlang/toit#3542 | toitlang/toit#3543 | otherwise NaN and infinity are read back as strings |
| close2/toit-tls13#1 | close2/toit-tls13#2 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#3 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#4 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#5 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#6 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#7 | targets its branch |
| close2/toit-tls13#2 | close2/toit-tls13#8 | targets its branch |

## Conflicts

No order, but whichever is merged second needs a change:

| PRs | change |
|---|---|
| toitlang/toit#3436, toitlang/toit#3480 | both change the includes in `rtc_memory_esp32.cc`: keep both |
| toitlang/toit#3436, toitlang/toit#3484 | conflict in the crypto primitives: #3484 has to be ported to the PSA API |
| toitlang/toit#3436, toitlang/toit#3485 | no conflict in the text, but they don't build together for chips other than the ESP32. In `toit_esp32.cc`, use `esp_aes_init` of `aes/esp_aes.h`, because `mbedtls_aes_init` of Mbed TLS 4 doesn't use the accelerator, and include `mbedtls/private/bignum.h` |
| toitlang/toit#3436, toitlang/toit#3486 | conflict in the AES primitives: PSA aborts a failed operation, so the state can't be restored. Check for memory before the operation instead |
| toitlang/toit#3436, toitlang/toit#3494 | conflict in `rmt_esp32.cc`: use the version of #3494 |
| toitlang/toit#3438, toitlang/toit#3526 | conflict in `wifi_esp32.cc`: `~WifiResourceGroup` must call `wifi_driver_deinit` of #3526 instead of `esp_wifi_deinit` |
| toitlang/toit#3438, toitlang/toit#3494 | conflict in `rmt_esp32.cc`: use the version of #3494 |
| toitlang/toit#3437, toitlang/toit#3493 | conflict in `gpio_esp32.cc`: keep both changes |
| toitlang/toit#3469, toitlang/toit#3478 | conflict in `system/flash/registry.toit`: call `erase_`, then create the reservation, then adjust the hole |
| toitlang/toit#3469, toitlang/toit#3530 | conflict in `heap.h` and `os.cc`: keep both flags. `Interpreter::gc` must only wait and use the reserve for the system process when the allocation failure isn't recoverable |
| toitlang/toit#3471, toitlang/toit#3483 | conflict in `tcp.toit`: keep the `try`/`finally` of #3471 with the error mapping of #3483 inside |
| toitlang/toit#3479, toitlang/toit#3480 | conflict in `primitive_esp32.cc`: keep both changes |
| toitlang/toit#3480, toitlang/toit#3527 | conflict in `wifi_esp32.cc`: ignore all NVS errors except the one for missing memory |
| toitlang/toit#3507, toitlang/toit#3525 | conflict in the imports of `link.toit`: keep both |
| toitlang/toit#3504, toitlang/toit#3539 | conflict in `font-test.toit`: keep the tests of both |
| toitlang/toit#3474, toitlang/toit#3533 | conflict in `lib/system/services.toit`: call `invoke-close_` of #3533, and then `remove-early-notifications_` of #3474 |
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
| toitlang/toit #3468, #3469, #3472, #3473, #3474, #3475 | conflict in `illegal-system-call-test.gold` (line numbers): run `ninja update_gold` |
