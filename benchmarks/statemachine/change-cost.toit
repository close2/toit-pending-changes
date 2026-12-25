/**
What a change of the state costs, on the host and on an ESP32.

Compares the `statemachine` with a class, a monitor, and with three machines that
  are written by hand on top of the runtime: one as the compiler generates it, one
  that reuses the objects of the states, and one that is flattened to a number for
  the state and fields in the machine.

See `change-cost-variants.py` for the variants of the runtime that show where the
  time goes.
*/

import system

M ::= 2_000
REPS ::= 5
time name/string [block]:
  best := int.MAX
  bytes := 0
  REPS.repeat:
    b := (system.process-stats)[system.STATS-INDEX-BYTES-ALLOCATED-IN-OBJECT-HEAP]
    start := Time.monotonic-us
    M.repeat block
    best = min best (Time.monotonic-us - start)
    bytes = ((system.process-stats)[system.STATS-INDEX-BYTES-ALLOCATED-IN-OBJECT-HEAP] - b) / M
  print "$(%-28s name) $(%5d best * 1000 / M) ns  $(%3d bytes) B"
main:
  print "architecture $system.architecture"
  plain := PlainSwitch
  monitored := MonitorSwitch
  machine := Switch
  hand := HandSwitch
  cached := CachedSwitch
  flat := FlatSwitch
  [plain, monitored, machine, hand, cached, flat].do: it.toggle
  time "empty loop": null
  time "class toggle": plain.toggle
  time "monitor toggle": monitored.toggle
  time "statemachine set": machine.set it
  time "statemachine toggle": machine.toggle
  time "by hand: set": hand.set it
  time "by hand: toggle": hand.toggle
  time "reused states: toggle": cached.toggle
  time "flat: set": flat.set it
  time "flat: toggle": flat.toggle
  print "TEST DONE"

class PlainSwitch:
  is-on_ := false
  level_ := 0
  toggle: is-on_ = not is-on_
  set level/int: if is-on_: level_ = level

monitor MonitorSwitch:
  is-on_ := false
  level_ := 0
  toggle: is-on_ = not is-on_
  set level/int: if is-on_: level_ = level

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

// The same machine by hand, as the compiler generates it.
class HState extends __State__:
  m/HandSwitch
  constructor .m:
  toggle -> none:
  set level/int -> none:
class HOff extends HState:
  constructor m: super m
  toggle: m.__become_ (HOn m)
class HOn extends HState:
  level := 0
  constructor m: super m
  toggle: m.__become_ (HOff m)
  set new: level = new
class HandSwitch extends __StateMachine__:
  constructor: __start_: HOff this
  toggle -> none: __event_: __state_.toggle
  set level/int -> none: __event_: __state_.set level

// By hand, but the objects of the states are reused.
class CState extends __State__:
  m/CachedSwitch
  constructor .m:
  toggle -> none:
  set level/int -> none:
class COff extends CState:
  constructor m: super m
  toggle:
    on := m.on_
    on.level = 0
    m.__become_ on
class COn extends CState:
  level := 0
  constructor m: super m
  toggle: m.__become_ m.off_
  set new: level = new
class CachedSwitch extends __StateMachine__:
  off_/COff? := null
  on_/COn? := null
  constructor:
    off_ = COff this
    on_ = COn this
    __start_: off_
  toggle -> none: __event_: __state_.toggle
  set level/int -> none: __event_: __state_.set level

// Flattened by hand: a number for the state, fields in the machine.
class FlatSwitch extends __StateMachine__:
  state_/int := 0
  level_ := 0
  constructor:
  toggle -> none:
    __event_:
      if state_ == 0:
        level_ = 0
        state_ = 1
      else:
        level_ = null
        state_ = 0
  set level/int -> none:
    __event_:
      if state_ == 1: level_ = level
