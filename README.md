# darling-perl

## Upstream URL

https://github.com/apple-oss-distributions/perl/tree/perl-175

The vendored revision is Apple's **`perl-175`**: `5.34/` (Perl 5.34.1), plus the
`5.18/` and `5.28/` trees (Perl 5.18.4 and 5.28.2) from the older `perl-131`
release.  Apple deletes the older trees as it goes — `perl-163` onwards ships only
`5.34/` — but this repository keeps all three: Darling builds 5.18 and 5.28 and
`/usr/bin/perl` points at 5.18.

Darling doesn't use Apple's Makefiles to build perl.  `CMakeLists.txt`, the
per-version `CMakeLists.txt` files, `fix/` and `versioner/` are Darling's own, and
each version also commits the **unpacked** Perl tree (`5.18/perl/`, `5.28/perl/`,
`5.34/perl/`) and the **installed** product tree in `DSTROOT/`.

`5.34/perl/` is produced by `5.34/extract.sh` (Apple's `perl-5.34.1.tar.gz` plus
the `fix/` series).  Like the 5.18 and 5.28 trees, it then also needs the files a
Darling build generates — `perl/config.h`, `perl/config.sh`, `perl/Makefile`,
`perl/cflags`, `perl/perlmain.c`, the `ExtUtils::ParseXS`/`ExtUtils::Constant`
output next to each `.xs`, `lib/Config*.pm`, `lib/{Errno,Fcntl,POSIX,Socket}.pm` —
and a regenerated `DSTROOT/`.  Until that build has been run and its output
committed, the top-level `CMakeLists.txt` builds 5.18 and 5.28 only.

## Updating Source

When updating the source code, make sure to refer to the [`Updating Sources`](https://docs.darlinghq.org/contributing/updating-sources/index.html#updating-sources) section from the Darling Docs website. Additional details (if any) can be found in [`darling/notes/UPDATE_SOURCE.md`](darling/notes/UPDATE_SOURCE.md).
