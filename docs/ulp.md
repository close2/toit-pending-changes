# Toit code on the ULP of the ESP32 (`ulp.spawn`)

Everything we know about [toitlang/toit#3618](https://github.com/toitlang/toit/pull/3618), as of 2026-12-23. The PR is a draft that asks for feedback. It isn't meant to be merged as it is, and it isn't part of `pending/all`.

The original ESP32 has a small coprocessor, the ULP, that continues to run while the main processor is in deep sleep. The PR makes it possible to write its program inline in Toit:

```toit
import esp32
import esp32.ulp
import gpio

PULSES ::= ulp.Shared 0
PIN ::= gpio.Pin 27 --input --pull-up

main:
  // After a deep sleep this attaches to the program that is still running.
  program := ulp.spawn --period=(Duration --ms=5)::
    last := PIN.get
    while true:
      now := PIN.get
      if last == 1 and now == 0:
        PULSES.value++
        if PULSES.value == 100: ulp.wake-main
      last = now
      ulp.yield

  if program.error: throw program.error
  print "Pulses so far: $PULSES.value"
  ulp.enable-wakeup
  esp32.deep-sleep (Duration --h=1)
```

## How it works

- A pass in the compiler replaces each `ulp.spawn` with machine code for the ULP. There is no interpreter on the ULP, and no external assembler is needed.
- The code can use a subset of Toit: 16-bit integers, booleans, control flow, global functions without recursion, captured variables that don't change, and the objects `ulp.Shared`, `gpio.Pin`, `ulp.Adc` and `ulp.I2c`. The compiler reports an error for everything else.
- If a result doesn't fit into 16 bits, the program stops, and `Program.error` has the file and line. The result is never silently wrong.
- Both processors can use the same `gpio.Pin` at the same time.
- The program survives deep sleep and the end of the process that started it. The same `ulp.spawn` attaches to it again.

## Numbers

### Measured

| What | Result | Measured with |
|---|---|---|
| Flash for the ULP support in the firmware | about 4 KB (0x170310 instead of 0x16f2c0 bytes) | ESP-IDF 6.1.1 |
| Size of the firmware with the ULP | 0x163cf0 bytes, 14% of the app partition is free | ESP-IDF 5.4.2 (the PR) |
| RTC memory that is reserved | 2 KB, for code and variables | configuration |
| `ulp.spawn`, starting a program | 17 ms | early version, ESP-IDF 6.1.1 |
| `ulp.spawn`, attaching after a deep sleep | 16 ms | early version, ESP-IDF 6.1.1 |
| Stopping a program that is in an endless loop | 0.9 ms | early version, ESP-IDF 6.1.1 |
| Size of the compiler pass | about 2,300 lines of C++ | - |

The three times are single measurements on one board.

### Size and speed of typical programs

The size is that of the image that the compiler of the PR generates. It includes the header of 40 bytes and the variables. The time is **calculated, not measured on a board**: we ran the programs in the simulator of the tests, and added up the cycles that Espressif documents for each instruction, at the nominal 8 MHz. The real clock differs by several percent.

| Program | Size | Longest run between two `ulp.yield` |
|---|---|---|
| Only `ulp.yield` in a loop | 136 bytes | 10 µs |
| Pulse counter (the example above) | 316 bytes | 32 µs |
| Pulse counter and supervision of a voltage (`examples/ulp.toit`) | 424 bytes | 43 µs, plus the time of the ADC |
| Read a 16-bit value from an I2C device | 540 bytes | about 1 ms |

With a period of 5 ms, the pulse counter is active for about 0.6% of the time. The I2C bus runs at roughly 50 kbit/s.

### Current consumption: not measured

The datasheet of the ESP32 has these values for deep sleep. We haven't checked them:

| State | Current |
|---|---|
| RTC timer and RTC memory | 10 µA |
| ULP takes ADC samples, active for 1% of the time | 100 µA |
| ULP is always on | 150 µA |

## What was tested

- **On an ESP32, with the PR (ESP-IDF 5.4.2):** the four programs `tests/hw/esp32/ulp-*.toit`. They cover deep sleep and wakeup, attaching to a running program, shared pins, the ADC, and overflows. One of them runs 11,700 generated ULP programs and compares all results with those of the normal VM. All results were correct.
- **On the host:** the new tests run the generated code in a simulator and check the error messages of the compiler. Together with the related existing tests, 605 of 605 passed.
- **With ESP-IDF 6.1.1 (on top of `pending/all`):** the same four programs passed on a board. The firmwares for the standard ESP32 and the ESP32-C3 build.

Not tested: I2C with a real device, the current consumption, and firmwares for other chips with the PR itself.

## What is missing

We would do all of this if there is interest. The state is in [`STATUS.md`](../STATUS.md), task `ulp-spawn-missing-parts`.

- I2C with a real sensor. So far only the levels of the bus and the missing acknowledgment without a device were checked.
- Current consumption in deep sleep.
- A prepared envelope, or the ULP in the standard firmware.
- Hardware tests in the CI. The output of two programs is still checked by hand.
- Documentation: a tutorial, a release note, and a note in the documentation of `gpio.Pin`.
- ESP-IDF 6.1.1: small adjustments between #3618 and #3436. The conflicts with other PRs are in [`merge-order.md`](merge-order.md).
- Splitting it into smaller PRs (firmware part, compiler part).

Known limits:

- Only the original ESP32. The ESP32-S2 and S3 have a similar coprocessor and also a RISC-V one, the ESP32-C6 only a RISC-V one. They would need their own code generator.
- No multiplications or divisions.
- Only the pins 0, 2, 4, 12-15, 25-27 and 32-39.
- While a program runs, `Pin.wait-for` can't wait for an edge on a shared pin.
- A program must fit into the 2 KB, together with its variables.

## Alternatives we looked at

| Alternative | Why not |
|---|---|
| Only load programs that were written with an assembler or in C | Much smaller, and could be done on its own. But there is no C compiler from Espressif for this coprocessor, and the code isn't checked together with the Toit program. |
| A library that builds the machine code on the device | Needs no change in the compiler, but the program isn't Toit code. |
| A bytecode interpreter on the ULP | Needs a large part of the little memory, and the ULP would be active for longer. |
| The native compiler (`native-*` branches) | Still needs the heap, the GC and the scheduler. A program of three lines gave an image of 25 KB. |

The branch `floitsch/ulp` has an early loader for the same coprocessor, and [#2696](https://github.com/toitlang/toit/issues/2696) is the related issue.

## Trying it

Build an envelope from the branch [`close2/toit:ulp-spawn-rfc`](https://github.com/close2/toit/tree/ulp-spawn-rfc) with these options in `sdkconfig.defaults`:

```
CONFIG_ULP_COPROC_ENABLED=y
CONFIG_ULP_COPROC_TYPE_FSM=y
CONFIG_ULP_COPROC_RESERVE_MEM=2048
```

With other firmwares `ulp.spawn` throws "ULP_UNSUPPORTED". The programs must be compiled with the SDK of the same branch.
