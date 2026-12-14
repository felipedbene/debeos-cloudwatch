# debeos-cloudwatch

A small daemon for DeBeOS (Haiku arm64) on EC2. Every 60 seconds it sends host
metrics to CloudWatch namespace `DeBeOS/Host`, dimension `InstanceId`.

| Metric | Unit |
|---|---|
| `CPUUtilization` | Percent |
| `MemoryUtilization` | Percent |
| `MemoryUsedBytes`, `MemoryAvailableBytes` | Bytes |
| `DiskUtilization` | Percent |
| `DiskUsedBytes` | Bytes |
| `NetworkInBytes`, `NetworkOutBytes` | Bytes |
| `ThreadCount` | Count |

CPU comes from Haiku's own kernel counters, not the hypervisor number, which
reads about 55 times too low on a Haiku arm64 guest.

It signs requests with the instance role (IMDSv2, SigV4). It only calls
`PutMetricData` and never touches SSM, so it can run beside `amazon-ssm-agent`.
It needs `cloudwatch:PutMetricData` on the instance role.

Flags: `--namespace`, `--interval`, `--once`, `--foreground`, `--no-time-sync`,
`--log-file`, `--log-level`, `--version`.

There is no CloudWatch Logs support in any tag. See `docs/LOGS.md`.

## Build

On a DeBeOS arm64 box with gcc:

    tools/build-mbedtls.sh        # static mbedTLS 3.6.2 into /boot/home/mbedtls-prefix
    make && make strip            # build/debeos-cloudwatch
    REVISION=2 packaging/build-cloudwatch-hpkg.sh

`docs/REPRODUCING.md` shows that tag 0.1.0 builds the binary that shipped in
`debeos_cloudwatch-0.1.0-1`.

## Releases

Change the code in a pull request here, merge, then tag `X.Y.Z`. DeBeOS
(`felipedbene/Haiku-Graviton`) builds only from a tag it pins by name and commit.

History up to 0.1.0 was imported from `felipedbene/haiku-mgmt-agent`, keeping only
the files this daemon uses.
