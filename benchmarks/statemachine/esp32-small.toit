import system

used -> int:
  3.repeat: system.process-stats --gc
  return (system.process-stats --gc)[system.STATS-INDEX-ALLOCATED-MEMORY]

class PlainSwitch:
  is-on_ := false
  level_ := 0
  toggle: is-on_ = not is-on_
  set level/int: if is-on_: level_ = level
  get -> int: return is-on_ ? level_ : 0

monitor MonitorSwitch:
  is-on_ := false
  level_ := 0
  toggle: is-on_ = not is-on_
  set level/int: if is-on_: level_ = level
  get -> int: return is-on_ ? level_ : 0

statemachine Switch:
  toggle -> none:
  set level/int -> none:
  get -> int: return 0
  initial state off:
    toggle: become on
  state on:
    level := 0
    toggle: become off
    set new: level = new
    get: return level

statemachine Runner:
  stop -> none:
  initial state on:
    run: sleep --ms=100_000
    stop: become off
  state off:

N ::= 50
M ::= 2000

memory name/string [create]:
  objects := List N
  size := 0
  2.repeat:
    objects.fill null
    before := used
    N.repeat: objects[it] = create.call
    yield
    size = (used - before) / N
  print "memory: $name: $size B"

time name/string [block]:
  best := int.MAX
  3.repeat:
    start := Time.monotonic-us
    M.repeat block
    best = min best (Time.monotonic-us - start)
  print "time: $name: $(best * 1000 / M) ns"

main:
  print "architecture $system.architecture"
  memory "class": PlainSwitch
  memory "monitor": MonitorSwitch
  memory "statemachine": Switch
  runners := []
  before := used
  10.repeat: runners.add Runner
  yield
  print "memory: statemachine with a running task: $((used - before) / 10) B"
  runners.do: it.stop
  time "empty loop": null
  plain := PlainSwitch
  monitored := MonitorSwitch
  machine := Switch
  plain.toggle
  monitored.toggle
  machine.toggle
  time "class set": plain.set it
  time "monitor set": monitored.set it
  time "statemachine set": machine.set it
  time "class toggle": plain.toggle
  time "monitor toggle": monitored.toggle
  time "statemachine toggle": machine.toggle
  print "TEST DONE"
