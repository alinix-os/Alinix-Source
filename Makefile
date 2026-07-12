# ==============================================================================
#  Alinix OS — Root Makefile for Packages and Repositories
# ==============================================================================

.PHONY: all package clean check-repo

# Default action is package (build all and publish to repo)
all: package

package:
	@chmod +x make-package.sh
	./make-package.sh all

clean:
	rm -rf dist/
	rm -rf repo/db/ repo/dists/ repo/pool/
	@echo "All build artifacts and repository pools cleaned."

# Build a specific package (e.g., make alinix-ali)
%:
	@chmod +x make-package.sh
	./make-package.sh $@
