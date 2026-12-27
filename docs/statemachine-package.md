# The package `statemachine`

State as of 2026-12-27. Toit won't have a [syntax for state machines](statemachine.md), but a package in pure Toit is welcome (answer to Q15). It is in [`close2/toit-statemachine`](https://github.com/close2/toit-statemachine). The README there describes how to use it. This page has the comparisons, and what isn't done.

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

The state manager of [toit-mdns](https://github.com/close2/toit-mdns) was rewritten with the package. That is an experiment in a local branch, not a release. All 32 tests pass. A scripted sequence with three seeds gave the same 31 packets as the original (order, names, types, TTLs and sizes; compared before the last changes of the package).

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

## Improvements of the compiler

Branch [`close2/toit:optimize-small-methods`](https://github.com/toitlang/toit/compare/master...close2:toit:optimize-small-methods), without a PR so far:

- **Small methods are inlined:** at most three operations on `this`, such as `return next_ == null` or `return machine as Door`, if the target of the call is known.
- **Null checks count:** after `if x:`, `if not x: return`, `while x:` and similar, calls of `x` can be static calls or field accesses, even if the type is nullable.
- **Type propagation:** fields that a class doesn't have are ignored. The types of unrelated fields were mixed in the ones of `Null_`.

A cast (`as`) was never expensive: one bytecode, 1 to 2 ns. The call of the getter around it takes 8 to 10 ns.

| 64-bit host, `-O2` | Before | After |
|---|---|---|
| Sum of a list with 1,000 nodes, 200 times | 4.6 ms | 2.3 ms |
| Last node of the same list, with a getter | 7.5 ms | 2.5 ms |
| Inserting into a binary tree | 10.1 ms | 10.0 ms |
| Provider example of mdns, 32-bit image | 88,668 B | 88,012 B |
| `examples/hello.toit`, 32-bit image | 21,864 B | 21,760 B |

The package and mdns gain almost nothing in speed, as their time is in blocks and `try`. In the package, a change of the state got faster by using one `try` instead of about nine. Compiling takes a bit longer (LSP server: 2.9 s before, 3.1 s after; measured on a busy machine).

**A disadvantage:** an inlined method isn't in the stack trace anymore. If its cast fails, the trace starts at the caller.

## Not done

- Nothing was run on an ESP32: neither the package nor the improvements of the compiler.
- The package isn't published in the registry.
- Code in `run` that uses the fields of its state without `event: ...` isn't detected.
