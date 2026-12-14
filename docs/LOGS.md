# CloudWatch Logs (`--logs`) is not shipped

The `--logs` option (tail syslog into CloudWatch Logs) was written on a branch of
`haiku-mgmt-agent` (`feat/119-cloudwatch-logs`, commit 0cbce29). The daemon
that went into the AMI, `debeos_cloudwatch-0.1.0-1`, was built before that commit
and has no such flag: `debeos-cloudwatch --logs` is an unknown option.

Decision: no tag carries it. The code has no tests and no one runs it. If it is
wanted, open a pull request with tests and a new tag (0.2.0), then document it.
