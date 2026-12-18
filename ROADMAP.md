# Roadmap

## Next

### Longer VeraCrypt passphrases

Support passphrases up to 128 bytes in UTF-8 when opening or creating a
non-system VeraCrypt volume or changing its passphrase.

### Custom PIM for VeraCrypt system partitions

Support a custom PIM when opening an existing VeraCrypt system partition,
using VeraCrypt's iteration rules for the volume's header hash.

### BLAKE2s for VeraCrypt system partitions

Open existing VeraCrypt system partitions with PBKDF2-HMAC-BLAKE2s-256.
With `--system-encryption=<disk>`, VCPlay reads the 512-byte system header
at byte 31,744 of the parent disk and maps the partition passed to `--device`.
A standard non-system header starts at byte 0 of its volume. Both headers store
a 64-byte salt at the beginning. When mapping a system partition, the data
offset is relative to the partition and XTS uses disk-relative sector numbers.
[VeraCrypt volume format](https://veracrypt.io/en/VeraCrypt%20Volume%20Format%20Specification.html) ·
[System header lookup in VCPlay](vcplay.c#L1125-L1129)

| BLAKE2s header | PIM omitted or set to 0 | Positive PIM |
| --- | ---: | ---: |
| Non-system | 500,000 iterations | `15,000 + PIM × 1,000` |
| System | 200,000 iterations | `PIM × 2,048` |

Add a system BLAKE2s entry alongside the existing system SHA-256 entry. On
unlock, select the formula by header type and hash. VeraCrypt uses the
non-system formula for system SHA-512 and Whirlpool. Accept system PIM values
from 0 to 65,535, matching VeraCrypt. An explicit PIM of 98 gives 200,704
iterations for system BLAKE2s. Base low-PIM warnings on the detected hash's
default iteration count for that header type.
[VeraCrypt iteration rules](https://github.com/veracrypt/VeraCrypt/blob/VeraCrypt_1.26.31/src/Common/Pkcs5.c#L1206-L1234) ·
[VeraCrypt system PIM limit](https://github.com/veracrypt/VeraCrypt/blob/VeraCrypt_1.26.31/src/Common/Password.h#L23-L25)

Verify with BIOS/MBR and UEFI/GPT disk images encrypted by VeraCrypt on Windows.
Check that `--info` reports the expected iteration count with the default and
custom PIM, and that `--map` exposes the same decrypted sectors as VeraCrypt.
Confirm that a wrong password or PIM fails to unlock and that existing
non-system BLAKE2s volumes still open with their own parameters.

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
