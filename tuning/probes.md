# Short optimization trials

Median paired speed versus C across ten inputs. Each input contributes one median over nine rounds. Above 1 favors Blood. These are development measurements on a shared host. Small differences can reflect scheduling. See the [experiment notes](README.md) for the changes and branches.

|Trial|Plain encode|Plain decode|Delta encode|Delta decode|
|---|---:|---:|---:|---:|
|[initial](initial.csv)|0.573×|0.410×|0.580×|0.692×|
|[fixed](fixed.csv)|0.770×|0.528×|0.695×|0.756×|
|[block](block.csv)|0.772×|0.928×|0.693×|0.757×|
|[masked](masked.csv)|0.772×|0.988×|0.695×|0.755×|
|[pair](pair.csv)|0.773×|0.988×|0.807×|0.922×|
|[uniform](uniform.csv)|0.774×|1.167×|0.808×|0.926×|
|[batch](batch.csv)|0.867×|1.181×|0.843×|0.926×|
|[fused](fused.csv)|0.888×|1.228×|0.860×|0.927×|
|[select](select.csv)|1.063×|1.178×|1.014×|0.927×|
|[compact](compact.csv)|1.063×|1.157×|1.019×|0.928×|
|[special](special.csv)|1.063×|1.154×|1.014×|0.927×|
|[swar](swar.csv)|1.064×|1.185×|1.018×|0.924×|
|[minmax](minmax.csv)|1.613×|1.156×|1.015×|0.928×|
|[carry](carry.csv)|1.069×|1.194×|1.019×|1.462×|
|[align](align.csv)|1.073×|1.194×|1.017×|1.471×|
|[zero](zero.csv)|1.061×|1.191×|1.010×|1.486×|
