# Fixed frame, variable reuse

Median ns per integer. Columns give source and output counts. Each sample decodes the same 32,768 values 128 times.

|Input|Path|1 / 1|128 / 1|1 / 128|128 / 128|
|---|---|---:|---:|---:|---:|
|log|branchy|0.084|0.112|0.095|0.125|
|log|prior|0.079|0.104|0.086|0.121|
|log|blood|0.071|0.106|0.091|0.131|
|log|default|0.087|0.110|0.087|0.129|
|full|branchy|0.081|0.131|0.143|0.186|
|full|prior|0.086|0.111|0.162|0.213|
|full|blood|0.074|0.114|0.107|0.181|
|full|default|0.094|0.139|0.093|0.162|
|four|branchy|0.041|0.146|0.053|0.175|
|four|prior|0.072|0.144|0.171|0.213|
|four|blood|0.037|0.142|0.057|0.156|
|four|default|0.089|0.141|0.090|0.189|
|small|branchy|0.044|0.044|0.067|0.070|
|small|prior|0.054|0.056|0.069|0.077|
|small|blood|0.044|0.044|0.066|0.071|
|small|default|0.093|0.096|0.097|0.099|
