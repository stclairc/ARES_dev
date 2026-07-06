#GOOS - Target Operating System	GOARCH - Target Platform
#android	arm
#darwin	386
#darwin	amd64
#darwin	arm
#darwin	arm64
#dragonfly	amd64
#freebsd	386
#freebsd	amd64
#freebsd	arm
#linux	386
#linux	amd64
#linux	arm
#linux	arm64
#linux	ppc64
#linux	ppc64le
#linux	mips
#linux	mipsle
#linux	mips64
#linux	mips64le
#netbsd	386
#netbsd	amd64
#netbsd	arm
#openbsd	386
#openbsd	amd64
#openbsd	arm
#plan9	386
#plan9	amd64
#solaris	amd64
#windows	386
#windows	amd64
#env GOOS=linux GOARCH=arm GOARM=5 go build


#There are seven “core” automatic variables:
#$@: The filename representing the target.
#$%: The filename element of an archive member specification.
#$<: The filename of the first prerequisite.
#$?: The names of all prerequisites that are newer than the target, separated by spaces.
#$^: The filenames of all the prerequisites, separated by spaces. This list has duplicate filenames removed since for most uses, such as compiling, copying, etc., duplicates are not wanted.
#$+: Similar to $^, this is the names of all the prerequisites separated by spaces, except that $+ includes duplicates. This variable was created for specific situations such as arguments to linkers where duplicate values have meaning.
#$*: The stem of the target filename. A stem is typically a filename without its suffix. Its use outside of pattern rules is discouraged.


PLATFORMS :=  linux/amd64 linux/arm64 linux/arm 
#PLATFORMS += windows/amd64
PLATFORMNATIVE := 
ifeq ($(shell go env GOHOSTOS),darwin)
	PLATFORMNATIVE := darwin/$(shell go env GOHOSTARCH)
else
	PLATFORMS += darwin/$(shell go env GOHOSTARCH)
endif

info:
	@echo "GOHOSTOS: $(shell go env GOHOSTOS)"
	@echo "GOHOSTARCH: $(shell go env GOHOSTARCH)"
	@echo "PLATFORMS: $(PLATFORMS)"
	@echo "PLATFORMNATIVE: $(PLATFORMNATIVE)"

temp = $(subst /, ,$@)
os = $(word 1, $(temp))
arch = $(word 2, $(temp))
#appid = $(word 3, $(temp))
appid = main

all: dirs release

dirs:
	for di in $(PLATFORMS); do \
		mkdir -p bin/$$di; \
	done

release: $(PLATFORMS) $(PLATFORMNATIVE)
	
$(PLATFORMNATIVE):
	echo "Building for $@";
	go build  -o bin/$(os)/$(arch)/app-$(os)-$(arch) $(appid)

$(PLATFORMS):
	echo "Building for $@";
	fyne-cross $(os) -arch $(arch) -app-id $(appid) .; \
	
	
local:
	go build -ldflags="-extldflags=-Wl,-no_warn_duplicate_libraries" -o bin/local/app-local .
fyne-clean:
	find fyne-cross -type f -exec rm -f {} \;
pi:
	env GOOS=linux GOARCH=arm GOARM=5 go build -o bin/raspberrypi/app-raspberrypi-armv5
