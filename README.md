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

VCPlay will stay simple KISS, easy to use, and portable across operating
systems and hardware architectures.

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

VCPlay is a BSD-licensed implementation of the TrueCrypt and VeraCrypt volume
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

## Volume compatibility

A check mark applies to the feature in that row. Opening a volume requires
support for its layout, header version, encryption settings, and key derivation.
The libcryptsetup column covers TCRYPT volumes on Linux. Its encryption support
depends on the available kernel algorithms and crypto backend. VeraCrypt
removed TrueCrypt mode in version 1.26.7.
[VeraCrypt release notes](https://veracrypt.io/en/Release%20Notes.html) ·
[libcryptsetup 2.8.9 TCRYPT support](https://github.com/mbroz/cryptsetup/blob/v2.8.9/lib/tcrypt/tcrypt.c)

<picture>![Supported][]</picture> Supported · <picture>![Unsupported][]</picture> Unsupported ·
<picture>![Planned][]</picture> Planned for an upcoming VCPlay update

| Feature | VCPlay | VeraCrypt 1.26.31 | libcryptsetup 2.8.9 |
| --- | --- | --- | --- |
| **Layouts and headers** | | | |
| V1 TrueCrypt volumes, including TrueCrypt 5.x | <picture>![Unsupported][]</picture> [PR #6](https://github.com/dennisrazumovsky/VCPlay/pull/6) | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| V2 TrueCrypt volumes, used by TrueCrypt 6.x–7.x | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| V2 VeraCrypt volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Non-system volume locations<br>File containers<br>Partitions<br>Whole devices without a bootloader | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| TrueCrypt header versions<br>1<br>2 | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read with compatible legacy settings |
| TrueCrypt header versions<br>3<br>4<br>5 | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| VeraCrypt header version 5 | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| **Volume operations** | | | |
| Open a V1 hidden volume | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| Open a V2 hidden volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Supported][]</picture> |
| Create a non-system volume, including a hidden volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Unsupported][]</picture> |
| Protect a hidden volume while its outer volume is open | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Unsupported][]</picture> |
| Open an existing system partition | <picture>![Supported][]</picture> Default PIM | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Supported][]</picture> |
| Open a system partition with a custom PIM | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Supported][]</picture> VeraCrypt volumes |
| Set up system encryption with a bootloader<br>Set up a hidden operating system | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Windows | <picture>![Unsupported][]</picture> |
| Use keyfiles for non-system volumes | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Supported][]</picture> |
| Change the passphrase<br>Change keyfiles<br>Change key derivation settings | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Unsupported][]</picture> |
| Open a volume using its backup header | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Supported][]</picture> |
| Restore a backup header to the volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> VeraCrypt volumes | <picture>![Unsupported][]</picture> |
| **Encryption modes and ciphers** | | | |
| XTS | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| LRW | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> With compatible legacy ciphers |
| Legacy TrueCrypt CBC (`cbc-tcw`) | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| Legacy TrueCrypt Inner CBC cascades<br>Legacy TrueCrypt Outer CBC cascades | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read header<br><picture>![Unsupported][]</picture> Open volume |
| AES-256<br>Serpent-256<br>Twofish-256 | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Camellia<br>Kuznyechik | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| CAST5<br>Triple DES | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> `cbc-tcw` |
| Blowfish | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read CBC header<br><picture>![Unsupported][]</picture> Open volume |
| GOST89 (legacy VeraCrypt) | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> |
| AES-Twofish<br>AES-Twofish-Serpent<br>Serpent-AES<br>Serpent-Twofish-AES<br>Twofish-Serpent | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Camellia-Kuznyechik<br>Camellia-Serpent<br>Kuznyechik-AES<br>Kuznyechik-Serpent-Camellia<br>Kuznyechik-Twofish | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| AES-Blowfish<br>AES-Blowfish-Serpent | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> Read CBC header<br><picture>![Unsupported][]</picture> Open volume |
| **Key derivation and passphrases** | | | |
| PBKDF2-HMAC-SHA-512<br>PBKDF2-HMAC-Whirlpool | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-SHA-256 (VeraCrypt) | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-RIPEMD-160 (legacy) | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-SHA-1 (legacy TrueCrypt) | <picture>![Unsupported][]</picture> | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> |
| PBKDF2-HMAC-BLAKE2s-256<br>PBKDF2-HMAC-Streebog | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Argon2id on non-system VeraCrypt volumes | <picture>![Unsupported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Open a non-system VeraCrypt volume with a custom PIM, including a hidden volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> |
| Set a custom PIM when creating a non-system VeraCrypt volume<br>Change or reset the PIM on an existing volume | <picture>![Supported][]</picture> | <picture>![Supported][]</picture> | <picture>![Unsupported][]</picture> |
| Non-system passphrase length | <picture>![Supported][]</picture> Up to 64 bytes<br><picture>![Planned][]</picture> Up to 128 UTF-8 bytes | <picture>![Supported][]</picture> Up to 128 UTF-8 bytes | <picture>![Supported][]</picture> Up to 128 bytes for VeraCrypt<br><picture>![Supported][]</picture> Up to 64 bytes for TrueCrypt |

VCPlay writes version 5 headers when creating a volume. Cascade names follow
the order shown in VeraCrypt. `vcplay --cipher=help` lists the names used on the
command line. [VeraCrypt ciphers](https://veracrypt.io/en/Encryption%20Algorithms.html) ·
[VeraCrypt key derivation](https://veracrypt.io/en/Header%20Key%20Derivation.html)

[Supported]: .github/supported.svg "Supported"
[Unsupported]: .github/unsupported.svg "Unsupported"
[Planned]: .github/planned.svg "Planned for an upcoming VCPlay update"

## Implementation notes

On Linux gcrypt is used for the encryption and decryption. For the hash/pbkdf2
either gcrypt or OpenSSL can be used. gcrypt only supports pbkdf2 since its
July 2011 release (1.5.0), while OpenSSL has had pbkdf2 since around December
2010, so its easier to find in most distros.

The crypto options can be chosen with make/Makefile parameters. Building on Linux
is as easy as doing

    make -f Makefile.classic SYSTEM=linux

you can even skip the SYSTEM=linux, since that's the default. To choose the
PBKDF backend, you can use either,

    make -f Makefile.classic PBKDF_BACKEND=openssl

or

    make -f Makefile.classic PBKDF_BACKEND=gcrypt

The Linux build uses libdevmapper to configure the device mapper. The legacy
DragonFly BSD port uses libdm for device mapping and OpenSSL for key derivation.
It uses cryptodev(9) with cryptosoft for encryption and decryption, as shown in
[`crypto-dev.c`](crypto-dev.c).

On Ubuntu, the following dev packages are needed to build VCPlay:

    apt-get install build-essential libdevmapper-dev libgcrypt11-dev uuid-dev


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

The project is under a two-clause BSD license. I would consider dual-licensing
it if required. Drop me an email to discuss the options.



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
