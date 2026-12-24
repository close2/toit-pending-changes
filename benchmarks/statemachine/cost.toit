import system
import net.tcpip.stack show *
import net.tcpip.dhcp4 show *
import net.tcpip.effects show *
N ::= 60
used -> int:
  3.repeat: system.process-stats --gc
  return (system.process-stats --gc)[system.STATS-INDEX-ALLOCATED-MEMORY]
allocated -> int: return (system.process-stats)[system.STATS-INDEX-BYTES-ALLOCATED-IN-OBJECT-HEAP]
main:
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
    if round == 1: print "heap per selecting client: $((used - before) / N) B"
  s := Stack #[2, 0, 0, 0, 0, 2]
  s.set-link-up true 1 effects
  s.start-dhcp 1 effects
  M ::= 20000
  best := int.MAX
  bytes := 0
  5.repeat:
    b := allocated
    start := Time.monotonic-us
    M.repeat:
      s.handle-timeouts s.next-deadline effects
      while effects.take-first: null
    best = min best (Time.monotonic-us - start)
    bytes = (allocated - b) / M
  print "retransmission: $(best * 1000 / M) ns, $bytes B allocated"
