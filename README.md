# VCPlay

VCPlay is an enhanced fork of [tc-play](https://github.com/bwalex/tc-play),
built on [Alex Hornung](https://github.com/bwalex)’s original codebase.
It supports a wider range of VeraCrypt volumes and improves
hidden volume protection.

## Acknowledgments

Special thanks to Alex Hornung for the years he devoted to developing and
maintaining the original software.
Behind the simplicity of opening an encrypted volume with a
single command are countless hours of patient, thoughtful work. This fork owes
its existence to that dedication and to Alex’s generosity in sharing his work.

VCPlay will stay simple (KISS), easy to use, and portable across hardware
architectures.

The main goal of VCPlay is full compatibility with volumes from current versions
of VeraCrypt. A volume created or changed in either program should open and work
safely in the other. VCPlay also supports legacy TrueCrypt volumes and uses the
kernel for fast disk encryption.

The fork has its own command, `vcplay`, so both tools can be installed side by
side and existing scripts can keep calling `tcplay`. This matters because
tc-play handles some volume operations differently from VeraCrypt.
VCPlay uses VeraCrypt as the reference for those operations, so compatibility
with every volume created or modified by tc-play cannot be guaranteed.

The original tc-play supports DragonFly BSD, which includes the `tcplay`
utility. VCPlay has ended support for DragonFly BSD to focus on VeraCrypt
compatibility on Linux. Questions about `tcplay` on DragonFly BSD can be raised
in the original project's
[issue tracker](https://github.com/bwalex/tc-play/issues).

## About

VCPlay is a GPLv3-licensed implementation of the TrueCrypt and VeraCrypt volume
formats. Its command-line tool is named `vcplay`.

This implementation supports mapping (opening) both system and normal TrueCrypt
volumes, as well as opening hidden volumes and opening an outer volume while
protecting a hidden volume. There is also support to create volumes, including
hidden volumes, etc. Since version 1.1, there is also support for restoring
from the backup header (if present), change passphrase, keyfile and PBKDF2
PRF function.

VCPlay is a fast alternative for working with VeraCrypt volumes. It encrypts and
decrypts data directly in the operating system’s kernel, taking full advantage
of hardware acceleration and avoiding FUSE overhead.

On Linux, VCPlay exposes unlocked volumes as block devices through the kernel's
dm-crypt target.

It is based solely on the documentation available on the TrueCrypt website,
many hours of trial and error and the output of the Linux' TrueCrypt client.
As it turns out, most technical documents on TrueCrypt contain mistakes, hence
the trial and error approach.


## VeraCrypt support

VCPlay supports creating, modifying and mapping VeraCrypt volumes. See the
[`vcplay(8)` manual](vcplay.8) for command-line options.
`vcplay --pbkdf-prf=help` lists the hashes available in the active crypto backend.

## Volume compatibility

A check mark applies to the feature in that row. Opening a volume requires
support for its layout, header version, encryption settings, and key derivation.
The kernel icon marks Linux kernel support required to map a volume through
dm-crypt. Standard Linux support can be built into the kernel or provided by a
loadable module. The libcryptsetup column covers TCRYPT volumes on Linux. Header
decryption and key derivation depend on its crypto backend.
On Linux, VeraCrypt uses FUSE for mount information and can process volume data
through FUSE or dm-crypt, depending on the cipher and mount options.
VeraCrypt removed TrueCrypt mode in version 1.26.7.
[VeraCrypt release notes](https://veracrypt.io/en/Release%20Notes.html) ·
[libcryptsetup 2.8.9 TCRYPT support](https://github.com/mbroz/cryptsetup/blob/v2.8.9/lib/tcrypt/tcrypt.c)

<picture>![Supported][]</picture> Supported<br>
<picture>![Unsupported][]</picture> Unsupported<br>
<picture>![Planned or under consideration][]</picture> Planned or under consideration<br>
<picture>![No plans to add support][]</picture> No plans to add support<br>
<picture>![Requires kernel support][]</picture> Requires kernel support<br>
<picture>![No standard kernel support (third-party kernel module or patched kernel required)][]</picture> No standard kernel support (third-party kernel module or patched kernel required)<br>
<picture>![Uses FUSE for volume data on Linux][]</picture> Uses FUSE for volume data on Linux

| Feature | VCPlay | VeraCrypt 1.26.31 | libcryptsetup 2.8.9 |
| --- | --- | --- | --- |
| **Layouts and headers** | | | |
| V1 TrueCrypt volumes (legacy), including TrueCrypt 5.x<br>Standard and hidden volumes | <picture>![Unsupported][]</picture> <picture>![Planned for an upcoming VCPlay update][]</picture> [PR #6](https://github.com/dennisrazumovsky/VCPlay/pull/6) | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| V2 TrueCrypt volumes (legacy), used by TrueCrypt 6.x–7.x | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| V2 VeraCrypt volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Non-system volume locations<br>File containers<br>Partitions<br>Whole devices without a bootloader | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| TrueCrypt header versions: 1, 2 (legacy) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read with compatible legacy settings |
| TrueCrypt header versions: 3, 4, 5 (legacy) | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| VeraCrypt header version 5 | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| **Volume operations** | | | |
| Open a V2 hidden volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Create a non-system volume, including a hidden volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Protect a hidden volume while its outer volume is open | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Unsupported][]</picture> |
| Open an existing system partition | <picture>![Supported][]</picture> Default PIM | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Open a system partition with a custom PIM | <picture>![Unsupported][]</picture> <picture>![Planned for an upcoming VCPlay update][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Set up system encryption with a bootloader<br>Set up a hidden operating system | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Supported][]</picture> Windows | <picture>![Unsupported][]</picture> |
| Use keyfiles for non-system volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Change the passphrase<br>Change keyfiles<br>Change key derivation settings | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Open a volume using its backup header | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Restore a backup header to the volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| **Encryption modes and ciphers** | | | |
| XTS | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| LRW (legacy TrueCrypt) | <picture>![Unsupported][]</picture> <picture>![Under consideration][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> With compatible legacy ciphers |
| Legacy TrueCrypt CBC (`cbc-tcw`), used through TrueCrypt 4.0 (2005) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| Cipher cascades | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| AES-256 | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| Camellia (VeraCrypt volumes) | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| Kuznyechik | <picture>![Unsupported][]</picture> <picture>![Requires kernel support][]</picture> <picture>![No standard kernel support (third-party kernel module or patched kernel required)][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> <picture>![No standard kernel support (third-party kernel module or patched kernel required)][]</picture> |
| Serpent-256 | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| Twofish-256 | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> | <picture>![Supported][]</picture> <picture>![Uses FUSE for volume data on Linux][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> |
| CAST5 (legacy TrueCrypt) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> `cbc-tcw` |
| Triple DES (legacy TrueCrypt) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> <picture>![Requires kernel support][]</picture> `cbc-tcw` |
| Blowfish (legacy TrueCrypt) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read CBC header<br><picture>![Unsupported][]</picture> Open volume |
| GOST89 (legacy VeraCrypt) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> |
| **Key derivation and passphrases** | | | |
| PBKDF2-HMAC-SHA-512 | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-Whirlpool | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-SHA-256 (VeraCrypt) | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-RIPEMD-160 (legacy) | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-SHA-1 (legacy TrueCrypt) | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-BLAKE2s-256 (non-system volumes) | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-BLAKE2s-256 (system partitions) | <picture>![Unsupported][]</picture> <picture>![Planned for an upcoming VCPlay update][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-Streebog-512 | <picture>![Unsupported][]</picture> <picture>![No plans to add support][]</picture><br>Unavailable in standard OpenSSL builds | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Argon2id on non-system VeraCrypt volumes | <picture>![Unsupported][]</picture> <picture>![Under consideration][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Open a non-system VeraCrypt volume with a custom PIM, including hidden volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Create a non-system VeraCrypt volume with a custom PIM, including hidden volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Change or reset the PIM of a non-system VeraCrypt volume, including hidden volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Use a separate PIM for hidden VeraCrypt volume protection | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Non-system passphrase length | <picture>![Supported][]</picture> Up to 64 bytes<br><picture>![Planned for an upcoming VCPlay update][]</picture> Up to 128 UTF-8 bytes | <picture>![Supported][]</picture> Up to 128 UTF-8 bytes | <picture>![Supported][]</picture> Up to 128 bytes for VeraCrypt<br><picture>![Supported][]</picture> Up to 64 bytes for TrueCrypt |

VCPlay writes version 5 headers when creating a volume. Available cipher
cascades vary by program. `vcplay --cipher=help` lists the combinations
supported by VCPlay. [VeraCrypt ciphers](https://veracrypt.io/en/Encryption%20Algorithms.html) ·
[VeraCrypt key derivation](https://veracrypt.io/en/Header%20Key%20Derivation.html)

[Supported]: .github/supported.svg "Supported"
[Unsupported]: .github/unsupported.svg "Unsupported"
[Planned or under consideration]: .github/planned.svg "Planned or under consideration"
[Planned for an upcoming VCPlay update]: .github/planned.svg "Planned for an upcoming VCPlay update"
[Under consideration]: .github/planned.svg "Under consideration"
[No plans to add support]: .github/not-planned.svg "No plans to add support"
[Requires kernel support]: .github/kernel-support.svg "Requires kernel support"
[No standard kernel support (third-party kernel module or patched kernel required)]: .github/nonstandard-kernel-support.svg "No standard kernel support (third-party kernel module or patched kernel required)"
[Uses FUSE for volume data on Linux]: .github/fuse.svg "Uses FUSE for volume data on Linux"

## Implementation notes

On Linux libgcrypt is used for encryption and decryption. The PBKDF2 backend
can use libgcrypt 1.5.0 or later or OpenSSL 3.0 or later.

To build VCPlay with the classic Makefile:

    make -f Makefile.classic

To choose the PBKDF backend:

    make -f Makefile.classic PBKDF_BACKEND=openssl

or

    make -f Makefile.classic PBKDF_BACKEND=gcrypt

VCPlay uses libdevmapper to configure the device mapper.

On Ubuntu, the following dev packages are needed to build VCPlay:

    apt-get install build-essential libdevmapper-dev libgcrypt11-dev uuid-dev

The OpenSSL backend also requires the `libssl-dev` package, version 3.0 or later.

### CMake

VCPlay can be built with CMake:

    mkdir objdir
    cd objdir
    cmake ..
    make

NOTE: building inside the source directory is discouraged, so please do
build inside an "objdir" directory. If you happen to do it anyway, you can
clean up behind cmake using:

    make -f Makefile.classic clean_cmake_mess

Before running `cmake`, make sure you have `pkg-config` installed; e.g. on a
Debian or Ubuntu system you can install it using:

    apt-get install pkg-config

This process will check for dependencies and automatically select whether to
use OpenSSL or gcrypt as PBKDF backend.

The build also generates `vcplay.pc`. After installation,
`pkg-config --cflags --libs vcplay` prints the compiler and linker flags for
`libvcplay`.

The classic single-file Makefile can still be used for building, however, using

    make -f Makefile.classic

Or, if you only want the command line tool:

    make -f Makefile.classic vcplay

### Formatting C code

With Uncrustify installed, the following command formats the C sources and
headers in place.

    make -f Makefile.classic fmt

## Library

The C library is named `libvcplay`. Its public header is `vcplay_api.h`, and
its functions use the `vc_api_` prefix. The [`vcplay(3)` manual](vcplay.3)
describes the available operations and their parameters.


## Documentation

The installed manuals are available as `man 8 vcplay` for the command-line
tool and `man 3 vcplay` for the C API.



## Download for packaging

The [VCPlay source archive](https://github.com/dennisrazumovsky/VCPlay/archive/refs/heads/master.tar.gz)
contains the current `master` branch. A specific commit can be used for a
reproducible package build.



## Bugs

Where practical, bug reports should include a small test volume that
demonstrates the issue in VCPlay.
The reduce_test_vol.sh script in test/ can significantly reduce the size
of a volume when compressed by stripping out all the unnecessary data,
leaving only the headers. After that, just bzip2 it and it should be fairly
tiny.

What would be even better is if you could write a small test case to
reproduce the issue. The README in the test/ directory has information on
how to write tests for VCPlay.



## OS Support

VCPlay supports Linux.



## Licensing

VCPlay is distributed under the [GNU General Public License, version 3](LICENSE)
(GPL-3.0-only). The original copyright and license notices are retained in
[NOTICE](NOTICE) and the source files.



## Development

Fixes, new features and ports can be submitted as
[pull requests to VCPlay](https://github.com/dennisrazumovsky/VCPlay/pulls).



## Bugs in the TrueCrypt documentation

The TrueCrypt documentation is pretty bad and does not really represent the
actual on-disk format nor the encryption/decryption process.

Some notable differences between actual implementation and documentation:
 - PBKDF using RIPEMD160 only uses 2000 iterations if the volume isn't a system
   volume.
 - The keyfile pool is not XOR'ed with the passphrase but modulo-256 summed.
 - Every field *except* the minimum version field of the volume header are in
   big endian.
 - Some volume header fields (creation time of volume and header) are missing
   in the documentation.
 - All two-way cipher cascades are the wrong way round in the documentation,
   but all three-way cipher cascades are correct.
