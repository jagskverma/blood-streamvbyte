include Makefile
.PHONY: width-check width-run
W = build/width
S = comparison/width
$(W)/package.blood: $(S)/package.blood
	mkdir -p $(W)
	cp $< $@
$(W)/libcompare.a: build/runner/libcompare.a
	mkdir -p $(W)
	cp $< $@
$(W)/prior.blood: width/before.blood.txt
	sed '1s/namespace svb/namespace prior/' $< > $@
$(W)/fixtures.blood: comparison/lab.blood
	sed '/^\/\/ Even methods/,$$d' $< > $@
$(W)/guard.blood: comparison/run.blood $(S)/Makefile
	sed -e '/^priv fn peak/,$$d' -e 's/total<320.0/total<450.0/' -e 's/app=="bench"/app=="bench" || app=="delbench" || app=="cohort.bin"/' $< > $@
build/width-run: $(W)/package.blood $(W)/libcompare.a $(W)/prior.blood $(W)/fixtures.blood $(W)/guard.blood svb.blood $(S)/run.blood $(S)/footprint.blood
	cp svb.blood $(S)/run.blood $(S)/footprint.blood $(W)/
	cd $(W) && $(BLOOD) --db ../widthdb build lab.main $(FLAGS) -o ../width-run
width-check: pins build/width-run
	./build/width-run check
width-run: width-check
	./build/width-run measure
	./build/width-run repeat
	./build/width-run footprint
.PHONY: width-report
build/width-report: $(S)/report/*.blood
	mkdir -p build
	cd $(S)/report && $(BLOOD) --db ../../../build/width-reportdb build report.main $(FLAGS) -o ../../../build/width-report
width-report: build/width-report
	./build/width-report
