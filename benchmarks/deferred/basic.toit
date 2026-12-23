// Benchmarks of the `deferred` statement. The results are in docs/deferred.md.
// Each variant runs once in a fixed order, so differences of a few percent are
// not reliable for exceptions and pins. Use rotated.toit for those.

import gpio
import monitor
import system

counter := 0
big-time := 1 << 40
work -> int:
  counter++
  return counter
cleanup -> none:
  counter++

// ---- Normal exit.
n-empty: work
n-plain:
  work
  cleanup
n-try:
  try:
    work
  finally:
    cleanup
n-try-critical:
  try:
    work
  finally:
    critical-do --no-respect-deadline: cleanup
n-deferred:
  deferred: cleanup
  work
n-try-parameters:
  try:
    work
  finally: | is-exception exception |
    cleanup
n-deferred-parameters:
  deferred: | is-exception exception |
    cleanup
  work
n-try-limit:
  try:
    work
  finally:
    critical-do --no-respect-deadline:
      with-timeout --ms=500: cleanup
n-deferred-limit:
  deferred --timeout-ms=500: cleanup
  work
n-deferred-silent:
  deferred --silent-timeout-ms=500: cleanup
  work
n-try3:
  try:
    try:
      try:
        work
      finally:
        cleanup
    finally:
      cleanup
  finally:
    cleanup
n-try-critical3:
  try:
    try:
      try:
        work
      finally:
        critical-do --no-respect-deadline: cleanup
    finally:
      critical-do --no-respect-deadline: cleanup
  finally:
    critical-do --no-respect-deadline: cleanup
n-deferred3:
  deferred: cleanup
  deferred: cleanup
  deferred: cleanup
  work

// ---- Early return.
r-plain -> int:
  result := work
  cleanup
  return result
r-try -> int:
  try:
    return work
  finally:
    cleanup
r-try-critical -> int:
  try:
    return work
  finally:
    critical-do --no-respect-deadline: cleanup
r-deferred -> int:
  deferred: cleanup
  return work
r-deferred-limit -> int:
  deferred --timeout-ms=500: cleanup
  return work

// ---- Exceptions.
fail: throw "X"
e-plain: catch: fail
e-try:
  catch:
    try:
      fail
    finally:
      cleanup
e-try-critical:
  catch:
    try:
      fail
    finally:
      critical-do --no-respect-deadline: cleanup
e-deferred:
  catch:
    deferred: cleanup
    fail
e-deferred-limit:
  catch:
    deferred --timeout-ms=500: cleanup
    fail

// ---- A cheap real resource.
p-plain:
  pin := gpio.Pin 4 --input
  pin.get
  pin.close
p-try:
  pin := gpio.Pin 4 --input
  try:
    pin.get
  finally:
    pin.close
p-deferred:
  pin := gpio.Pin 4 --input
  deferred: pin.close
  pin.get

stats := List 11
bytes-allocated -> int:
  system.process-stats stats
  return stats[system.STATS-INDEX-BYTES-ALLOCATED-IN-OBJECT-HEAP]
gc-count -> int:
  system.process-stats stats
  return stats[system.STATS-INDEX-GC-COUNT]
allocated-memory -> int:
  system.process-stats --gc stats
  return stats[system.STATS-INDEX-ALLOCATED-MEMORY]

measure name/string n/int [block] -> none:
  n.repeat block  // Warm up.
  times := []
  bytes-allocated
  bytes := bytes-allocated
  gcs := gc-count
  9.repeat:
    start := Time.monotonic-us
    n.repeat block
    times.add (Time.monotonic-us - start)
  bytes = (bytes-allocated - bytes + (1 << 30)) % (1 << 30)
  gcs = gc-count - gcs
  times.sort --in-place
  print "TIME,$name,$(%.3f times[4].to-float / n),$(%.3f times[0].to-float / n),$(%.3f times[8].to-float / n),$(%.2f bytes.to-float / (9 * n)),$gcs"
  sleep --ms=5

time-all:
  N := 2000
  measure "n-empty" N: n-empty
  // After 18 minutes the microsecond clock doesn't fit into a small integer.
  measure "large-integer" N: big-time = big-time + 1
  measure "n-plain" N: n-plain
  measure "n-try" N: n-try
  measure "n-try-critical" N: n-try-critical
  measure "n-deferred" N: n-deferred
  measure "n-try-parameters" N: n-try-parameters
  measure "n-deferred-parameters" N: n-deferred-parameters
  measure "n-try-limit" N: n-try-limit
  measure "n-deferred-limit" N: n-deferred-limit
  measure "n-deferred-silent" N: n-deferred-silent
  measure "n-try3" N: n-try3
  measure "n-try-critical3" N: n-try-critical3
  measure "n-deferred3" N: n-deferred3
  measure "r-plain" N: r-plain
  measure "r-try" N: r-try
  measure "r-try-critical" N: r-try-critical
  measure "r-deferred" N: r-deferred
  measure "r-deferred-limit" N: r-deferred-limit
  measure "e-plain" 300: e-plain
  measure "e-try" 300: e-try
  measure "e-try-critical" 300: e-try-critical
  measure "e-deferred" 300: e-deferred
  measure "e-deferred-limit" 300: e-deferred-limit
  measure "p-plain" 200: p-plain
  measure "p-try" 200: p-try
  measure "p-deferred" 200: p-deferred

// ---- Stack: how many more frames fit in the maximum stack?
depth := 0
probe -> none:
  depth++
  probe
  depth--
frames-left -> int:
  depth = 0
  catch: probe
  return depth

s-body-plain -> int: return frames-left
s-body-try -> int:
  left := 0
  try:
    left = frames-left
  finally:
    cleanup
  return left
s-body-deferred -> int:
  left := 0
  if true:
    deferred: cleanup
    left = frames-left
  return left
s-body-deferred-limit -> int:
  left := 0
  if true:
    deferred --timeout-ms=500: cleanup
    left = frames-left
  return left
s-body-try3 -> int:
  left := 0
  try:
    try:
      try:
        left = frames-left
      finally:
        cleanup
    finally:
      cleanup
  finally:
    cleanup
  return left
s-body-deferred3 -> int:
  left := 0
  if true:
    deferred: cleanup
    deferred: cleanup
    deferred: cleanup
    left = frames-left
  return left

LONG-MS ::= 100_000
s-cleanup-try -> int:
  left := 0
  try:
    work
  finally:
    left = frames-left
  return left
s-cleanup-critical -> int:
  left := 0
  try:
    work
  finally:
    critical-do --no-respect-deadline: left = frames-left
  return left
s-cleanup-critical-limit -> int:
  left := 0
  try:
    work
  finally:
    critical-do --no-respect-deadline:
      with-timeout --ms=LONG-MS: left = frames-left
  return left
s-cleanup-deferred -> int:
  left := 0
  if true:
    deferred: left = frames-left
    work
  return left
s-cleanup-deferred-limit -> int:
  left := 0
  if true:
    deferred --timeout-ms=LONG-MS: left = frames-left
    work
  return left

stack name/string [block]:
  left := block.call
  left = block.call  // The stack has its maximum size now.
  print "STACK,$name,$left"

stack-all:
  stack "body-plain": s-body-plain
  stack "body-try": s-body-try
  stack "body-deferred": s-body-deferred
  stack "body-deferred-limit": s-body-deferred-limit
  stack "body-try3": s-body-try3
  stack "body-deferred3": s-body-deferred3
  stack "cleanup-try": s-cleanup-try
  stack "cleanup-critical": s-cleanup-critical
  stack "cleanup-critical-limit": s-cleanup-critical-limit
  stack "cleanup-deferred": s-cleanup-deferred
  stack "cleanup-deferred-limit": s-cleanup-deferred-limit

// ---- Heap of a task that waits in the protected code, or in the cleanup.
t-plain body cleanup:
  body.get
  cleanup.get
t-try body cleanup:
  try:
    body.get
  finally:
    cleanup.get
t-critical body cleanup:
  try:
    body.get
  finally:
    critical-do --no-respect-deadline: cleanup.get
t-critical-limit body cleanup:
  try:
    body.get
  finally:
    critical-do --no-respect-deadline:
      with-timeout --ms=LONG-MS: cleanup.get
t-deferred body cleanup:
  deferred: cleanup.get
  body.get
t-deferred-limit body cleanup:
  deferred --timeout-ms=LONG-MS: cleanup.get
  body.get

TASKS ::= 10
heap name/string code/Lambda:
  body := monitor.Latch
  end := monitor.Latch
  done := monitor.Semaphore
  before := allocated-memory
  TASKS.repeat:
    task::
      code.call body end
      done.up
  sleep --ms=50
  in-body := allocated-memory
  body.set 0
  sleep --ms=50
  in-cleanup := allocated-memory
  end.set 0
  TASKS.repeat: done.down
  sleep --ms=20
  print "HEAP,$name,$((in-body - before) / TASKS),$((in-cleanup - before) / TASKS)"

heap-all:
  heap "warmup":: | b c | t-plain b c
  heap "plain":: | b c | t-plain b c
  heap "try":: | b c | t-try b c
  heap "critical":: | b c | t-critical b c
  heap "critical-limit":: | b c | t-critical-limit b c
  heap "deferred":: | b c | t-deferred b c
  heap "deferred-limit":: | b c | t-deferred-limit b c

main:
  print "START $system.architecture word=$system.BYTES-PER-WORD"
  heap-all
  time-all
  stack-all
  print "TEST DONE"
