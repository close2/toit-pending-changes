// Benchmarks of the `deferred` statement. The results are in docs/deferred.md.
// All variants are measured in changing order. The names that end in "2" are
// identical copies, which show how large the measuring error is.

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

LONG-MS ::= 100_000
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


direct [cleanup] -> none:
  self ::= Task_.current
  deadline := self.deadline_
  self.critical-count_++
  self.deadline_ = null
  try:
    cleanup.call
  finally:
    self.deadline_ = deadline
    self.critical-count_--

direct is-exception/bool timeout-ms/int is-silent/bool [cleanup] -> none:
  self ::= Task_.current
  old-deadline := self.deadline_
  deadline := Time.monotonic-us + timeout-ms * 1000
  self.critical-count_++
  self.deadline_ = deadline
  try:
    cleanup.call
  finally: | is-cleanup-exception exception |
    self.deadline_ = old-deadline
    self.critical-count_--
    if is-cleanup-exception
        and exception.value == DEADLINE-EXCEEDED-ERROR
        and Time.monotonic-us >= deadline
        and (is-silent or is-exception):
      return

n-direct:
  try:
    work
  finally: direct: cleanup
n-direct-limit:
  try:
    work
  finally: | is-exception exception |
    direct is-exception 500 false: cleanup
e-direct:
  catch:
    try:
      fail
    finally: direct: cleanup
s-direct -> int:
  left := 0
  try:
    work
  finally: direct: left = frames-left
  return left
s-direct-limit -> int:
  left := 0
  try:
    work
  finally: | is-exception exception |
    direct is-exception LONG-MS false: left = frames-left
  return left

// Controls: identical to the versions without '2'.
e-plain2: catch: fail
e-try2:
  catch:
    try:
      fail
    finally:
      cleanup
e-deferred2:
  catch:
    deferred: cleanup
    fail
p-plain2:
  pin := gpio.Pin 4 --input
  pin.get
  pin.close
p-try2:
  pin := gpio.Pin 4 --input
  try:
    pin.get
  finally:
    pin.close
p-deferred2:
  pin := gpio.Pin 4 --input
  deferred: pin.close
  pin.get

rotate title/string names/List blocks/List n/int:
  times := List names.size: []
  ROUNDS ::= 2 * names.size
  ROUNDS.repeat: | round |
    names.size.repeat: | i |
      index := (i + round) % names.size
      code/Lambda := blocks[index]
      system.process-stats --gc stats
      start := Time.monotonic-us
      n.repeat: code.call
      times[index].add (Time.monotonic-us - start)
  names.size.repeat: | i |
    t/List := times[i]
    t.sort --in-place
    print "$title,$names[i],$(%.3f t[t.size / 2].to-float / n),$(%.3f t[0].to-float / n),$(%.3f t[t.size - 1].to-float / n)"

TASKS ::= 20
heap code/Lambda -> List:
  body := monitor.Latch
  end := monitor.Latch
  done := monitor.Semaphore
  before := allocated-memory
  TASKS.repeat:
    task::
      code.call body end
      done.up
  sleep --ms=60
  in-body := allocated-memory
  body.set 0
  sleep --ms=60
  in-cleanup := allocated-memory
  end.set 0
  TASKS.repeat: done.down
  sleep --ms=20
  return [in-body - before, in-cleanup - before]

main:
  print "START"
  names := ["plain", "try", "critical", "critical-limit", "deferred", "deferred-limit"]
  codes := [
    :: | b c | t-plain b c,
    :: | b c | t-try b c,
    :: | b c | t-critical b c,
    :: | b c | t-critical-limit b c,
    :: | b c | t-deferred b c,
    :: | b c | t-deferred-limit b c,
  ]
  body-bytes := List names.size: []
  cleanup-bytes := List names.size: []
  heap codes[0]
  12.repeat: | round |
    names.size.repeat: | i |
      index := (i + round) % names.size
      result := heap codes[index]
      body-bytes[index].add result[0]
      cleanup-bytes[index].add result[1]
  names.size.repeat: | i |
    b/List := body-bytes[i]
    c/List := cleanup-bytes[i]
    b.sort --in-place
    c.sort --in-place
    print "HEAP,$names[i],body,$(b[6] / TASKS),$(b[0] / TASKS),$(b[11] / TASKS),cleanup,$(c[6] / TASKS),$(c[0] / TASKS),$(c[11] / TASKS)"
  rotate "N" ["plain", "try", "critical", "deferred", "direct", "critical-limit", "deferred-limit", "direct-limit"] [
    :: n-plain, :: n-try, :: n-try-critical, :: n-deferred, :: n-direct, :: n-try-limit, :: n-deferred-limit, :: n-direct-limit] 1000
  rotate "E" ["plain", "plain2", "try", "try2", "critical", "deferred", "deferred2", "direct", "deferred-limit"] [
    :: e-plain, :: e-plain2, :: e-try, :: e-try2, :: e-try-critical, :: e-deferred, :: e-deferred2, :: e-direct, :: e-deferred-limit] 200
  rotate "P" ["plain", "plain2", "try", "try2", "deferred", "deferred2"] [
    :: p-plain, :: p-plain2, :: p-try, :: p-try2, :: p-deferred, :: p-deferred2] 200
  s-direct
  print "STACK,direct,$s-direct,direct-limit,$s-direct-limit,plain,$frames-left"
  print "TEST DONE"
