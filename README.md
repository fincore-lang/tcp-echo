# tcp-echo

Zero-GC, zero-`libc`, zero-`Context` **M:N coroutine** TCP echo server written in **FinCore v0.40.0** (Minimal & Dependent Core).

## Highlights

- **Structured Ambient Cancellation — ZERO `Context` / `drainCtx` plumbing:**
  - `sig.CancelOn(conns, SIGINT, SIGTERM)` and `conns.Cancel()` cancel the accept loop and all active connection coroutines atomically via `epoll`.
  - Lexical `timeout(idleTimeout) { ... }` sets per-operation deadlines automatically on the current coroutine.
  - Lexical `shield(drainHorizon) { ... }` opens a bounded uncancelable grace window so in-flight writes and `CloseWrite()` complete cleanly on shutdown.
- **M:N `epoll(7)` Coroutine Scheduler (`NewFiberScope`):**
  - Multiplexes up to **`10,000` concurrent coroutines** (`MaxConns = 10000`) onto a configurable pool of OS CPU worker threads (`ECHO_WORKERS=1..32`, default `4`) — zero `clone(2)` per connection!
  - All fiber stacks (`32 KiB` each, demand-paged by Linux) and descriptors live in one contiguous `mmap` region freed in $O(1)$ on exit.
  - At full peak (`10,000` simultaneous connections, `4` workers): ~`80–120 MiB` user-space RSS and only `4` OS threads (~`64 KiB` kernel stacks).
- **First-class dependent types & refinements (`echo/echo.fc`):**
  - Direct type-level function `func ConnBufType(bufSize usize) Type { return [bufSize]u8 }` (`4 KiB` streaming read chunk buffer on each coroutine's stack — does **not** cap message/stream length).
  - Dependent return refinement `(n usize where n <= len(data), err error)` proven statically by FinCore's linear prover.
  - Value refinement `type Port = u16 where self > 0`.
- **Unified algebraic effects & Koka-style `with` ZLayers:**
  - Protocol logic (`echo.HandleConn`, `echo.WriteAll`) depends only on `echo.ConnIO` — tested in microseconds with zero sockets (`echo/echo_test.fc`) and wired to live TCP sockets via `with io := withConn(conn)` (`main.fc`).
- **Linear resource safety & two-tier totality (`Total` < `with Guarded`):**
  - `Listener` and `Conn` are `linear` types closed deterministically via `defer`.
  - `echo.WriteAll` is **Layer-2 Total** (`decreases(len(rem))`); `echo.HandleConn` and `acceptLoop` are **Layer-3 `with Guarded`** (`E4006`).

## Configuration

| Environment Variable / CLI | Default | Description |
| :--- | :--- | :--- |
| `ECHO_ADDR` (or `argv[1]`) | `0.0.0.0:8080` | Bind address (`host:port`) |
| `ECHO_WORKERS` | `4` | Number of OS CPU worker threads (`1..32`) |

## Quick Start

```bash
# Type-check & run unit + 16-client concurrent loopback tests
make test

# Build standalone static binary (zero libc, zero runtime dependencies)
make build

# Run with 8 CPU worker threads on 127.0.0.1:8080
ECHO_WORKERS=8 ./tcp-echo 127.0.0.1:8080
```
