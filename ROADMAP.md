# Roadmap

## Next

### Longer VeraCrypt passphrases

Support passphrases up to 128 bytes in UTF-8 when opening or creating a
non-system VeraCrypt volume or changing its passphrase.

### Custom PIM for VeraCrypt system partitions

Support a custom PIM when opening an existing VeraCrypt system partition,
using VeraCrypt's iteration rules for the volume's header hash.

### BLAKE2s and Streebog for VeraCrypt volumes

Support PBKDF2-HMAC-BLAKE2s-256 and PBKDF2-HMAC-Streebog-512 when deriving
header keys for non-system VeraCrypt volumes, including hidden volumes.

## Later

### Argon2id for VeraCrypt volumes

Evaluate support for Argon2id in non-system VeraCrypt volumes. Unlocking these
volumes can use hundreds of megabytes of memory. Password changes and recovery
from backup headers also need to work across VCPlay and VeraCrypt.

### LRW for legacy TrueCrypt volumes

Evaluate support for opening existing TrueCrypt volumes encrypted in LRW mode.

### A single build system

Move the build to GNU Make. Before removing CMake, decide how to build
the `.deb` and `.rpm` packages currently handled by CPack and how to generate
and install `vcplay.pc`.

### Gentoo packaging and maintenance

Submit a package update to Gentoo and volunteer to take over package
maintenance by peaceful means. Every Gentoo fan and potential ruler of the
world has to start somewhere. Muahaha!
