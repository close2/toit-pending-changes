import crypto.sha256
import net.tcpip.stack show *
import net.tcpip.dhcp4 show *
import net.tcpip.effects show *
import net.tcpip.packet show PacketView
import net.tcpip.wire.arp as arp
import net.tcpip.wire.dhcp4 as wire
import net.tcpip.wire.ethernet as ethernet
import net.tcpip.wire.ipv4 as ipv4
import net.tcpip.wire.udp as udp

SERVER ::= #[192, 168, 4, 1]
SERVER-HW ::= #[2, 0, 0, 0, 0, 1]
CLIENT-HW ::= #[2, 0, 0, 0, 0, 2]

/** Independent of the generator that the client uses. */
class Lcg:
  state/int := ?
  constructor .state:
  next n/int -> int:
    state = (state * 1103515245 + 12345) & 0x7fff_ffff
    return (state >> 8) % n

last-request/wire.Packet? := null
visited := {:}

main args:
  from := int.parse args[0]
  to := int.parse args[1]
  verbose := args.size > 2
  for seed := from; seed < to; seed++: print "$seed $(run-seed seed verbose)"
  names := visited.keys.sort
  print "coverage: $(names.map: "$it=$visited[it]")"

run-seed seed/int verbose/bool -> string:
  set-random-seed "seed-$seed"
  rng := Lcg seed * 7919 + 1
  now := 1_000_000
  effects := Effects
  client := Stack CLIENT-HW
  client.set-link-up true now effects
  sha := sha256.Sha256
  last-request = null
  note := : | s/string |
    if verbose: print "  $s"
    sha.add s
  drain := :
    while effect := effects.take-first:
      if effect is TransmitEffect:
        note.call "tx $(effect.frame[..effect.length])"
        frame/ByteArray := effect.frame
        if frame[12] == 8 and frame[13] == 6 and frame[21] == 1 and frame[38..42] == SERVER and frame[28..32] != #[0, 0, 0, 0] and frame[28..32] != SERVER:
          // Answer ARP requests for the server, so that unicast renewals work.
          reply := frame[14..42].copy
          reply[7] = 2
          reply.replace 8 SERVER-HW
          reply.replace 14 SERVER
          reply.replace 18 frame[22..32]
          client.handle-frame (ethernet.build CLIENT-HW SERVER-HW ethernet.ETHERTYPE-ARP (PacketView reply)) now effects
        catch:
          packet := ipv4.parse (ethernet.parse (PacketView effect.frame)).payload
          last-request = wire.parse (udp.parse packet.payload).payload
      else if effect is ConfigurationChangedEffect:
        note.call "config $effect.reason $(effect.configuration != null)"
        visited.update effect.reason --init=0: it + 1
      else: note.call "effect"
  // Sometimes, the client is started without a link.
  client.start-dhcp now effects
  drain.call
  300.repeat: | step |
    before := client.dhcp-state
    action := rng.next 100
    if action < 45:
      // The timer. Sometimes late.
      deadline := client.next-deadline
      if deadline and deadline > now: now = deadline
      if (rng.next 10) == 0: now += (rng.next 1000) * 1_000_000
      client.handle-timeouts now effects
    else if action < 90:
      if last-request:
        // Mostly the useful answer, but also everything else.
        useful := before == DHCP-SELECTING ? wire.MESSAGE-OFFER : wire.MESSAGE-ACK
        k := rng.next 20
        type := k < 14 ? useful : k < 16 ? wire.MESSAGE-NAK : k < 18 ? wire.MESSAGE-OFFER : wire.MESSAGE-ACK
        now += rng.next 200_000
        host := (rng.next 12) == 0 ? 8 : 7
        e := catch:
          frame := type == wire.MESSAGE-NAK
              ? (answer type last-request --host=0 --lease=0)
              : (answer type last-request --host=host --lease=(rng.next 5) * 300)
          client.handle-frame frame now effects
        if e: note.call "exception $e"
    else if action < 94:
      // Another host claims an address.
      address := #[192, 168, 4, (rng.next 3) == 0 ? 8 : 7]
      claim := arp.build-request #[2, 0, 0, 0, 0, 9] address address
      client.handle-frame (ethernet.build #[0xff, 0xff, 0xff, 0xff, 0xff, 0xff] #[2, 0, 0, 0, 0, 9] ethernet.ETHERTYPE-ARP (PacketView claim)) now effects
    else if action < 98:
      client.set-link-up false now effects
      drain.call
      now += rng.next 5_000_000
      if (rng.next 2) == 0: client.handle-timeouts now effects
      client.set-link-up true now effects
    else:
      client.stop-dhcp now effects
      drain.call
      if (rng.next 3) == 0:
        client.set-link-up false now effects
        client.start-dhcp now effects
        client.set-link-up true now effects
      else:
        client.start-dhcp now effects
    drain.call
    state := client.dhcp-state
    visited.update "$(dhcp-state-name before)>$(dhcp-state-name state)" --init=0: it + 1
    lease := client.dhcp-lease
    note.call "$step a=$action s=$state l=$(lease ? lease.address : null) d=$client.next-deadline"
  client.stop-dhcp now effects
  drain.call
  hash := sha.get
  return "$(hash[0..8])"

answer type/int request/wire.Packet --host/int --lease/int -> ByteArray:
  message := type == wire.MESSAGE-NAK
      ? (wire.build-server type request SERVER)
      : (wire.build-server type request SERVER
          --your-address=#[192, 168, 4, host]
          --subnet-mask=#[255, 255, 255, 0]
          --lease-seconds=lease)
  datagram := udp.build SERVER BROADCAST-IPV4-ADDRESS DHCP-SERVER-PORT DHCP-CLIENT-PORT (PacketView message)
  reply := ipv4.build SERVER BROADCAST-IPV4-ADDRESS ipv4.PROTOCOL-UDP (PacketView datagram) --identification=0
  return ethernet.build CLIENT-HW SERVER-HW ethernet.ETHERTYPE-IPV4 (PacketView reply)
