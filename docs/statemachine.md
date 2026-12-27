# The `statemachine` syntax

> **Rejected on 2026-12-26.** Toit won't have this syntax: about 3,000 lines in the compiler and the tools, and the restrictions, aren't worth it for how rarely it would be used ([answer to Q15](https://github.com/close2/toit-pending-changes/issues/1)). Its successor is a package, see [`statemachine-package.md`](statemachine-package.md). This page stays as a record of the design and the measurements. The branches still exist.

Everything we know about our proposal for state machines, as of 2026-12-26. It is implemented in the compiler and the core library. The draft PR [#3696](https://github.com/toitlang/toit/pull/3696) asks for feedback: first we would like to know whether Toit should have this at all (Q15 in [`FLORIAN.md`](../FLORIAN.md)). The documentation, the formatter and the support in the editors are prepared, see [below](#what-is-prepared).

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

`enter`, `leave` and `run` in a state are methods with a special meaning, as `constructor` is in a class. A fourth one, `after`, is an extension in its own branches: see [Timeouts with `after`](#timeouts-with-after). None of the words is reserved: they can still be names of variables, methods and classes. The only exception, as with `monitor`: a top-level function called `statemachine` can't start with a positional parameter, because `statemachine x:` declares a state machine.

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
| Heap while looking for a server, 64-bit host | 225 bytes | 265 bytes |
| Heap while looking for a server, ESP32 | 124 bytes | 144 bytes |
| Heap with a lease, 64-bit host | 553 bytes | 625 bytes |
| Time for a retransmission, 64-bit host | 35.8 µs | 36.3 µs |
| Time for a retransmission, ESP32 | 1.85 ms | 1.96 ms |
| Program, as an image for 32-bit devices | 101.7 KB | 105.7 KB |

Lines and characters are without comments, blank lines and the parsing of leases.

**The size of the code is the main cost.** This program is 4.0 KB larger. Part of that is the runtime, which is only there once, and only in programs that use a `statemachine`. The rest is for this machine: the states become classes, and events need a method that calls the one of the current state. The same client with a class for each state, written by hand, needs 1 KB more than the original.

The time is nearly the same: the state machine is only a few percent of the work of a retransmission.

The numbers changed over time:

- **Size:** the first version needed 4.7 KB, and the next one 3.8 KB. Making [changes of the state cheaper](#what-a-change-of-the-state-costs) added 0.2 KB, because the code of every `enter` and `leave` is now wrapped. (The very first number, 8.4 KB, was wrong: the sizes were rounded to pages of 4 KB.)
- **Time on the ESP32:** earlier versions of this page said 2.22 ms for both. The VM of the measurements doesn't have the checksum primitive of the TCP/IP stack, and the code in Toit that replaces it is faster now. With the runtime before the last change, the client needed 1.94 ms. The difference to 1.96 ms is smaller than what a different layout of the program in the flash can cause.

### Small machines on an ESP32

Measured on one board (revision 1.0) with an object that has a single value or state:

| | Class | `monitor` | `statemachine` |
|---|---|---|---|
| Memory for each object | 12 bytes | 32 bytes | 32 bytes |
| ... with a `run` that is active | - | - | 1,064 bytes |
| A call that sets a value | 1.5 µs | 19.0 µs | 10.6 µs |
| A call that changes the value or the state | 1.8 µs | 19.0 µs | 36.2 µs |

### What a change of the state costs

The first version needed 63.5 µs for a change of the state on the ESP32, four times as much as for another event. We measured where the time goes, with variants of the runtime that switch off one part each ([`change-cost-variants.py`](../benchmarks/statemachine/change-cost-variants.py)). The machine has two states, and neither `enter`, `leave`, `run` nor inner states:

| Variant | Time for each call | Saved |
|---|---|---|
| Event that doesn't change the state | 14.7 µs | |
| Event that changes the state | 59.3 µs | |
| The objects of the states are reused | 55.6 µs | 3.7 µs |
| The object for the change is reused | 59.1 µs | 0.2 µs |
| No `try` around `enter`, `leave` and the start of `run` | 52.0 µs | 7.3 µs |
| No search for `run` code to start | 50.5 µs | 8.8 µs |
| Only "set the new state" instead of the code for the change | 27.9 µs | 31.4 µs |
| Flattened by hand: a number for the state, fields in the machine | 14.5 µs | 44.8 µs |

So the allocations weren't the problem. Most of the time went to code that every change ran, also for states that didn't need it. Now a state only costs time for what it has:

- The code of `enter` and `leave` catches its exception itself. A state without them costs a call of an empty method.
- Only machines with a `run` look for tasks to start.
- An event that doesn't change the state releases the machine with fewer calls.

| | Before | Now | Flattened by hand |
|---|---|---|---|
| Event that doesn't change the state | 14.7 µs | 10.4 µs | 10.3 µs |
| Event that changes the state | 59.3 µs | 36.0 µs | 10.3 µs |

The last column shows what is left. The compiler could translate a machine to a number for the state and fields in the machine, instead of a class for each state. A change of the state would then cost as much as any other event, and the program would be smaller. We didn't do this: it is a second way to translate machines, and users wouldn't see a difference except in the numbers. The 10 µs for every event are the synchronization, which this wouldn't change.

On the 64-bit host, a change of the state went from 1.9 µs to about 0.9 µs, and other events from 0.26 µs to about 0.18 µs. The host was busy, so these numbers vary by 20%. One number on the ESP32 was off, too: the call of the monitor took 42.5 µs in two of seven programs, and 18.8 µs in the others, with the same code. We don't know why.

The programs for the measurements are in [`benchmarks/statemachine`](../benchmarks/statemachine): `cost.toit` and `diff.toit` for the host, `esp32-dhcp.toit` and `esp32-small.toit` for the ESP32, and `change-cost.toit` for both. `dhcp4.toit` replaces `lib/net/tcpip/dhcp4.toit` in the branch `tcpip-rebased`.

## Rules

**States**

1. A state can use the fields and methods of the machine directly. `this` is the machine.
2. The parameters and fields of a state only exist while the machine is in it.
3. If a state doesn't implement an event, the outer state is asked, then the machine. The fields of a state also implement events, as in classes: a field `x` implements the getter `x` and the setter `x=`.
4. A state doesn't repeat types: `on-ack answer:` gets them from the declaration in the machine.
5. A change between inner states neither leaves the outer state nor touches its fields.
6. An inner state can only be entered from the outside if none of the outer states that have to be entered has parameters.

**Events**

7. The machine handles one event at a time. Calls of other tasks wait. Every call from the outside is an event, also if the method is private.
8. A call from inside of an event belongs to that event, so there is no deadlock if a callback calls the machine again.
9. `await: condition` works as in a monitor. If the state was left in the meantime, it throws `STATE_CHANGED`.

**Changing the state**

10. `become` evaluates its arguments and creates the fields of the new state. Then it leaves the method. The state changes when the event is done, so the code of an event never runs in a state that has already been left. (For `run`, see rule 14.)
11. `leave` runs from the inside to the outside, then `enter` from the outside to the inside.
12. If the event throws, the state doesn't change. If `enter` or `leave` throws, the change is completed, and then the exception continues.
13. A second `become` in the same event throws. `become` in `enter` is allowed.

**Work that takes time**

14. `run` starts when the change is complete, and is canceled when the state is left. `leave` starts after the cleanup of `run` is done. There is one exception: if `run` itself calls an event that changes the state, it can't wait for its own end. The change then happens immediately, `run` continues until it waits the next time, and its cleanup runs after `leave`.
15. A `become` in `run`, or a call of an event, waits for the current event first. If the state was left by that event, it throws `STATE_CHANGED`, or the task is canceled. In both cases `finally` can release what the code wanted to pass on.
16. An exception in `run` ends the program, as in any other task.

**Limits:** a `statemachine` can implement interfaces, but can neither extend a class, use mixins, nor be extended. `become` isn't allowed in lambdas, in `leave`, and in methods that return a value.

The compiler also refuses these:

- A method of an outer state that has parameters with default values, if an inner state overrides it. The declaration has to be in the machine. This restriction could be removed later.
- Events that depend on the state, if they are called before the machine is in its initial state: in the constructor, or in the initializers of the fields of the initial state. If the call is hidden in a different method, it fails when the program runs.
- `stringify` in a state, if the machine doesn't declare it.

## Timeouts with `after`

An extension on top of #3696, in the branch [`close2/toit:statemachine-after`](https://github.com/close2/toit/tree/statemachine-after). It isn't part of the PR.

```toit
statemachine Light:
  press -> none:

  initial state off:
    press: become on

  state on:
    press: become on                 // Starts the time again.
    after --s=30: become off
```

Without it, a timeout is `run: sleep --s=30; become off`, which needs a task for every state that waits. With `after`, all timers of a program share one task.

**Rules**

1. The time is written as for `sleep`: `--h`, `--m`, `--s`, `--ms` and `--us`, which can be combined. The values are integers.
2. The time can be an expression in parentheses, as a default value of a parameter: `after --ms=(100 * attempt):`. It is evaluated when the state is entered, after `enter`, and can use the fields of the state and of the machine.
3. The timer starts when the state is entered, and stops when it is left. A state that is entered again is a new state with a new timer. If `enter` changes the state with `become`, the timer doesn't start.
4. The code runs as an event, if the machine is still in the state. Without a `become` it runs once.
5. A state has at most one `after`. The timer of an outer state keeps running while the inner states change, so a second time belongs in an outer state.
6. If the code waits with `await`, and another event leaves the state, the code ends there. This isn't an error.
7. As with `run`: an exception that the code doesn't catch ends the program, and an active timer keeps the program and the machine alive.
8. If the time can't be computed, the machine is in the new state without a timer, and the caller gets the exception, as for `enter`.

**How it works**

- For the parser, `after --ms=500:` is a method with a named parameter that has a default value. It needs no change, and the formatter handles it already.
- The compiler turns it into two methods of the state, one for the code and one for the time in microseconds, and adds two fields for the timer. `__enter_` starts the timer, and `__leave_` stops it.
- The runtime has one binary heap for all timers of the program. The states are its entries, so a timer needs no object of its own. One task waits for the earliest timer. It only exists while there are timers.
- When a timer ends, its code runs in a new task. Slow code thus doesn't delay the timers of other machines. The task only exists while the code runs.
- Programs that don't use `after` don't change: their images have the same size, and the same methods.

**Cost**, with [`after-cost.toit`](../benchmarks/statemachine/after-cost.toit) and [`after-cost-run.toit`](../benchmarks/statemachine/after-cost-run.toit). A machine waits in a state for an hour, and is kicked into the same state again:

| 64-bit host | `after` | `run` with `sleep` |
|---|---|---|
| Memory for each machine that waits | 121 bytes | 2,155 bytes |
| Leaving the state and entering it again | 2.7 µs | 64 µs |

Not measured on an ESP32 yet: both boards were in use. There, a task that waits needs about 1 KB (see [above](#small-machines-on-an-esp32)), which `after` saves for every state that waits.

A small program with two `after` is 1.6 KB larger than without them, as an image for 32-bit devices. Most of that is the runtime, which is only there once. The benchmark with `run` and `sleep` is 0.5 KB larger than the one with `after`.

**What was tested**

- **New tests:** 20 for the behavior, among them 200 machines with timers in random order of which 80 are canceled, a state that is left while the timer's code waits for the machine, and code that is slower than the next timer. 18 compile errors. `after` in the tests of the language server.
- **Busy machine:** 300 runs of the test, 12 at a time, at a load of 65 to 78. The first version of two tests depended on time and failed there. The runtime didn't.
- **Debug build:** all tests for state machines.
- **By hand:** a program whose main task ends keeps running until its timer is done.
- **The two other branches:** the tests for state machines, and those of the formatter.
- **Highlighting:** the three CodeMirror modes and the Vim syntax with a test program. The grammar for VS Code only got its pattern checked.
- **Not tested:** an ESP32 (both boards were in use), the whole test suite, macOS, and Windows.

**Not done**

- A state can't have two `after`. An outer state is the way to get a second one.
- There is no timer that repeats. `become` to the same state does that.
- The values can't be floats or a `Duration`.

## Implementation

`monitor` was the model. The VM and the bytecodes don't change.

- **Parser:** the four constructs.
- **Translation** (about 1,200 lines): the states become classes. This happens before names are resolved.
- **Resolver** (about 700 lines): in a state, names are looked up in the state, in its outer states, and then in the machine. `become` creates the object of the new state.
- **Synchronization** (about 300 lines): wraps events as `monitor` does with its methods, but calls inside of an event go directly to the implementation.
- **Core library** (about 430 lines): a machine has four fields. The queues for waiting tasks are only allocated if a task has to wait. A change of the state only runs code for what the states have, see [above](#what-a-change-of-the-state-costs).
- **Language server:** completion, definition, hover, rename, selection, outline and toitdoc.

This is a large change for a language feature, clearly more than `deferred`.

## What was tested

- **New tests** for the language, for tasks and races, for a connection that retries, for exceptions, for compile errors, and for the language server. They pass with a debug build. The tests of the language and of tasks also passed on an ESP32, but before the corrections from the review below.
- **The whole test suite**, including the slow tests. Six or seven of about 1,470 tests fail: they need the network, or programs that weren't installed (`socat`, `valgrind`, the tests of libyaml).
- **The DHCP client:** its 5 tests, and the 160 random runs above. The random runs were repeated after changes of the state were made cheaper; the 5 tests weren't.
- **Cheaper changes of the state:** new tests for states that only have some of `enter`, `leave` and `run`. They also pass with the runtime before the change, so the behavior is the same. All tests for state machines pass, also with a debug build. Not run again: the whole test suite, and the tests on the ESP32.
- **Races:** a connection that is closed at 150 different points in time, also while it is connecting. Nothing leaked.
- **Busy machines:** 1,500 runs of the tests with tasks at a high load. The tests don't depend on time anymore.
- **A review** of our own code, after the first version was published. It found 11 mistakes in the compiler, among them crashes, and one race in the core library: an event that `run` called too late could still change the new state. All are fixed, and the ones in the compiler and the core library have tests, except for renaming at the keyword `constructor`.
- **The compiler** with several thousand programs that contain random mistakes. This found two crashes, but missed the ones that the review found. After the corrections, about 1,900 more programs didn't crash.
- **The CI** of the PR: all jobs on Linux and Windows, and for the ESP32, passed before the corrections. The macOS jobs were canceled, so **nothing was tested on macOS**.
- **The language server** with 1,310 requests at different positions of a program.

## What is prepared

| Part | Where | State |
|---|---|---|
| Compiler, core library, language server, tests | [#3696](https://github.com/toitlang/toit/pull/3696), `close2/toit:statemachine` | based on `master` |
| The same on top of the refactoring of the frontend (toitlang/toit#3302 to #3315) | [`close2/toit:statemachine-ast-resolution`](https://github.com/close2/toit/tree/statemachine-ast-resolution) | on top of #3315's branch, with the current `master` merged; the whole test suite has the same result as #3696 |
| Formatter | [`close2/toit:statemachine-formatter`](https://github.com/close2/toit/tree/statemachine-formatter) | on top of the formatter PRs (toitlang/toit#3188 to #3195); the whole test suite has the same result as #3696 |
| Documentation for the website | [`close2/web-docs:statemachine`](https://github.com/close2/web-docs/tree/statemachine), page "State machines" | the examples compile and run; needs an SDK release with the feature |
| Syntax highlighting in VS Code and other editors | [`close2/ide-tools:statemachine`](https://github.com/close2/ide-tools/tree/statemachine) | on top of its PRs #297 and #301 |
| Syntax highlighting on the website | [`close2/npm-packages:statemachine`](https://github.com/close2/npm-packages/tree/statemachine) | on top of its PR #42 |
| Library documentation (toitdoc viewer) | [`close2/web-toitdocs:statemachine`](https://github.com/close2/web-toitdocs/tree/statemachine) | on top of its PR #346 |
| Instructions for AI agents | [`statemachine-ai-instructions.patch`](statemachine-ai-instructions.patch) | a patch for `toitlang/ai-instructions` |
| Release note | below | |
| `after`: compiler, core library, tests | [`close2/toit:statemachine-after`](https://github.com/close2/toit/tree/statemachine-after) | one commit on top of #3696, see [above](#timeouts-with-after) |
| `after` on top of the refactoring of the frontend | [`close2/toit:statemachine-after-ast-resolution`](https://github.com/close2/toit/tree/statemachine-after-ast-resolution) | one commit on top of `statemachine-ast-resolution` |
| `after` with the formatter | [`close2/toit:statemachine-after-formatter`](https://github.com/close2/toit/tree/statemachine-after-formatter) | on top of `statemachine-formatter`; the formatter needed no change, only a test |
| `after` in the documentation, the highlighting and the instructions | branches `statemachine-after` of `close2/web-docs`, `close2/ide-tools`, `close2/npm-packages` and `close2/web-toitdocs`; [`statemachine-after-ai-instructions.patch`](statemachine-after-ai-instructions.patch) | each one commit on top of the branch `statemachine` |

There are no PRs for the other branches yet. They only make sense if the syntax is accepted.

### Order

1. #3696. If the refactoring of the frontend is merged first, use the last commits of `statemachine-ast-resolution` instead.
2. The formatter, once its PRs are merged. Without it, the formatter doesn't know the new constructs.
3. Highlighting, at any time after 1. The editor of `toitlang.org` uses a generated copy of the mode in `ide-tools`, which has to be generated again.
4. The page for the website and the instructions for AI agents, when there is a release with the syntax.

### Release note

> **State machines.** `statemachine` is a new syntax for classes whose behavior depends on a state, such as drivers and protocols. Each state has its own fields and methods, and `become` changes the state. A state can have a task (`run`) that is canceled when the state is left.

## Where it doesn't help

- **Protocols that go straight on**, such as requests with Modbus or 1-wire, aren't state machines.
- **Many small objects**, for example TCP connections: each machine needs more memory than a field with a number: 20 bytes on an ESP32 for the smallest one.
- **MQTT:** most of its complexity isn't in the states.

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
