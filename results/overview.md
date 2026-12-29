# Across inputs

Each operation has 40 equally weighted cases. Speed is Blood throughput divided by C throughput in paired trials. The table summarizes case medians. Wins count values above 1. A wide interval means the time Q3 exceeded 1.1 times Q1 for Blood.

|Path|Mode|Operation|Median speed|Range|Wins|Wide intervals|Lowest speed case|
|---|---|---|---:|---:|---:|---:|---|
|Blood scalar|Plain|Encode|0.849×|0.578–1.404|6|5|small 500000|
|Blood scalar|Plain|Decode|0.985×|0.677–1.796|20|7|four 500000|
|Blood scalar|Delta|Encode|0.867×|0.484–1.121|6|9|sparse 32768|
|Blood scalar|Delta|Decode|0.914×|0.563–1.607|16|9|full 4194304|
|Blood SIMD|Plain|Encode|1.073×|1.041–2.631|40|9|four 1024|
|Blood SIMD|Plain|Decode|1.224×|0.814–2.431|34|11|full 4194304|
|Blood SIMD|Delta|Encode|1.013×|0.986–1.094|37|10|full 4194304|
|Blood SIMD|Delta|Decode|1.466×|1.128–1.504|40|11|dense 1024|
|Blood checked|Plain|Encode|1.067×|0.917–2.536|37|11|sum-full 4194304|
|Blood checked|Plain|Decode|1.204×|0.766–2.198|34|9|sum-full 4194304|
|Blood checked|Delta|Encode|1.012×|0.966–1.097|36|8|sum-full 4194304|
|Blood checked|Delta|Decode|1.445×|1.089–1.490|40|7|dense 1024|
|Blood fresh|Plain|Encode|1.068×|1.012–2.321|40|10|mixed 4194304|
|Blood fresh|Plain|Decode|1.160×|0.868–1.606|34|10|sparse 4194304|
|Blood fresh|Delta|Encode|1.022×|0.994–1.084|37|8|log 4194304|
|Blood fresh|Delta|Decode|1.381×|1.185–1.503|40|10|sum-small 1024|

## Native throughput by input size

Median of ten case medians at each size, with the same weight for each distribution.

|Mode|Operation|1,024|32,768|500,000|4,194,304|
|---|---|---:|---:|---:|---:|
|Plain|Encode|1.081×|1.070×|1.069×|1.082×|
|Plain|Decode|1.581×|1.271×|1.200×|0.938×|
|Delta|Encode|1.023×|1.017×|1.008×|1.011×|
|Delta|Decode|1.329×|1.484×|1.482×|1.463×|
