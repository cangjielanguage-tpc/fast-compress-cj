#! /bin/bash
lib_path=$(cd `dirname $0`; pwd)


# create lib folder
if [ ! -d "${lib_path}/lib/" ];then
    mkdir ${lib_path}/lib
fi

# ---------------------------------------------------------------------------
# prebuilt windows dependencies (stable across builds)
# built from pinned sources: snappy 1.1.10 / bitshuffle 0.3.4 (incl. lz4)
#   libsnappy.dll snappy.h snappy-stubs-public.h
#   libbitshuffle.dll bitshuffle.h bitshuffle_core.h
#   liblz4.dll
# If they already exist in lib/ (e.g. provided by CI from the ci_lib repo,
# or by a previous build), building snappy/bitshuffle from source is skipped.
#   FORCE_REBUILD=1  always build snappy/bitshuffle from source
# ---------------------------------------------------------------------------
DEP_FILES="libsnappy.dll snappy.h snappy-stubs-public.h libbitshuffle.dll bitshuffle.h bitshuffle_core.h liblz4.dll"

have_all_deps() {
    for f in ${DEP_FILES}; do
        [ -f "${lib_path}/lib/${f}" ] || return 1
    done
    return 0
}

if [ -z "${FORCE_REBUILD}" ] && have_all_deps; then
    echo "use prebuilt snappy/bitshuffle dependencies in lib/"
else
    # compile snappy dependencies
    if [ -d "${lib_path}/snappy/" ]; then
        mkdir -p ${lib_path}/snappy/build
    else
        echo "Please download snappy first"
        exit 1
    fi

    cd ${lib_path}/snappy/build
    "D:\cmake-3.26.3-windows-x86_64\bin\cmake" -DBUILD_SHARED_LIBS=ON -DCMAKE_BUILD_TYPE=Release -G "MinGW Makefiles" ..
    "C:\msys64\mingw64\bin\mingw32-make.exe"
    cp ./libsnappy.dll ../../lib/libsnappy.dll
    cp ../snappy.h ../../lib/snappy.h
    cp ./snappy-stubs-public.h ../../lib/snappy-stubs-public.h

    # compile bitshuffle dependencies
    if [ -d "${lib_path}/bitshuffle/" ]; then
        cd ${lib_path}/bitshuffle/lz4
        gcc  -shared -o liblz4.dll lz4.c -O3 -lm
        cd ${lib_path}/bitshuffle/src
        gcc -shared -o libbitshuffle.dll bitshuffle_core.c bitshuffle.c iochain.c -I../lz4 -L../lz4 -llz4 -O3 -lm
        cp ./libbitshuffle.dll  ../../lib/libbitshuffle.dll
        cp bitshuffle.h ../../lib/bitshuffle.h
        cp bitshuffle_core.h ../../lib/bitshuffle_core.h
        cd ${lib_path}/bitshuffle/lz4
        cp ./liblz4.dll ../../lib/liblz4.dll
    else
        echo "Please download bitshuffle first"
        exit 1
    fi
fi

# mingw runtime dlls required by the built dlls at runtime (copy once if missing)
for f in libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll; do
    if [ ! -f "${lib_path}/lib/${f}" ] && [ -f "/mingw64/bin/${f}" ]; then
        cp "/mingw64/bin/${f}" "${lib_path}/lib/${f}"
    fi
done

cd ${lib_path}/
g++ -shared -o ./lib/libnative.dll ./include/native.cc -L./lib -lsnappy -lbitshuffle -llz4 -I./lib -O3

# snappy4cj
echo start build snappy4cj
cjpm build -V
echo end build snappy4cj
