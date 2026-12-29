# StreamVByte on Apple M5

This report covers the [previous codec](width/before.blood.txt). See the [latest plain decode study](width/REPORT.md) for the current implementation and 40-input comparison with branchy C.

**Plain decode reached 1.224× the default C throughput** across 40 inputs. The prior Blood implementation reached 0.418× in its original run. On 500,000 log-uniform values, optimized Blood decoded 14.44 billion integers/s and C decoded 11.67 billion/s. Blood produced the same bytes as upstream in all 976 compatibility cases.

The advantage depended on size. At 4,194,304 integers the median plain decode ratio was 0.938×. Delta decode stayed ahead at every size. Delta encoding was close enough to parity that small differences should be treated cautiously.

[Assembly and experiments](tuning/README.md) · [Before/after comparison](tuning/paired.md) · [Archived run](baseline/REPORT.md)

[All timings](results/TABLES.md) · [Summary CSV](results/summary.csv) · [Raw samples](results/samples.csv) · [Size and path breakdown](results/overview.md) · [Stock perf output](results/perf.txt) · [Reproduction](README.md#reproduce-the-comparison)

## Matched native performance

Each of 40 inputs has equal weight per operation. Each cell is a median of nine paired C-time/Blood-time ratios per case, then the median across cases. A value above 1 favors Blood. All paths here reuse buffers. The baseline and current columns come from separate full runs of the same harness. The additional [same-process experiment](tuning/paired.md) tests the direct improvement against the earlier Blood source.

|Operation|Prior Blood / C|New Blood / C|Cases above 1|New range|
|---|---:|---:|---:|---:|
|Plain encode|0.576×|1.073×|40/40|1.041–2.631×|
|Plain decode|0.418×|1.224×|34/40|0.814–2.431×|
|Delta encode|0.583×|1.013×|37/40|0.986–1.094×|
|Delta decode|0.686×|1.466×|40/40|1.128–1.504×|

![Blood throughput relative to native C for 500,000 values](results/speed.svg)

### Same-process comparison

Optimized Blood decoded plain values **2.771× as fast as prior Blood** in a separate run. This experiment linked both versions and the upstream default and branchy decoders into one executable. It covered every size for log, full, four, small, dense, sparse and mixed. The load guard then kept the process waiting during concurrent Blender renders. I ended this optional run at that boundary. The three cumulative distributions are included in the full run above only. The [supplemental log](tuning/paired.log) records the stop.

|Operation|New / prior Blood|New / default C|New / branchy C|
|---|---:|---:|---:|
|Plain encode|1.908×|1.074×|—|
|Plain decode|2.771×|1.220×|1.021×|
|Delta encode|1.766×|1.017×|—|
|Delta decode|2.038×|1.390×|1.388×|

![Before and after throughput versus default C, seven distributions per size](tuning/progress.svg)

Blood beat the branchy C decoder in 17 of 28 plain cases. At 500,000 values it reached 0.795× branchy C on small values, 0.820× on forced four-byte values and 1.546× on dense IDs. The two large-array runs disagreed on which default implementation led. The new Blood code was faster than prior Blood on all 28 plain decode inputs. The advantage over C is less stable. See [paired case medians](tuning/paired-summary.csv) and [3,528 raw samples](tuning/paired.csv).

### Why performance changed

Original Blood and C both use the ARM table shuffle. The original Blood code checked dynamic table lengths and slice bounds around each shuffle. The optimized implementation uses fixed arrays, one 64-bit control load per 32 integers and bounds checks on a 144-byte window. A packed prefix sum computes all eight payload offsets together. The common mixed-control path for 32 integers fell from 284 instructions to 85, compared with 95 for the upstream loop. These are counts from the [actual assembly](tuning/README.md), excluding setup and tails.

The [short sweeps](tuning/probes.md) help isolate the effect of each edit. Fixed tables raised plain decode from 0.410× to 0.528× C. Loading eight controls with a bounded block raised it to 0.928×. Giving LLVM a seven-bit offset bound reached 0.988×. Repeated controls and packed prefix sums account for much of the remaining gain. The short sweeps used ten inputs, so their medians differ from the full run.

For delta decode, broadcasting a local sum before adding the running value leaves one vector addition on the dependency chain per eight integers. Encoding now computes the control and payload length with a single horizontal sum. The pack table shrank from 4,096 bytes to 1,024 bytes.

### Remaining losses and uncertainty

All six plain decode losses occurred at 4,194,304 integers. The worst was full-range random input at 0.814× (Q1–Q3 0.724–0.918×). Its Blood median was 0.246 ns/int. On the same distribution at 500,000 integers, the median was 0.092 ns/int. Input plus output at the largest size can exceed 34 MB. Memory traffic, branch behavior on near-uniform keys and host activity are plausible contributors. These measurements do not isolate their effects.

The ratio for the 500,000-value sparse delta encoder was 0.992× (0.955–1.011×). This interval spans parity. Across all 160 Blood SIMD cases, 41 had a time Q3 more than 10% above Q1. The [raw samples](results/samples.csv) retain every round. The results apply to this shared M5 host.

### Upstream example and sorted lists

These are matched measurements with reused buffers. Each timing cell gives **ns/int · billion integers/s**. The final column gives the median paired speed and Q1–Q3. Prefix sums of the upstream log-uniform values reproduce its delta input. The last two workloads use increasing IDs.

|500,000 integers|Operation|C native|Blood SIMD|Blood / C|
|---|---|---:|---:|---:|
|Log, plain|Encode|0.150 · 6.650|0.145 · 6.885|1.044× (1.016–1.070)|
|Log, plain|Decode|0.086 · 11.668|0.069 · 14.440|1.226× (1.187–1.271)|
|Sum-log, delta|Encode|0.167 · 5.999|0.162 · 6.157|1.022× (1.014–1.029)|
|Sum-log, delta|Decode|0.181 · 5.520|0.122 · 8.169|1.485× (1.454–1.491)|
|Dense, delta|Encode|0.165 · 6.047|0.166 · 6.036|1.003× (0.987–1.005)|
|Dense, delta|Decode|0.178 · 5.611|0.121 · 8.299|1.474× (1.473–1.496)|
|Sparse, delta|Encode|0.164 · 6.094|0.165 · 6.045|0.992× (0.955–1.011)|
|Sparse, delta|Decode|0.177 · 5.648|0.120 · 8.357|1.482× (1.474–1.508)|

### Compression

The ratio to C was exactly 1 for every frame. Each 500,000-integer raw array was 2,000,000 bytes. Dense IDs took 1,598,613 bytes plain and 625,000 delta. Sparse IDs took 2,092,049 plain and 1,000,649 delta. For full-range random values even plain compression expanded the input to 2,122,977 bytes. Four-byte values pay one control byte per four integers, or 6.25% overhead for a complete group. The [input manifest](results/inputs.csv) records both lengths at every size.

![Plain and delta bytes per integer versus raw uint32](results/size.svg)

### Scalar, checked and allocation costs

Each cell is **C / Blood in ns per integer** for log plain and sum-log delta at 500,000 integers. The scalar code is unchanged. Across all 40 cases scalar Blood reached 0.849× and 0.985× for plain encode and decode, and 0.867× and 0.914× for delta. The checked SIMD decoder retained a median advantage of 1.204× in plain mode and 1.445× in delta mode.

|Method IDs in samples|Contract|Plain encode|Plain decode|Delta encode|Delta decode|
|---|---|---:|---:|---:|---:|
|0 / 1|Scalar, trusted, reuse|4.793 / 4.209|5.114 / 4.447|4.746 / 4.399|4.534 / 4.514|
|2 / 3|Native, trusted, reuse|0.150 / 0.145|0.086 / 0.069|0.167 / 0.162|0.181 / 0.122|
|4 / 5|Native, checked, reuse|0.154 / 0.145|0.093 / 0.075|0.175 / 0.166|0.188 / 0.127|
|6 / 7|Native, trusted, fresh|0.175 / 0.166|0.115 / 0.095|0.194 / 0.193|0.212 / 0.148|

- The scalar C build selects the upstream portable algorithm. Both compilers may optimize scalar code. C native uses the default padded NEON functions. Blood SIMD uses exact logical input slices for both modes and bounds each load. The matched comparison excludes C's optional branchy and unpadded variants. Stock output includes them where available.
- For checked encoding the C harness checks capacity. Checked C decoding first calls the upstream length validator on the same 1/2/3/4 controls, including for differences. C still needs padding. Blood verifies exact length, unused fields and destination capacity. All timed frames are valid and all counts are multiples of four. Short tails and invalid frames are tested separately.
- Fresh mode creates and drops one zero-initialized Blood Vec for each call on both sides. Capacity is identical. This measures the same allocator and codec work, including any lazy page commitment. It excludes allocating the input or constructing the tables.

## Memory

**Peak caller-provided scratch is zero bytes for both codecs** beyond the input and destination. Neither codec allocates heap workspace per reused call. Blood holds 5,376 bytes in reusable fixed arrays (1,024 pack mask bytes, 4,096 expand mask bytes and 256 lengths). The scalar reference needs none. C uses static lookup tables. Blood's vector conversion helpers each declare one temporary 16-byte array. Optimized code contains register shuffles. These figures exclude registers, stack frames, allocator overhead and code. Exact peak stack consumption was not measured.

The Blood encoding bound is 4n + ceil(n/4) bytes. For 500,000 integers this is 2,125,000 bytes. The runner gives both encoders 2,125,016 bytes, including C padding, and decodes into 2,000,000 bytes. Only the logical encoded length enters compression results. All readers in the C comparison have 16 accessible bytes after the frame.

[Memory measurements](results/memory.csv) use Darwin getrusage high-water RSS on 4,194,304 log-uniform integers. Each row below summarizes three fresh processes per method. Both source forms and Blood tables were already resident to the extent touched. Measurements start just before destination allocation and end after one native call. All three deltas agreed for each method.

|Operation|C RSS increase, bytes|Blood RSS increase, bytes|Difference|
|---|---:|---:|---:|
|Plain encode|10,780,672|10,780,672|0|
|Delta encode|15,532,032|15,532,032|0|
|Plain decode|16,793,600|16,793,600|0|
|Delta decode|16,793,600|16,793,600|0|

These increases mainly reflect output pages. Reservation raised the recorded peak by only 16,384 bytes before first use. Equal deltas cannot establish equal instruction footprint or stack use. The raw file includes the baseline, post-reservation peak, final peak and both differences.

## Original C benchmark

The unchanged [perf.c](https://github.com/lemire/StreamVByte/blob/6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195/tests/perf.c) ran to completion, including upstream assertions. The table gives its own arithmetic averages in billions of integers/s for 500,000 integers. Its adaptive trial counts and fixed order differ from the paired design. No speed ratio in this report uses these averages. The small-value case illustrates why separate runs can disagree substantially on a shared host.

|Original input|Encode|Decode|Bytes|
|---|---:|---:|---:|
|Log, plain|5.715|9.873|1,281,539|
|Full, plain|5.574|8.771|2,122,977|
|Four, plain|2.441|8.355|2,125,000|
|Small, plain|5.855|9.399|625,000|
|Sum-log, delta|3.673|3.376|1,281,539|
|Sum-full, delta|1.414|1.383|2,122,977|
|Sum-small, delta|2.758|4.136|625,000|

[Full output](results/perf.txt) · [Counter availability](results/perf.stderr) · [Upstream unit result](results/unit.txt)

## Protocol and limitations

- The host was an Apple M5 with 10 CPU cores and 24 GiB RAM on macOS 27.2.1. One caller thread ran each measurement. Blood 0.0.25 e480e909 used release optimization 3. Apple Clang 21.0.0 used C11 and -O3. Both used -mcpu=native, resolved to apple-m4 by these tools. [Compiler and binary audit](results/audit.txt).
- The C revision was [6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195](https://github.com/lemire/StreamVByte/tree/6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195). Its CMake recipe follows sea_counters main. This build pins [1d5478633f2ced0979bdd4d8aeb5718426e39138](https://github.com/lemire/sea_counters/tree/1d5478633f2ced0979bdd4d8aeb5718426e39138) and passes the header path directly. The [decision record](DECISIONS.md) details the separate scalar build and generator shim.
- For each distribution the sizes were 1,024, 32,768, 500,000 and 4,194,304 integers. The corresponding raw footprints are 4 KiB, 128 KiB, 2 MB and 16 MiB. Cache residency was not measured.
- Log, full, four and small use the exact upstream generators with srand(12345). Sum-log, sum-full and sum-small are their wrapping cumulative sums. Dense and sparse IDs start at zero and add gaps of 1–4 or 1–1,024. Mixed shifts a random word by 0, 8, 16 or 24 bits per value. These three use xorshift32 (13, 17, 5) with seed 0x7a6d1234. All timed delta calls start at zero. The [frozen manifest](comparison/frozen.csv) records a wrapping 64-bit FNV-style hash over uint32 words and both byte counts. Each case regenerates one shared input, checks its hash and compares all bytes and decoded values before timing.
- The [runner](comparison/run.blood) warms each method twice, measures nine rounds, rotates the four pairs and reverses C/Blood order each round. Each sample processes ceil(1,000,000 / n) complete frames. It reads the returned length and a changing output sample on every call. Sums must agree across all methods. Clocks surround the batch, including common dispatch and consumption. Setup, correctness checks, file I/O and table creation are outside the interval.
- The [analysis](report/report.blood) divides elapsed nanoseconds by integers processed. Rate is 10⁹ divided by median ns/int. Speed is the median of the nine paired C-time/Blood-time ratios. Ratios are truncated to six decimals before display rounding. Q1, median and Q3 use sorted positions 3, 5 and 7. Quartiles describe within-run variability. They do not provide confidence bounds across machines.
- The stock, calibration and matched runs were serial. The [16 shorter sweeps](tuning/probes.md) guided selection and are excluded from the full comparison. The [final log](results/run.log) records automatic load delays. Each input waits for other processes to total less than 320% CPU on this ten-core host, with extra checks for busy tasks and other benchmark runners. The final sweep waited 10 three-second intervals. Processes can start during a group. Frequency, core placement and desktop activity were uncontrolled. No privileged counters or CPU affinity were used.

## Correctness evidence

Five independent Blood tests passed in release and AddressSanitizer builds. They cover the README vector, wrapping delta bytes, every control on both sides of the 144-byte threshold, exact buffers, unaligned slices, canaries, truncation at every byte of a test frame, altered control fields, extra bytes and insufficient destinations. The [comparison suite](comparison/lab.blood) passed 976 cases with six encoder/opposite-language decoder pairs each. It includes zero through 133 values, extremes and byte transitions, repeated values, nonzero initial values, seeded inputs and all timed cases. It compares encoded bytes, bytes consumed, decoded integers and a destination sentinel. No malformed data was submitted to a trusted C decoder.
