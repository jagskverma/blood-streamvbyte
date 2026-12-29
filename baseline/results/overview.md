# Across inputs

Each operation has 40 equally weighted cases. Speed is Blood throughput divided by C throughput in paired trials. The table summarizes case medians. Wins count values above 1. A wide interval means the time Q3 exceeded 1.1 times Q1 for Blood.

|Path|Mode|Operation|Median speed|Range|Wins|Wide intervals|Lowest speed case|
|---|---|---|---:|---:|---:|---:|---|
|Blood scalar|Plain|Encode|0.781×|0.503–1.070|3|2|four 1024|
|Blood scalar|Plain|Decode|0.946×|0.529–1.679|20|1|four 32768|
|Blood scalar|Delta|Encode|0.886×|0.499–1.750|9|3|sparse 32768|
|Blood scalar|Delta|Decode|0.936×|0.668–1.451|16|3|sparse 32768|
|Blood SIMD|Plain|Encode|0.576×|0.520–1.000|0|3|sum-small 1024|
|Blood SIMD|Plain|Decode|0.418×|0.357–0.450|0|0|sum-full 1024|
|Blood SIMD|Delta|Encode|0.583×|0.562–0.602|0|2|dense 1024|
|Blood SIMD|Delta|Decode|0.686×|0.517–0.694|0|4|mixed 4194304|
|Blood checked|Plain|Encode|0.574×|0.522–0.994|0|3|sum-small 1024|
|Blood checked|Plain|Decode|0.428×|0.364–0.444|0|1|sum-full 1024|
|Blood checked|Delta|Encode|0.582×|0.568–0.615|0|1|dense 500000|
|Blood checked|Delta|Decode|0.691×|0.524–0.706|0|3|mixed 4194304|
|Blood fresh|Plain|Encode|0.637×|0.598–1.009|1|2|sum-small 1024|
|Blood fresh|Plain|Decode|0.494×|0.446–0.544|0|0|mixed 4194304|
|Blood fresh|Delta|Encode|0.628×|0.601–0.667|0|2|small 500000|
|Blood fresh|Delta|Decode|0.715×|0.530–0.734|0|2|mixed 4194304|

## Native throughput by input size

Median of ten case medians at each size, with the same weight for each distribution.

|Mode|Operation|1,024|32,768|500,000|4,194,304|
|---|---|---:|---:|---:|---:|
|Plain|Encode|0.555×|0.579×|0.595×|0.595×|
|Plain|Decode|0.412×|0.413×|0.429×|0.427×|
|Delta|Encode|0.583×|0.582×|0.584×|0.585×|
|Delta|Decode|0.600×|0.690×|0.692×|0.685×|
