# `catch` clauses for `try`

State as of 2026-12-27. **A proposal, with a working prototype.** It isn't a PR, as the design is still open: the blog post ["The future of Toit"](https://toit.io/blog/future-of-toit/) wants "a better way to catch and handle exceptions", and names Java and Dart as examples.

Prototype: [`close2/toit:try-catch`](https://github.com/toitlang/toit/compare/master...close2:toit:try-catch)

```toit
try:
  connect
catch e/HttpError if e.status == 503:
  retry
catch e if e == DEADLINE-EXCEEDED-ERROR:
  return null
catch e trace:                       // Optional: the stack trace.
  log.error "failed: $e"
finally:
  close
```

The same today:

```toit
try:
  exception := catch --unwind=(: not (it is HttpError and it.status == 503) and it != DEADLINE-EXCEEDED-ERROR):
    connect
  if exception is HttpError: retry
  else if exception: return null
finally:
  close
```

## Rules

- `catch [name[/Type] [trace]] [if condition]:`. Everything between `catch` and the colon is optional.
- The clauses are tried in order. If none matches, the exception continues, with its original stack trace.
- The conditions run before the `finally` blocks of the callers. The handler runs after the body has ended.
- The handlers aren't blocks: `return`, `break` and `continue` work as usual, and variables can be initialized in the body and the handlers.
- An exception in a handler isn't caught by the other clauses of the same `try`. `finally` always runs.
- As with the function `catch`: a canceled task can't catch its cancelation, and an expired deadline can't be ignored.
- `catch` isn't reserved. The function `catch` still works, and existing code doesn't change. The compiler already warns that declarations with this name "will be reserved in future releases".
- A clause after one that catches everything is an error.

## Implementation and cost

- About 400 lines in the compiler, and one function in `core`. No change of the VM and no new bytecodes.
- 64-bit host, `-O2`, on a busy machine:

| | `catch:` | `catch` clause |
|---|---|---|
| Nothing is thrown | 159 ns | 137 ns |
| Nothing is thrown, the body returns | 134 ns | 117 ns |
| Something is thrown | 2.97 µs | 2.85 µs |

- The test suite passes. New: a test of the behavior, and two for the error messages.

## Two shorter forms

The clauses above are mostly the ones of Java, with conditions like `when` of C#. Two forms fit better to how Toit is written. Both are in a second prototype, on top of the first one: [`close2/toit:try-catch-short`](https://github.com/close2/toit/compare/try-catch...close2:toit:try-catch-short), about 150 more lines in the compiler. They are independent: any combination is possible.

### 1. Clauses of a method, without `try`

```toit
fetch url -> string?:
  return (client.get url).body
catch e if e == DEADLINE-EXCEEDED-ERROR:
  return null
finally:
  client.close
```

- The whole body is protected, without another level of indentation. Handlers can use the parameters, but not the variables of the body. A method can also only have a `finally`.
- **Only methods and functions,** not blocks and lambdas: there, `catch:` in the next line already is a call of the function `catch`. Constructors can't have clauses either.
- **It could break code** that declares a method `catch` without named or block parameters and without return type, directly after another method. The compiler already warns about such names.

### 2. A fallback for an expression

```toit
port := int.parse text catch: 8080
value := int.parse text catch e: return "not a number: $e"
config := (json.decode bytes) catch e/string:
  log.warn "using the defaults: $e"
  DEFAULTS
```

- The value of the clause is its last expression, as in a block. Types, conditions, `return` and `continue` work as in the other clauses.
- **It applies to everything on its left:** `1 + foo x catch: 0` is 0 if `foo` throws. In `a ? b : c catch: 0` the prototype only protects `c`, which is surprising. That should be an error without parentheses.
- In the condition of an `if` it needs parentheses, as the colon belongs to the `if`.
- **It doesn't break code,** unless a variable is called `catch`: today, an argument `catch` followed by a colon is an error.
- The compiler doesn't know the type of the result yet, it is `any`.
- **Risk:** it makes it easy to ignore all exceptions, including typos such as `LOOKUP_FAILED`. The same is true for `catch:` today.

### Measurements

64-bit host, `-O2`, best of 720 runs on a busy machine. Differences below 5 ns mean nothing. The size is for each use, in an image for 32-bit devices, measured with 1,000 copies.

| Returns a default, if a call throws | Nothing is thrown | Something is thrown | Size |
|---|---|---|---|
| Today: `catch: return foo x`, then `return 0` | 104 ns | 2.68 µs | 25 B |
| `try` with a clause | 94 ns | 2.58 µs | 34 B |
| **Clause of the method** | 93 ns | 2.56 µs | 34 B |

| Assigns a value, or a default | Nothing is thrown | Something is thrown | Size |
|---|---|---|---|
| Today: `catch: r = foo x` | 127 ns | 2.69 µs | 30 B |
| `try` with a clause | 115 ns | 2.60 µs | 30 B |
| **Fallback of an expression** | 120 ns | 2.64 µs | 38 B |

| Size with a condition, `e == "X"` | |
|---|---|
| Today: `catch --unwind=(: it != "X")` | 55 B |
| Clause of the method | 84 B |
| Fallback of an expression | 93 B |

So the new forms are about the same speed as the code today, and slightly **larger**. They are about readability, not about the cost.

**How often would they fit?** We searched 391 files (SDK, tools, and the packages of five projects) with regular expressions, so the numbers are approximate:

- 24 of 6,984 methods consist of a single `try` or `catch`. In 19 more, the first statement is a `catch` and the rest handles the exception. In total that is less than a tenth of the 251 `try` and 315 `catch`.
- 25 of the 315 `catch` return or assign one value, and could be a fallback.

**Our opinion:** both read well, but each fits less than a tenth of the places. The fallback replaces three lines with one, so it's the more useful one. We would start with the clauses of `try`, and add these later if you like them.

## What goes wrong today

Each case was tried on the SDK of the prototype. The PRs are bugs of this kind that we found in real code.

| Mistake | What happens | Real bugs | What helps |
|---|---|---|---|
| **Cleanup that waits, after a timeout or a cancelation** | The first operation that waits throws again, and the rest of the cleanup is skipped. `critical-do` isn't enough after a timeout, only `critical-do --no-respect-deadline` is | [#3533](https://github.com/toitlang/toit/pull/3533), [#3636](https://github.com/toitlang/toit/pull/3636), [#3633](https://github.com/toitlang/toit/pull/3633), [#3739](https://github.com/toitlang/toit/pull/3739), [mqtt#121](https://github.com/toitware/mqtt/pull/121), [mqtt#122](https://github.com/toitware/mqtt/pull/122), [pkg-http#185](https://github.com/toitlang/pkg-http/pull/185) | **Not `defer`:** it behaves like `finally` here. A protected cleanup |
| **An error in the cleanup** | It replaces the original error. The same with `defer` | | A cleanup that logs its errors instead |
| **`return`, `break` or `continue` in a `finally`** | The error disappears, even a timeout | | An error or a warning of the compiler |
| **`catch:` catches everything** | Typos (`LOOKUP_FAILED`) and `OUT_OF_MEMORY` look like the expected error. One package has its own `is-unrecoverable-error` for this | | Types and conditions |
| **`--unwind` is the wrong way round** | One lists the errors that are *not* caught: 37 of 60 uses are negations, such as `(: it != "X")` | | `catch e if e == "X":` |
| **Whose timeout was it?** | `DEADLINE_EXCEEDED` of an inner operation looks like one's own | | `with-timeout --on-timeout`, see below |
| **The result of `catch:` is ignored** | 124 of 311 uses neither look at the error nor print it | [mqtt#121](https://github.com/toitware/mqtt/pull/121): `catch` hid the failed cleanup | |

So the clauses fix the unwanted catching. They **don't** fix the most common bug, the interrupted cleanup, and neither does `defer`.

## What the handlers do

All 311 `catch` in 391 files (SDK, tools, packages), sorted with rules by their purpose. The numbers are approximate.

| | Purpose | Could be instead |
|---|---|---|
| 74 | Ignore the errors of one cleanup call: `catch: socket.close` | A protected cleanup, or a `close` that never throws |
| 56 | Use another value if it fails | `--if-error`, or the [fallback](#2-a-fallback-for-an-expression) |
| 53 | Log the error and continue, often around a whole task | Stays |
| 42 | Throw or report another error | Stays; shorter with a clause |
| 33 | Continue after one expected error | `--if-error`, or a clause with a condition |
| 32 | A timeout that is a normal result | `with-timeout --on-timeout` |
| 21 | Other | |

Of the 251 `finally`, about 52 only do something on failure: `if not done: close`.

**More than half of the handlers aren't about exceptions,** but about three things that need no syntax at all:

### 1. A timeout with a result

```toit
reply := with-timeout --ms=500 --on-timeout=(: null): socket.receive
```

Only the own timeout is handled. An outer one, and the one of an inner operation, continue as exceptions. This is five lines in the library. We tried it with all these cases.

### 2. A protected cleanup

```toit
defer: cleanup: socket.close
```

`cleanup` isn't interrupted by timeouts and cancelations, gives up after a second, and logs errors instead of throwing them. This is one line in the library. We tried it: after a timeout, two resources were closed although a third cleanup threw, and the timeout stayed the visible error. The same as an option, `defer --protected:`, would be shorter. The best would be if `defer` always did that, as in the [first version](deferred.md#design-decisions), but its current behavior is intended and tested.

### 3. `--if-error` for operations that often fail

```toit
port := int.parse text --if-error=(: 8080)
```

This exists for `int.parse` and a few others, but not for `json.decode` or `file.read-contents`, for example. Nothing is thrown, so it is ten times as fast if it fails, and it can't hide other errors:

| `int.parse` with a default | Valid | Invalid |
|---|---|---|
| `--if-error` | 0.12 µs | 0.41 µs |
| `catch` | 0.21 µs | 4.24 µs |

**Our recommendation:** these three first. The clauses of `try` are then mostly for the 42 + 53 + 33 other cases, where the type or the condition matters.

## What isn't done

- Renaming the variable of a clause in an editor can miss the condition or the handler, as the compiler has one variable for each.
- No documentation, no syntax highlighting, and no conversion of existing code.
- Not run on an ESP32.

## Questions

1. Is this the direction you want? The alternative that is closest to Dart is `on HttpError catch e:`.
2. Should `if` conditions be part of it, or only types? Most exceptions in Toit are strings, and a type can't tell them apart.
3. Should the function `catch` be deprecated later?
4. Do you like one of the [two shorter forms](#two-shorter-forms)?

## Can `try` be faster?

A `try` costs about 26 ns, a block call about 27 ns. We looked at three ways, and did none of them:

- **Running the body of a `try` in the same frame** instead of in a block: saves about 15 ns, but changes the bytecodes, the unwinding in the interpreter and the type propagation. #3365 changes the same code.
- **Inlining methods that take blocks,** such as `critical-do`: the code grows, and the methods disappear from stack traces.
- **One `try` less in `statemachine`:** saves 5 of 319 bytecodes.

What helped is the null check analysis in the compiler PR, see [`statemachine-package.md`](statemachine-package.md#improvements-of-the-compiler): `critical-do` takes 100 instead of 138 ns.
