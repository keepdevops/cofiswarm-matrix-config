ROLE := matrix-config
.PHONY: build test test-standalone-layout
build:
	./scripts/build.sh
test: test-standalone-layout
test-standalone-layout:
	./test/scripts/assert-layout.sh $(ROLE)
