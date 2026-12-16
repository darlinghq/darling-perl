# Apple's perl-175 only ships 5.34 (DEFAULT = 5.34, KNOWNVERSIONS = 5.34); this
# repository adds 5.34 to the existing 5.18/5.28 set instead of replacing them,
# so 5.18 stays the default version the /usr/bin/perl stubs point at.
DEFAULT = 5.18
KNOWNVERSIONS = 5.18 5.28 5.34
BOOTSTRAPPERL =
EXTRAVERSIONERFLAGS = -DFORCE_TWO_NUMBER_VERSIONS

MY_ARCHS := $(or $(RC_ARCHS),$(MY_HOST))
ARCHFLAGS := $(foreach A,$(MY_ARCHS),-arch $(A))
EXTRAMERGE = mergeplist mergeman
MERGEDEFAULT = usr/local/OpenSourceLicenses
