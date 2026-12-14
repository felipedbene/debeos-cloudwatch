# Reproducing the binary in `debeos_cloudwatch-0.1.0-1`

Result: tag 0.1.0 builds a `debeos-cloudwatch` that is byte-identical to the one
inside the hpkg that is in the canonical AMI.

| | |
|---|---|
| Shipped hpkg | `debeos_cloudwatch-0.1.0-1-arm64.hpkg`, 427396 bytes, sha256 `6f3aa819a68f7d227d4e26b519e2e907682974d237835b5c4be418193b42fe78` (the same file sits in both bake pools) |
| Binary inside it | 979984 bytes, sha256 `930a266ea32b0b391260e17a7a03684307dbb416339941c6d4ad4fef3b7c8452` |
| Original source | `felipedbene/haiku-mgmt-agent` commit `b5e48c2aa4dee41d7b39f62704bcab37c7ec3770` |
| Toolchain | native gcc 13.3.0 on a DeBeOS arm64 box (hrev59996) |
| mbedTLS | 3.6.2, static, `CFLAGS="-O2 -fPIC -D_GNU_SOURCE"`, tarball sha256 `8b54fb9bcf4d5a7078028e0520acddefb7900b3e66fec7f7175bb5b7d85ccdca` |

Steps, on a DeBeOS arm64 box:

    git clone https://github.com/felipedbene/debeos-cloudwatch && cd debeos-cloudwatch
    git checkout 0.1.0
    PREFIX=$HOME/mp tools/build-mbedtls.sh
    make MBEDTLS=$HOME/mp && make strip
    sha256sum build/debeos-cloudwatch

Both builds on 2026-12-14 gave `930a266e...c8452`:

1. the original commit `b5e48c2` in `haiku-mgmt-agent`, built with its own Makefile;
2. this repo at the commit before the 0.1.0 tag (docs only differ).

What differs from the original tree, and why the bytes do not change:

- Only files the daemon uses were kept. They are unchanged: the 8 `.cpp` files
  are the same bytes as at `b5e48c2`.
- The Makefile lost the SSM agent targets. The source list, compile flags and
  link line are the same.
- `packaging/cloudwatch/PackageInfo.in` names this repo as packager. That
  changes the hpkg, not the binary, so the next build is `0.1.0-2`.

The hpkg itself is not byte-identical across builds, since `package create`
stamps times. Compare the binary inside, or the manifest in Haiku-Graviton.
