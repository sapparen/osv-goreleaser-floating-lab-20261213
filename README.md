# OSV-Scanner floating GoReleaser validation lab

This researcher-controlled workflow runs the exact pinned `goreleaser-action`
commit used by OSV-Scanner against a loopback HTTPS release channel. It first
serves one benign v2 builder, then publishes a higher v2 builder whose archive
and checksum are both controlled by the simulated supplier.

No target repository, production credential, external release, or third-party
service is modified.
