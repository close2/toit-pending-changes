# The `deferred` statement

Everything we know about [toitlang/toit#3641](https://github.com/toitlang/toit/pull/3641), as of 2026-12-23. The PR is a draft that asks for feedback. It isn't meant to be merged as it is, and it isn't part of `pending/all`. It is based on [#3640](https://github.com/toitlang/toit/pull/3640), a fix that also makes sense on its own.

A `deferred` statement contains cleanup code that runs when the surrounding block is left:

```toit
copy from/string to/string:
  in := open from
  deferred: in.close
  out := open to
  deferred: out.close

  while data := in.read: out.write data
```

All forms:

```toit
deferred: ...                            // No time limit.
deferred --timeout-ms=500: ...           // Throws DEADLINE_EXCEEDED if the time is up.
deferred --silent-timeout-ms=500: ...    // Gives up quietly.
deferred: | is-exception exception | ... // As in `finally`. Also works with the flags.
```

## Design decisions

| Decision | Why |
|---|---|
| The cleanup belongs to the surrounding block, not to the function | Toit has blocks everywhere. It also works in loops, where the cleanup runs in every iteration. |
| It runs on every way out, but only if the `deferred` was reached. Several run in reverse order | As in other languages. The cleanup can only use variables that were declared before it. |
| It is protected from surrounding timeouts and from cancellation | A `finally` that runs because of a timeout is aborted as soon as it has to wait. One needs `critical-do --no-respect-deadline`, which is easy to forget. Even a plain `critical-do` isn't enough. |
| Optional time limit for the cleanup | Protected code could otherwise block for a long time. The time starts when the cleanup starts. The value is evaluated at the `deferred`. |
| An expired limit doesn't replace an exception that is already on its way, or a cancellation | The first problem is the important one. With `with-timeout` inside of the cleanup it would get lost. |
| `return`, `break` and `continue` can't leave the cleanup | They would silently drop an exception, as they do in a `finally`. |
| The value of the surrounding block or lambda doesn't change | Adding a cleanup must not change what a block returns. |
| Code after a `deferred` in a constructor is still at the top level | It can initialize final fields and call `super`. |
| Warning if no code follows | The cleanup would run immediately. |
| `deferred` isn't reserved | Existing programs that use the name still work, but get a warning. |
| `try` and `finally` don't change | Except for the fix in #3640. |

The compiler puts the statements after the `deferred` into the body of a `try`, and calls a function in the core library for the cleanup. The VM and the bytecodes don't change.

## Numbers

All numbers were measured on an ESP32 (revision 1, 240 MHz, ESP-IDF 5.4.2, no WiFi), unless noted. The programs are in [`benchmarks/deferred`](../benchmarks/deferred). Two runs of the same program differ by less than 3%.

### Time

Added time per use, compared with calling the cleanup directly at the end:

| | Normal exit | Early `return` | Three in one function |
|---|---|---|---|
| `finally` (not protected) | 0.9 µs | 1.3 µs | 5.5 µs |
| `finally` with `critical-do` | 12.2 µs | 12.4 µs | 39 µs |
| **`deferred`** | **12.7 µs** | **12.9 µs** | **41 µs** |
| `finally` with `critical-do` and `with-timeout` | 39.9 µs | - | - |
| **`deferred --timeout-ms`** | **33.3 µs** | **34.7 µs** | - |

The first column is from `rotated.toit`, the others are from `basic.toit`. For three in one function, the comparison is with a single direct call of the cleanup. The silent limit costs the same as the normal one. The parameters `| is-exception exception |` add about 0.9 µs.

The time is nearly completely that of the protection, not of the statement.

Compared with other work:

| | Without `deferred` | With `deferred` |
|---|---|---|
| Throw and catch an exception, with a `finally` that uses `critical-do` | 402 µs | 403 to 415 µs |
| The same with a time limit | not measured | 441 µs |
| Open, read and close a `gpio.Pin` | 824 to 834 µs | 848 to 851 µs |

Identical copies of a function differ by up to 12 µs when an exception is thrown, so the difference in the first row isn't significant.

### Memory

| | Stack in the protected code | Stack when the cleanup starts | Code per use |
|---|---|---|---|
| `finally` (not protected) | 40 bytes | 16 bytes | about 19 bytes |
| `finally` with `critical-do` | 40 bytes | 96 bytes | about 40 bytes |
| **`deferred`** | **40 bytes** | **104 bytes** | **about 40 bytes** |
| `finally` with `critical-do` and `with-timeout` | 40 bytes | 208 bytes | about 63 bytes |
| **`deferred --timeout-ms`** | **40 bytes** | **112 bytes** | **about 48 bytes** |

- The stack is measured in steps of 8 bytes. A task can have about 4,000 bytes. Three nested uses need 112 bytes (`try`: 104) in the protected code.
- The size of the code was measured on the host, with images for 32-bit devices. The error is up to 3 bytes.
- **Heap per waiting task:** about 1,020 bytes with `deferred`, about 1,040 bytes with `try`, and 800 bytes without any cleanup. The reason is that the stack of a task starts small and has to grow. While a cleanup with a time limit waits, it is about 1,050 bytes in both variants.
- **Allocations per use:** none, and no garbage collections. After about 18 minutes of running time, the clock in microseconds doesn't fit into a small integer anymore. A use with a time limit should then allocate about 24 bytes. This is calculated from the measured 12 bytes per large integer.
- **Firmware:** no change in the VM. The function in the core library is only part of programs that use it.

### The time limit without `critical-do` and `with-timeout`

The first version of the time limit called the existing functions. Now the function sets the deadline itself:

| | First version | Now |
|---|---|---|
| Added time | 43.5 µs | 33.3 µs |
| Stack when the cleanup starts | 232 bytes | 112 bytes |

For the variant without a limit, the same change would only save about 2 µs and 8 bytes. It still uses `critical-do`.

## The fix for `try` (#3640)

The compiler ignored assignments in the body of a `try` when it checked whether variables are initialized. It rejected correct programs, and accepted some that assign a final variable twice. `deferred` needs this fix, because all code after it is in such a body.

It changes the same analysis as [#3625](https://github.com/toitlang/toit/pull/3625). The two merge without conflicts, and the related tests pass with both.

## What was tested

- **On the host:** the whole test suite, including the slow tests. The tests that failed also fail without the change, or need programs that weren't installed, or a server with a certificate problem. After the last change, to the function for the time limit, only the related tests ran again.
- **On an ESP32:** the new tests for `deferred`, for timeouts and cancellation, for constructors, and for #3640. All passed.
- **Language server:** completion, definition, rename and selection.

Not tested: other chips than the ESP32, and the speed with WiFi.

## What is missing

We would do all of this if there is interest. The state is in [`STATUS.md`](../STATUS.md), task `deferred-missing-parts`.

- Documentation on the website and a release note. It should explain the difference to `finally`, and that `Task.group` only waits one second for canceled tasks, so that a long cleanup may still be running when it returns.
- The branches for the formatter need a case for the new statement.
- Syntax highlighting in the editors.
- The refactoring of the frontend (#3304 to #3314) changes the same files. The change can be ported if that is merged first.
- Using it in the core libraries, where it is simpler or fixes a cleanup that can be interrupted.

## Alternatives we looked at

| Alternative | Why not |
|---|---|
| A library function with a block | It needs a level of nesting for every resource, and can't run at the end of the block it is called in. |
| Only change `finally` so that it is protected | It would change existing programs. The nesting stays. |
| A time limit with `with-timeout` in the cleanup | If the time is up, its exception replaces the original one. It also needs more stack. |
| The name `defer` | Possible. It is one of the questions in the PR. |

## Questions

They are in the PR: whether Toit should have the statement, its form and name, whether the protection should be the default, and whether the time limits are needed.

## Trying it

Build the SDK from the branch [`close2/toit:deferred`](https://github.com/close2/toit/tree/deferred). Programs that were compiled with it need a firmware that was built from the same branch.
