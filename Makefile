# Copyright 2026 The Snello Programming Language. All rights reserved.
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file.

# The commands sgrep is built, tested and checked with. SNELLO names the
# compiler when it is not snello on the path.

SNELLO ?= snello

.PHONY: build test check fmt

build:
	$(SNELLO) build -o sgrep .

test:
	$(SNELLO) test .

check:
	$(SNELLO) check .
	@unformatted="$$($(SNELLO) fmt -l .)"; \
	if [ -n "$$unformatted" ]; then echo "not laid out as snello fmt lays them out, make fmt fixes them:"; echo "$$unformatted"; exit 1; fi

fmt:
	$(SNELLO) fmt .
