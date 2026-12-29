# Why plain decode was slow

The baseline already uses NEON. The extra work surrounds each shuffle. [Original Blood](asm/plain-before.txt) advances eight integers per loop iteration. It loads separate controls, reloads vector lengths and pointers, tests both masks, checks the two payload loads and checks both stores. In [upstream C](asm/plain-c.txt) the input is trusted and padded. C reads eight controls in one 64-bit load, shifts out one control at a time and indexes static tables.

### Count on the common path

The counts below follow one path through the disassembly of the measured comparison executables. They include loop branches. They exclude setup, tails, exceptional exits and caller dispatch. The Blood counts assume a full interior block with different control bytes. They describe instructions in the listing. They do not measure cycles, branch misses or retired instructions.

|Code for 32 integers|Instructions|Conditional branches|Byte shuffles|
|---|---:|---:|---:|
|Original Blood, 4 × 8|284|80|8|
|Upstream default C, 8 × 4|95|9|8|
|Optimized Blood, 1 × 32|85|8|8|

- Original Blood spans 0x71b8–0x72d0, 71 instructions and 20 conditional branches per eight values. Addresses here omit the image base 0x100000000.
- C has two setup instructions at 0x570cc, then 11 instructions per group at 0x570d4–0x570fc, followed by five for the outer loop at 0x57100–0x57110.
- [Optimized Blood](asm/plain-after.txt) executes 0x74d8–0x7514 and 0x75dc–0x76ec on mixed controls. The eight shuffles have no intervening bounds branches. Repeated controls use one mask and a constant stride. All four-byte groups use paired loads and stores.

### What changed

1. Fixed arrays give LLVM the bounds of all lookup tables. Each control is an unsigned byte. Its mask always fits in the 4,096-byte decoder table.
2. The decoder handles 32 values when at least eight controls and a 144-byte payload window are available. Each group consumes 4–16 bytes. The last of eight groups starts at most 112 bytes into that window. Masking its offset by 127 leaves it unchanged and gives the compiler an upper bound. Even offset 127 permits a 16-byte access inside the window. The decoder advances by the actual bytes consumed. Smaller windows use the original bounded vector and scalar paths. The encoder uses the same window rule for overlapping stores.
3. For mixed widths, `group_ends` sums adjacent two-bit codes within each byte, adds four bytes per group, then multiplies the eight packed lengths by 0x0101010101010101. Byte j of the low 64 bits holds the inclusive sum through group j. The maximum is 128. This removes eight length lookups and the chain of dependent address increments. The optimized listing contains a multiply-add at 0x7610.
4. [Original delta decode](asm/delta-before.txt) broadcasts the final decoded lane after applying the previous carry. [Optimized delta decode](asm/delta-after.txt) computes eight local prefix sums per block, two at a time. It broadcasts each local pair total before adding the incoming carry. The next pair depends on one vector addition. The ARM sequence at 0x7328–0x7338 shows the two output additions, independent broadcast and carry update. The [C version](asm/delta-c.txt) also processes pairs.
5. [Original encoding](asm/encode-before.txt) applies three independent threshold masks and looks up the encoded length. [Optimized encoding](asm/encode-after.txt) selects a packed width and two-bit contribution in each lane. One horizontal sum gives the key and byte count. The mask table uses only six control bits since unused bytes of the fourth value can be overwritten. The [C encoder](asm/encode-c.txt) uses vector leading-zero counts. The Blood solution uses comparisons and selects supported by this compiler.

### Experiments and reproduction

[Trial measurements](probes.md) use log, full, dense, sparse and mixed distributions at 32,768 and 500,000 values. The [probe patch](patches/probe.patch) selects these ten cases and the two trusted native methods from the standard harness. Each CSV contains two alternating methods, nine recorded rounds after two warmups and the same varying consumption check. Each trial runs the compatibility check for each selected input. These small trials guided implementation. The full comparison is in the [report](../REPORT.md).

Each [patch](patches/) starts from the version named on its first line. Start with [initial](../baseline/svb.blood.txt). The main sequence was fixed arrays, grouped controls, masked offsets, paired delta scans, repeated controls, batched encoding, fused width calculation, SIMD selection and compact masks. From compact, the parallel length sums in swar led to carry and align. The release patch records final cleanup and factoring. Special, minmax and zero are separate trials. The min/max test sped uniform encoding but slowed mixed encoding, so it was dropped. The two delta special cases added code without a consistent improvement across distributions.

The saved supplemental run has 28 complete cases across seven distributions. The load guard paused the process before sum-log, sum-full and sum-small because of concurrent rendering. I stopped that extra run while it was waiting. The full 40-case main comparison completed independently. A fresh supplemental run attempts all 40 cases. The reporting code accepts either the saved 28 cases or a completed 40-case run.

For the direct before/after comparison run the commands below from the project root after `make fetch`. It builds both versions of the Blood codec into one process. Only the prior namespace changes. It also links upstream's default and branchy decoders. Each input runs on one thread after a load check with the same count, padding, previous value, repetitions and buffers. Two warmups check outputs. Nine measured rounds rotate and reverse the order. Each method consumes its output on every repetition. The earlier run and the new run can have different host conditions, so use these paired results to estimate the effect of the code change.

```sh
make -f comparison/paired/Makefile paired
make report
./build/report paired
```

[Paired results](paired.md) · [By case](paired-summary.csv) · [Raw rounds](paired.csv) · [Runner](../comparison/paired/entry.blood)

To inspect a trial, apply each patch from its named parent. The initial input is an exact copy of the archived codec. For example, these commands reconstruct the first optimization and the short runner from the project root. The complete patch set was checked against the measured sources with cmp.

```sh
mkdir -p build/replayed
cp baseline/svb.blood.txt build/replayed/initial.txt
patch -s -o build/replayed/fixed.txt build/replayed/initial.txt < tuning/patches/fixed.patch
patch -s -o build/replayed/run.blood.txt comparison/run.blood < tuning/patches/probe.patch
```

To recheck the instruction counts use `otool -tv build/compare`. The saved extracts use the executable hashes in the [current](../results/audit.txt) and [original](../baseline/results/audit.txt) audits. Compiler versions and even unrelated changes to the linked binary can move the addresses. Locate the load of the control word and the table instructions in the new listing before counting.
