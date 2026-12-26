/** The same as `after-cost.toit`, with `run` and `sleep`. */
import system

N ::= 50
M ::= 2_000

statemachine WithRun:
  count := 0
  kick -> none:
  initial state waiting:
    kick: become waiting
    run:
      sleep (Duration --s=3600)
      count++
  state stopped:
  stop: become stopped

used -> int:
  3.repeat: system.process-stats --gc
  return (system.process-stats --gc)[system.STATS-INDEX-ALLOCATED-MEMORY]

main:
  print "architecture $system.architecture"
  machines := List N
  before := used
  N.repeat: machines[it] = WithRun
  yield
  print "run: $((used - before) / N) bytes for each waiting machine"
  machine/WithRun := machines[0]
  best := int.MAX
  5.repeat:
    start := Time.monotonic-us
    M.repeat:
      machine.kick
      // Let the task start, as it would in a real program.
      yield
    best = min best (Time.monotonic-us - start)
  print "run: $(best * 1000 / M) ns for a change of the state"
  machines.do: it.stop
  print "TEST DONE"
