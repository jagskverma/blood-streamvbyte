# Short plain decode on Apple M5

**Blood reached 40/40 in the selection run and 38/40 in each independent run.** The main confirmation was 1.155× branchy C at the median, with 28 gains of at least 10%. It won all ten short cases in both orders. No input fell more than 1% behind C. Two small margins changed sign between selection and confirmation. A reliable 40/40 lead remains unproven.

The previous decoder won 35/40 in this same executable. The [earlier study](../align/REPORT.md) measured 34/40 on a different run. All comparisons below are trusted plain decode with reused buffers. No change to delta, encode, memory allocation or the wire format was needed.

|Run|Blood / branchy C|Wins|Both orders|Lower quartile > 1|≥10% lead|Blood / default C|
|---|---:|---:|---:|---:|---:|---:|
|[Selection](pilots/summary.csv)|1.169|40|37|34|27|1.481|
|[Fresh comparison](summary.csv)|1.155|38|38|34|28|1.490|
|[Pre-regression baseline included](history/summary.csv)|1.161|38|37|35|28|1.475|

Only the fresh comparison and history run test the decision after selection. All rows count 40 inputs. The first two executables have identical disassembly. The history build replaces the previous Blood source with the version before the dense slowdown. The same C and current Blood sources run in each. Results are separate because code placement, system load and allocation can change small margins.

![Paired speed ratios for the fresh comparison](speed.svg)

## Six previous losses and the dense regression

Ratios above 1 favor the current decoder. The previous column uses the [decoder at the start of this study](before.blood.txt) as the numerator. The next three columns come from the fresh comparison. The last column gives wins against branchy C across [20 buffer layouts](grid.md) tested separately.

|Input|Count|Previous / C|Current / C|Q1–Q3 vs C|Current / previous|Layouts won|
|---|---:|---:|---:|---:|---:|---:|
|four|1,024|0.941|1.005|0.996–1.029|1.066|5/20|
|small|1,024|0.991|1.005|0.997–1.015|1.015|20/20|
|small|32,768|0.998|0.99999|0.955–1.011|1.002|10/20|
|small|500,000|1.001|1.022|0.999–1.042|1.026|18/20|
|sparse|4,194,304|1.068|1.088|1.042–1.151|1.028|20/20|
|sum-log|1,024|0.988|1.027|1.015–1.059|1.040|13/20|
|dense|1,024|2.086|2.107|2.071–2.146|0.998|20/20|

- **Five of the six previous losses became wins.** Sparse and small at 500,000 also crossed parity with the old decoder on this run. The remaining original loss, small at 32,768, measured 0.9999885×. The other miss was sum-log at 32,768 with 0.99025×. Its two orders measured 1.016× and 0.971×. Both interquartile ranges include parity.
- **Dense at 1,024 recovered on the median.** In a direct comparison to [the pre-regression source](../align/before.blood.txt), speed was 1.038×, with 0.990× forward and 1.038× reverse. Against the immediately preceding decoder it measured 0.9985×, with 1.031× forward and 0.996× reverse. The former 4% loss did not repeat. The evidence does not establish a consistent speedup over either version.
- **Regressions.** The median gain against immediately previous Blood was 0.3%. Blood led on 27 inputs. The largest decline was dense at 32,768 (0.982×, interquartile range 0.973–1.020×). No input fell below 0.98×. Both prior Blood and C remained ahead on some rounds. The current decoder beat default C on all 40 inputs in both confirmation runs.

## What changed

1. **Widen one-byte values directly.** At the minimum possible frame length, every integer must use one byte. For complete 32-value batches the [loop](asm/one.txt) skips control reads, loads two vectors, uses eight NEON TBL shuffles and writes eight vectors. The [C loop](asm/branchy.txt) uses two widening stages. The [compiler-generated widening experiment](asm/widen-auto.txt) also used USHLL. Direct scalar conversion performed poorly on large buffers. The checked API still validates all control bytes first.
2. **Keep page setup out of short calls.** Below 2,048 values the compiler specializes two loops. A nearly uncompressed frame can use a [four-byte prefix loop](asm/four.txt) that checks one 64-bit control word, then transfers 128 bytes in ascending order. A mixed group exits that prefix. More accessible bytes alone never imply four-byte values, since trusted callers can pass trailing storage. Packed streams test for repeated three-byte fields early and reject irregular keys with one rotation. Each short three-byte batch uses seven successive 12-byte steps and a final load at offset 80 to stay inside 96 bytes.
3. **Bound the distance from control scanning to copying.** Long wide runs still require all-ones controls. Each [bulk copy](asm/large.txt) now covers up to 16 verified pages, or 128 KiB of payload. The [CLI](asm/cli.txt) and benchmark both emit a libSystem memcpy for this loop. Long four-byte results were 1.028×, 1.152× and 1.065× C at 32,768, 500,000 and 4,194,304. The largest sparse and sum-small cases reached 1.088× and 1.122×.
4. **Keep mixed pages branch-free in the inner width calculation.** A follow-up test checked for pure four-byte groups inside mixed pages. It reduced the largest full-range case to 0.865× prior Blood and sum-log at 32,768 to 0.947× C. See [pilot data and alternatives](pilots/README.md).

## Test conditions

Apple M5 with ten cores, macOS 27.2.1, one thread, Blood 0.0.25 and Apple Clang 21, native CPU and level 3 optimization. Upstream StreamVByte at `6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195` was unchanged. The [study build](../comparison/short/Makefile) reuses the [Blood runner](../comparison/align/run.blood) and [frozen inputs](../comparison/frozen.csv). The sum inputs are prefix sums decoded as plain values. No privileged counters or CPU pinning.

Each case verified input hash, encoded size, every output after poisoning and exact consumed length before timing. C had 16 or more readable bytes of padding. Blood saw the logical frame. After two warmup rounds per pass, four methods rotated through each position equally in 24 rounds per order. One sample covers ceil(1,000,000 / count) calls. Every call contributes the consumed length and a sampled integer to a verified sum. Setup, allocation, encoding, validation and I/O are outside timing.

The [guard](../comparison/align/load.blood) accepted background process CPU below 95% of one core across ten cores, with separate vetoes for individual jobs and recognized benchmarks. It checked both ends of each case or group of four layouts and retried the entire batch on rejection. The logs add 10,000 for an individual process veto. Accepted readings ranged from 24.7% to 91.0% in the main comparison, 27.8% to 79.0% in the grid and 18.1% to 89.7% in the history run. These were quiet windows on a shared machine. Core migration or brief load spikes remain possible.

Per-input ratios are medians of paired reference time divided by Blood time. Each input has equal weight in the overall median. Wins use unrounded reported ratios strictly above one. Quartiles describe variation across rounds. A 10% lead is a practical threshold. The 140 layout cases use 24 rounds with the same buffer addresses across methods. Payload byte offsets were 0, 4, 16, 64 and 1 modulo 128. Outputs used 0, 4, 16 and 64. The two raw copy controls on four are excluded from decoder rankings.

[Main samples](measure.csv) · [Reverse](repeat.csv) · [Grid](grid.csv) · [Grid summary](grid-summary.csv) · [History forward](history/measure.csv) · [History reverse](history/repeat.csv) · [Selection forward](pilots/full/merge-measure.csv) · [Selection reverse](pilots/full/merge-repeat.csv) · [Audit](audit.txt) · [Reproduction](../README.md#reproduce-the-short-decoder-study)
