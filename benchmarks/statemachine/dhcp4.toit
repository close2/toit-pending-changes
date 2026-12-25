// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be
// found in the lib/LICENSE file.

import .configuration
import .deadline-queue show DeadlineEntry
import .effects show Effects
import .packet show PacketView
import .stack show Stack BROADCAST-IPV4-ADDRESS
import .wire.dhcp4 as wire

DHCP-CLIENT-PORT ::= 68
DHCP-SERVER-PORT ::= 67

DHCP-INIT ::= 0
DHCP-SELECTING ::= 1
DHCP-REQUESTING ::= 2
DHCP-PROBING ::= 3
DHCP-BOUND ::= 4
DHCP-RENEWING ::= 5
DHCP-REBINDING ::= 6

dhcp-state-name state/int -> string:
  return ["init", "selecting", "requesting", "probing", "bound", "renewing", "rebinding"][state]

/** Timing policy for the DHCP client. */
class DhcpClientPolicy:
  /** First retransmission interval; doubles up to $maximum-retry-us. */
  initial-retry-us/int
  maximum-retry-us/int
  /** How long to wait for an ARP conflict after an ACK. */
  probe-wait-us/int
  /** Restart delay after a DECLINE. */
  decline-delay-us/int
  /** Minimum interval between renewal retransmissions. */
  minimum-renewal-retry-us/int

  constructor
      --.initial-retry-us=2_000_000
      --.maximum-retry-us=64_000_000
      --.probe-wait-us=500_000
      --.decline-delay-us=10_000_000
      --.minimum-renewal-retry-us=60_000_000:
    if initial-retry-us < 100_000 or maximum-retry-us < initial-retry-us or
        probe-wait-us < 0 or decline-delay-us < 0 or minimum-renewal-retry-us < 1_000_000:
      throw "INVALID_ARGUMENT"

/** The lease currently held or being acquired. */
class DhcpLease:
  address/ByteArray
  prefix-length/int
  gateways/List
  dns-servers/List
  server/ByteArray
  lease-us/int
  renewal-us/int
  rebinding-us/int
  acquired-us/int

  constructor .address .prefix-length .gateways .dns-servers .server
      .lease-us .renewal-us .rebinding-us .acquired-us:

  expires-us -> int: return acquired-us + lease-us

  configuration -> Ipv4Configuration:
    return Ipv4Configuration address prefix-length --gateways=gateways --dns-servers=dns-servers

/**
An RFC 2131 DHCP client for one interface.

The client is owned and driven by a $Stack: it receives server messages
  through $handle, ARP conflicts through $address-conflict and timers
  through $handle-timeout, and it installs the acquired configuration on the
  stack. Address conflict detection uses one ARP probe as ESP-IDF's lwIP does.
*/
statemachine DhcpClient:
  stack_/Stack
  policy/DhcpClientPolicy
  hostname/string?
  deadline_/DeadlineEntry := DeadlineEntry null
  transaction-id_/int := 0
  started-us_/int := 0
  // The time and the effects of the event that is being handled.
  now_/int := 0
  effects_/Effects? := null

  constructor .stack_ --.policy=DhcpClientPolicy --.hostname=null:
    deadline_.owner = this

  // What is visible from the outside.

  abstract state -> int
  lease -> DhcpLease?: return null
  /** The address being probed or held, for ARP conflict detection. */
  candidate-address -> ByteArray?: return null

  start now-us/int effects/Effects -> none:
    set-context_ now-us effects
    become selecting

  /** Releases the lease, if any, and stops all timers. */
  stop now-us/int effects/Effects -> none:
    set-context_ now-us effects
    release_ "dhcp-stopped"
    become idle

  /** Restarts acquisition after link loss. */
  restart now-us/int effects/Effects -> none:
    set-context_ now-us effects
    abandon_ "link-down"
    become selecting

  /** Processes a DHCP server message addressed to this client. */
  handle message/wire.Packet now-us/int effects/Effects -> none:
    if message.op != wire.OP-REPLY or message.transaction-id != transaction-id_: return
    if not message.client-hardware-equals stack_.hardware-address: return
    set-context_ now-us effects
    type := message.option-uint8 wire.OPTION-MESSAGE-TYPE
    if type == wire.MESSAGE-NAK:
      on-nak_
    else if type == wire.MESSAGE-OFFER or type == wire.MESSAGE-ACK:
      answer := lease-from_ message now-us
      if not answer: return
      if type == wire.MESSAGE-OFFER: on-offer_ answer
      else: on-ack_ answer

  /** Reports that $hardware-address uses the address we are probing or holding. */
  address-conflict hardware-address/ByteArray now-us/int effects/Effects -> none:
    set-context_ now-us effects
    on-conflict_

  handle-timeout kind/int now-us/int effects/Effects -> none:
    set-context_ now-us effects
    on-timeout_

  // The events. By default, they are ignored.

  on-offer_ offer/DhcpLease -> none:
  on-ack_ answer/DhcpLease -> none:
  on-nak_ -> none:
  on-conflict_ -> none:
  on-timeout_ -> none:
  /** Tells the server that the address isn't needed anymore. */
  release_ reason/string -> none:
  /** Sets the reason for giving up the address. */
  abandon_ reason/string -> none:

  // The states. The types of the events are in the declarations above.

  initial state idle:
    state: return DHCP-INIT
    enter: stack_.deadlines_.cancel deadline_

  /** Looks for a server. */
  state selecting:
    retry-us := policy.initial-retry-us

    state: return DHCP-SELECTING

    enter:
      begin-transaction_
      discover_

    on-offer_ offer: become requesting offer

    on-timeout_:
      retry-us = min policy.maximum-retry-us (retry-us * 2)
      discover_

    discover_:
      send_ wire.MESSAGE-DISCOVER
      arm-with-jitter_ retry-us

  /** Asks the server for the address that it offered. */
  state requesting offer/DhcpLease:
    retry-us := policy.initial-retry-us

    state: return DHCP-REQUESTING
    enter: request_
    on-ack_ answer: become probing answer
    on-nak_: become selecting

    on-timeout_:
      retry-us = min policy.maximum-retry-us (retry-us * 2)
      if retry-us == policy.maximum-retry-us: become selecting
      request_

    request_:
      send_ wire.MESSAGE-REQUEST --requested-address=offer.address --server-identifier=offer.server
      arm-with-jitter_ retry-us

  /** Checks that nobody else uses the address. */
  state probing candidate/DhcpLease:
    state: return DHCP-PROBING
    candidate-address: return candidate.address

    enter:
      stack_.dhcp-arp-probe_ candidate.address effects_
      arm_ --us=policy.probe-wait-us

    on-conflict_:
      send_ wire.MESSAGE-DECLINE --requested-address=candidate.address --server-identifier=candidate.server
      become declined

    on-timeout_: become leased candidate

  /** Gives the server time to offer a different address. */
  state declined:
    state: return DHCP-INIT
    enter: arm_ --us=policy.decline-delay-us
    on-timeout_: become selecting

  /** Uses the address, until the lease is lost. */
  state leased lease/DhcpLease:
    reason := "dhcp-expired"

    candidate-address: return lease.address

    enter:
      install_
      stack_.dhcp-arp-announce_ lease.address effects_

    leave: stack_.dhcp-unbound_ now_ effects_ --reason=reason

    install_: stack_.dhcp-bound_ lease.configuration now_ effects_

    on-conflict_:
      // RFC 5227 section 2.4: cede the address rather than fight for it.
      reason = "address-conflict"
      become selecting

    abandon_ why: reason = why

    release_ why:
      reason = why
      send_ wire.MESSAGE-RELEASE
          --client-address=lease.address
          --server-identifier=lease.server
          --destination=lease.server
          --broadcast=false

    /** Nothing to do until it is time to extend the lease. */
    initial state bound:
      state: return DHCP-BOUND
      enter: arm_ --us=(lease.acquired-us + lease.renewal-us - now_)

      on-timeout_:
        begin-transaction_
        become renewing

    /** Asks for an extension until $until-us_. Retransmits halfway, at most every minute. */
    state extending:
      is-last-attempt := false

      abstract until-us_ -> int
      /** The server to ask, or null for all of them. */
      abstract server_ -> ByteArray?
      abstract on-expired_ -> none

      on-ack_ answer:
        if answer.address != lease.address:
          // The server moved us to a different address.
          reason = "dhcp-readdressed"
          become probing answer
        lease = answer
        install_
        become bound

      on-nak_:
        reason = "dhcp-nak"
        become selecting

      on-timeout_:
        if is-last-attempt: on-expired_
        else: extend_

      extend_:
        send_ wire.MESSAGE-REQUEST
            --client-address=lease.address
            --destination=(server_ or BROADCAST-IPV4-ADDRESS)
            --broadcast=(not server_)
        remaining-us := max 0 (until-us_ - now_)
        wait-us := max policy.minimum-renewal-retry-us (remaining-us / 2)
        is-last-attempt = wait-us >= remaining-us
        arm_ --us=(min wait-us remaining-us)

      /** Asks the server of the lease. */
      state renewing:
        state: return DHCP-RENEWING
        until-us_: return lease.acquired-us + lease.rebinding-us
        server_: return lease.server
        enter: extend_
        on-expired_: become rebinding

      /** Asks all servers. */
      state rebinding:
        state: return DHCP-REBINDING
        until-us_: return lease.expires-us
        server_: return null

        enter:
          is-last-attempt = false
          extend_

        on-expired_: become selecting

  // Helpers.

  set-context_ now-us/int effects/Effects -> none:
    now_ = now-us
    effects_ = effects

  /** Sets the timer, replacing the previous one. */
  arm_ --us/int -> none:
    stack_.deadlines_.arm deadline_ (now_ + us) 0

  arm-with-jitter_ us/int -> none:
    arm_ --us=(us + (random (us / 4 + 1)))

  begin-transaction_ -> none:
    transaction-id_ = random 0x1_0000_0000
    started-us_ = now_

  send_ type/int
      --client-address/ByteArray=#[0, 0, 0, 0]
      --requested-address/ByteArray?=null
      --server-identifier/ByteArray?=null
      --destination/ByteArray=BROADCAST-IPV4-ADDRESS
      --broadcast/bool=true -> none:
    seconds := min 0xffff ((now_ - started-us_) / 1_000_000)
    message := wire.build-client type stack_.hardware-address transaction-id_
        --client-address=client-address
        --requested-address=requested-address
        --server-identifier=server-identifier
        --seconds=seconds
        --broadcast=broadcast
        --hostname=hostname
    stack_.dhcp-transmit_ message client-address destination now_ effects_


  /** Extracts and validates a lease from an OFFER or ACK. */
  lease-from_ message/wire.Packet now-us/int -> DhcpLease?:
    address := message.your-address
    if not valid-unicast-ipv4-address address: return null
    server := message.option-address wire.OPTION-SERVER-IDENTIFIER
    if not server: server = message.server-address
    if not valid-unicast-ipv4-address server: return null
    lease-seconds := message.option-uint32 wire.OPTION-LEASE-TIME
    if not lease-seconds or lease-seconds == 0: return null
    mask := message.option-address wire.OPTION-SUBNET-MASK
    prefix := mask ? (prefix-length-of_ mask) : (classful-prefix_ address)
    if not prefix: return null
    gateways := []
    routers := message.option-addresses wire.OPTION-ROUTER
    dns := message.option-addresses wire.OPTION-DNS-SERVER
    lease-us := lease-seconds * 1_000_000
    renewal := message.option-uint32 wire.OPTION-RENEWAL-TIME
    rebinding := message.option-uint32 wire.OPTION-REBINDING-TIME
    // Clamp degenerate timers instead of rejecting the lease.
    // A timer of 0 would renew again as soon as the server has answered.
    renewal-us := renewal and renewal > 0 ? renewal * 1_000_000 : lease-us / 2
    rebinding-us := rebinding and rebinding > 0 ? rebinding * 1_000_000 : lease-us * 7 / 8
    if rebinding-us >= lease-us: rebinding-us = lease-us * 7 / 8
    if renewal-us >= rebinding-us: renewal-us = rebinding-us / 2
    // The constructor rejects the network and broadcast addresses of the prefix.
    // Such an answer must not take down the reactor.
    candidate/Ipv4Configuration? := null
    catch: candidate = Ipv4Configuration address prefix
    if not candidate: return null
    if routers:
      routers.do: | router/ByteArray |
        if gateways.size < MAX-GATEWAYS and candidate.is-on-link-unicast router: gateways.add router
    dns-servers := []
    if dns:
      dns.do: | server/ByteArray |
        if dns-servers.size < MAX-DNS-SERVERS and valid-unicast-ipv4-address server: dns-servers.add server
    return DhcpLease address prefix gateways dns-servers server lease-us renewal-us rebinding-us now-us

  static prefix-length-of_ mask/ByteArray -> int?:
    if mask.size != 4: return null
    value := ipv4-key mask
    length := 0
    while length < 32 and (value & (0x8000_0000 >> length)) != 0: length++
    // The mask must be contiguous.
    if value != ((0xffff_ffff << (32 - length)) & 0xffff_ffff): return null
    if length == 0 or length > 30: return null
    return length

  static classful-prefix_ address/ByteArray -> int?:
    first := address[0]
    if first < 128: return 8
    if first < 192: return 16
    if first < 224: return 24
    return null
