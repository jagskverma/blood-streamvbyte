# Kernel screens

The [initial comparison](baseline.csv) puts two builds of the same decoder in the same process. It estimates how much ratios can move without a source change. Inputs are the 40 frozen plain frames. The [SIMD screen](streams.csv) and [control screen](fast.csv) restrict timing to the ten losses in both earlier sweeps. All methods had to decode the full contents and return the correct byte count before timing. These are exploratory results with 16 rounds and a 205% total process CPU guard on ten cores. The two twelve-way screens cannot balance each position equally in 16 rounds. Use the four-way comparison for final results.

|Screen|Method|Change|
|---|---|---|
|streams|wide8, wide4|Loop over an entire 8 KiB payload with eight or four lanes. Peel four-byte blocks before the tail.|
|streams|roll|Load four u32x8 vectors before storing each batch of 32 values.|
|streams|vector|Use a scalar little-endian load loop and let LLVM choose vectorization.|
|streams|peel, start|Consume all-ones control words before the tail or before the main loop.|
|streams|segment, block|Check for a wide prefix in batches of 256 or 128 values. The latter stages the four vector loads.|
|fast|merged, simdtest|Change the reduction start index or compare 32-byte vectors explicitly.|
|fast|runs, pages|Require enough bytes for an all-wide frame, then AND controls for each prefix of 512 or 1,024 values.|
|fast|fold, entire, slim|Check all-ones prefixes with SIMD AND and unsigned minimum reduction over 512, 1,024 or 128 values.|
|fast|dual|Test both all-ones and all-zero 512-value prefixes using separate vector reductions.|

Every prefix variant checks control bytes. Input capacity never establishes the field widths by itself. A general decoder must handle an exact frame or a larger trusted slice containing additional accessible bytes. The raw copy controls in the alignment grid do not meet this contract and do not enter the codec rankings.

## Follow-up comparisons

The previous product is [before.blood.txt](../before.blood.txt). In each follow-up the prior and candidate labels point to separate namespaces built into the same executable. The load guard is below 95% total background CPU on ten cores, with checks before and after each batch. In the logs a value over 10000 adds a rejection flag for an individual busy process. Rejected batches do not enter the CSV.

- [Initial address probe](old-grid.csv) measured the previous product on the four-byte and one-byte cases. This partial survey helped isolate the transfer costs. It is excluded from final rankings.
- [One fixed page per call](page/codec.blood.txt) lowered to an 8 KiB copy. Both [forward](page/measure.csv) and [reverse](page/repeat.csv) passes finished. The [partial grid](page/grid.csv) covers the first two four-byte sizes. We retired this candidate after the regression at 32,768.
- Three 24-round forward sweeps screened [coalesced runs](length.csv), [fixed 64 KiB transfers](large.csv), and [a size threshold for 8 KiB transfers](split.csv). The corresponding Blood sources are preserved alongside the data. In these drafts the copy helper comments describe its 8 KiB predecessor. The actual loop bounds determine the transfer length.
- [The next run](run/codec.blood.txt) separated the short loop and coalesced contiguous pages. The [forward](run/measure.csv) and [reverse](run/repeat.csv) passes finished. [Partial alignment data](run/grid.csv) cover the first three four-byte sizes. Compilation of the CLI selected a vector loop while the comparison selected memcpy, so this version was excluded from the final choice.

The primary tests in the parent directory use separate source snapshots and runs. The exploratory ratios describe their own binaries. Absolute times should not be compared between runs.
- [Unconditional coalescing](coalesced/codec.blood.txt) uses the final copy helper on all four-byte runs of whole pages. Its [two passes](coalesced/summary.csv) and [full grid](coalesced/grid.md) show gains on wide frames. It fell below 0.98× prior Blood on six inputs. The selected version keeps the previous loop for frames shorter than the uncompressed array and for small counts.
