# make build TITLE=portal-2      cross-build on the Mac
# make install TITLE=portal-2    copy to the Pi (settings: tools/install.sh)
TITLE ?= portal-2

build:
	tools/build.sh $(TITLE)

install:
	tools/install.sh $(TITLE)

.PHONY: build install
