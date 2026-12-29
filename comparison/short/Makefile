# Reuse the previous comparison with the same balanced 24+24 round schedule.
include comparison/align/Makefile
S = build/short
F = comparison/short/Makefile
.PHONY: short-check short-run short-report short-history history-report
build/short-run: $(H)/*.blood $(F) comparison/lab.blood $(A)/libcompare.a short/before.blood.txt svb.blood
	mkdir -p $(S)
	cp svb.blood $(A)/libcompare.a $(H)/load.blood $(H)/package.blood $(S)/
	sed '/^\/\/ Even methods/,$$d' comparison/lab.blood > $(S)/fixtures.blood
	sed '1s/namespace svb/namespace prior/' short/before.blood.txt > $(S)/prior.blood
	sed -e 's@align/@short/@g' -e 's@// Cases below parity in both prior sweeps.@// Six previous losses plus the short dense regression.@' -e 's/k==2 || ((k==3.*$$/k==2 \&\& j==0 || (k==3 \&\& j<3) || (k==4 \&\& j==0) || (k==5 \&\& j==3) || (k==7 \&\& j==0)/' $(H)/run.blood > $(S)/run.blood
	cd $(S) && $(BLOOD) --db ../shortdb build lab.main $(FLAGS) -o ../short-run
short-check: pins build/short-run
	./build/short-run check
short-run: short-check
	./build/short-run measure
	./build/short-run repeat
	./build/short-run grid
build/short-report: build/align-report $(F)
	mkdir -p build/shortstats
	cp build/alignstats/package.blood build/shortstats/
	sed 's@align/@short/@g' build/alignstats/main.blood > build/shortstats/main.blood
	sed -e 's@align/@short/@g' -e 's/8u64,9,10,11,12,13,23,28,29,39/8u64,12,13,14,16,23,28/' -e 's/Four-byte payload alignment/Short decoder and previous losses/' -e 's/if ways==6 {/if true {/' -e 's/## $$n integers/## $${f[0]} · $$n integers/' build/alignstats/grid.blood > build/shortstats/grid.blood
	cd build/shortstats && $(BLOOD) --db ../shortreportdb build report.main $(FLAGS) -o ../short-report
short-report: build/short-report
	./build/short-report

# Compare directly with the snapshot from before the dense ID regression.
build/short-history: build/short-run align/before.blood.txt
	mkdir -p build/history
	cp $(S)/*.blood $(S)/libcompare.a build/history/
	sed '1s/namespace svb/namespace prior/' align/before.blood.txt > build/history/prior.blood
	sed 's@short/\$$op.csv@short/history/$$op.csv@' $(S)/run.blood > build/history/run.blood
	cd build/history && $(BLOOD) --db ../historydb build lab.main $(FLAGS) -o ../short-history
short-history: pins build/short-history
	mkdir -p short/history
	./build/short-history check
	./build/short-history measure
	./build/short-history repeat
build/history-report: build/short-report $(F)
	mkdir -p build/historystats
	cp build/shortstats/package.blood build/historystats/
	sed -e 's@short/@short/history/@g' -e '/matrix()?/d' build/shortstats/main.blood > build/historystats/main.blood
	cd build/historystats && $(BLOOD) --db ../historyreportdb build report.main $(FLAGS) -o ../history-report
history-report: build/history-report
	./build/history-report
