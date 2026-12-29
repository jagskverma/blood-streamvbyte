# Decoder experiments

These are selection runs. Use [the independent runs](../REPORT.md) for the performance claim. All screens reuse the frozen generator, warmups, balanced order, sink checks and load guard in the [alignment runner](../../comparison/align/run.blood). Each timed combination first passed an exact output and consumed-length check. All runs were serial. The check and setup happen outside timing.

## Kernel screens

Each file holds 24 rounds per input with 12 methods. The four common methods are branchy C, the [page decoder](../../align/before.blood.txt) as prior, the [decoder at the start of this study](../before.blood.txt) as blood and default C. Each screen adds eight variants to the blood namespace. Their source fragments are stored beside the raw files. The variants are independent probes. They are not public APIs.

- [Widening](widen.csv) compares scalar loops, different unroll lengths, explicit vector lanes and table shuffles on the minimum-length case. The 32-value shuffle loop was competitive at all four sizes. The direct scalar loop reached 1.139× C at 32,768 but only 0.416× at 4,194,304. [Code](widen.blood.txt)
- [Short copies](copy.csv) varies per-block checks, contiguous slices, staged transfers, 64- and 128-value tests, and a complete control scan followed by a platform copy. The fully scanned copy reached 0.867× at 1,024. Some loops that beat C by 1% there fell to 0.53× at 32,768. [Code](copy.blood.txt)
- [Near-wide frames](near.csv) test copy loops that handle an irregular group without restarting. Peeling an initial four-byte run reached 1.006× C on short four and 1.001× on short sum-log. [Code](near.blood.txt)
- [Width ordering](dense.csv) varies the order of the fixed-width checks. Letters a through d mean one through four bytes. Widths without a special case go through general unpacking. The abcd variant reached 2.57× C on dense but only 0.918× C on four at 1,024. [Code](dense.blood.txt)
- [Copy limits](chunks.csv) vary the maximum coalesced payload in KiB. The 128 KiB limit reached 1.077×, 1.073× and 1.067× C on the largest four, sparse and sum-small arrays. It retained the 500,000-value four result within 1% of the unlimited loop. [Code](chunks.blood.txt)

## Integrated screens

[Full source snapshots, raw files and guard logs](full/) use four methods with the prior label now pointing to [the previous product](../before.blood.txt). The blood label identifies the candidate. All 40 cases ran for 24 rounds forward. The last ten designs also ran 24 rounds in reverse.

|File prefix|Candidate|
|---|---|
|swift1|Separate short wide function with reordered general width checks|
|swift2|Separate short wide and packed functions, inlined, page setup out of line|
|swift3|Counted block loop specialized for wide or packed frames|
|swift4|Probe a pair of wide blocks at a time|
|swift5|Peel an initial wide run|
|swift6|Counted loop, detect irregular control bytes with a rotation|
|swift7|Peel a wide run and use rotation for packed inputs|
|swift8|Counted loop with a bounded control slice and rotation|
|swift9–12|Share short code with partial pages, vary width order and iteration|
|cap|Limit swift7 copies to 128 KiB|
|rotate2|Replace the packed rotation with a two-bit uniform-width test|
|unified|Share the two-bit loop with page tails|
|pair3|Use two overlapping loads for each eight short three-byte fields|
|line3|Load consecutive 12-byte groups except for a shifted final vector|
|early3|Move the three-byte case ahead of irregular-key detection|
|merge|Combine line3 and early3. This is the selected codec.|
|midw|Follow-up with a four-byte branch inside mixed wide pages|
|mid16|Same branch plus 16-value one-byte expansion|
|midauto|Automatic widening below 65,536 values for exact one-byte batches|

Swift3 showed 40 forward medians above parity. The four-byte 1,024 ratio was 1.000015× with only 12 of 24 rounds above parity. Short log and mixed both fell to 0.956× prior Blood. We excluded this design because it lost speed on those inputs. The first full confirmation of swift7 includes a second baseline and an alignment sweep. Results near parity vary with test order and executable layout.

The [swift7 confirmation](swift7/summary.csv) led on 39 inputs and fell below 0.98× prior on short sparse. Its [earlier baseline comparison](swift7/history/summary.csv) led on 38. Line3 and merge both reached 40/40 over 48 rounds. Short sparse was 0.975× prior on line3 and 1.081× prior on merge. The worst merge result relative to prior was 0.985×. We selected merge and ran independent comparisons. The [selection summary](summary.csv) comes from the same Blood report code using [forward](full/merge-measure.csv) and [reverse](full/merge-repeat.csv) samples.

The three mid variants were subsequent probes for two narrow misses at 32,768. Adding a branch on mixed pages reduced the median vs C to 1.108× on midw and 1.091× on mid16. Midauto reached 40 pooled wins and 37 in both orders. Its 32,768-value one-byte result vs prior was 1.047× forward, 0.959× reverse and 0.988× overall. This did not establish a reliable gain over the selected loop.
