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
- `catch` isn't reserved. The function `catch` still works, and existing code doesn't change.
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

## What isn't done

- Renaming the variable of a clause in an editor can miss the condition or the handler, as the compiler has one variable for each.
- No documentation, no syntax highlighting, and no conversion of existing code.
- Not run on an ESP32.

## Questions

1. Is this the direction you want? The alternative that is closest to Dart is `on HttpError catch e:`.
2. Should `if` conditions be part of it, or only types? Most exceptions in Toit are strings, and a type can't tell them apart.
3. Should the function `catch` be deprecated later?

## Can `try` be faster?

A `try` costs about 26 ns, a block call about 27 ns. We looked at three ways, and did none of them:

- **Running the body of a `try` in the same frame** instead of in a block: saves about 15 ns, but changes the bytecodes, the unwinding in the interpreter and the type propagation. #3365 changes the same code.
- **Inlining methods that take blocks,** such as `critical-do`: the code grows, and the methods disappear from stack traces.
- **One `try` less in `statemachine`:** saves 5 of 319 bytecodes.

What helped is the null check analysis in the compiler PR, see [`statemachine-package.md`](statemachine-package.md#improvements-of-the-compiler): `critical-do` takes 100 instead of 138 ns.
