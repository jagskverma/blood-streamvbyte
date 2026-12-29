# Plain StreamVByte decode on Apple M5

**Blood reached 1.121× branchy C across 40 inputs.** At 4,194,304 integers, the median rose from 0.994× to 1.103×. The largest log-uniform and full-range random inputs reached 1.260× and 1.247×. Blood led branchy C on 30 inputs and cleared a 10% lead on 23. The 40-input sweep fell short of a clean win.

All 30 smaller inputs improved over [previous Blood](before.blood.txt). Their lower quartiles for paired speed also exceeded 1. The sole regression against previous Blood was dense IDs at 4,194,304 integers. Blood reached 0.968× its prior speed there, with a wide interquartile range of 0.923–1.056×. Both orders showed the slowdown. It still beat branchy C by 18.9% on that input.

|Integers|Prior vs branchy C|New vs branchy C|Wins|≥1.10×|New vs prior|New vs default C|
|---:|---:|---:|---:|---:|---:|---:|
|1,024|1.041×|1.067×|7/10|5/10|1.105×|2.297×|
|32,768|1.107×|1.167×|7/10|6/10|1.164×|1.697×|
|500,000|1.012×|1.159×|9/10|7/10|1.143×|1.367×|
|4,194,304|0.994×|1.103×|7/10|5/10|1.161×|1.128×|
|All|1.008×|1.121×|30/40|23/40|1.130×|1.353×|

Each cell uses the median of case medians. Each reference is paired separately. Wins count ratios strictly above 1 before rounding. The 10% threshold describes a practical gain. It is not a statistical significance test. Twenty-eight inputs beat branchy C in both orders and 27 had a lower quartile above 1.

![Speed vs branchy C and previous Blood](speed.svg)

[Per-input timings and quartiles](summary.csv) · [Forward samples](measure.csv) · [Reverse samples](repeat.csv) · [Test and binary audit](audit.txt)

## Repeatability

A [second complete run](replicate/width/summary.csv) used the same binary, sources and settings. It found the same 30 wins over branchy C and 23 leads of at least 10%. The median reached 1.131× overall and 1.133× at 4,194,304 integers. All 40 medians exceeded previous Blood on that run. Large dense IDs went from 0.968× to 1.049× previous Blood. The direction changed, so the primary slowdown remains uncertain. Both complete runs are reported separately.

Two primary wins were effectively ties. The one-byte case reached 1.0000175× at 500,000 and 1.002× at 4,194,304. The largest all-four-byte case remained below parity on both runs. The one-byte prefix optimization improved the worst small case with a slight trade-off for small four-byte inputs.

[Repeat forward](replicate/width/measure.csv) · [Repeat reverse](replicate/width/repeat.csv) · [Repeat working set test](replicate/width/footprint.md) · [Repeat chart](replicate/width/speed.svg)

## Why large arrays slowed down

The four-byte workload has a 17 MiB frame and 16 MiB output at the largest size. One MiB of control bytes precedes 16 MiB of payload. The output alone is 128 times larger than at 32,768 integers. A decoder that already copies four-byte runs with paired vector loads and stores has little arithmetic left to remove.

The [controlled experiment](footprint.md) repeats the same 32,768 integers 128 times. Each trial has the same control pattern, number of calls, data values and amount of work. We independently cycle through 1 or 128 copies of each buffer. For the four-byte distribution the results were as follows.

|ns/int|Reuse both|Rotate input|Rotate output|Rotate both|
|---|---:|---:|---:|---:|
|Branchy C|0.043|0.089|0.052|0.139|
|Previous Blood|0.076|0.099|0.154|0.182|
|New Blood|0.039|0.096|0.050|0.141|

With a reused input and rotating output, previous Blood took almost three times C's time. New Blood reduced that cost to 0.050 ns/int. With both buffers rotating, the new decoder took 3.6 times its fully reused time. C slowed by 3.2 times. This isolates sensitivity to working set size even when control decisions stay the same. The experiment cannot establish a particular cache miss rate, memory bandwidth ceiling or branch misprediction count. All measurements use elapsed time. [Raw working set trials](footprint.csv)

## What changed in the assembly

- The [previous four-byte loop](asm/prior.txt#L57) accessed offsets 64, 96, 0, 32. The [new loop](asm/plain.txt#L189) uses paired vector loads and stores at offsets −64, −32, 0, 32 from a centered pointer. These ascend through each 128-byte block, as in [branchy C](asm/branchy.txt). Explicit u32x8 loads and exact input windows changed the emitted order. Other code changed with it, so the measurements cannot assign all gains to ordering.
- C branches on eight control bytes. Its one-byte path uses widening shifts. Its mixed path updates the payload pointer using a length lookup for each four integers. The [Blood decoder](../svb.blood) scans 512 control bytes with vector XOR and OR. A uniform page of 2,048 values selects one of four width loops. Mixed pages skip repeated width decisions. Packed arithmetic computes eight end offsets with one multiply per 32 integers. Nibble sums are at most 12, so the code can mask after addition.
- The one-byte loop expands two loads with eight constant table shuffles. The two-byte loop uses four loads. The three-byte loop shifts the last load inside each 48-byte group to protect the exact end. Mixed windows use the bounded short path when fewer than 144 payload bytes remain. No caller padding, new tables, per-call heap scratch or precomputed frame metadata are required.
- Short streams and partial pages first handle leading one-byte blocks. This raised the 1,024-value one-byte result from [0.838×](pilots/page/summary.csv) to 0.996× C. The small four-byte result went from 0.973× to 0.951×. We kept the change for its better worst case. See [kernel trials](pilots/README.md).

## Remaining limits

The four-byte distribution trailed C at every size. The worst case reached 0.951× at 1,024 integers. Other losses were one-byte values and sum-log at 1,024 and 32,768, plus sparse and sum-small at 4,194,304. The largest four-byte, sparse and sum-small ratios were 0.994×, 0.981× and 0.957×. Their interquartile ranges all included parity. Small wins near 1 also varied. A consistent 10% lead on every distribution remains unproven.

## Reproduce

Use the [README commands](../README.md#reproduce-the-latest-plain-decode-study). The [Makefile](../comparison/width/Makefile) checks upstream commit 6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195 and reuses the isolated native archive. Apple Clang 21 and Blood 0.0.25 used native targeting and optimization level 3 on macOS 27.2.1. One thread ran all four methods on the same buffers. No affinity controls or privileged counters were used. The product links only libSystem and a fresh build from the four root Blood files matched byte for byte.

The [Blood runner](../comparison/width/run.blood) verifies hashes and encoded sizes against the [frozen inputs](../comparison/frozen.csv), poisons output, compares every decoded integer and checks bytes consumed before timing. All methods decode plain unsigned integers into reused buffers. The sum datasets contain prefix sums but still use plain decode. Both C functions get 16 or more readable padding bytes. Both trusted Blood paths see the exact logical frame. Allocation, encoding, validation, I/O and table setup are outside the timer. Every call contributes its length and a sampled output to a checked sum. The [earlier study](../REPORT.md) covers checked paths, allocation, delta and encoding with the prior codec.

Each pass warms twice. Each sample repeats ceil(1,000,000 / count) calls. The order alternates and rotates so every method occupies every position equally. The first pass runs 32 rounds. A second pass reverses distribution and size order for 16 rounds. For each input the [Blood report](../comparison/width/report/main.blood) pairs elapsed times by round, computes reference time divided by Blood time and reports the median and medians of the lower and upper halves. It also reports median ns/int, billions of integers/s and encoded bytes/int. The raw size is 4 bytes/int. All implementations use the identical encoded frame.

This was a shared host. The guard sampled total background CPU before each distribution. The primary passes began groups at 333–443% on a ten-core machine. The cap was 450% to accommodate persistent system media indexing. The guard also waits for individual processes above 90% except mediaanalysisd, and known competing benchmarks above 10%. It does not guarantee isolation throughout a group. No slow samples were dropped from either completed pass. The [timing log](timing.log) records waits.


To keep a second run separate, run these commands from the project root after the primary comparison. This replaces the repeat samples only.

```sh
mkdir -p width/replicate/width width/replicate/comparison
cp comparison/frozen.csv width/replicate/comparison/
(
  set -e
  cd width/replicate
  for run in measure repeat footprint
  do
    ../../build/width-run "$run"
  done
  ../../build/width-report
)
```

Use `otool -tv build/width-run` to inspect the actual loops. The assembly addresses can change on rebuild. The archived excerpts came from the executable hashed in [audit.txt](audit.txt).
