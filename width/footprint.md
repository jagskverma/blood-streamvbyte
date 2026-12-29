# Fixed frame, variable reuse

Median ns per integer. Columns give source and output counts. Each sample decodes the same 32,768 values 128 times.

|Input|Path|1 / 1|128 / 1|1 / 128|128 / 128|
|---|---|---:|---:|---:|---:|
|log|branchy|0.125|0.132|0.118|0.132|
|log|prior|0.103|0.116|0.111|0.120|
|log|blood|0.095|0.104|0.111|0.121|
|log|default|0.117|0.124|0.114|0.131|
|full|branchy|0.133|0.122|0.154|0.156|
|full|prior|0.132|0.119|0.160|0.165|
|full|blood|0.124|0.126|0.154|0.148|
|full|default|0.155|0.147|0.155|0.172|
|four|branchy|0.043|0.089|0.052|0.139|
|four|prior|0.076|0.099|0.154|0.182|
|four|blood|0.039|0.096|0.050|0.141|
|four|default|0.094|0.112|0.094|0.154|
|small|branchy|0.041|0.041|0.056|0.057|
|small|prior|0.050|0.051|0.056|0.056|
|small|blood|0.041|0.041|0.056|0.055|
|small|default|0.087|0.089|0.086|0.089|
