# Plain decode under different buffer alignments

**Blood beat branchy C on 34 of 40 inputs.** Median throughput was 1.167× C. There were 26 leads of at least 10%, 31 wins in both orders and 31 lower quartiles above parity. The 40/40 goal remains open. The strongest repeatable change was a 19.2% gain over the previous Blood decoder on 500,000 four-byte values. At that size Blood delivered 19.93 billion integers/s, or 0.0502 ns/int, against C at 0.0588 ns/int.

The [previous study](../width/REPORT.md) found 30 wins at higher background load. The [same source](before.blood.txt) won 32 in this executable. Against that matched baseline, the change turned three losses into wins and gave up a narrow win on the largest sparse case. The median paired change was +0.2%. Both the code and the test conditions matter.

|Count|Prior / branchy C|Blood / branchy C|Wins|≥10% lead|Blood / prior|Blood / default C|
|---:|---:|---:|---:|---:|---:|---:|
|1,024|1.176|1.177|7|5|1.004|2.324|
|32,768|1.225|1.216|9|5|1.000|1.675|
|500,000|1.158|1.182|9|9|1.000|1.383|
|4,194,304|1.165|1.167|9|7|1.005|1.155|
|All 40|1.163|1.167|34|26|1.002|1.340|

Against default C, Blood won 39/40. The exception was sum-log at 4,194,304 (0.910×). [Full timings, quartiles and order splits](summary.csv) include both C variants. Each comparison uses its own paired ratios.

![Plain decode speed vs branchy C and prior Blood](speed.svg)

## The ten previous losses

The first three speed columns use ordinary allocations. The last two use a separate pass with 20 explicit layouts per case. All ratios in this table use branchy C as the reference.

|Input|Count|Prior|Blood|Blood Q1–Q3|Layout median|Layouts won|
|---|---:|---:|---:|---:|---:|---:|
|four|1,024|0.947|0.958|0.949–0.966|0.960|0/20|
|four|32,768|0.989|1.020|1.009–1.033|1.309|20/20|
|four|500,000|1.002|1.201|1.167–1.218|1.238|20/20|
|four|4,194,304|0.995|1.116|0.920–1.203|1.067|19/20|
|small|1,024|0.990|0.994|0.990–0.998|0.995|3/20|
|small|32,768|0.998|0.995|0.969–1.003|0.997|3/20|
|sum-log|1,024|0.971|0.983|0.981–0.986|0.998|8/20|
|sum-log|32,768|1.012|1.026|1.022–1.032|1.070|19/20|
|sparse|4,194,304|1.006|0.999|0.960–1.023|1.020|16/20|
|sum-small|4,194,304|1.000|1.052|0.944–1.157|1.014|15/20|

Five of the original ten crossed parity. One earlier marginal win, small at 500,000, fell to 0.997×. The 1,024-value sum-log frame has just one byte less payload than an all-wide frame. It uses the short loop. For small, C widens bytes with NEON USHLL and Blood uses eight TBL shuffles per 32 values. Both must write 128 output bytes from 32 payload bytes. They remain within 1% in all four ordinary small cases.

At 4,194,304, four measured 0.9998× forward and 1.166× reverse. Sparse measured 0.970× and 1.010×, and sum-small measured 1.096× and 0.982×. All three interquartile ranges cross parity. These wins and losses depend on the run.

**Regression check.** Blood improved on 25 inputs against prior Blood. At 500,000 it gained 19.2% on four and 18.7% on sparse. Dense at 1,024 was the sole median below 0.98× prior at 0.960×. Its forward and reverse ratios were 1.001× and 0.957×. It still reached 2.058× branchy C. Smaller losses of 1.5–1.8% on full and dense at 32,768 and sum-full at 32,768 and 500,000 appeared in both orders. The data do not establish a regression-free change.

## Four-byte copy experiment

The [layout grid](grid.md) crosses payload byte offsets 0, 4, 16, 64 and 1 with output byte offsets 0, 4, 16 and 64 modulo 128. The runner verifies actual addresses and keeps output aligned for u32. It reserves 128 extra bytes per buffer. Each layout uses 24 rounds. Two [copy controls](asm/copies.txt) skip the control stream after verifying it outside timing. They measure a platform copy and a Blood u32x8 loop. Neither is a decoder. Only complete decoders count toward the 40 wins.

|Count|Blood / C range|Prior / C median|Blood / C median|Platform copy / C|Raw SIMD / C|
|---:|---:|---:|---:|---:|---:|
|1,024|0.954–0.997|0.963|0.960|0.915|0.978|
|32,768|1.071–1.564|1.012|1.309|1.486|0.645|
|500,000|1.122–1.314|1.001|1.238|1.312|0.809|
|4,194,304|0.986–1.120|1.027|1.067|1.107|0.766|

- At 1,024 the platform copy alone won only for the five layouts with destination offset 4. A blanket switch to that copy for short inputs has weak support. At 4,194,304 the sole loss used offsets 0 and 64.
- The raw SIMD loop emits paired transfers in order 64, 96, 0, 32 within each 128-byte block. The old page loop issues them in ascending order. Removing control work alone did not improve the transfer. The tests do not isolate instruction order from bounds checks, register allocation or other code generation effects.
- Low address bits cannot explain the whole spread. At 32,768, offsets 0 and 0 gave 1.264× in the grid and 1.020× in the ordinary passes. The grid changes allocation, method mix and timing order. At 500,000 the ordinary payload offset was 72, outside the grid. Keep both results separate. No caller alignment change is required.

[All layouts, ns/int and paired quartiles](grid-summary.csv) · [Study statistics](stats.txt)

## What changed in the decoder

The old [Blood page loop](asm/wide.txt) and [branchy C](asm/branchy.txt) both move 128 bytes with four pairs of NEON loads and stores. C checks eight control bytes per iteration. Blood first checks 512 control bytes for a uniform page, then still checks the input and output slice bounds on every 128-byte step. On four-byte data there is no unpack arithmetic to remove. The largest call reads 1 MiB of controls and 16 MiB of payload, then writes 16 MiB. The earlier [buffer reuse experiment](../width/footprint.md) also showed the cost of rotating these buffers.

In [svb.blood](../svb.blood), frames with at least 2,048 integers and at least four input bytes per integer can use a separate loop. That size test only selects the loop. It never authorizes a copy. The first page must have all control bits set. Each following complete page joins the run only if AND over all 64 control words still gives all ones. A narrow field stops the run. The existing dispatch processes that page and handles the exact tail.

The new helper takes two bounded slices and groups the SIMD transfers into a single loop. LLVM emits a tail branch to libSystem memcpy in both the [benchmark](asm/new.txt) and [standalone CLI](asm/cli.txt). No product FFI, extra scratch, padding or alignment requirement was added. Code generation can differ on another compiler or CPU.

The [pilot screens](pilots/README.md) tested four and eight lanes, staging loads before stores, compiler vectorization, peeling runs and several scalar and SIMD control reductions. At 1,024 four-byte integers, none of the 16 variants beat branchy C in its screen. Fixed 8 KiB copies hurt some 32,768-value layouts. An [unconditional version](pilots/coalesced/summary.csv) coalesced wide pages in the general loop. It dropped below 0.98× prior Blood on six cases including three log-uniform sizes. The selected version separates that work from the common compressed path.

## Measurement and verification

- Apple M5, ten cores, macOS 27.2.1, one thread per run. Blood 0.0.25 and Apple Clang 21, native CPU, optimization level 3. Upstream StreamVByte at `6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195`, unmodified. No core pinning or privileged counters. See the [build audit](audit.txt) and [exceptions](../DECISIONS.md#alignment-experiments).
- [Blood runner](../comparison/align/run.blood), same [40 inputs](../comparison/frozen.csv), trusted plain decode into reused buffers. The sum cases contain prefix sums. Each method sees the same addresses per round. C has at least 16 readable padding bytes. Blood sees the exact frame. Before timing, the runner checks input hash, length, poisoned output overwritten with every correct value, and consumed bytes.
- Two warmup rounds per pass. Then 24 timed rounds each in forward and reverse case order. Methods rotate and alternate direction. Every method occupies each position equally often. Each sample includes ceil(1,000,000 / count) calls. Every call contributes its byte count and a sampled output to a checked sum. Allocation, encoding, table setup, full validation and file access are outside timing.
- The [load guard](../comparison/align/load.blood) samples ordinary process CPU before and after each input or group of four offsets. It retries an entire batch if background usage reaches 95% of one core across all ten, any process except mediaanalysisd exceeds 35%, or a recognized benchmark exceeds 10%. The aggregate limit includes mediaanalysisd. Logs add 10,000 for a process veto. Accepted readings ranged from 7.1% to 78.4% for the two main passes and from 10.5% to 91.3% for the grid. These are quieter windows on a shared host. Samples cannot rule out brief spikes or core migration. No timing-based trimming.
- Reported speeds are medians of paired reference time divided by Blood time. Overall results give each input equal weight. Quartiles describe round variation. A win is strictly above 1 before rounding. A lead of at least 10% is a practical threshold. Neither count is a significance test.
- [Forward samples](measure.csv) · [Reverse samples](repeat.csv) · [Grid samples](grid.csv) · [Forward log](measure.log) · [Reverse log](repeat.log) · [Grid log](grid.log) · [Blood analysis](../comparison/align/report/grid.blood) · [Reproduction commands](../README.md#reproduce-the-alignment-study)
