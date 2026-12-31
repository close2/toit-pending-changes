# The package `statemachine`

State as of 2026-12-31. Toit won't have a [syntax for state machines](statemachine.md), but a package in pure Toit is welcome (answer to Q15). It is in [`close2/toit-statemachine`](https://github.com/close2/toit-statemachine). The README there describes how to use it. This page has the comparisons, and what isn't done.

## Compared to the syntax

| | Syntax | Package |
|---|---|---|
| Change of the compiler and the tools | about 3,300 lines | none |
| Events | every method | methods with `event: ...`; a forgotten one throws `NOT_IN_EVENT` |
| `become` | leaves the method | doesn't: the state changes when the event is done |
| An event that an inner state doesn't handle | goes to the outer state | goes to the superclass |
| Resources of a state | closed by hand in `leave` | `own`, also if the state is never entered |
| Timers | `after` in an extension, one per state | `after`, any number, can be restarted |
| Independent states at the same time | no | `region` |
| States that are never entered | the compiler reports them | not reported |

64-bit host, `-O2`:

| | `monitor` | Syntax | Package |
|---|---|---|---|
| Memory for each machine | 64 B | 63 B | 86 B |
| ... that waits with `after` | - | 82 B | 178 B |
| A call that doesn't change the state | 0.23 µs | 0.16 µs | 0.18 µs |
| A call that changes the state | 0.24 µs | 0.6 µs | 1.6 µs |
| ... with a timer | - | 2.1 µs | 5.7 µs |

## Tried with toit-mdns

The state manager of [toit-mdns](https://github.com/close2/toit-mdns) was rewritten with the package. It is in the branch `statemachine`, not released yet. All 32 tests pass. A scripted sequence with three seeds gave the same 31 packets as the original (order, names, types, TTLs and sizes; compared before the last changes of the package).

Three bugs of the original can't happen anymore. A test shows each of them:

- After updating a service and registering another one right away, the new one is never announced: a task that was canceled still overwrites the state.
- An answer can be sent after the goodbye of `stop`.
- The old host name can be answered after its goodbye in `set-hostname`.

A fourth one isn't about states, and still exists: `unregister-service` doesn't remove answers that are already queued.

| 64-bit host | Original | Package |
|---|---|---|
| Memory of a responder while probing | 2,120 B | 829 to 874 B |
| ... when established | 790 B | 874 B |
| Query for another name | 2.5 µs | 3.2 µs |
| Query for our name, answer suppressed | 5.6 µs | 6.8 µs |
| Response of another host | 2.3 µs | 3.0 µs |
| Provider example, image for 32-bit devices, `-O2` | 88.7 KB | 93.1 KB |

Parsing a packet takes 21 µs, in both versions. The code isn't shorter.

## Tried with MQTT

The rewrite of the MQTT package ([mqtt#116](https://github.com/toitware/mqtt/pull/116), with MQTT 5 on top) has two versions of the same client and broker: with monitors ([mqtt#160](https://github.com/toitware/mqtt/pull/160) is the last PR of the stack), and with the package, in the branch [`mqtt/statemachine`](https://github.com/close2/mqtt/compare/mqtt/25-audit-findings...mqtt/statemachine). All tests pass with both, also the ones with Mosquitto. The branch is only for comparing. It contains the package as of [#4](https://github.com/close2/toit-statemachine/pull/4).

"First" is with version 1.0.0 as prepared, plus the fixes #1 and #2. "Now" is with [#3](https://github.com/close2/toit-statemachine/pull/3). Measured before the audits. 64-bit host, `-O2`, master at f11379eea9:

| | Monitors | First | Now |
|---|---|---|---|
| Lines of code | 1,515 | 1,655 | 1,649 |
| Program: client, broker | 78.9 KB, 62.6 KB | 86.1 KB, 66.4 KB | 87.6 KB, 67.5 KB |
| Memory of a connected client, with its side in the broker | 12.9 KB | 19.4 KB | 14.6 KB |
| Publish with QoS 1, and receive it again | 0.30 ms | 0.37 ms | 0.36 ms |
| Lose the connection, connect again, and publish | 0.41 ms | 0.70 ms | 0.61 ms |
| Client while the heap is full again and again | all runs finish | all 8 runs crash | more than 1,000 runs finish |
| Broker while the heap is full again and again | all runs finish | 2 of 8 runs hang, 4 lose connection slots | 12 runs finish |

With the branch `devirtualize` all times are about 5 % shorter, for both versions.

- **Better:** about ten fields and flags are gone, late events of an old connection can't change anything, and the states close what they own.
- **Worse:** size and speed. Most of the code isn't about states.
- **Result:** keep the monitors for MQTT. The package is better for programs with more states and less traffic.
- **Compared to the syntax:** there is no MQTT version with it, so this is an estimate. The methods that only pass an event on to the state would go away. But it has no `own` and no regions, so the connection would be closed by hand.

Changes of the package that came out of it:

- [#1](https://github.com/close2/toit-statemachine/pull/1): a program hung if a state was left while its task waited in `await`.
- [#2](https://github.com/close2/toit-statemachine/pull/2): `run --background`.
- [#3](https://github.com/close2/toit-statemachine/pull/3), contains the other two: the machine repeats its own steps when the memory runs out, `failed` handles the exceptions of a state and its inner states, and `await --deadline`. A change of the state then takes 2.4 instead of 1.7 µs, and a machine needs 120 instead of 86 B. The tables on this page are from before.
- [#4](https://github.com/close2/toit-statemachine/pull/4), contains the other three: fixes for eight rounds of audits. The last two rounds only found minor problems. The important ones: a machine could stay locked, tasks get the machine in the order in which they came, and a state object can only be used once. A machine now needs 152 B, and a change of the state takes 2.5 µs.

Both versions of MQTT were part of the same audits. In the last stress test, 120 runs of each version with a full heap finished without a failure.

### On an ESP32

ESP32-D0WDQ6, released SDK v2.0.0, the package with #1 to #4. All tests and both examples pass. The stress test with a full heap (`tests/full-heap-stress.toit`) passes too, but needs 13 minutes there, as the firmware prints a report for each failed allocation. Its own limit of 60 s had to be raised for that.

The benchmark, with `-O2`:

| | Memory | Call | Change of the state |
|---|---|---|---|
| Class with a field for the state | 12 B | 1.56 µs | 1.77 µs |
| Monitor | 32 B | 43.2 µs | 31.7 µs |
| State machine | 76 B | 14.9 µs | 118 µs |
| State machine with `after` | 137 B | | 474 µs |
| State machine with `run` | 900 B | | 7.3 ms |

## Improvements of the compiler

PR: [#3849](https://github.com/toitlang/toit/pull/3849)

- **Small methods are inlined:** at most three operations on `this`, such as `return next_ == null` or `return machine as Door`, if the target of the call is known. With `-O1` only those that can't throw, so stack traces stay complete during development. With `-O2`, an inlined method that throws is missing in the stack trace.
- **Null checks count:** after `if x:`, `if not x: return`, `while x:` and similar, calls of `x` can be static calls or field accesses, even if the type is nullable. The same is true after a call `x.foo` that null doesn't have.
- **Type propagation:** fields that a class doesn't have are ignored. The types of unrelated fields were mixed in the ones of `Null_`.

Both versions of the bytecodes on the same VM, 64-bit host, `-O2`, best of 5 runs:

| | Before | After |
|---|---|---|
| Last node of a list, with a getter, for each node | 42.2 ns | 10.9 ns |
| Sum of a list, for each node | 29.7 ns | 12.2 ns |
| Inserting into a binary tree | 941 ns | 577 ns |
| `critical-do` | 138 ns | 100 ns |
| `catch`, a simple call | 106 ns, 21 ns | the same |
| Provider example of mdns, 32-bit | 88,652 B | 87,936 B |
| `examples/hello.toit`, 32-bit | 21,848 B | 21,684 B |

The package and mdns gain nothing we can measure, as their time is in blocks and `try`. See [`try-catch.md`](try-catch.md#can-try-be-faster) for why those stay as they are. Compiling with `-O2` takes about 8 % longer (LSP server: 2.93 instead of 2.71 s of CPU time), with `-O1` no measurable difference.

**Audits:** two independent audits found three bugs, all fixed, each with a test: `null is Object` counted as proof that the value isn't null, an assignment to the receiver in an argument (`tail.next = tail = x`) wasn't considered, and the compiler crashed for classes that are never instantiated. With the fixes, 1,986 generated programs behaved the same at `-O0`, `-O1` and `-O2`.

### Tried: use the propagated types for calls

Branch [`devirtualize`](https://github.com/close2/toit/tree/devirtualize), not a PR. With `-O2` the compiler compiles a program twice, and knows after the first time which classes a receiver can have. If all of them have the same method, the call becomes static, and small methods are inlined. In addition to #3849:

| | #3849 | Branch |
|---|---|---|
| Call through an interface | 33 ns | 24.5 ns |
| List without types, for each node | 23.5 ns | 12.7 ns |
| Provider example of mdns, 32-bit | 87,936 B | 87,584 B |
| `examples/hello.toit`, 32-bit | 21,684 B | 21,580 B |
| Richards and DeltaBlue | | the same |

The gain is small, and wrong types now lead to wrong calls. That's why the branch contains #3578, #3579, #3620 and #3852, and shouldn't be merged before them. With all of them, 539 generated programs behaved the same with and without optimizations, and a VM that checks the propagated types found nothing.

**Bugs on master:** the audit of this branch showed that with `-O2` the compiler can already remove needed code today. Two causes were new, and are fixed in [#3852](https://github.com/toitlang/toit/pull/3852): `super` in lambdas and the shortcuts of `==`. The others are fixed in the open PRs [#3578](https://github.com/toitlang/toit/pull/3578) and [#3579](https://github.com/toitlang/toit/pull/3579). The generated programs also crashed because of the bug that [#3620](https://github.com/toitlang/toit/pull/3620) fixes: parameters of blocks that a lambda changes. This one happens at every optimization level.

## Not done

- The improvements of the compiler weren't run on an ESP32.
- The package isn't published in the registry. #1 to #4 are merged. A tag `v1.0.0` starts the workflow. The branch [`statemachine`](https://github.com/close2/toit-mdns/tree/statemachine) of toit-mdns is prepared as v2.2.0, and its CI can only pass after that.
- Code in `run` that uses the fields of its state without `event: ...` isn't detected.
