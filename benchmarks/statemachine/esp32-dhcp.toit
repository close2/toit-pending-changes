import system
import net.tcpip.stack show *
import net.tcpip.effects show *

N ::= 16
M ::= 300

used -> int:
  3.repeat: system.process-stats --gc
  return (system.process-stats --gc)[system.STATS-INDEX-ALLOCATED-MEMORY]

main:
  print "architecture $system.architecture"
  effects := Effects
  2.repeat: | round |
    stacks := List N:
      s := Stack #[2, 0, 0, 0, 0, 2]
      s.set-link-up true 1 effects
      s
    before := used
    stacks.do: it.start-dhcp 1 effects
    while effects.take-first: null
    sleep --ms=5
    print "round $round: heap per selecting client: $((used - before) / N) B"
  s := Stack #[2, 0, 0, 0, 0, 2]
  s.set-link-up true 1 effects
  s.start-dhcp 1 effects
  5.repeat:
    start := Time.monotonic-us
    M.repeat:
      s.handle-timeouts s.next-deadline effects
      while effects.take-first: null
    print "retransmission: $((Time.monotonic-us - start) / M) us"
  print "TEST DONE"
