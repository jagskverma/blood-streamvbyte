# Notices

The Blood port implements the standard and differential StreamVByte format under the [Apache License 2.0](LICENSE). It adapts the layout and ARM shuffle and prefix-sum approach from [lemire/StreamVByte at 6ac9df7](https://github.com/lemire/StreamVByte/tree/6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195). The Blood implementation generates its own masks and adds checked framing and unpadded decoding for both variants. The pinned source remains unchanged.

- The [upstream author list](notices/AUTHORS) names Daniel Lemire, Kendall Willets, Alexander Gallego, @aqrit and Vladimir Kazanov. Upstream supplies LICENSE and AUTHORS. That revision contains no separate NOTICE file.
- The comparator includes the upstream ISA detection header. Its [copyright, conditions and disclaimer](notices/ISA.txt) apply to that component. The same text remains in the original header.
- The timing dependency [lemire/sea_counters at 1d54786](https://github.com/lemire/sea_counters/tree/1d5478633f2ced0979bdd4d8aeb5718426e39138) carries [Daniel Lemire’s MIT notice](notices/sea_counters.txt). Its Apple events header credits YaoYuan’s public-domain design. The benchmark used elapsed time without hardware counters.
- The README byte vector and upstream random input functions come from the pinned project. No downloaded datasets or third-party test corpora are required.

Retain these notices and license texts with redistributed comparison binaries. The product does not link the comparison libraries.
