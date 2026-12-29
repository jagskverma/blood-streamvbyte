include Makefile
A = build/align
H = comparison/align
.PHONY: align-check align-run align-report
$(A)/libcompare.a: build/runner/libcompare.a $(H)/offset.c
	mkdir -p $(A)
	cp $< $@
	clang $(CFLAGS) -c $(H)/offset.c -o build/offset.o
	ar rcs $@ build/offset.o
build/align-run: $(A)/libcompare.a $(H)/*.blood $(H)/Makefile comparison/lab.blood align/before.blood.txt svb.blood
	sed '1s/namespace svb/namespace prior/' align/before.blood.txt > $(A)/prior.blood
	sed '/^\/\/ Even methods/,$$d' comparison/lab.blood > $(A)/fixtures.blood
	cp svb.blood $(H)/*.blood $(A)/
	cd $(A) && $(BLOOD) --db ../aligndb build lab.main $(FLAGS) -o ../align-run
align-check: pins build/align-run
	./build/align-run check
align-run: align-check
	./build/align-run measure
	./build/align-run repeat
	./build/align-run grid
build/align-report: $(H)/report/*.blood comparison/width/report/main.blood $(H)/Makefile
	mkdir -p build/alignstats
	cp $(H)/report/*.blood build/alignstats/
	sed -e 's@width/@align/@g' -e 's/if rev { 16u64 } else { 32u64 }/24u64/g' -e 's/if rev { 32u64 }/if rev { 24u64 }/g' -e 's/2,0,32/2,0,24/g' -e 's/2,32,16/2,24,24/g' -e 's/reuse()?/matrix()?/' comparison/width/report/main.blood > build/alignstats/main.blood
	cd build/alignstats && $(BLOOD) --db ../alignreportdb build report.main $(FLAGS) -o ../align-report
align-report: build/align-report
	./build/align-report
