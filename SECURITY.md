# Security

This development library processes observations in memory. It has no account, network or device interface. Callers control data access, storage, clock accuracy, input units and time zone rules.

## Report privately

For a vulnerability, use the repository's **Security → Report a vulnerability** option when available. If the option is unavailable, ask the maintainer for a private contact channel without describing the issue publicly. Do not post sensitive details in issues, pull requests or build logs.

Include the version, runtime, expected behavior, observed behavior and a minimal synthetic reproducer. Do not send health records, device identifiers, screenshots of personal data, credentials or private links. No response time or clinical support is guaranteed.

## Integration boundaries

- Bound the number of input readings before constructing a series. The constructor materializes its input. An unbounded iterable can exhaust resources.
- Validate units, the origin of the stream, physical plausibility and source timestamps before use. Reject mixed streams. Only pass a trusted offset function.
- Review data coverage and bin counts. Missing data and a measured zero percent have different meanings.
- Keep measurements and derived outputs out of public logs and crash reports. Do not rely on these calculations for alarms or treatment.
- Review changes to the workflow and dependency manifest before merging. The included checks require no secrets and do not publish packages.

Only the current development line is under active review. No production support policy is implied.
