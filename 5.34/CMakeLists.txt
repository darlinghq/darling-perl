project(perl-5.34)

include_directories(
	${CMAKE_CURRENT_SOURCE_DIR}/perl
)

#
# libperl
#

set(DYLIB_INSTALL_NAME "/System/Library/Perl/5.34/darwin-thread-multi-2level/CORE/libperl.dylib")
set(DYLIB_CURRENT_VERSION "5.34.1")
set(DYLIB_COMPAT_VERSION "5.34.0")

add_darling_library(libperl5.34
	perl/av.c
	perl/caretx.c
	perl/deb.c
	perl/doio.c
	perl/doop.c
	perl/dquote.c
	perl/dump.c
	perl/globals.c
	perl/gv.c
	perl/hv.c
	perl/keywords.c
	perl/locale.c
	perl/mathoms.c
	perl/mg.c
	perl/mro_core.c
	perl/numeric.c
	perl/op.c
	perl/pad.c
	perl/perl.c
	perl/perlio.c
	perl/perly.c
	perl/pp.c
	perl/pp_ctl.c
	perl/pp_hot.c
	perl/pp_pack.c
	perl/pp_sort.c
	perl/pp_sys.c
	perl/reentr.c
	perl/regcomp.c
	perl/regexec.c
	perl/run.c
	perl/scope.c
	perl/sv.c
	perl/taint.c
	perl/time64.c
	perl/toke.c
	perl/universal.c
	perl/utf8.c
	perl/util.c

	perl/ext/DynaLoader/DynaLoader.c
)

set_source_files_properties(perl/ext/DynaLoader/DynaLoader.c PROPERTIES
	COMPILE_DEFINITIONS "VERSION=\"1.50\";XS_VERSION=\"1.50\";LIBC="
)

target_compile_definitions(libperl5.34 PRIVATE
	PERL_CORE
)
target_link_libraries(libperl5.34
	system
)

set_target_properties(libperl5.34 PROPERTIES
	OUTPUT_NAME "perl"
)

install(TARGETS libperl5.34 DESTINATION libexec/darling/System/Library/Perl/5.34/darwin-thread-multi-2level/CORE)

#
# perl executable
#

add_darling_executable(perl5.34
	perl/perlmain.c
)
make_fat(perl5.34)

target_compile_definitions(perl5.34 PRIVATE
	PERL_CORE
)
target_link_libraries(perl5.34
	libperl5.34
)

install(TARGETS perl5.34 DESTINATION libexec/darling/usr/bin)

#
# bundle helper function
#

function(add_bundle install_path version)
	foreach(f IN LISTS ARGN)
		set(sources ${sources} ${f})
	endforeach()

	string(REPLACE "/" "_" name "${install_path}")
	set(name "perl5.34_${name}")

	get_filename_component(bundle_name "${install_path}" NAME)
	get_filename_component(dir_name "${install_path}" DIRECTORY)

	add_darling_bundle("${name}" ${CMAKE_CURRENT_BINARY_DIR}/libperl.dylib ${sources})

	set_target_properties("${name}" PROPERTIES
		PREFIX ""
		OUTPUT_NAME "${bundle_name}"
		SUFFIX ".bundle"
	)

	target_link_options("${name}" PRIVATE
		-Wl,-flat_namespace
	)

	add_dependencies("${name}" libperl5.34)

	target_compile_definitions("${name}" PRIVATE
		VERSION="${version}"
		XS_VERSION="${version}"
	)

	install(TARGETS "${name}" DESTINATION "libexec/darling/System/Library/Perl/5.34/darwin-thread-multi-2level/auto/${dir_name}")
endfunction()

#
# actual bundle definitions
#

add_bundle(attributes/attributes 0.33
	perl/ext/attributes/attributes.c
)

add_bundle(B/B 1.82
	perl/ext/B/B.c
)

add_bundle(Compress/Raw/Bzip2/Bzip2 2.101
	perl/cpan/Compress-Raw-Bzip2/Bzip2.c
)
target_compile_definitions(perl5.34_Compress_Raw_Bzip2_Bzip2 PRIVATE
	BZ_NO_STDIO
)
target_link_libraries(perl5.34_Compress_Raw_Bzip2_Bzip2
	bz2
)

add_bundle(Compress/Raw/Zlib/Zlib 2.101
	perl/cpan/Compress-Raw-Zlib/Zlib.c
)
target_compile_definitions(perl5.34_Compress_Raw_Zlib_Zlib PRIVATE
	NO_VIZ
	Z_SOLO
	GZIP_OS_CODE=3
)
target_link_libraries(perl5.34_Compress_Raw_Zlib_Zlib
	z
)

add_bundle(Cwd/Cwd 3.80
	perl/dist/PathTools/Cwd.c
)
target_compile_definitions(perl5.34_Cwd_Cwd PRIVATE
	DOUBLE_SLASHES_SPECIAL=0
	NO_PPPORT_H
)

add_bundle(Data/Dumper/Dumper 2.179
	perl/dist/Data-Dumper/Dumper.c
)

add_bundle(DB_File/DB_File 1.855
	perl/cpan/DB_File/DB_File.c
	perl/cpan/DB_File/version.c
)
target_compile_definitions(perl5.34_DB_File_DB_File PRIVATE
	_NOT_CORE
	mDB_Prefix_t=size_t
	mDB_Hash_t=u_int32_t
)

add_bundle(Devel/Peek/Peek 1.30
	perl/ext/Devel-Peek/Peek.c
)

add_bundle(Devel/PPPort/PPPort 3.62
	perl/dist/Devel-PPPort/RealPPPort.c
	perl/dist/Devel-PPPort/module2.c
	perl/dist/Devel-PPPort/module3.c
)

add_bundle(Digest/MD5/MD5 2.58
	perl/cpan/Digest-MD5/MD5.c
)
target_compile_definitions(perl5.34_Digest_MD5_MD5 PRIVATE
	U32_ALIGNMENT_REQUIRED
)

add_bundle(Digest/SHA/SHA 6.02
	perl/cpan/Digest-SHA/SHA.c
)

add_bundle(Encode/Byte/Byte 2.04
	perl/cpan/Encode/Byte/Byte.c
	perl/cpan/Encode/Byte/byte_t.c
)

add_bundle(Encode/Encode 3.08_01
	perl/cpan/Encode/Encode.c
	perl/cpan/Encode/def_t.c
	perl/cpan/Encode/encengine.c
)

add_bundle(Encode/CN/CN 2.03
	perl/cpan/Encode/CN/CN.c
	perl/cpan/Encode/CN/cp_00_t.c
	perl/cpan/Encode/CN/eu_01_t.c
	perl/cpan/Encode/CN/gb_02_t.c
	perl/cpan/Encode/CN/gb_03_t.c
	perl/cpan/Encode/CN/ir_04_t.c
	perl/cpan/Encode/CN/ma_05_t.c
)

add_bundle(Encode/EBCDIC/EBCDIC 2.02
	perl/cpan/Encode/EBCDIC/EBCDIC.c
	perl/cpan/Encode/EBCDIC/ebcdic_t.c
)

add_bundle(Encode/JP/JP 2.04
	perl/cpan/Encode/JP/JP.c
	perl/cpan/Encode/JP/cp_00_t.c
	perl/cpan/Encode/JP/eu_01_t.c
	perl/cpan/Encode/JP/ji_02_t.c
	perl/cpan/Encode/JP/ji_03_t.c
	perl/cpan/Encode/JP/ji_04_t.c
	perl/cpan/Encode/JP/ma_05_t.c
	perl/cpan/Encode/JP/sh_06_t.c
)

add_bundle(Encode/KR/KR 2.03
	perl/cpan/Encode/KR/KR.c
	perl/cpan/Encode/KR/cp_00_t.c
	perl/cpan/Encode/KR/eu_01_t.c
	perl/cpan/Encode/KR/jo_02_t.c
	perl/cpan/Encode/KR/ks_03_t.c
	perl/cpan/Encode/KR/ma_04_t.c
)

add_bundle(Encode/Symbol/Symbol 2.02
	perl/cpan/Encode/Symbol/Symbol.c
	perl/cpan/Encode/Symbol/symbol_t.c
)

add_bundle(Encode/TW/TW 2.03
	perl/cpan/Encode/TW/TW.c
	perl/cpan/Encode/TW/bi_00_t.c
	perl/cpan/Encode/TW/bi_01_t.c
	perl/cpan/Encode/TW/cp_02_t.c
	perl/cpan/Encode/TW/ma_03_t.c
)

add_bundle(Encode/Unicode/Unicode 2.18
	perl/cpan/Encode/Unicode/Unicode.c
)

set(ENCODE_MODULES
	Encode/Encode
	Encode/Byte/Byte
	Encode/CN/CN
	Encode/EBCDIC/EBCDIC
	Encode/JP/JP
	Encode/KR/KR
	Encode/Symbol/Symbol
	Encode/TW/TW
	Encode/Unicode/Unicode
)
foreach(MOD IN LISTS ENCODE_MODULES)
	string(REPLACE "/" "_" name "${MOD}")
	set(name "perl5.34_${name}")

	target_include_directories("${name}" PRIVATE
		perl/cpan/Encode/Encode
	)
endforeach()

add_bundle(Fcntl/Fcntl 1.14
	perl/ext/Fcntl/Fcntl.c
)

add_bundle(File/DosGlob/DosGlob 1.12
	perl/ext/File-DosGlob/DosGlob.c
)

add_bundle(File/Glob/Glob 1.33
	perl/ext/File-Glob/bsd_glob.c
	perl/ext/File-Glob/Glob.c
)

add_bundle(Filter/Util/Call/Call 1.60
	perl/cpan/Filter-Util-Call/Call.c
)

add_bundle(Hash/Util/FieldHash/FieldHash 1.21
	perl/ext/Hash-Util-FieldHash/FieldHash.c
)

add_bundle(Hash/Util/Util 0.25
	perl/ext/Hash-Util/Util.c
)
target_compile_definitions(perl5.34_Hash_Util_Util PRIVATE
	PERL_EXT
)

add_bundle(I18N/Langinfo/Langinfo 0.19
	perl/ext/I18N-Langinfo/Langinfo.c
)

add_bundle(IO/IO 1.46
	perl/dist/IO/IO.c
	perl/dist/IO/poll.c
)

add_bundle(IPC/SysV/SysV 2.09
	perl/cpan/IPC-SysV/SysV.c
)

add_bundle(List/Util/Util 1.55
	perl/cpan/Scalar-List-Utils/ListUtil.c
)
target_compile_definitions(perl5.34_List_Util_Util PRIVATE
	PERL_EXT
)
# we already have a target that generates Util.bundle, so put this one somewhere else
# ninja is the only one that warns us about this, but it probably causes silent issues in other build systems as well
set_target_properties(perl5.34_List_Util_Util PROPERTIES
	LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/src/external/perl/5.34/List"
)

add_bundle(Math/BigInt/FastCalc/FastCalc 0.5009
	perl/cpan/Math-BigInt-FastCalc/FastCalc.c
)

add_bundle(MIME/Base64/Base64 3.16
	perl/cpan/MIME-Base64/Base64.c
)

add_bundle(mro/mro 1.25_001
	perl/ext/mro/mro.c
)

add_bundle(NDBM_File/NDBM_File 1.15
	perl/ext/NDBM_File/NDBM_File.c
)

add_bundle(Opcode/Opcode 1.50
	perl/ext/Opcode/Opcode.c
)

add_bundle(PerlIO/encoding/encoding 0.30
	perl/ext/PerlIO-encoding/encoding.c
)

add_bundle(PerlIO/mmap/mmap 0.017
	perl/ext/PerlIO-mmap/mmap.c
)

add_bundle(PerlIO/scalar/scalar 0.31
	perl/ext/PerlIO-scalar/scalar.c
)

add_bundle(PerlIO/via/via 0.18
	perl/ext/PerlIO-via/via.c
)

add_bundle(POSIX/POSIX 1.97
	perl/ext/POSIX/POSIX.c
)

add_bundle(re/re 0.41
	perl/ext/re/re.c
	perl/ext/re/re_exec.c
	perl/ext/re/re_comp.c
)
target_compile_definitions(perl5.34_re_re PRIVATE
	PERL_EXT_RE_BUILD
	PERL_EXT_RE_DEBUG
	PERL_EXT
)

add_bundle(SDBM_File/SDBM_File 1.15
	perl/ext/SDBM_File/SDBM_File.c
	perl/ext/SDBM_File/hash.c
	perl/ext/SDBM_File/pair.c
	perl/ext/SDBM_File/sdbm.c
)
target_compile_definitions(perl5.34_SDBM_File_SDBM_File PRIVATE
	SDBM
	DUFF
)

add_bundle(Socket/Socket 2.031
	perl/cpan/Socket/Socket.c
)

add_bundle(Storable/Storable 3.23
	perl/dist/Storable/Storable.c
)

add_bundle(Sys/Hostname/Hostname 1.23
	perl/ext/Sys-Hostname/Hostname.c
)

add_bundle(Sys/Syslog/Syslog 0.36
	perl/cpan/Sys-Syslog/Syslog.c
)

add_bundle(threads/threads 2.26
	perl/dist/threads/threads.c
)

add_bundle(threads/shared/shared 1.62
	perl/dist/threads-shared/shared.c
)

add_bundle(Time/HiRes/HiRes 1.9767
	perl/dist/Time-HiRes/HiRes.c
)
target_compile_definitions(perl5.34_Time_HiRes_HiRes PRIVATE
	TIME_HIRES_NANOSLEEP
	TIME_HIRES_CLOCKID_T
	TIME_HIRES_CLOCK_GETTIME
	TIME_HIRES_CLOCK_GETRES
	TIME_HIRES_CLOCK_NANOSLEEP
	TIME_HIRES_CLOCK_NANOSLEEP_EMULATION
	TIME_HIRES_CLOCK
	HAS_FUTIMENS
	HAS_UTIMENSAT
	TIME_HIRES_UTIME
	TIME_HIRES_STAT_ST_XTIMESPEC
	TIME_HIRES_STAT=1
	ATLEASTFIVEOHOHFIVE
)

add_bundle(Time/Piece/Piece 1.3401
	perl/cpan/Time-Piece/Piece.c
)

add_bundle(Unicode/Collate/Collate 1.29
	perl/cpan/Unicode-Collate/Collate.c
)

add_bundle(Unicode/Normalize/Normalize 1.28
	perl/dist/Unicode-Normalize/Normalize.c
)
