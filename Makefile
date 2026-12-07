FINC ?= finc

.PHONY: build test check run clean

build:
	$(FINC) build -o tcp-echo .

check:
	$(FINC) check .

test:
	$(FINC) test -v .

run: build
	./tcp-echo

clean:
	rm -f tcp-echo
