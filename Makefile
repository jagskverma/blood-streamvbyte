BLOOD ?= blood
export BLOOD_THREADS = 1
export BLOOD_CPU = -mcpu=native
FLAGS = --release --opt 3
U = comparison/upstream
T = comparison/sea_counters
REV = 6ac9df7ec17d5f9a4ab0ef1c14d7c59d6a118195
TREV = 1d5478633f2ced0979bdd4d8aeb5718426e39138
CFLAGS = -std=c11 -O3 -mcpu=native -mmacosx-version-min=15.0 -I$(U)/include -I$(U)/src
CORE = streamvbyte_encode streamvbyte_decode streamvbytedelta_encode streamvbytedelta_decode
NATIVE = $(addprefix build/,$(addsuffix .o,$(CORE)))
SCALAR = $(addprefix build/s_,$(addsuffix .o,$(CORE)))
EXTRA = $(addprefix $(U)/src/,streamvbyte_0124_encode.c streamvbyte_0124_decode.c streamvbyte_zigzag.c)
.PHONY: all fetch pins test check stock bench report
all: build/svb
build/svb: Makefile package.blood svb.blood cli.blood
	mkdir -p build
	$(BLOOD) --db build/db build cli.main $(FLAGS) -o $@
test: build/svb verify.blood
	$(BLOOD) --db build/db test --release
	./build/svb
fetch:
	test -d $(U)/.git || (git init $(U) && git -C $(U) fetch --depth=1 https://github.com/lemire/StreamVByte.git $(REV) && git -C $(U) checkout --detach FETCH_HEAD)
	test -d $(T)/.git || (git init $(T) && git -C $(T) fetch --depth=1 https://github.com/lemire/sea_counters.git $(TREV) && git -C $(T) checkout --detach FETCH_HEAD)
	$(MAKE) pins
pins:
	test "$$(git -C $(U) rev-parse HEAD)" = $(REV)
	test "$$(git -C $(T) rev-parse HEAD)" = $(TREV)
	git -C $(U) diff --exit-code HEAD
	git -C $(T) diff --exit-code HEAD
build/%.o: $(U)/src/%.c | pins
	mkdir -p build
	clang $(CFLAGS) -c $< -o $@
build/s_%.o: $(U)/src/%.c comparison/scalar.h | pins
	clang $(CFLAGS) -include comparison/scalar.h -c $< -o $@
build/runner/libcompare.a: $(NATIVE) $(SCALAR) build/fills.o
	mkdir -p build/runner
	ar rcs $@ $^
build/perf: $(U)/tests/perf.c $(NATIVE) $(EXTRA)
	clang $(CFLAGS) -I$(T)/include $^ -lm -o $@
build/unit: $(U)/tests/unit.c $(NATIVE) $(EXTRA)
	clang $(CFLAGS) $^ -o $@
build/fills.o: comparison/fills.c $(U)/tests/perf.c | pins
	clang $(CFLAGS) -I$(T)/include -c $< -o $@
build/compare: Makefile svb.blood $(wildcard comparison/*.blood) build/runner/libcompare.a
	cp svb.blood comparison/*.blood build/runner/
	cd build/runner && $(BLOOD) --db ../cmpdb build lab.main $(FLAGS) -o ../compare
check: pins test build/compare build/unit
	mkdir -p results
	./build/unit > results/unit.txt
	./build/compare check
	cmp comparison/frozen.csv results/inputs.csv
stock: check build/perf
	./build/compare quiet
	./build/perf > results/perf.txt 2> results/perf.stderr
bench: check
	./build/compare bench
	$(MAKE) memory
.PHONY: memory
memory: build/compare
	@echo 'method,decode,delta,base_rss,reserved_rss,peak_rss,total_delta,call_delta' > results/memory.csv
	@set -e; for trial in 1 2 3; do for op in encode decode; do for mode in plain delta; do for m in 2 3; do ./build/compare memory $$m $$op $$mode >> results/memory.csv; done; done; done; done
build/report: Makefile report/*.blood
	mkdir -p build
	cd report && $(BLOOD) --db ../build/reportdb build report.main $(FLAGS) -o ../build/report
report: build/report
	./build/report
