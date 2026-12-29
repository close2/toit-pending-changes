# Decisions

**Answered on 2026-12-26:** yes to D1 and D3 to D16, as recommended. For D2, the last 4 of the 32 tasks and 8 of the 64 places in the queue are reserved for programs that have none. D1 was dropped on 2026-12-28: the system process should run out of memory and restart, unless avoiding it is trivial and cheap; user containers can handle it themselves. The state of the work is in [FLORIAN.md](../FLORIAN.md#questions).

Things we found but didn't change, because they change the behavior of Toit.
Each has the options and what we would do. An answer like "D2: yes" is enough.
"From code" means that nobody has seen it happen; it was only read.

The questions in [FLORIAN.md](../FLORIAN.md) aren't repeated here.

## System and firmware

- **D1.** Messages are lost if the receiver is out of memory, for example the notice that another process has ended. Whoever waits for it waits forever. This is rarer with [#3530](https://github.com/toitlang/toit/pull/3530). Options: (a) accept it, (b) reserve memory for such messages, (c) try again later. Recommendation: (c) for notices about ended processes, (a) for the rest.
- **D2.** Two programs together can still block all services. One program can use 24 of the 32 tasks ([#3475](https://github.com/toitlang/toit/pull/3475)), so two can use all. Options: (a) accept it, (b) keep a few tasks for programs that have none. Recommendation: (a) until somebody has the problem.
- **D3.** Settings in flash fail completely if the storage area of ESP-IDF (NVS) has no free page. Options: (a) an error, as now, (b) erase the area. (b) also deletes the data of others. Recommendation: (a), but document how to erase it.

## Network

- **D4.** Large UDP packets. The new stack drops packets above 1472 bytes and keeps at most 4 waiting ones. Options: (a) document it, (b) make it configurable. Recommendation: (b), with the current values as default.
- **D5.** A UDP packet above 2048 bytes that is sent through a network service is split into two packets. The receiver gets two half messages. Options: (a) throw an error, (b) support up to the real limit. Recommendation: (a), as (b) costs memory.
- **D6.** DNS: if a server answers "I have a problem", the next server isn't asked. This is documented. Other systems do ask the next one. Recommendation: ask the next one, and only report the error if all servers have failed.
- **D7.** ESP-NOW: adding a peer with a rate turns off all normal Wi-Fi speeds (from code). The device then only understands the long-range mode. Recommendation: keep the normal modes switched on, but test it with two boards first.

## Memory

- **D8.** `json.stringify` needs one large free block of memory. With 24 KB free a document of 7 KB failed, because the memory was in small pieces. `json.encode-stream` doesn't have the problem. Recommendation: let the HTTP client use `encode-stream` for `post-json`.
- **D9.** ESP32 build options that aren't consistent: where the PSRAM is used, and 26 KB of Wi-Fi buffers on the S3. Recommendation: measure on a board, then use one setting for all.

## Tools

- **D10.** A command with subcommands and a default (`toit`) silently ignores some options, for example `toit --sdk-dir=x foo.toit`. Options: (a) an error, (b) pass them on. Recommendation: (b), because (a) breaks existing calls.

## Bluetooth

- **D11.** BLE: if a program answers a read request too late, the answer is used for the next request. Seen on a board: the value is an old one. Options: (a) leave it, as the new Bluetooth implementation in Toit replaces this code, (b) number the requests. Recommendation: (a) if the new one comes soon.

## Releases

- **D14.** `ci.yml` also updates AUR and winget for pre-releases, `tar-ball.yml` doesn't. Shall these users get pre-releases? Recommendation: no.
- **D15.** Editing the text of an old Jaguar release builds it again, and sets AUR and winget back to it (from code). Recommendation: only react to `released`.
- **D16.** (Wrong, see the correction in [FLORIAN.md](../FLORIAN.md#questions): `toitlang/esptool` still uses it.) Nothing has used `action-code-sign` since 2024. Recommendation: archive it.

## Artemis

- **D12.** A firmware download is cut off after 3 minutes. On slow links it takes several synchronizations. Recommendation: a timeout per received block instead, and a much larger total limit.
- **D13.** One failed connection throws away a new firmware. The device goes back to the old one and downloads everything again. Recommendation: allow several attempts (for example 10 minutes) before going back.
