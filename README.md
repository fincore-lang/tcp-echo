# tcp-echo

Zero-GC, zero-`libc`, statically compiled TCP echo server written in **FinCore v0.40.0** (Minimal & Dependent Core).

## Highlights

- **First-class dependent types & refinements (`echo/echo.fc`):**
  - Direct type-level function `func ConnBufType(bufSize usize) Type { return [bufSize]u8 }` (zero `Code`/`El`, zero heap allocation).
  - Dependent return refinement `(n usize where n <= len(data), err error)` proven statically by FinCore's linear prover.
  - Value refinement `type Port = u16 where self > 0`.
- **Unified algebraic effects & Koka-style `with` ZLayers:**
  - Protocol logic (`echo.HandleConn`, `echo.WriteAll`) depends only on `cap.ConnIO` — tested in microseconds with zero sockets (`echo/echo_test.fc`) and wired to live TCP sockets via `with io := withConn(conn)` (`main.fc`).
- **Linear resource safety & deterministic cleanup:**
  - `Listener` and `Conn` are `linear` types closed deterministically via `defer` — connection leaks (`E3005`) and double closes (`E3003`) are compile-time errors.
- **Two-tier totality (`Total` < `with Guarded`):**
  - `echo.WriteAll` is **Layer-2 Total** (`decreases(len(rem))`).
  - `echo.HandleConn` and `serve` are **Layer-3 Productive Coinduction (`with Guarded`)** — every loop back-edge is statically proven to cross a productive I/O step (`E4006`).
- **Bounded structured concurrency & graceful drain:**
  - `scope conns := NewScope(MaxConns)` enforces a hard connection ceiling (`1024`) with backpressure (`conns.Ready`), automatic closure effect inference (`conns.Go(func() { ... })`), and `SIGINT`/`SIGTERM` graceful drain (`conns.WaitTimeout(DrainHorizon)`).

## Quick Start

```bash
# Type-check & run unit + live loopback integration tests
make test

# Build standalone static binary (zero libc, zero runtime dependencies)
make build

# Run on default 0.0.0.0:8080 (or override via arg / ECHO_ADDR)
./tcp-echo 127.0.0.1:8080
```
