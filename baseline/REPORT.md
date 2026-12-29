# StreamVByte on Apple M5

**Blood matched every encoded byte. Native C was faster.** For 500,000 dense IDs, delta coding reduced the stream to 625,000 bytes, 68.75% below raw uint32. Blood decoded that stream at 3.73 billion IDs/s. C decoded it at 5.46 billion IDs/s. For unordered log-uniform values, delta coding increased the size from 2.563 to 3.696 bytes/int.

[All timings](results/TABLES.md) · [Summary CSV](results/summary.csv) · [Raw samples](results/samples.csv) · [Size and path breakdown](results/overview.md) · [Stock perf output](results/perf.txt) · [Reproduction](../README.md#reproduce-the-comparison)

## Matched native performance

The table gives median paired throughput relative to native C. Each of 40 inputs has equal weight per operation. A value of 1 means equal throughput. Blood had no higher native median across the 160 comparisons. Forced four-byte plain encoding tied at 4,194,304 values to the reported precision.

|Operation|Plain|Delta|Plain range|Delta range|
|---|---:|---:|---:|---:|
|Encode|0.576×|0.583×|0.520–1.000×|0.562–0.602×|
|Decode|0.418×|0.686×|0.357–0.450×|0.517–0.694×|

![Blood throughput relative to native C for 500,000 values](results/speed.svg)

The largest relative deficit was plain decode of 1,024 cumulative full-range values at 0.357×. Delta decode of 4,194,304 mixed-width values fell to 0.517×, with a middle 50% of 0.506–0.535×. The median for delta decode across distributions at this size was 0.685×. This run cannot separate data effects, CPU scheduling and memory traffic. Nine of the 160 Blood SIMD cases had time Q3 more than 10% above Q1. All samples remain in the results.

### Upstream example and sorted lists

These are matched measurements with reused buffers. Each timing cell gives **ns/int · billion integers/s**. The final column gives the median paired speed and Q1–Q3. Prefix sums of the upstream log-uniform values reproduce its delta input. The last two workloads use increasing IDs.

|500,000 integers|Operation|C native|Blood SIMD|Blood / C|
|---|---|---:|---:|---:|
|Log, plain|Encode|0.146 · 6.873|0.254 · 3.930|0.569× (0.560–0.585)|
|Log, plain|Decode|0.085 · 11.788|0.220 · 4.553|0.385× (0.380–0.389)|
|Sum-log, delta|Encode|0.166 · 6.018|0.285 · 3.507|0.581× (0.578–0.585)|
|Sum-log, delta|Decode|0.178 · 5.630|0.257 · 3.897|0.693× (0.687–0.693)|
|Dense, delta|Encode|0.171 · 5.862|0.293 · 3.417|0.583× (0.579–0.585)|
|Dense, delta|Decode|0.183 · 5.456|0.268 · 3.734|0.691× (0.684–0.711)|
|Sparse, delta|Encode|0.167 · 5.991|0.288 · 3.468|0.585× (0.574–0.588)|
|Sparse, delta|Decode|0.180 · 5.562|0.260 · 3.854|0.693× (0.693–0.693)|

### Compression

The ratio to C was exactly 1 for every frame. Each 500,000-integer raw array was 2,000,000 bytes. Dense IDs took 1,598,613 bytes plain and 625,000 delta. Sparse IDs took 2,092,049 plain and 1,000,649 delta. For full-range random values even plain compression expanded the input to 2,122,977 bytes. Four-byte values pay one control byte per four integers, or 6.25% overhead for a complete group. The [input manifest](results/inputs.csv) records both lengths at every size.

![Plain and delta bytes per integer versus raw uint32](results/size.svg)

### Scalar, checked and allocation costs

Each cell below is **C / Blood in ns per integer** for the matching upstream examples. Scalar fallback performance varies with widths. On log-uniform data Blood scalar was slightly faster. Across all 40 inputs its median paired ratios were 0.781× and 0.946× for plain encode and decode, and 0.886× and 0.936× for delta. In the plain log example, Blood SIMD reduced median decode time from 4.533 to 0.220 ns/int.

|Method IDs in samples|Contract|Plain encode|Plain decode|Delta encode|Delta decode|
|---|---|---:|---:|---:|---:|
|0 / 1|Scalar, trusted, reuse|4.553 / 4.260|4.752 / 4.533|4.396 / 4.234|5.058 / 4.243|
|2 / 3|Native, trusted, reuse|0.146 / 0.254|0.085 / 0.220|0.166 / 0.285|0.178 / 0.257|
|4 / 5|Native, checked, reuse|0.146 / 0.255|0.090 / 0.225|0.166 / 0.286|0.182 / 0.262|
|6 / 7|Native, trusted, fresh|0.171 / 0.280|0.111 / 0.243|0.188 / 0.308|0.205 / 0.284|

- The scalar C build selects the upstream portable algorithm. Both compilers may optimize scalar code. C native uses the default padded NEON functions. Blood SIMD uses exact logical input slices for both modes and bounds each load. The matched comparison excludes C's optional branchy and unpadded variants. Stock output includes them where available.
- For checked encoding the C harness checks capacity. Checked C decoding first calls the upstream length validator on the same 1/2/3/4 controls, including for differences. C still needs padding. Blood verifies exact length, unused fields and destination capacity. All timed frames are valid and all counts are multiples of four. Short tails and invalid frames are tested separately.
- Fresh mode creates and drops one zero-initialized Blood Vec for each call on both sides. Capacity is identical. This measures the same allocator and codec work, including any lazy page commitment. It excludes allocating the input or constructing the tables.

## Memory

**Peak caller-provided scratch is zero bytes for both codecs** beyond the input and destination. Neither codec allocates heap workspace per reused call. Blood holds 8,448 bytes of reusable table payload (two 4,096-byte shuffle maps and 256 lengths) plus vector metadata. The scalar reference needs none. C uses static lookup tables. Blood's vector conversion helpers each declare one temporary 16-byte array. Optimized code contains register shuffles. These figures exclude registers, stack frames, allocator overhead and code. Exact peak stack consumption was not measured.

The Blood encoding bound is 4n + ceil(n/4) bytes. For 500,000 integers this is 2,125,000 bytes. The runner gives both encoders 2,125,016 bytes, including C padding, and decodes into 2,000,000 bytes. Only the logical encoded length enters compression results. All readers in the C comparison have 16 accessible bytes after the frame.

[Memory measurements](results/memory.csv) use Darwin getrusage high-water RSS on 4,194,304 log-uniform integers. Each row below summarizes three fresh processes per method. Both source forms and Blood tables were already resident to the extent touched. Measurements start just before destination allocation and end after one native call. All three deltas agreed for each method.

|Operation|C RSS increase, bytes|Blood RSS increase, bytes|Difference|
|---|---:|---:|---:|
|Plain encode|10,846,208|10,846,208|0|
|Delta encode|15,597,568|15,597,568|0|
|Plain decode|16,859,136|16,859,136|0|
|Delta decode|16,859,136|16,859,136|0|

These increases mainly reflect output pages. Reservation raised the recorded peak by only 16,384 bytes before first use. Equal deltas cannot establish equal instruction footprint or stack use. The raw file includes the baseline, post-reservation peak, final peak and both differences.

## Original C benchmark

The unchanged [perf.c](https://github.com/lemire/StreamVByte/blob/6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195/tests/perf.c) ran to completion, including upstream assertions. The table gives its own arithmetic averages in billions of integers/s for 500,000 integers. Its adaptive trial counts and fixed order differ from the paired design. No speed ratio in this report uses these averages. The small-value case illustrates why separate runs can disagree substantially on a shared host.

|Original input|Encode|Decode|Bytes|
|---|---:|---:|---:|
|Log, plain|6.507|11.607|1,281,539|
|Full, plain|2.240|4.503|2,122,977|
|Four, plain|2.368|7.609|2,125,000|
|Small, plain|1.980|2.928|625,000|
|Sum-log, delta|3.782|4.773|1,281,539|
|Sum-full, delta|4.331|4.826|2,122,977|
|Sum-small, delta|4.090|4.661|625,000|

[Full output](results/perf.txt) · [Counter availability](results/perf.stderr) · [Upstream unit result](results/unit.txt)

## Protocol and limitations

- The host was an Apple M5 with 10 CPU cores and 24 GiB RAM on macOS 27.2.1. One caller thread ran each measurement. Blood 0.0.25 e480e909 used release optimization 3. Apple Clang 21.0.0 used C11 and -O3. Both used -mcpu=native, resolved to apple-m4 by these tools. [Compiler and binary audit](results/audit.txt).
- The C revision was [6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195](https://github.com/lemire/StreamVByte/tree/6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195). Its CMake recipe follows sea_counters main. This build pins [1d5478633f2ced0979bdd4d8aeb5718426e39138](https://github.com/lemire/sea_counters/tree/1d5478633f2ced0979bdd4d8aeb5718426e39138) and passes the header path directly. The [decision record](DECISIONS.md.txt) details the separate scalar build and generator shim.
- For each distribution the sizes were 1,024, 32,768, 500,000 and 4,194,304 integers. The corresponding raw footprints are 4 KiB, 128 KiB, 2 MB and 16 MiB. Cache residency was not measured.
- Log, full, four and small use the exact upstream generators with srand(12345). Sum-log, sum-full and sum-small are their wrapping cumulative sums. Dense and sparse IDs start at zero and add gaps of 1–4 or 1–1,024. Mixed shifts a random word by 0, 8, 16 or 24 bits per value. These three use xorshift32 (13, 17, 5) with seed 0x7a6d1234. All timed delta calls start at zero. The [frozen manifest](../comparison/frozen.csv) records a wrapping 64-bit FNV-style hash over uint32 words and both byte counts. Each case regenerates one shared input, checks its hash and compares all bytes and decoded values before timing.
- The [runner](../comparison/run.blood) warms each method twice, measures nine rounds, rotates the four pairs and reverses C/Blood order each round. Each sample processes ceil(1,000,000 / n) complete frames. It reads the returned length and a changing output sample on every call. Sums must agree across all methods. Clocks surround the batch, including common dispatch and consumption. Setup, correctness checks, file I/O and table creation are outside the interval.
- The [analysis](../report/report.blood) divides elapsed nanoseconds by integers processed. Rate is 10⁹ divided by median ns/int. Speed is the median of the nine paired C-time/Blood-time ratios. Ratios are truncated to six decimals before display rounding. Q1, median and Q3 use sorted positions 3, 5 and 7. Quartiles describe within-run variability. They do not provide confidence bounds across machines.
- The stock, calibration and final runs were serial. An earlier partial pilot used different kernels and was discarded. The [final log](results/run.log) records automatic load delays. Each input waits for other processes to total less than 320% CPU on this ten-core host, with extra checks for busy tasks and other benchmark runners. The final sweep waited 16 three-second intervals. Processes can start during a group. Frequency, core placement and desktop activity were uncontrolled. No privileged counters or CPU affinity were used.

## Correctness evidence

Four independent Blood tests passed in release and AddressSanitizer builds. They cover the README vector, wrapping delta bytes, every control, exact buffers, unaligned slices, canaries, truncation at every byte of a test frame, altered control fields, extra bytes and insufficient destinations. The [comparison suite](../comparison/lab.blood) passed 976 cases with six encoder/opposite-language decoder pairs each. It includes zero through 133 values, extremes and byte transitions, repeated values, nonzero initial values, seeded inputs and all timed cases. It compares encoded bytes, bytes consumed, decoded integers and a destination sentinel. No malformed data was submitted to a trusted C decoder.
