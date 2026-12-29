# Same-process comparison

Median of paired throughput ratios. Each size includes 7 distributions. Each operation includes 28 cases. A ratio above 1 favors optimized Blood. Wins count case medians above 1.

|Operation|Reference|1,024|32,768|500,000|4,194,304|All|Wins|
|---|---|---:|---:|---:|---:|---:|---:|
|Plain encode|Prior Blood|1.913×|1.922×|1.853×|1.958×|1.908×|28|
|Plain encode|Default C|1.075×|1.113×|1.061×|1.073×|1.074×|28|
|Plain decode|Prior Blood|3.452×|2.822×|2.604×|2.418×|2.771×|28|
|Plain decode|Default C|1.502×|1.243×|1.165×|1.206×|1.220×|28|
|Plain decode|Branchy C|1.075×|1.101×|1.011×|1.003×|1.021×|17|
|Delta encode|Prior Blood|1.768×|1.783×|1.725×|1.745×|1.766×|28|
|Delta encode|Default C|1.021×|1.020×|1.014×|1.011×|1.017×|25|
|Delta decode|Prior Blood|2.107×|2.048×|2.054×|1.958×|2.038×|28|
|Delta decode|Default C|1.287×|1.483×|1.480×|1.424×|1.390×|27|
|Delta decode|Branchy C|1.284×|1.459×|1.479×|1.425×|1.388×|27|
