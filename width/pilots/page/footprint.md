# Fixed frame, variable reuse

Median ns per integer. Columns give source and output counts. Each sample decodes the same 32,768 values 128 times.

|Input|Path|1 / 1|128 / 1|1 / 128|128 / 128|
|---|---|---:|---:|---:|---:|
|log|branchy|0.087|0.102|0.098|0.105|
|log|prior|0.082|0.087|0.088|0.101|
|log|blood|0.074|0.077|0.096|0.098|
|log|default|0.091|0.098|0.090|0.100|
|full|branchy|0.133|0.141|0.151|0.201|
|full|prior|0.131|0.138|0.145|0.180|
|full|blood|0.121|0.134|0.135|0.200|
|full|default|0.154|0.175|0.155|0.211|
|four|branchy|0.043|0.125|0.055|0.161|
|four|prior|0.076|0.129|0.154|0.187|
|four|blood|0.041|0.123|0.054|0.170|
|four|default|0.094|0.130|0.094|0.175|
|small|branchy|0.041|0.040|0.047|0.048|
|small|prior|0.051|0.053|0.052|0.054|
|small|blood|0.043|0.041|0.049|0.050|
|small|default|0.086|0.088|0.086|0.089|
