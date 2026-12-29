# StreamVByte in Blood

Encode and decode unsigned 32-bit integers. The [codec](svb.blood), [CLI](cli.blood) and [tests](verify.blood) use Blood only. They build and run independently of the C project. The default path uses 128-bit SIMD and a scalar tail. The separate scalar implementation provides a reference.

[Short plain decode and dense IDs](short/REPORT.md) · [Previous alignment study](align/REPORT.md) · [Earlier page study](width/REPORT.md) · [Earlier measurements for all operations](REPORT.md) · [Assembly analysis](tuning/README.md) · [Paired before and after](tuning/paired.md) · [All timings](results/TABLES.md) · [Decisions and build audit](DECISIONS.md) · [License and notices](NOTICE.md)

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
- For a valid minimum-length frame with a whole number of 32-value batches, plain decode widens bytes directly. Other short frames test control words. The general page loop checks 512 control bytes at a time. A uniform page of 2,048 integers uses a dedicated loop for its width. On frames at least as large as the raw array, the decoder copies up to 16 consecutive full four-byte pages per call after checking all their controls. Mixed pages compute eight offsets per 32 integers. Short streams and partial pages check one control word at a time. Uniform blocks read exactly 32, 64, 96 or 128 payload bytes. Mixed and delta blocks use a 144-byte window, then shorter SIMD groups and a bounded scalar tail. The thresholds are internal.
- The encoder reduces four lane widths into both a control and a payload size. Delta decode computes two local prefix sums at a time.

## Reproduce the short decoder study

From this directory, run these commands serially. Skip the fetch if both checkouts are present. The [study Makefile](comparison/short/Makefile) reuses the alignment runner and Blood reports. The timing commands require ordinary access to `/bin/ps`. They wait for low background load and replace the corresponding CSVs. The two report commands alone work from saved samples without C or network access.

```sh
make fetch
make -f comparison/short/Makefile short-check
make -f comparison/short/Makefile short-run
make -f comparison/short/Makefile short-report
make -f comparison/short/Makefile short-history
make -f comparison/short/Makefile history-report
```

The main run compares the current codec, [previous Blood](short/before.blood.txt) and two upstream C decoders. It covers 40 plain inputs and 140 address combinations. The history run repeats all 40 with [the pre-regression codec](align/before.blood.txt) as prior Blood. [Results and assembly](short/REPORT.md)

## Reproduce the alignment study

Run serially from this directory. Skip the fetch if both comparison checkouts already exist. The timing command needs ordinary access to `/bin/ps` and waits for quiet windows. It replaces the three raw CSVs in [align/](align/). Run only the last command to analyze saved samples without C or Git.

```sh
make fetch
make -f comparison/align/Makefile align-check
make -f comparison/align/Makefile align-run
make -f comparison/align/Makefile align-report
```

The [Blood runner](comparison/align/run.blood) checks the 40 frozen inputs and 200 offset combinations. The recorded study compared [this snapshot](short/before.blood.txt), [prior Blood](align/before.blood.txt), branchy C and default C. The [report](align/REPORT.md) separates full decoders from two diagnostic copy loops.

## Earlier page study

Run from this directory with the tools above. The recorded page study used [this snapshot](align/before.blood.txt) as its working codec. Fetch only if the pinned checkouts are absent. Timing requires ordinary access to /bin/ps and can wait for background work. The last two commands replace the captured samples and derived files in [width/](width/).

```sh
make fetch
make -f comparison/width/Makefile width-check
make -f comparison/width/Makefile width-run
make -f comparison/width/Makefile width-report
```

The [runner](comparison/width/run.blood) compares the working codec, [previous Blood](width/before.blood.txt), upstream branchy C and upstream default C in one executable. It checks the 40 frozen plain inputs, runs forward and reverse passes, then measures [source and output reuse](comparison/width/footprint.blood). The [report generator](comparison/width/report/main.blood) works from saved CSVs without the upstream checkouts.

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

For a second direct comparison, run the following after fetching the comparison sources. This reruns the prior and optimized Blood code together with C's default implementation and optional branchy decoders. The second command updates the comparison tables and the summary of the archived short trials.

```sh
make -f comparison/paired/Makefile paired
./build/report paired
```

For an additional bounds check, run `BLOOD_CPU=-mcpu=native blood --db build/db test --release --asan`. The [decision record](DECISIONS.md) describes the isolated C sources, Make rules and host APIs.
