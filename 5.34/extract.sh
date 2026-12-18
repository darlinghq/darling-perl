#!/bin/sh

# Unpack Apple's perl-5.34.1 tarball and apply the fix/ series.
#
# This is Darling's version of 5.34/GNUmakefile's "$(OBJROOT)/$(PROJECT)" rule:
# Apple unpacks and patches inside OBJROOT just before configuring; we produce the
# patched tree in the repository instead (5.34/perl), the same way 5.18/extract.sh
# and 5.28/extract.sh produce 5.18/perl and 5.28/perl from Apple's -mod tarballs.
#
# Unlike 5.18/5.28 (tarball built from the tree plus fix/*.ed), perl-5.34.1.tar.gz
# is the pristine upstream tarball and every change lives in fix/ as an .ed script
# or a .patch, so this list has to mirror GNUmakefile's exactly.
#
# Run from this directory:  ./extract.sh

set -eu

SRCROOT="$(pwd)"
export SRCROOT
export TARBALL="perl-5.34.1.tar.gz"
export PROJECT="perl"
export VERSION="5.34.1"
export PROJVERS="${PROJECT}-${VERSION}"
export ENV_PERL_BASE_VERSION="$(basename "${VERSION}")"
export ENV_VERSION_ALT=""

# The two Compress-Raw-* patches are preprocessed with @SDKROOT@; Darling builds
# those two modules from its own CMakeLists.txt and the patch only touches
# Makefile.PL, so an empty value is fine here.
export SDKROOT=""

# The tarball has read-only files, which makes patching painful; that chmod is a
# Darling addition (Apple's build works on a copy it owns).
set -x && \
tar -xozf "${TARBALL}" && \
rm -rf ${PROJECT} && \
mv ${PROJVERS} ${PROJECT} && \
find "${PROJECT}" -type f -perm 0444 -exec chmod 0644 {} \; && \
find "${PROJECT}" -type f -perm 0555 -exec chmod 0755 {} \; && \
cat hints.append >> ${PROJECT}/hints/darwin.sh && \
ed - ${PROJECT}/Configure < fix/Configure.ed && \
ed - ${PROJECT}/cpan/DB_File/config.in < fix/cpan_DB_File_config.in.ed && \
ed - ${PROJECT}/cpan/DB_File/Makefile.PL < fix/cpan_DB_File_Makefile.PL.ed && \
ed - ${PROJECT}/cpan/Pod-Perldoc/lib/Pod/Perldoc.pm < fix/lib_Pod_Perldoc.pm.ed && \
ed - ${PROJECT}/cpan/Pod-Perldoc/lib/Pod/Perldoc/ToMan.pm < fix/lib_Pod_Perldoc_ToMan.pm.ed && \
ed - ${PROJECT}/doio.c < fix/doio.c.ed && \
ed - ${PROJECT}/ext/DynaLoader/dl_dlopen.xs < fix/dl_dlopen.xs.ed && \
ed - ${PROJECT}/handy.h < fix/handy.h.ed && \
ed - ${PROJECT}/hints/darwin.sh < fix/darwin.sh.ed && \
ed - ${PROJECT}/patchlevel.h < fix/patchlevel.h.ed && \
patch -p0 ${PROJECT}/perl.c fix/perl.c.patch && \
patch -p0 ${PROJECT}/perl.c fix/deprecate.diff && \
patch -p0 ${PROJECT}/perlio.c fix/perlio.c.patch && \
ed - ${PROJECT}/pp_sys.c < fix/pp_sys.c.ed && \
patch -p0 -F0 ${PROJECT}/config_h.SH fix/CORE-config.h.diff && \
(cd ${PROJECT} ; patch -p1 -F0 < ${SRCROOT}/fix/perl_inc.diff) && \
sed -e 's/@VERSION@/'"${VERSION}"'/g' \
	-e 's/@VERSION_DEFAULT@/'"${ENV_PERL_BASE_VERSION}"'/g' \
	-e 's/@VERSION_ALT@/'"${ENV_VERSION_ALT}"'/g' \
	fix/README.macosx.ed | ed - ${PROJECT}/README.macosx && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-extutils-makemaker-tbd-support.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-extutils-makemaker-bootstrap-support.patch) && \
(cd ${PROJECT} ; sed -e 's#@SDKROOT@#'"${SDKROOT}"'#g' ${SRCROOT}/fix/perl-compress-raw-bzip2-use-sdk.patch | patch -p1) && \
(cd ${PROJECT} ; sed -e 's#@SDKROOT@#'"${SDKROOT}"'#g' ${SRCROOT}/fix/perl-compress-raw-zlib-use-sdk.patch | patch -p1) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-regexec-fix-underflow.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-rootless-check-fd.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-rootless-v2.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/ff1f9f59360afeebd6f75ca1502f5c3ebf077da3.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/0001-Apply-upstream-patch-73bc3211d5e683f5027b335f232795c0fabde31b.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/0002-Apply-upstream-c58b55d0c22c86ec015e694450585b0c23c4750c.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/87f42aa0e0096e9a346c9672aa3a0bd3bef8c1dd.patch) && \
(cd ${PROJECT} ; patch -p1 < ${SRCROOT}/fix/perl-CVE-2025-40909.patch)

# GNU patch leaves .orig backups behind when it has to use an offset or fuzz (it
# does on perlio.c here); the 5.18/5.28 trees do not carry those, so drop them.
find "${PROJECT}" -name '*.orig' -delete
find "${PROJECT}" -name '*.rej' -delete

# The remaining fix files -- cflags.ed, config.h.ed, Makefile.ed, perlmain.c.ed and
# Config_heavy.pl.ex -- are not applied here: GNUmakefile's patchconfig rule runs
# them against the files Configure and make generate (config.h, Makefile, cflags,
# miniperlmain.c, lib/Config_heavy.pl), which only exist after a build.
