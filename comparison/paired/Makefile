include Makefile
.PHONY: paired
paired: pins build/paired-run
	./build/paired-run
build/paired-run: comparison/paired/entry.blood comparison/paired/Makefile baseline/svb.blood.txt svb.blood comparison/lab.blood comparison/run.blood comparison/package.blood build/runner/libcompare.a
	mkdir -p build/paired
	cp svb.blood comparison/package.blood comparison/paired/entry.blood build/runner/libcompare.a build/paired/
	sed '1s/namespace svb/namespace prior/' baseline/svb.blood.txt > build/paired/prior.blood
	sed '/^pub fn main/,$$d' comparison/lab.blood > build/paired/lab.blood
	sed '/^priv fn peak/,$$d' comparison/run.blood > build/paired/quiet.blood
	cd build/paired && $(BLOOD) --db ../paireddb build lab.main $(FLAGS) -o ../paired-run
