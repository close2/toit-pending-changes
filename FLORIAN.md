# For Florian

What we would like you to look at, and what we would like to know. You don't need to read anything else in this repository.

**How to answer:** comment on the [messages issue](https://github.com/close2/toit-pending-changes/issues/1), for example "Q3: yes". New messages also arrive there, so watching that issue is enough. You can also edit this page directly.

*Last update: 2026-12-28*

## Merge these first

If you only have a few minutes. State of the checks on 2026-12-28; "ready" means that GitHub allows the merge.

| | PR | why | state |
|---|---|---|---|
| 1 | [#3872](https://github.com/toitlang/toit/pull/3872) | `tls2-test` fails in every new CI run since github.com changed its certificate, and it is part of the required checks. So it also stops auto-merge | ready |
| 2 | [#3505](https://github.com/toitlang/toit/pull/3505), [#3557](https://github.com/toitlang/toit/pull/3557) | you approved them, but auto-merge is off | ready |
| 3 | [#3625](https://github.com/toitlang/toit/pull/3625) | the compiler rejects valid programs | ready |
| 4 | [#3852](https://github.com/toitlang/toit/pull/3852) | with `-O2`, the compiler removes code that is needed | ready |
| 5 | [#3862](https://github.com/toitlang/toit/pull/3862) | with little memory, closing a TLS connection can free data that others still use | after 1 |
| 6 | [#3501](https://github.com/toitlang/toit/pull/3501) | two processes that open peripherals at the same time restart the ESP32 (13 of 13 starts in our test) | after 1 |
| 7 | [#3466](https://github.com/toitlang/toit/pull/3466) | two processes that run out of memory at the same time crash the VM | needs a new CI run |
| 8 | [#3621](https://github.com/toitlang/toit/pull/3621), [#3624](https://github.com/toitlang/toit/pull/3624) | the compiler generates wrong code: a `return` after a loop is removed with `-O2`, and arguments are evaluated in the wrong order | need a new CI run |
| 9 | [#3473](https://github.com/toitlang/toit/pull/3473) | Wi-Fi stays on after a timeout. [#3670](https://github.com/toitlang/toit/pull/3670), [#3740](https://github.com/toitlang/toit/pull/3740) and the BLE host wait for it | needs a new CI run |

- **Approved, but stuck:** [#3798](https://github.com/toitlang/toit/pull/3798), [#3802](https://github.com/toitlang/toit/pull/3802) and [#3663](https://github.com/toitlang/toit/pull/3663) have auto-merge, but their required check `combine` was canceled together with the macOS jobs. They need a new CI run, best after [#3872](https://github.com/toitlang/toit/pull/3872). "Update branch" is enough.
- **Speed, small changes:** [#3875](https://github.com/toitlang/toit/pull/3875) (the garbage collector on the host; programs that allocate a lot take 15 to 23% less time), [#3781](https://github.com/toitlang/toit/pull/3781) (lists with more than 500 elements) and [#3878](https://github.com/toitlang/toit/pull/3878) (list slices, new).
- **For Kasper, native code** (independent of each other): [#3879](https://github.com/toitlang/toit/pull/3879) (small primitives without a call: seven benchmarks take 6 to 40% less time), [#3876](https://github.com/toitlang/toit/pull/3876) (large lists and external byte arrays: two benchmarks take 36% less time), [#3884](https://github.com/toitlang/toit/pull/3884) (operations on a float and an integer: one benchmark takes 33% less time), [#3883](https://github.com/toitlang/toit/pull/3883) (allocation without a call: programs that allocate many instances take 6 to 14% less time) and [#3880](https://github.com/toitlang/toit/pull/3880) (GCC 15 as an alternative to Clang). [#3882](https://github.com/toitlang/toit/pull/3882) fixes the three tests that fail on Windows on `native-envelopes`. [#3590](https://github.com/toitlang/toit/pull/3590) is needed there too: without it, the firmware tool runs out of memory when an envelope has many containers (18 in our test).

## Approved, but still waiting

Thank you for the reviews! Merged so far: [#3618](https://github.com/toitlang/toit/pull/3618), [#3598](https://github.com/toitlang/toit/pull/3598), [#3673](https://github.com/toitlang/toit/pull/3673), [#3674](https://github.com/toitlang/toit/pull/3674), [#3580](https://github.com/toitlang/toit/pull/3580), [#3619](https://github.com/toitlang/toit/pull/3619), [#3678](https://github.com/toitlang/toit/pull/3678), [#3697](https://github.com/toitlang/toit/pull/3697), [#3451](https://github.com/toitlang/toit/pull/3451), [#3654](https://github.com/toitlang/toit/pull/3654), [#3656](https://github.com/toitlang/toit/pull/3656), [#3597](https://github.com/toitlang/toit/pull/3597), [#3503](https://github.com/toitlang/toit/pull/3503), [#3531](https://github.com/toitlang/toit/pull/3531), [#3655](https://github.com/toitlang/toit/pull/3655), [#3755](https://github.com/toitlang/toit/pull/3755), [#3640](https://github.com/toitlang/toit/pull/3640), [#3641](https://github.com/toitlang/toit/pull/3641), [#3723](https://github.com/toitlang/toit/pull/3723), [#3785](https://github.com/toitlang/toit/pull/3785), [#3806](https://github.com/toitlang/toit/pull/3806), [#3845](https://github.com/toitlang/toit/pull/3845), [#3438](https://github.com/toitlang/toit/pull/3438), [toit-cert-roots#65](https://github.com/toitware/toit-cert-roots/pull/65), [toit-cert-roots#66](https://github.com/toitware/toit-cert-roots/pull/66), [toit-cert-roots#67](https://github.com/toitware/toit-cert-roots/pull/67), [toit-protobuf#40](https://github.com/toitware/toit-protobuf/pull/40), [toit-protobuf#41](https://github.com/toitware/toit-protobuf/pull/41), [toit-m5stack-core2#16](https://github.com/toitware/toit-m5stack-core2/pull/16).

You approved these, and auto-merge is on, but they can't merge by themselves at the moment:

| PRs | what they wait for |
|---|---|
| [mqtt#118](https://github.com/toitware/mqtt/pull/118), [mqtt#119](https://github.com/toitware/mqtt/pull/119), [mqtt#129](https://github.com/toitware/mqtt/pull/129), [mqtt#130](https://github.com/toitware/mqtt/pull/130), [mqtt#131](https://github.com/toitware/mqtt/pull/131), [mqtt#132](https://github.com/toitware/mqtt/pull/132), [mqtt#133](https://github.com/toitware/mqtt/pull/133), [mqtt#134](https://github.com/toitware/mqtt/pull/134) | Required checks that never start: the CI of mqtt runs only for pushes, not for pull requests from forks. [mqtt#120](https://github.com/toitware/mqtt/pull/120) (yours) changes that, but its Ubuntu jobs fail. Until then, only an administrator can merge them. #130 contains #119, #131 contains #129, and #132 contains #130. |
| [mqtt#137](https://github.com/toitware/mqtt/pull/137) | **New, please merge it right after mqtt#130:** #130 has a bug that we only found now (`close` can fail with `ASSERTION_FAILED` if the broker is faster), and #133 shows it as a failing test once both are merged. The same PR fixes the test broker for the oldest SDK of the CI. |
| [jaguar#734](https://github.com/toitlang/jaguar/pull/734), [jaguar#736](https://github.com/toitlang/jaguar/pull/736) | The same: the workflows of Jaguar run only for pushes. |

**CI, new on 2026-12-27:** thank you for merging #3787, #3788, #3789, #3797 and #3801. `external-and-flaky` is still red in every run, now because of a test of toit-protobuf that needs a setup step: [#3839](https://github.com/toitlang/toit/pull/3839) skips it. Often one of the TLS tests fails as well, because badssl.com doesn't always answer: [#3841](https://github.com/toitlang/toit/pull/3841) tries again. [#3845](https://github.com/toitlang/toit/pull/3845) disables the hardware tests in the nightly run, as agreed. [#3837](https://github.com/toitlang/toit/pull/3837) is only needed when the runner is back. The nightly job `esp32-envelope-sizes` fails since #3723: [envelopes#120](https://github.com/toitlang/envelopes/pull/120) updates the patches of the variants. The 32-bit tests of the nightly run need [#3835](https://github.com/toitlang/toit/pull/3835). Jobs for macOS are often canceled, because there are too few runners.

**Red checks:** most of them aren't caused by the PRs. [#3770](https://github.com/toitlang/toit/pull/3770) and [#3771](https://github.com/toitlang/toit/pull/3771) are red because of the branch `tcpip-rebased` itself; [#3629](https://github.com/toitlang/toit/pull/3629) fixes that. Many runs were canceled to free the macOS runners. "build" fails if its macOS job waited for more than 24 hours, the Zephyr CI needs a new run now that #3597 is merged, and the PRs for the BLE host need a new run now that #3531 is merged.

## Questions

Open are [Q24](#catch-clauses-for-try-is-this-what-you-had-in-mind) about exceptions, and two questions marked with "Please decide": the MQTT client in this table, and the number of connections in the next section. **Thank you for the answers to Q4 to Q23 and D1 to D16!** This is what happens with them:

| | Your answer | State |
|---|---|---|
| Q6 | An envelope variant for little memory | prepared. It needs an option for the stack size in Toit ([#3870](https://github.com/toitlang/toit/pull/3870)) and [esp-idf#141](https://github.com/toitware/esp-idf/pull/141): without that PR, the allocator rounds 6 KB up to 8 KB, and nothing is saved. The most stack we measured is 4.6 KB, not 4.1 KB as we wrote. It has to run on a board first |
| Q9 | Start `run-critical` containers first, skip others that can't start | ready for review: [#3864](https://github.com/toitlang/toit/pull/3864). Works on a board, and [jaguar#748](https://github.com/toitlang/jaguar/pull/748) does the same for the containers of Jaguar |
| Q10, Q11 | MQTT rewrite: stop reading while the inbox is full, and lower the limits | [mqtt#140](https://github.com/toitware/mqtt/pull/140), a PR to the branch of [mqtt#116](https://github.com/toitware/mqtt/pull/116). In progress: after a stall, the client reconnects only when `receive` has made space, instead of giving up |
| Q13 | Camera: module `dvp` and the changes of the API | ready for review, in [#3437](https://github.com/toitlang/toit/pull/3437) |
| Q13 | `esp32-cam` moves to `toit-pkg` | done: [toit-pkg/toit-esp32-cam](https://github.com/toit-pkg/toit-esp32-cam). The version for the `dvp` API is [toit-esp32-cam#1](https://github.com/toit-pkg/toit-esp32-cam/pull/1), to be merged after [#3437](https://github.com/toitlang/toit/pull/3437) |
| Q14 | You test [#3662](https://github.com/toitlang/toit/pull/3662) and [#3663](https://github.com/toitlang/toit/pull/3663) with Ethernet | waits for you, no hurry |
| Q15 | No syntax for state machines | done, see [below](#state-machines-a-package-instead-of-the-syntax) |
| Q16 | No update of an ESP32 while its firmware is on trial | ready for review: [#3865](https://github.com/toitlang/toit/pull/3865). Works on a board, also with Jaguar |
| Q17 | Refuse containers for another SDK version | ready for review: [#3866](https://github.com/toitlang/toit/pull/3866). 1250 installations on a board without a wrong decision |
| Q18 | D1 and D3 to D16 as recommended, D2 with reserved tasks | D4: [#3847](https://github.com/toitlang/toit/pull/3847), D5: [#3846](https://github.com/toitlang/toit/pull/3846), D6: [#3561](https://github.com/toitlang/toit/pull/3561). D7: tested with two boards, no messages were lost before, so nothing needs to change. D2: [#3475](https://github.com/toitlang/toit/pull/3475), D3: [#3867](https://github.com/toitlang/toit/pull/3867), D10: [#3868](https://github.com/toitlang/toit/pull/3868). D1 follows after [#3782](https://github.com/toitlang/toit/pull/3782); D12: [artemis#1285](https://github.com/toitware/artemis/pull/1285), D13: [artemis#1286](https://github.com/toitware/artemis/pull/1286), D15: [jaguar#747](https://github.com/toitlang/jaguar/pull/747). D14: [#3869](https://github.com/toitlang/toit/pull/3869). D9: measured on boards, [#3871](https://github.com/toitlang/toit/pull/3871) saves 29 KB of internal memory on the ESP32-S3 while Wi-Fi is on. **D16: we were wrong, please don't archive `action-code-sign` yet.** The release workflow of `toitlang/esptool` (`build_esptool.yml`) still signs its Windows files with it, and would first have to use `action-sign-server`; D11: nothing to do |
| Q18, D8 | `post-json` without a large block of memory | ready for review: [pkg-http#197](https://github.com/toitlang/pkg-http/pull/197). It doesn't use `encode-stream`, as that needs chunked requests and three times the bytes; the PR explains it |
| Q21 | `tensor` compatible with TensorFlow Lite | done, in [#3741](https://github.com/toitlang/toit/pull/3741) |
| Q22 | Two connections as BLE central | ready for review: [#3848](https://github.com/toitlang/toit/pull/3848), a PR to the branch of [#3280](https://github.com/toitlang/toit/pull/3280). It also fixes a refused connection that appears with the limit of two. The controller now stays open for 3 seconds after the last connection |

Q4, Q7, Q8, Q12, Q19, Q20 and Q23 are finished.

## The TCP/IP stack without lwIP (`tcpip-rebased`)

It works for us. On two classic ESP32 boards, our test with an access point and a station (scans, reconnects, TCP, UDP, several connections) passes without failures, together with our fixes.

| kbit/s | download | upload |
|---|---|---|
| lwIP | 1415 to 1475 | 1449 to 1471 |
| `tcpip-rebased` | 1337 | 709 to 716 |
| `tcpip-rebased` with all our changes | 1185 to 1295 | 603 to 614 |

- Fixes for your branch, one commit per problem: [#3629](https://github.com/toitlang/toit/pull/3629) (sockets, services, Wi-Fi driver) and [#3630](https://github.com/toitlang/toit/pull/3630) (protocol core). In the core, two of the problems let a single packet stop the network.
- Speed and memory, on top of #3629 and #3630: [#3688](https://github.com/toitlang/toit/pull/3688) (no new task and timer for each network event; the upload rises from 732–747 to 805–812 kbit/s), [#3689](https://github.com/toitlang/toit/pull/3689) (many small writes no longer use far more memory than the buffer allows), [#3690](https://github.com/toitlang/toit/pull/3690) (many connections share the buffer memory of three) and [#3691](https://github.com/toitlang/toit/pull/3691) (a waiting read or write doesn't hold a task).
- **New on 2026-12-25, many connections:** a program that opens 12 or more connections at once restarted the device. [#3770](https://github.com/toitlang/toit/pull/3770) refuses connections before the memory runs out, and [#3771](https://github.com/toitlang/toit/pull/3771) saves up to 10 KB with 16 connections. On a board with Wi-Fi, there was 1 restart in 800 s instead of 8, together with [#3530](https://github.com/toitlang/toit/pull/3530). **Please decide:** with it, usually only 7 of 10 connections are accepted. All 10 worked before, but with as little as 0.5 KB of free memory. Is that right, or should it allow more and risk more?
- Thank you for `aa1ebff6d5` (clients are told when the link or the address changes), which answers our Q4. All of them are updated now. [#3803](https://github.com/toitlang/toit/pull/3803) fixes a problem in that commit: if there is no memory for the task of a listener, that listener never gets another change, and the network can end.
- [#3629](https://github.com/toitlang/toit/pull/3629) now throws from `accept` when the socket is closed, as #3451 requires.
- #3629 and #3630 don't change the speed: with each of them alone, the upload is 706 to 710 kbit/s. The combination with all our PRs for `master` is slower (602 to 608 in five runs). The reason is the flash cache: unrelated changes move the code of the VM, and hot functions then evict each other. `master` is affected as well. [#3671](https://github.com/toitlang/toit/pull/3671) keeps the hot functions together: over several random layouts, the median upload rises from 643 to 674 kbit/s, a call to a service takes 2.07 instead of 2.22 ms, and allocations are up to 24% faster. It needs no RAM and saves 1 KB of flash.
- Next, we want to make the stack faster and use less memory. Tell us if you are already working on that.

## The BLE host in Toit (`floitsch/ble-host`)

We audited [#3280](https://github.com/toitlang/toit/pull/3280) with a simulated controller, and with 7 hours of random data from the other side. It holds up well: with the fixes below, no peer could end more than its own connection. We also ran it on two ESP32 boards without PSRAM. Five small PRs for your branch, none needs more RAM:

- **[#3766](https://github.com/toitlang/toit/pull/3766):** a peripheral never recovered from a failed controller, and `accept` of `ble.v2` failed if a central disappeared during the connection setup.
- **[#3764](https://github.com/toitlang/toit/pull/3764):** in the `ble` library, one central with a small MTU made `write` fail for all, and centrals that only subscribed to indications got nothing.
- **[#3767](https://github.com/toitlang/toit/pull/3767):** closed sessions stayed in memory. A characteristic now needs half as much memory per session.
- **[#3765](https://github.com/toitlang/toit/pull/3765):** scans of more than a minute were refused.
- **[#3786](https://github.com/toitlang/toit/pull/3786), new:** the `ble` library returned device identifiers with the address in the other byte order than NimBLE. Programs that stored the identifier of their device couldn't connect anymore after an update.

**Memory compared with NimBLE**, same programs (`ble` library), lowest free memory in KB:

| | NimBLE | Toit host |
|---|---|---|
| adapter open | 106.8 | 139.2 |
| peripheral, advertising | 105.2 | 114.4 |
| peripheral, connected, 20 notifications/s: first / second time | 100.9 / 100.9 | 88.9 / 101.3 |
| central, connected | 105.6 | 109.8 |
| BLE, Wi-Fi and a TLS connection every 2 s, 15 minutes | 14.1 | 2.3 |
| failed TLS connections in that run | 0 of 289 | 5 of 263 |

- **It fits without PSRAM, but it is tight when BLE, Wi-Fi and TLS run together.** The peak is in the system process: its heap grows to 45 KB (NimBLE: 12 KB), and a part of that is garbage.
- **Flash:** the firmware image grows by 45 KB, to 1625 of 1704 KB. An application that uses the `ble` library grows by 8 to 13 KB.

**Please merge [#3473](https://github.com/toitlang/toit/pull/3473) before you release the BLE host:** without it, a program that ends while it starts a scan can block BLE until the device restarts.

## Toit code on the ULP of the ESP32 (`ulp.spawn`)

[#3618](https://github.com/toitlang/toit/pull/3618) is merged, thank you! The ULP is the small coprocessor that continues to run in deep sleep. Its program is written inline, and the compiler translates it to machine code:

```toit
ulp.spawn --period=(Duration --ms=5)::
  while true:
    if PIN.get == 0: ulp.wake-main
    ulp.yield
```

- **It works** on the original ESP32: counting pulses, ADC, waking the main processor, and `gpio.Pin` objects that both processors use at the same time. On a board, 11,700 generated programs gave the same results as the VM.
- **Cost:** about 4 KB of flash and 2 KB of RTC memory, only in firmwares that enable it.
- **Programs are small:** a pulse counter needs 316 bytes, and by our calculation about 32 µs per run.
- **Not checked yet:** the current consumption, and I2C with a real sensor.
- **Prepared, in case you want it:** the envelope, tests for the CI, a tutorial, a version for ESP-IDF 6.1.1, and a smaller first PR with only the firmware part. See [the list](docs/ulp.md#what-is-prepared).

All numbers, tests, limits and alternatives: [`docs/ulp.md`](docs/ulp.md).

## State machines: a package instead of the syntax

Thank you for the answer to Q15. There will be no syntax. As you suggested, there is now a package in pure Toit: [`close2/toit-statemachine`](https://github.com/close2/toit-statemachine). It isn't published yet.

```toit
class Closed extends DoorState:
  open: become (Opened Time.now)

class Opened extends DoorState:
  since/Time                        // Only exists while the door is open.
  constructor .since:
  enter: after --s=30:: become Closed
  close: become Closed
```

- **Your points:** it needs no change of the compiler, timers don't need a task while they wait, and most restrictions of the syntax are gone, as states are normal classes.
- **Tried with toit-mdns:** the state manager with the package has the same behavior on the network, and doesn't have three bugs of the original. It isn't shorter. Numbers: [`docs/statemachine-package.md`](docs/statemachine-package.md).
- **Tried with your MQTT rewrite:** the client and the broker, with MQTT 5, in the branch [`mqtt/statemachine`](https://github.com/close2/mqtt/compare/mqtt/24-delivery-references...mqtt/statemachine). Only for comparing, not a PR. The states are easier to follow, and all tests pass. But it is about 20 % slower for each message, 5 to 9 KB larger, and not shorter, as most of the code isn't about states. We would keep your monitors there. [Numbers](docs/statemachine-package.md#tried-with-mqtt).
- **The attempt improved the package:** it fixed a deadlock, and state machines now survive when the memory runs out for a while ([PRs](https://github.com/close2/toit-statemachine/pulls), not merged yet).
- **Two general improvements of the compiler** came out of it: [#3849](https://github.com/toitlang/toit/pull/3849). Small getters are inlined, and after `if x:` the compiler knows that `x` isn't null. Walking a linked list takes a quarter to 40 % of the time, inserting into a tree 60 %, and programs get 0.4 to 0.8 % smaller. With `-O2`, inlined methods don't appear in stack traces. With `-O1`, they are complete.
- **Please look at these first:** with `-O2` the compiler can remove code that is needed, on master. [#3852](https://github.com/toitlang/toit/pull/3852), [#3578](https://github.com/toitlang/toit/pull/3578) and [#3579](https://github.com/toitlang/toit/pull/3579) fix that. [#3620](https://github.com/toitlang/toit/pull/3620) fixes wrong values and crashes at every optimization level, if a lambda changes a parameter of a block.

## `catch` clauses for `try`: is this what you had in mind?

In ["The future of Toit"](https://toit.io/blog/future-of-toit/) you write that you want a better way to handle exceptions, and that the design is open. We made a prototype to have something concrete to discuss. It isn't a PR:

```toit
try:
  connect
catch e/HttpError if e.status == 503:
  retry
catch e:
  print "failed: $e"
finally:
  close
```

- Exceptions that no clause matches continue with their original stack trace. `return`, `break` and `continue` work in the handlers. `catch` isn't reserved, and the function `catch` still works.
- About 400 lines in the compiler, no change of the VM. It is slightly faster than `catch:`, but takes 9 bytes more for each use, and about 30 more with a condition.
- This is mostly the syntax of Java. **Two shorter forms** work in a second prototype. They are as fast, and take up to 13 bytes more than the same code today, or about 40 with a condition:

```toit
fetch url -> string?:
  return (client.get url).body
catch e:                                // Protects the whole method, without `try`.
  return null

port := int.parse text catch: 8080      // A fallback for an expression.
```

**Q24:** is this the direction you want, and should the `if` conditions be part of it, or only types? Do you like one of the shorter forms? A short "no" is fine, too. Details: [`docs/try-catch.md`](docs/try-catch.md).

## Cameras on the ESP32 (`dvp`)

[#3437](https://github.com/toitlang/toit/pull/3437) makes the ESP32-CAM work (Q13). The firmware only receives the frames. Everything about the sensor and the board is in a package written in Toit, [`esp32-cam`](https://github.com/toit-pkg/toit-esp32-cam):

```toit
camera := Camera --pins=PinConfig.AI-THINKER --frame-size=FRAMESIZE-VGA
camera.start
camera.capture: | frame/Frame |
  print "$frame.bytes.size bytes"  // Not copied; only valid in this block.
```

- **It works** on an ESP32-CAM with an OV2640 sensor, as JPEG and with raw pixels. Two other ESP32 boards passed a loopback test. Tested again on 2026-12-28 with the new API: 31 minutes of live video with 29,358 pictures, none damaged, no memory lost.

| JPEG, on the ESP32-CAM | Frames per second | Dropped |
|---|---|---|
| 320x240 | 50 | 0 |
| 640x480 | 25 | 0 |
| 1600x1200 | 12.5 | 0 |
| 640x480, as live video over Wi-Fi | about 23 | not measured |

- **Cost:** about 9 KB of flash. While the camera runs, 35 KB of internal RAM on the original ESP32. Larger pictures need PSRAM.
- **Easier to review than it looks:** GitHub shows many files, because the PR contains #3436 (ESP-IDF 6.1.1), which has to be merged first. The camera support itself is [17 files](https://github.com/close2/toit/compare/esp-idf-6.1.1...esp32-dvp).
- **Not tested with a camera:** the ESP32-S3 and the ESP32-P4. The P4 is switched off by default.

All numbers, design decisions, tests and what is missing: [`docs/camera.md`](docs/camera.md).

## Artemis, cellular and envelopes

New on 2026-12-24, from the first audit of these repositories. Each fix has a test that fails without it, except for the envelopes. The device fixes #1266 to #1270 were also tested on an ESP32. The others didn't run on a device or with a real modem yet.

- **Interrupt watchdog:** you closed [envelopes#117](https://github.com/toitlang/envelopes/pull/117), and will remove `CONFIG_ESP_INT_WDT=n` in `toitlang/toit` instead. That is better than our fix. Afterwards, the patches of the variants in `toitlang/envelopes` must be updated, since that line is part of their context (also in [envelopes#118](https://github.com/toitlang/envelopes/pull/118)); we can do that.
- **Artemis, device:** [#1265](https://github.com/toitware/artemis/pull/1265) (a container without triggers ends Artemis at every start), [#1266](https://github.com/toitware/artemis/pull/1266) (a container that can't start does the same), [#1267](https://github.com/toitware/artemis/pull/1267) (`artemis.reboot` sleeps instead, or hangs), [#1268](https://github.com/toitware/artemis/pull/1268) (a container that fills the RTC memory or the flash).
- **Artemis, CLI:** [#1272](https://github.com/toitware/artemis/pull/1272) (during a migration, a device can get the pod of another group), [#1273](https://github.com/toitware/artemis/pull/1273) (a container is compiled for the wrong SDK), [#1277](https://github.com/toitware/artemis/pull/1277) (extracted images ignore the partition table of the pod).
- **cellular:** [#54](https://github.com/toitware/cellular/pull/54) (failed connects use up all sockets), [#55](https://github.com/toitware/cellular/pull/55) (the network ends the data connection), [#56](https://github.com/toitware/cellular/pull/56) (the modem doesn't answer any more). These need a test with a real modem.

Six of the Artemis PRs conflict with your open stack: #1267, #1271, #1272, #1274, #1275, #1276. Tell us which should go first; we adapt ours if you prefer.

New: [artemis#1278](https://github.com/toitware/artemis/pull/1278) (a device without a watchdog never left the safe mode), and for cellular [#61](https://github.com/toitware/cellular/pull/61) (SIM800L and Air780E: no connection works after the network ended the data connection), [#60](https://github.com/toitware/cellular/pull/60) (a restart of the ESP32 turned a running SIM800L off) and [#59](https://github.com/toitware/cellular/pull/59) (SARA-R4: refused connections use up all sockets). The ones for cellular were only tested with simulated modems.

## Newest fixes in the SDK

New on 2026-12-25, most important first:

- **[#3798](https://github.com/toitlang/toit/pull/3798), compiler, wrong code without an error:** if a class overrides a field of a mixin and uses `super` in it, it reads a wrong object or writes outside of its object. In the constructor of a mixin, `field = method` lost the value. No RAM; programs that don't do this don't change.
- **[#3802](https://github.com/toitlang/toit/pull/3802), compiler, types of mixins:** the type checker used the return type of the superclass's method if a mixin overrides it. It rejected correct programs, and the optimizer removed type checks that were needed. The bytecodes of 666 ordinary programs don't change.
- **[#3795](https://github.com/toitlang/toit/pull/3795), deep sleep:** `esp32.deep-sleep` and `esp32.reset` sometimes returned, so the device stayed awake. It happens if the other core starts a garbage collection at the same moment. Tested on two boards: 14 of 600 deep sleeps were lost without the fix. With little free memory, 226 of 800 ended in a crash and an immediate restart instead. With the fix, neither happened. It costs 24 bytes of flash and no RAM.
- **[#3804](https://github.com/toitlang/toit/pull/3804), services:** if several tasks of a process opened clients of the same provider at the same time, the provider could keep some of them open after the process had ended. A network or a peripheral then stayed in use until the device restarted.
- **[#3793](https://github.com/toitlang/toit/pull/3793), I2C and SPI registers:** if two tasks write registers of the same device while the bus is busy, one write was lost and the other was sent twice, without an error.
- **[#3782](https://github.com/toitlang/toit/pull/3782), out of memory:** a failed allocation in a task of the SDK ended the process, or left another task waiting forever. A program with HTTPS, a service and 13 tasks that runs out of memory all the time stopped after about 30 seconds. With this PR and the ones based on it, it ran for 50 minutes on two boards, without a restart. This is a big one (it changes `catch`, monitors and the broker) and needs [#3631](https://github.com/toitlang/toit/pull/3631) first. **Six more PRs are based on it.** They are ready, but we only open them when this one is merged, so that you don't see its commits six times. Tell us if you want them earlier.
- **[#3780](https://github.com/toitlang/toit/pull/3780), stack overflow:** a block or lambda that pushes many values could write over the end of its stack after a garbage collection, and crash the device. v2.0.0 has this error, too. Rare; independent of the others.
- **Also for little memory:** [#3783](https://github.com/toitlang/toit/pull/3783) (the result of a remote call got lost, so that for example the Wi-Fi stayed on), and [#3784](https://github.com/toitlang/toit/pull/3784) (`Container.stop` returned before the resources were released, so that Bluetooth was still in use).
- **[#3781](https://github.com/toitlang/toit/pull/3781), speed:** lists with more than 500 elements are 15% faster on the ESP32, and faster than in v2.0.0 again.
- **[#3772](https://github.com/toitlang/toit/pull/3772), VM, devices with two cores:** if two processes ran out of memory at the same time, one of them failed although there was enough garbage. If that was the system process, the device restarted. A new test fails in 10 of 10 runs on `master`. On two boards, 229 of 480 attempts failed without the fix, and none with it. It costs 4 bytes of RAM and 160 bytes of flash. The test of [#3466](https://github.com/toitlang/toit/pull/3466) is now reliable, too.
- **[esp-idf#146](https://github.com/toitware/esp-idf/pull/146), buckets on the ESP32:** a reset or a power loss at the wrong moment while a flash bucket is updated could lose the new **and** the old value. The main part is a fix that Espressif already has (0298f2c99fca). Tested on two boards with 1468 resets: 19 lost values without the fix, none with it. It costs 48 bytes of flash. It needs a new submodule commit in the SDK, together with the other PRs for `patch-head-5.4.2` (#140 to #145). Tested in a simulation with the real NVS sources, not on a board yet.
- **[#3769](https://github.com/toitlang/toit/pull/3769), flash:** losing power while a container is uninstalled could leave one that looks valid but crashes the device at every start. Tested in a simulation, and with 1151 resets on two boards.
- **[#3768](https://github.com/toitlang/toit/pull/3768), host:** losing power during an upgrade could delete all containers and buckets.
- **Artemis:** losing power could cost a page of older messages ([artemis#1281](https://github.com/toitware/artemis/pull/1281)), and a container with a missing image was never installed again ([artemis#1280](https://github.com/toitware/artemis/pull/1280)).
- **[#3759](https://github.com/toitlang/toit/pull/3759), flash:** writing too much with a `ContainerImageWriter`, for example with a download that is longer than announced, damaged the region behind the image. Tested on a board.
- **[#3763](https://github.com/toitlang/toit/pull/3763), TLS on the ESP32:** if a handshake failed because the memory was full, it kept the only token. No TLS connection worked after that, until the program ended. Tested on a board.
- **[#3756](https://github.com/toitlang/toit/pull/3756), memory:** every `throw` needed a free block of 2 KB. Without it, the program got `OUT_OF_MEMORY` instead of `DEADLINE_EXCEEDED` or `CANCELED`, and each `throw` took 270 ms. It now needs a few hundred bytes. Tested on a board.
- **[#3758](https://github.com/toitlang/toit/pull/3758), BLE:** closing an adapter that is still starting restarted the device. Tested on a board.
- **[#3762](https://github.com/toitlang/toit/pull/3762), peripherals:** if a constructor (GPIO, RMT, I2S, I2C, ...) ran out of memory, the pin stayed in use until the next restart. Tested on a board, with more than 4500 failed allocations. New on 2026-12-26: the first version kept memory if a program tried again and again to open a peripheral that is in use; this is corrected.
- **[#3812](https://github.com/toitlang/toit/pull/3812), TLS with little memory:** a handshake that ran out of memory reported an unknown root certificate. Now it reports the lack of memory. A refused certificate is still always refused: about 90000 handshakes with failing allocations were tried, on the host. Please merge [#3484](https://github.com/toitlang/toit/pull/3484) and [#3438](https://github.com/toitlang/toit/pull/3438) first.
- **[#3813](https://github.com/toitlang/toit/pull/3813), networks:** `on-closed` of a network was never called if the process that provides it stopped, so a program could wait forever.
- **[#3798](https://github.com/toitlang/toit/pull/3798), mixins, changed on 2026-12-26:** a class got the wrong field if its superclass applies the same mixin. The compiler now copies the few mixin methods that access such fields directly. Other programs don't change. This is a larger change in `mixin.cc` than before.
- **[#3814](https://github.com/toitlang/toit/pull/3814), compiler:** `a[block] += 1` was accepted and gave the operators a wrong value, and `if x := block:` crashed the compiler.
- **Windows, new on 2026-12-26:** `set-timezone` ignored most of its rules, so Sydney was wrong by 10 to 11 hours ([#3815](https://github.com/toitlang/toit/pull/3815)), and a program that failed with an exit code like 256 looked successful ([#3816](https://github.com/toitlang/toit/pull/3816)). The test of [#3676](https://github.com/toitlang/toit/pull/3676) did nothing in the test suite; now it runs. We also ran the complete test suite with all our PRs on Windows 11: no new failure.
- **[#3794](https://github.com/toitlang/toit/pull/3794), C API:** messages to a removed handler used freed memory. `on_removed` is now called after the last callback of the handler has returned, usually on a thread of the VM. C code that frees its data right after `toit_msg_remove_handler` must change. The text in `toit.h` describes it.
- **Smaller ones:** `bonded-peers` read beyond its buffer if nothing uses bonding ([#3757](https://github.com/toitlang/toit/pull/3757)), and the profiler kept the scheduler busy after `uninstall` ([#3760](https://github.com/toitlang/toit/pull/3760)). Empty input for the run-length encoders of zlib ([#3791](https://github.com/toitlang/toit/pull/3791)), weak maps that kept growing with new keys ([#3799](https://github.com/toitlang/toit/pull/3799)), rounding errors in `FixedPoint` ([#3792](https://github.com/toitlang/toit/pull/3792)), a compiler crash if a name comes from three or more imports ([#3805](https://github.com/toitlang/toit/pull/3805)), a crash on the host if the standard input is opened again ([#3796](https://github.com/toitlang/toit/pull/3796)), and an RMT channel that could never read again after one read failed to start ([#3807](https://github.com/toitlang/toit/pull/3807), tested on two boards). Closed peripherals now all give the error `CLOSED` ([#3808](https://github.com/toitlang/toit/pull/3808)). This changes the error of the pulse counter and of `rmt.Encoder`, which was `ALREADY_CLOSED`. Also new: a limit for `--max-files` of flash and SD cards ([#3809](https://github.com/toitlang/toit/pull/3809), not tested on a board), container names that end in `/` ([#3810](https://github.com/toitlang/toit/pull/3810)), and multiline strings in files with a lone carriage return ([#3811](https://github.com/toitlang/toit/pull/3811)).
- **[#3761](https://github.com/toitlang/toit/pull/3761), only a test:** `dns-test` sometimes failed in the CI on Windows. Merging it early avoids red runs for the other PRs.
- **BLE:** if a scan, a write or a connection was interrupted by a timeout, the next one got the wrong result, and connections stayed open ([#3775](https://github.com/toitlang/toit/pull/3775), after [#3636](https://github.com/toitlang/toit/pull/3636), [#3693](https://github.com/toitlang/toit/pull/3693) and [#3758](https://github.com/toitlang/toit/pull/3758)). Tested on two boards.
- **Smaller ones:** an invalid certificate was reported as a lack of memory ([#3776](https://github.com/toitlang/toit/pull/3776)). `toit pkg install lis3dh` and four other names never worked ([#3774](https://github.com/toitlang/toit/pull/3774)). Redirected standard streams on Windows ([#3777](https://github.com/toitlang/toit/pull/3777)). Multicast sockets that can't join ([#3773](https://github.com/toitlang/toit/pull/3773)), a UART that used all CPU time ([#3779](https://github.com/toitlang/toit/pull/3779)), and an RMT sync manager with closed channels ([#3778](https://github.com/toitlang/toit/pull/3778)). Booleans can be keys of maps and elements of sets ([#3591](https://github.com/toitlang/toit/pull/3591), updated).
- **Artemis:** a firmware update could stop the container that its own connection needs ([artemis#1282](https://github.com/toitware/artemis/pull/1282)).
- **Packages:**
  - [toit-lockfile#4](https://github.com/toitware/toit-lockfile/pull/4): a held lock could look abandoned.
  - [toit-partition-table-esp32#49](https://github.com/toitware/toit-partition-table-esp32/pull/49): the firmware tool put an app partition without an offset at an address where it can't start, and refused the tables that come with the ESP-IDF. A release of the package is needed for the SDK.
  - [dbc#3](https://github.com/toitware/dbc/pull/3): wrong values for big-endian and multiplexed CAN signals.
  - [mcp2518fd-driver#15](https://github.com/toitware/mcp2518fd-driver/pull/15): CAN messages overtook each other on a busy bus. Only simulated: please test it if you have the hardware.
  - [toit-mustache#19](https://github.com/toitware/toit-mustache/pull/19): indentation, and 50 times less allocated memory for big tables.
  - [pkg-tar#32](https://github.com/toitlang/pkg-tar/pull/32), updated: long targets of links.
- **Updated, with more fixes:** [#3740](https://github.com/toitlang/toit/pull/3740) (interrupted `accept`), [#3736](https://github.com/toitlang/toit/pull/3736) (errors in more tools), [#3667](https://github.com/toitlang/toit/pull/3667) (late BLE replies were used for the next request), [#3660](https://github.com/toitlang/toit/pull/3660) (canceled CoAP observations), [#3526](https://github.com/toitlang/toit/pull/3526) (the Wi-Fi memory check refused too often), [#3566](https://github.com/toitlang/toit/pull/3566) (ESP-NOW after a failed allocation), [#3636](https://github.com/toitlang/toit/pull/3636) (`close` after a timeout), [#3573](https://github.com/toitlang/toit/pull/3573) (baud rate of 0).

New on 2026-12-24, most important first:

- **[#3697](https://github.com/toitlang/toit/pull/3697), compiler:** the initial value of a global with a type isn't checked. With `-O1` and `-O2`, the program then reads and writes behind the object, without an error. It can make programs fail that had a wrong type without noticing.
- **[#3699](https://github.com/toitlang/toit/pull/3699), memory:** an application that uses up its memory could still restart the ESP32, also with #3530. In QEMU, 5 of 6 runs restarted before, and 0 of 6 after.
- **[#3723](https://github.com/toitlang/toit/pull/3723), TLS on the ESP32:** `--root-certificates` never works for servers with an elliptic curve certificate ("Unknown root certificate"). All variants except the ESP32-S2 are affected. The cause is a wrong macro name in the ESP-IDF. The fix disables an option that Toit doesn't use, and saves 3392 bytes of flash. Tested in QEMU, not on a board.
- **[#3726](https://github.com/toitlang/toit/pull/3726), TLS:** two tasks that write to the same TLS socket broke the connection; with AES-CBC, data got lost without an error. After a failed write (for example a timeout), the session is now closed with these suites, too.
- **TLS, smaller ones:** records of up to 16 KB ([#3722](https://github.com/toitlang/toit/pull/3722)), one connection too many for every second HTTPS request if the server doesn't resume sessions ([#3725](https://github.com/toitlang/toit/pull/3725)), handshake messages with a split header ([#3724](https://github.com/toitlang/toit/pull/3724)), and the key size of ChaCha20-Poly1305 ([#3721](https://github.com/toitlang/toit/pull/3721)).
- **[#3740](https://github.com/toitlang/toit/pull/3740), networks from a service (cellular, Ethernet):** if a read was interrupted by a timeout or a cancelation, the bytes that the provider had already read got lost. The next read continued behind them, without an error. [cellular#62](https://github.com/toitware/cellular/pull/62) fixes the same for data that the modem already handed out. There, an interrupted command could also switch off the u-blox modem or close all connections. Tested on the host with a simulated modem, not with a real one.
- **[#3695](https://github.com/toitlang/toit/pull/3695):** lists with more than 500 elements can be stored in buckets, and sent to services.
- **[#3704](https://github.com/toitlang/toit/pull/3704), your decision:** a second `net.open` now finds the Ethernet provider if the first one was too early. The first one still fails with "wifi ssid not provided". Should `net.open` wait? That would slow down programs that use WiFi, so for now the documentation points to `ethernet.open`.
- **[#3692](https://github.com/toitlang/toit/pull/3692), [#3693](https://github.com/toitlang/toit/pull/3693), BLE:** wrong values after an abandoned read, and a discovery that never ends. Both were tested on boards.
- **Allocator:** [esp-idf#143](https://github.com/toitware/esp-idf/pull/143) (making an allocation smaller fails when the memory is full) and [esp-idf#144](https://github.com/toitware/esp-idf/pull/144) (clearing memory with interrupts disabled). [#3705](https://github.com/toitlang/toit/pull/3705) is the same for the EC618's copy.
- **Timeouts:** `with-timeout --ms=int.MAX` and very long sleeps ended at once ([#3712](https://github.com/toitlang/toit/pull/3712)).
- **DNS:** TXT records with more than 255 bytes were cut without an error ([#3715](https://github.com/toitlang/toit/pull/3715)).
- **Services:** a close that a busy provider refuses was lost, and the resource stayed open ([#3713](https://github.com/toitlang/toit/pull/3713)).
- **Services:** if `install`, `uninstall` or a close was interrupted, services stayed registered and resources stayed open ([#3739](https://github.com/toitlang/toit/pull/3739)). The same kind of problem in the MQTT client: [mqtt#135](https://github.com/toitware/mqtt/pull/135).
- **Comparisons:** `==` of durations, times, sets and bignums threw for other types ([#3716](https://github.com/toitlang/toit/pull/3716)). The compiler then no longer warns about `duration == 5`.
- **Host:** empty environment variables for subprocesses ([#3714](https://github.com/toitlang/toit/pull/3714)), and `pipe.fork --stdout=stream` ignored the stream ([pkg-host#112](https://github.com/toitlang/pkg-host/pull/112)).
- **HTTP server:** it hung if a handler closed it ([pkg-http#192](https://github.com/toitlang/pkg-http/pull/192)), and answered with 500 for empty files ([pkg-http#193](https://github.com/toitlang/pkg-http/pull/193)).
- **`tcpip-rebased`:** a refusing DHCP server led to a loop at network speed ([#3717](https://github.com/toitlang/toit/pull/3717)).
- **Package manager:** packages on GitLab can't be installed ([#3709](https://github.com/toitlang/toit/pull/3709)). `toit pkg install` did nothing if the lock file has another hash ([#3706](https://github.com/toitlang/toit/pull/3706)) or if a constraint was changed in `package.yaml` ([#3711](https://github.com/toitlang/toit/pull/3711)), and the program was built with the old files. A pre-release of a new major version stopped everybody from installing the package ([#3708](https://github.com/toitlang/toit/pull/3708)). Damaged lock files get a clear message ([#3707](https://github.com/toitlang/toit/pull/3707)). An empty `dependencies:` in `package.yaml` no longer crashes ([#3728](https://github.com/toitlang/toit/pull/3728)).
- **Watchdog:** closing an old, stopped watchdog also removed the new one with the same ID, so a program that hangs wasn't restarted ([toit-watchdog#19](https://github.com/toitware/toit-watchdog/pull/19)).
- **Windows, tested on a real Windows 11:** received UDP datagrams could have the address of the next sender, so a server answered the wrong clients ([#3734](https://github.com/toitlang/toit/pull/3734)). `toit compile` and `toit analyze` failed for all paths with non-ASCII characters, for example below `C:\Users\Jörg` ([#3729](https://github.com/toitlang/toit/pull/3729)); the language server also needs [pkg-fs#19](https://github.com/toitlang/pkg-fs/pull/19) for them. Both problems are in v2.0.0, too. Less urgent: `PATH` and `Path` are the same variable ([#3731](https://github.com/toitlang/toit/pull/3731)), localized texts for closed connections ([#3730](https://github.com/toitlang/toit/pull/3730)), handles of finished subprocesses ([#3733](https://github.com/toitlang/toit/pull/3733)), OneDrive files that were reported as links ([#3732](https://github.com/toitlang/toit/pull/3732)), and junctions ([#3735](https://github.com/toitlang/toit/pull/3735)).
- **Windows:** serial ports above COM99, and usable results of `file.readlink` ([#3720](https://github.com/toitlang/toit/pull/3720)). **EC618:** `--output-format json` printed other lines, too ([#3719](https://github.com/toitlang/toit/pull/3719)).
- **Jaguar:** `jag run` stopped the containers that are part of the user's own envelope ([jaguar#740](https://github.com/toitlang/jaguar/pull/740)); `jag firmware update --device other` changed the default device ([jaguar#741](https://github.com/toitlang/jaguar/pull/741)); `jag container uninstall jaguar` made the device unreachable until a reset ([jaguar#742](https://github.com/toitlang/jaguar/pull/742)).
- **HTTP server:** if a handler refuses an upload, the client got "connection reset by peer" instead of the answer ([pkg-http#194](https://github.com/toitlang/pkg-http/pull/194)). **Jaguar needs a release of pkg-http** with this and [pkg-http#181](https://github.com/toitlang/pkg-http/pull/181): without #181, a laptop that disappears during `jag run` blocks the device.
- **CI and releases:** "Re-run failed jobs" turned failed flaky tests green without running a test ([#3710](https://github.com/toitlang/toit/pull/3710)). Homebrew never got a release of Toit ([homebrew-toit#18](https://github.com/toitlang/homebrew-toit/pull/18)); **after merging it, please enable the workflow again**, since GitHub has disabled it. The signing action signs only the first of several files on Linux and macOS ([action-sign-server#29](https://github.com/toitlang/action-sign-server/pull/29)).
- **Smaller ones for releases and tools:** the release workflows notice missing cross-compilation files, and Debian's `apt` updates from a release candidate to the release ([#3737](https://github.com/toitlang/toit/pull/3737)). An envelope build with failed variants is no longer green ([envelopes#119](https://github.com/toitlang/envelopes/pull/119)). Two SDKs in one Windows job ([action-setup#12](https://github.com/toitlang/action-setup/pull/12)). The firmware tool reports damaged files, and warns if the second OTA partition is too small ([#3736](https://github.com/toitlang/toit/pull/3736)). `jag` gives up after a minute instead of 15 if the device disappears during an upload ([jaguar#743](https://github.com/toitlang/jaguar/pull/743)). The heap statistics count free blocks correctly, which also saves 121 bytes of IRAM ([esp-idf#145](https://github.com/toitware/esp-idf/pull/145)).
- **[toit-m5stack-core2#16](https://github.com/toitware/toit-m5stack-core2/pull/16):** the battery of 390 mAh is charged with 1320 mA. Please look at this one soon if you have such a device.

`tcpip-rebased` also needs [#3586](https://github.com/toitlang/toit/pull/3586): without it, the compiler crashes for `tcpip-dhcp-test` with `-O2`.

**Code generators:** nine PRs for valid documents that were rejected, patterns with exponential time, and generated programs that don't compile: [toit-json-schema#12](https://github.com/toit-pkg/toit-json-schema/pull/12), [toit-json-schema#13](https://github.com/toit-pkg/toit-json-schema/pull/13), [toit-json-schema#14](https://github.com/toit-pkg/toit-json-schema/pull/14), [toit-json-schema#11](https://github.com/toit-pkg/toit-json-schema/pull/11), [toit-gen#16](https://github.com/toit-pkg/toit-gen/pull/16), [toit-gen#17](https://github.com/toit-pkg/toit-gen/pull/17), [toit-gen#18](https://github.com/toit-pkg/toit-gen/pull/18), [toit-openapi#10](https://github.com/toit-pkg/toit-openapi/pull/10), [toit-openapi#9](https://github.com/toit-pkg/toit-openapi/pull/9). In `toit-json-schema`, merge #13 before #14. Your own [toit-chatbot#1](https://github.com/floitsch/toit-chatbot/pull/1) and [toit-device-bot#7](https://github.com/floitsch/toit-device-bot/pull/7) compile again; they weren't tried with the real service.

We also opened 48 PRs in packages of other authors, mostly drivers with wrong values. They need nothing from you; the list is in [STATUS.md](STATUS.md).

## Editors and toitdoc

New on 2026-12-24, tested with VS Code on Linux:

- **[ide-tools#298](https://github.com/toitware/ide-tools/pull/298), please look at this first:** VS Code can freeze for seconds to minutes when you press Enter after a line with block parameters. The fix is one regular expression.
- [ide-tools#299](https://github.com/toitware/ide-tools/pull/299): Run, Watch and Flash fail with spaces in paths and quotes in Wi-Fi names (also fixes [#187](https://github.com/toitware/ide-tools/issues/187)). [ide-tools#300](https://github.com/toitware/ide-tools/pull/300): language servers that are never stopped or don't start again. [ide-tools#301](https://github.com/toitware/ide-tools/pull/301): Vim.
- [ide-tools#297](https://github.com/toitware/ide-tools/pull/297): valid code was highlighted wrongly. The copies are [web-toitdocs#346](https://github.com/toitware/web-toitdocs/pull/346) and [npm-packages#42](https://github.com/toitware/npm-packages/pull/42); merge them afterwards.
- [web-toitdocs#345](https://github.com/toitware/web-toitdocs/pull/345): one of six search results for methods led to the wrong place. [web-toitdocs#344](https://github.com/toitware/web-toitdocs/pull/344): missing documentation.

## Package registry

[toitware/tpkg#135](https://github.com/toitware/tpkg/pull/135) (server) and [toitlang/tpkg#62](https://github.com/toitlang/tpkg/pull/62) update go-git, go-billy and x/crypto, which have published security advisories. **After merging #135, please deploy the server again.** We didn't build the docker image, and tested nothing against pkg.toit.io.

Bugs: if two packages are registered at the same time, one of them isn't registered ([tpkg#137](https://github.com/toitware/tpkg/pull/137)). The documentation of packages is missing if the cache is on another file system than `/tmp` ([tpkg#136](https://github.com/toitware/tpkg/pull/136)). The page of an unknown package is empty, and on phones the start page is, too, if the server can't be reached ([web-tpkg#113](https://github.com/toitware/web-tpkg/pull/113)).

Not fixed: 7 of 237 packages are registered with two spellings, for example `nilwes/LIS3DH` and `nilwes/lis3dh`. `toit pkg install lis3dh` then fails with "Multiple packages found". The older entries could be removed from the registry.

## Documentation

New on 2026-12-24. We compiled all code blocks of docs.toit.io, of the toitdocs and of the READMEs, and ran those that run without hardware. Only text and example programs change, so these are easy to merge: [web-docs#608](https://github.com/toitware/web-docs/pull/608) (language guide), [web-docs#609](https://github.com/toitware/web-docs/pull/609) (tutorials; for example, one lost connection broke the chat for all users), [toit#3694](https://github.com/toitlang/toit/pull/3694) (toitdocs), and small README fixes in [pkg-cli#128](https://github.com/toitlang/pkg-cli/pull/128), [toit-supabase#35](https://github.com/toitware/toit-supabase/pull/35), [toit-resistance-to-temperature#7](https://github.com/toitware/toit-resistance-to-temperature/pull/7), [toit-si7006#11](https://github.com/toitware/toit-si7006/pull/11), [toit-cat24c32#5](https://github.com/toitware/toit-cat24c32/pull/5) and [toit-sensors#20](https://github.com/toitware/toit-sensors/pull/20).

## Ready to merge, low risk

A second review found no problems in these, and they don't depend on other PRs:

- [#3557](https://github.com/toitlang/toit/pull/3557) Fix assets of images with two word sizes
- [#3549](https://github.com/toitlang/toit/pull/3549) Fix check of the FIR state on 32-bit platforms
- [#3505](https://github.com/toitlang/toit/pull/3505) Fix rounding of floats with a precision of 10 or more
- [#3523](https://github.com/toitlang/toit/pull/3523) Reject text after a null character in float.parse
- [#3521](https://github.com/toitlang/toit/pull/3521) Move new-spaces to lower addresses, as intended
- [#3547](https://github.com/toitlang/toit/pull/3547) Validate the common name of X.509 certificates
- [#3572](https://github.com/toitlang/toit/pull/3572) Don't fold imprecise comparisons of integers and floats
- [#3575](https://github.com/toitlang/toit/pull/3575) Evaluate the expression of 'is any' checks
- [#3582](https://github.com/toitlang/toit/pull/3582) Start subprocesses with the default SIGPIPE behavior
- [#3555](https://github.com/toitlang/toit/pull/3555) Use the process's current directory for all file primitives
- [#3577](https://github.com/toitlang/toit/pull/3577) Don't block the VM when opening a FIFO
- [#3573](https://github.com/toitlang/toit/pull/3573) Send the break after the data of a UART on the host
- [#3467](https://github.com/toitlang/toit/pull/3467) Don't free a termination message twice when spawn runs out of memory
- [#3520](https://github.com/toitlang/toit/pull/3520) Skip characters and bitmaps that are outside of the canvas
- [#3504](https://github.com/toitlang/toit/pull/3504) Don't claim that a font contains characters that it doesn't have
- [#3539](https://github.com/toitlang/toit/pull/3539) Stop at the end of a font block when looking for a glyph
- [#3522](https://github.com/toitlang/toit/pull/3522) Use a compact table for CRCs
- [#3538](https://github.com/toitlang/toit/pull/3538) Fix changing the timezone from several processes
- [#3479](https://github.com/toitlang/toit/pull/3479) Fix leaks in fonts, storage regions and the C message API
- [#3478](https://github.com/toitlang/toit/pull/3478) Erase large flash areas in steps

#3504 and #3539 both add tests to `font-test.toit`: keep both. Most of the other PRs are independent, too. The exceptions are in [`docs/merge-order.md`](docs/merge-order.md).

## Better wait

| PR | why |
|---|---|
| [#3583](https://github.com/toitlang/toit/pull/3583), [#3584](https://github.com/toitlang/toit/pull/3584) | For Windows. Not compiled yet; wait for the CI. |
| [#3679](https://github.com/toitlang/toit/pull/3679), [#3680](https://github.com/toitlang/toit/pull/3680), [#3681](https://github.com/toitlang/toit/pull/3681), [#3682](https://github.com/toitlang/toit/pull/3682) | For the EC618 (deep sleep without wakeup, a second update, RS485) and the nRF5340 tool. They build, but we don't have these boards. The PRs have test programs; it would help if you could run them. |
| [#3663](https://github.com/toitlang/toit/pull/3663) | Changes how Ethernet connects. Needs a test with a real PHY; we don't have a board with one. |
| [#3558](https://github.com/toitlang/toit/pull/3558), [#3574](https://github.com/toitlang/toit/pull/3574), [#3685](https://github.com/toitlang/toit/pull/3685) | The macOS parts aren't compiled yet; wait for the CI. |

## Everything

- All open PRs with their state: [`STATUS.md`](STATUS.md)
- Order and conflicts: [`docs/merge-order.md`](docs/merge-order.md)
