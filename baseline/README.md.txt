# StreamVByte in Blood

Encode and decode unsigned 32-bit integers. The [codec](svb.blood), [CLI](cli.blood) and [tests](verify.blood) use Blood only. They build and run independently of the C project. The default path uses 128-bit SIMD and a scalar tail. The separate scalar implementation provides a reference.

[Measurements and charts](REPORT.md) · [All timings](results/TABLES.md) · [Decisions and build audit](DECISIONS.md) · [License and notices](NOTICE.md)

## Run the example

Use Blood 0.0.25, store e480e909, and macOS command line tools. Tested on Apple Silicon, little endian. Run from this directory. Put Blood on PATH or set `BLOOD` to its absolute path for Make.

```sh
make
make test
./build/svb
./build/svb plain 0 100 200 300 400 500 600 700
./build/svb delta 4294967295 0 0 256 255
```

The demo prints the encoded hex, then decodes the exact stream and verifies every value. With no arguments the expected hex is `40550064c82c019001f4015802bc02`. The delta example prints `d001000001ffffffff`. Empty lists are valid. Supply decimal uint32 values. An invalid argument exits with code 2.

## Use the library

Add [svb.blood](svb.blood) to a Blood package. The namespace is `svb`. Create the tables once and keep both buffers for later calls.

```blood
let t=svb.tables()
let ids=[101u32,101,357,90000]
let n=ids.len().to_u32()
let buf=Vec.filled(svb.bound(n),0u8)
let out=Vec.filled(ids.len(),0u32)
let .Some(size)=svb.encode(t,ids,mut buf,true,100) else { return }
let .Some(used)=svb.decode(t,buf[0..size],mut out,n,true,100) else { return }
assert used==size && out[3]==90000
```

- Store the count, mode, frame length and starting value separately. The wire format contains only the controls and payload. Use `false` for plain values. The codec ignores the previous value in this mode.
- With `true`, the first difference is the first ID minus the supplied previous value. Each following difference uses the preceding ID. Subtraction and addition wrap modulo 2³². For consecutive frames, pass the last decoded ID to the next call. An empty frame leaves it unchanged.
- Each control byte describes up to four integers in low-to-high two-bit fields. Width is field plus one. The payload stores the low bytes of each integer in little-endian order. Encoders use the shortest width and clear unused fields. Count zero takes zero bytes. This project implements the standard 1/2/3/4 format and its delta variant. It excludes 0/1/2/4 and zigzag.
- `bound(n)` returns `ceil(n/4) + 4n` as u64. Checked `encode` needs at least this many bytes and a count that fits u32. A vector store can change bytes after the returned size within that bound. Save only the returned prefix.
- `valid(t,src,n)` checks exact framing and zero unused control bits. `decode` also checks output capacity. Both checked codec calls return `.None` before writing on failure, or `.Some(bytes)` on success. Pass exactly one frame. Wider representations of small integers are accepted. Structural checks cannot detect all payload corruption or a wrong previous value.
- `encode_trusted` and `decode_trusted` return u64 and skip preflight. Decoding takes `(t,src,mut out,delta,prev)` and uses the output slice length as count. Use a correct count and well-formed input. `scalar_encode` and `scalar_decode` have the same trusted contracts without the tables argument. Invalid arguments can trap. All paths require disjoint input and output. No Blood path needs padding.
- The encoder calculates four widths with SIMD comparisons, forms a control and shuffles bytes. The decoder expands with a second table. It computes two four-lane prefix sums per iteration in delta mode. It switches to one group and then scalar reads when fewer than 32 or 16 bytes remain.

## Reproduce the comparison

Run the following serially on macOS. Git needs network access only for missing comparison checkouts. The timing commands use ordinary process statistics and clocks. Run as a normal user with access to `/bin/ps`. The runner waits during high CPU use. New runs replace the corresponding files in `results/`.

```sh
make fetch
make check
make stock
make bench
make report
```

`check` includes product tests, upstream unit tests, cross-decoding and a comparison with the [frozen manifest](comparison/frozen.csv). The upstream random generator uses the host C library. A different implementation of rand may fail the manifest check. `stock` runs upstream perf. `bench` runs the matched sweep and fresh-process memory trials. `report` regenerates the tables, CSV summary and SVG charts from the stored samples with Blood alone. [REPORT.md](REPORT.md) interprets the captured run.

The original C decoders receive trusted data and at least 16 bytes of accessible padding. The harness allocates this space in addition to the Blood bound. It never passes malformed input to the C decoder. Keep counts within the tested sizes when using this harness. Upstream uses 32-bit arithmetic in some control-length calculations.

For an additional bounds check, run `BLOOD_CPU=-mcpu=native blood --db build/db test --release --asan`. The [decision record](DECISIONS.md) describes the isolated C sources, Make rules and host APIs.
