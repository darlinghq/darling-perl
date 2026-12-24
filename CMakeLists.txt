project(perl)

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -std=c89 -fwrapv -fPIC -fno-common -fno-strict-aliasing -pipe -fstack-protector")

add_compile_options(
	-w
)

add_definitions(
	-ansi
	-nostdinc
)

add_compile_definitions(
	PERL_DARWIN
	DTRACE_PROBES_DISABLED # Darling doesn't do DTrace (yet?)
)

include(darling_bundle)
include(versioner)

# 5.34 is Apple's current release (perl-175); 5.18 and 5.28 are the trees Apple
# has since deleted but which this repository keeps, so 5.34 is added alongside
# them instead of replacing them.
#
# The vendored 5.34/perl tree comes from 5.34/extract.sh (Apple's tarball plus
# the fix/ series), which is only half of what the 5.18/5.28 trees contain: they
# are the output of a Darling build (see the "Darling build of perl-131" commit)
# and additionally carry config.h/config.sh/Makefile/cflags/perlmain.c, the
# ExtUtils::ParseXS and ExtUtils::Constant generated .c/.inc files next to each
# .xs, lib/Config*.pm, lib/{Errno,Fcntl,POSIX,Socket}.pm and DSTROOT/.
#
# TODO(5.34): once that build has been run for 5.34 and its output committed,
# drop the condition below and keep the three lines inside it.
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/5.34/perl/config.h")
	versioner(perl "5.18;5.28;5.34" "5.18")

	add_subdirectory(5.34)
else()
	message(STATUS "perl 5.34: vendored tree not built yet, building 5.18/5.28 only (see 5.34/extract.sh)")
	versioner(perl "5.18;5.28" "5.18")
endif()
# we need to install a copy of `perl` for `a2p` (that's what Apple's Makefile does),
# but i'm not sure how at the moment
#
# ¯\_(ツ)_/¯ we weren't doing up 'til now, so it can stay that way for a bit longer

add_subdirectory(5.18)
add_subdirectory(5.28)
# add_subdirectory(5.34)  -- see the TODO above, it is added conditionally

# Windows cannot check out file names with a colon, so DSTROOT has %3A in its place.
install(DIRECTORY "DSTROOT/" DESTINATION libexec/darling PATTERN "*%3A*" EXCLUDE)
file(GLOB_RECURSE COLON_FILES CONFIGURE_DEPENDS RELATIVE "${CMAKE_CURRENT_SOURCE_DIR}/DSTROOT" "DSTROOT/*%3A*")
foreach(COLON_FILE IN LISTS COLON_FILES)
	get_filename_component(DIR "${COLON_FILE}" DIRECTORY)
	get_filename_component(NAME "${COLON_FILE}" NAME)
	string(REPLACE "%3A" ":" NAME "${NAME}")
	install(FILES "DSTROOT/${COLON_FILE}" DESTINATION "libexec/darling/${DIR}" RENAME "${NAME}")
endforeach()

set(DUMMIES
	c2ph
	config_data
	corelist
	cpan
	cpan2dist
	cpanp
	cpanp-run-perl
	enc2xs
	encguess
	find2perl
	h2ph
	h2xs
	instmodsh
	json_pp
	libnetcfg
	perlbug
	perldoc
	perlivp
	perlthanks
	piconv
	pl2pm
	pod2html
	pod2latex
	pod2man
	pod2text
	pod2usage
	podchecker
	podselect
	prove
	psed
	pstruct
	ptar
	ptardiff
	ptargrep
	s2p
	shasum
	splain
	xsubpp
	zipdetails
)

foreach(DUMMY IN LISTS DUMMIES)
	install(PROGRAMS fix/dummy.pl DESTINATION libexec/darling/usr/bin RENAME "${DUMMY}")
endforeach()
