# MCUI downloads

Public installation packages maintained by Joan-bbs. Private MCUI deployment files are not copied here.

- Agent releases use tags such as `v1.3.0`. Linux amd64 and arm64 binaries are compiled from a pinned public MCUI source revision, with the Go module path migrated to `github.com/Joan-bbs/mcui`.
- sing-box mirrors use tags such as `singbox-v1.14.7`. Original archives are checked against pinned SHA-256 values before publishing.
- Each release includes checksums, provenance, license notices and corresponding public source.
- The workflow runs after publishing-script changes, or manually through Actions. Versions are deliberately pinned. To publish another version, review and update source revisions, versions and archive hashes in the scripts.
- Installation package source and notices originate from [MCUI](https://github.com/hurried9326/mcui) and [singbox_v2ray_api](https://github.com/hurried9326/singbox_v2ray_api). Refer to the included GPL licenses.

No cross-repository access token is required. The workflow only reads public sources and publishes to this repository with its own GITHUB_TOKEN.
