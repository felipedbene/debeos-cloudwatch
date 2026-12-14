# debeos-cloudwatch -- the CloudWatch host-metrics daemon for DeBeOS/Haiku arm64.
#
# Native build, on a DeBeOS arm64 box with gcc and a static mbedTLS in $(MBEDTLS)
# (tools/build-mbedtls.sh makes one). The release binary is built this way:
# tag 0.1.0 rebuilds the 0.1.0-1 binary byte for byte (docs/REPRODUCING.md).
#
# Usage:  make            -- build build/debeos-cloudwatch
#         make strip      -- strip it (what the hpkg ships)
#         make clean
#
# Cross-building from Linux needs a Haiku arm64 cross-compiler; override
#   CXX=<cross>-g++ STRIP=<cross>-strip

MBEDTLS     ?= /boot/home/mbedtls-prefix
CXX         ?= g++
STRIP       ?= strip

SRC         := src/json.cpp src/util.cpp src/log.cpp src/http.cpp src/aws.cpp \
               src/metrics.cpp src/timesync.cpp src/cw_metrics_main.cpp
OBJ         := $(patsubst src/%.cpp,build/%.o,$(SRC))
BIN         := build/debeos-cloudwatch

CXXFLAGS    ?= -std=c++17 -O2 -Wall -Wextra -Wno-unused-parameter
CXXFLAGS    += -I$(MBEDTLS)/include -Isrc
# Static TLS, so the binary has no dependency that haiku/arm64 cannot satisfy.
LDFLAGS     ?= -L$(MBEDTLS)/lib
LDLIBS      := -lmbedtls -lmbedx509 -lmbedcrypto -lnetwork

.PHONY: all strip clean cloudwatch strip-cloudwatch

all: $(BIN)

$(BIN): $(OBJ)
	@mkdir -p build
	$(CXX) $(OBJ) $(LDFLAGS) $(LDLIBS) -o $@
	@echo "built $@"

build/%.o: src/%.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -c $< -o $@

strip: $(BIN)
	$(STRIP) $(BIN)

# Names the mgmt-agent Makefile used; kept so old recipes still work.
cloudwatch: $(BIN)
strip-cloudwatch: strip

clean:
	rm -rf build
