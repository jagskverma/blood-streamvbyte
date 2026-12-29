# Screening runs

These short trials guided kernel selection. Use the [main study](../REPORT.md) for final ratios. The columns named branchy and default always refer to the two upstream C functions. Prior is the [original codec for this round](../before.blood.txt). Blood duplicates prior in the early screens, then tracks the working candidate. The ten-way trials have more code in the same executable and fewer samples per method. They do not have the balanced four-way design of the final runs.

|File|Question|
|---|---|
|initial.csv|What is the difference between branchy C and the prior decoder on all 40 cases?|
|w1.csv|Compare exact-span copies and shuffle expansion with scalar lane widening, wider groups and general decoding.|
|w2.csv|How does classifying fixed-size chunks affect arithmetic and ordering? Stopped during the load wait after 36 inputs.|
|w3.csv|Compare a 32-value dispatch with skipping classification after an irregular block.|
|w4.csv|Use exact two- and three-byte loads. Test repeated control detection and different dispatch orders.|
|w5.csv|Compare speculative skipping with verifying all controls over 1,024 or 2,048 values. The latter is scan2.|
|w6.csv|Compare small-loop branch ordering and shorter page sizes. Maxkey checks the four-byte case first.|
|page/|Full four-way trial of the page decoder before adding a separate narrow prefix loop. Includes source, both passes and working set control.|
|w7.csv|Check prefix loops and branch ordering at the two smallest sizes. Blood is the page version. Narrow is the final strategy.|

The first screens used the original load guard. Later screens allowed up to 450% total background CPU. The partial timing attempt with the original guard was discarded before starting page/. The final two full comparisons used the same 450% cap and extra benchmark exclusions. The screening names describe local experiments. Only the two complete four-way variants and their baseline are preserved as source.
