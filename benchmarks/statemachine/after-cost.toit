/**
What a state that waits costs with `after`: memory for each machine, and the time
  for a change of the state that stops one timer and starts the next.
*/
import system

N ::= 50
M ::= 2_000

statemachine WithAfter:
  count := 0
  kick -> none:
  initial state waiting:
    kick: become waiting
    after --s=3600: count++
  state stopped:
  stop: become stopped

used -> int:
  3.repeat: system.process-stats --gc
  return (system.process-stats --gc)[system.STATS-INDEX-ALLOCATED-MEMORY]

main:
  print "architecture $system.architecture"
  machines := List N
  before := used
  N.repeat: machines[it] = WithAfter
  yield
  print "after: $((used - before) / N) bytes for each waiting machine"
  machine/WithAfter := machines[0]
  best := int.MAX
  5.repeat:
    start := Time.monotonic-us
    M.repeat: machine.kick
    best = min best (Time.monotonic-us - start)
  print "after: $(best * 1000 / M) ns for a change of the state"
  machines.do: it.stop
  print "TEST DONE"
