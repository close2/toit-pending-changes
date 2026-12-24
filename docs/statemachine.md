# The `statemachine` syntax

Everything we know about our proposal for state machines, as of 2026-12-24. It is implemented in the compiler and the core library. The draft PR [#3696](https://github.com/toitlang/toit/pull/3696) asks for feedback: first we would like to know whether Toit should have this at all (Q15 in [`FLORIAN.md`](../FLORIAN.md)).

```toit
statemachine Door:
  // The events, and what happens by default.
  open -> none: throw "NOT_ALLOWED"
  close -> none:
  abstract is-open -> bool     // Every state has to implement it.

  initial state closed:
    is-open: return false
    open: become opened Time.now

  state opened since/Time:     // Only exists while the door is open.
    is-open: return true
    enter: light_.on
    leave: light_.off
    close: become closed
```

A `statemachine` is a class, and an event is a normal method call. Code that uses the class doesn't see that it is a state machine. There are four new constructs:

| | |
|---|---|
| `statemachine Name:` | A class with states. |
| `state name parameters:` | A state, with its own fields and methods. States can contain states. |
| `initial state name:` | The state in which the machine, or a state with inner states, starts. |
| `become name arguments` | Changes the state, and leaves the method. |

`enter`, `leave` and `run` in a state are methods with a special meaning, as `constructor` is in a class. None of the words is reserved: outside of a `statemachine` they are ordinary names.

## Why

Drivers and protocols often have a field with the current state, and many fields that are only valid in some states. Typical mistakes are a forgotten check of the state, a field that is still set from the last time, a timer or a task that isn't stopped, and a second task that calls a method in the middle of a change.

With the syntax, the compiler or the core library takes care of these:

- What belongs to a state is a field or a parameter of that state. It can't be used, or be left over, in a different state.
- A state can't be entered without its arguments.
- The compiler reports unknown states, missing implementations of `abstract` events, and states that are never entered.
- `leave` runs however the state is left, and isn't interrupted by timeouts or cancellation.
- Work that takes time is in `run`, which has its own task. It is canceled when the state is left. States without `run` don't need a task.
- One event at a time, as in a monitor.

```toit
state connecting attempt/int:
  close: become closed         // Also cancels `run`.
  run:
    link/Link? := null
    failure := catch: link = modem_.connect
    if failure: become connecting (attempt + 1)
    try:
      become online link
    finally: | is-exception _ |
      // Only if another event was faster.
      if is-exception: critical-do --no-respect-deadline: link.close
```

With `deferred` ([#3641](https://github.com/toitlang/toit/pull/3641)), the last four lines would be shorter, and the `critical-do` couldn't be forgotten.

## Example: the DHCP client of `tcpip-rebased`

We rewrote the client, which has 7 states: [`dhcp4.toit`](../benchmarks/statemachine/dhcp4.toit). In 160 random runs with 300 events each, every packet, effect, state and deadline is the same as in the original.

| | Original | `statemachine` |
|---|---|---|
| Lines of code | 181 | 184 |
| Characters | 6,446 | 5,382 |
| Comparisons with the state | 14 | 0 |
| Heap while looking for a server | 225 bytes | 265 bytes |
| Heap with a lease | 553 bytes | 625 bytes |
| Time for a retransmission | 39.3 µs | 40.5 µs |
| Program, as an image for 32-bit devices | 109.8 KB | 118.3 KB |

Lines and characters are without comments, blank lines and the parsing of leases. Heap and time were measured on a 64-bit host, so the heap should be about half as much on an ESP32. They were not measured on an ESP32.

**The size of the code is the main cost.** This program is 8.4 KB larger. About 2.2 KB of that is the runtime, which is only there once, and only in programs that use a `statemachine`. The rest is for this machine: the states become classes, and each event needs a method that calls the one of the current state. Some of it could be optimized, but we don't know yet how much.

The programs `cost.toit` and `diff.toit` for the measurements are in [`benchmarks/statemachine`](../benchmarks/statemachine). `dhcp4.toit` replaces `lib/net/tcpip/dhcp4.toit` in the branch `tcpip-rebased`.

## Rules

**States**

1. A state can use the fields and methods of the machine directly. `this` is the machine.
2. The parameters and fields of a state only exist while the machine is in it.
3. If a state doesn't implement an event, the outer state is asked, then the machine.
4. A state doesn't repeat types: `on-ack answer:` gets them from the declaration in the machine.
5. A change between inner states neither leaves the outer state nor touches its fields.
6. An inner state can only be entered from the outside if none of the outer states that have to be entered has parameters.

**Events**

7. The machine handles one event at a time. Calls of other tasks wait. Every call from the outside is an event, also if the method is private.
8. A call from inside of an event belongs to that event, so there is no deadlock if a callback calls the machine again.
9. `await: condition` works as in a monitor. If the state was left in the meantime, it throws `STATE_CHANGED`.

**Changing the state**

10. `become` evaluates its arguments and creates the fields of the new state. Then it leaves the method. The state changes when the event is done, so no code runs in a state that has already been left.
11. `leave` runs from the inside to the outside, then `enter` from the outside to the inside.
12. If the event throws, the state doesn't change. If `enter` or `leave` throws, the change is completed, and then the exception continues.
13. A second `become` in the same event throws. `become` in `enter` is allowed.

**Work that takes time**

14. `run` starts when the change is complete, and is canceled when the state is left. `leave` starts after the cleanup of `run` is done.
15. A `become` in `run` waits for the current event first. If the state was left by that event, it throws `STATE_CHANGED`, so that the code can release what it wanted to pass on.
16. An exception in `run` ends the program, as in any other task.

**Limits:** a `statemachine` can implement interfaces, but can neither extend a class, use mixins, nor be extended. `become` isn't allowed in lambdas, in `leave`, and in methods that return a value.

## Implementation

`monitor` was the model. The VM and the bytecodes don't change.

- **Parser:** the four constructs.
- **Translation** (about 1,200 lines): the states become classes. This happens before names are resolved.
- **Resolver** (about 600 lines): in a state, names are looked up in the state, in its outer states, and then in the machine. `become` creates the object of the new state.
- **Synchronization** (about 220 lines): wraps events as `monitor` does with its methods, but calls inside of an event go directly to the implementation.
- **Core library** (about 370 lines): a machine has four fields. The queues for waiting tasks are only allocated if a task has to wait.
- **Language server:** completion, definition, hover, rename, selection, outline and toitdoc.

This is a large change for a language feature, clearly more than `deferred`.

## What was tested

All on the host, nothing on an ESP32.

- **New tests** for the language, for tasks and races, for a connection that retries, for exceptions, for compile errors, and for the language server. They pass with a debug build, too.
- **The whole test suite**, including the slow tests. What fails also fails without the change (two tests that need the network), or needs programs that weren't installed (`socat`, `valgrind`, the tests of libyaml).
- **The DHCP client:** its 5 tests, and the 160 random runs above.
- **Races:** a connection that is closed at 150 different points in time, also while it is connecting. Nothing leaked.
- **The compiler** with several thousand programs that contain random mistakes. It crashed for two of them, which is fixed.
- **The language server** with 1,310 requests at different positions of a program.

## What is missing

The state is in [`STATUS.md`](../STATUS.md), task `statemachine-missing-parts`.

- Measurements on an ESP32.
- Fewer methods for each machine, to reduce the size of the code.
- Documentation on the website, the formatter, and syntax highlighting.
- The refactoring of the frontend (#3304 to #3314) changes the same files.

## Where it doesn't help

- **Protocols that go straight on**, such as requests with Modbus or 1-wire, aren't state machines.
- **Many small objects**, for example TCP connections: each machine needs 40 to 72 bytes more than a field with a number (on a 64-bit host).
- **MQTT:** most of its complexity isn't in the states.
- **Timeouts without a task.** `run: sleep ...` works, but needs a task. Something like `after --ms=500: become x` would be nice.

## Alternatives we looked at

| Alternative | Why not |
|---|---|
| A function or a task for each state | A task that waits needs about 800 bytes of heap on an ESP32 ([measured for `deferred`](deferred.md#memory)). |
| A class for each state, written by hand | Needs about as little memory as the original, but more code than it: the DHCP client has 208 instead of 181 lines. |
| A library with lambdas | A lambda per change of the state, and the compiler can't check anything. |

## Questions

1. Does Toit want a syntax for state machines? Is it worth the size of the change?
2. Are the form and the names right?
3. Should an exception in `run` end the program? It does now.
4. Should reading something simple, such as `is-open`, wait for the current event? It does now.
5. Should an event that no state handles be an error by default? Now, the machine decides for each event: ignore it, throw, or `abstract`.
