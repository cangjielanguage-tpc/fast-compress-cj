<div align="center">
<h1>fast-compress-cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v1.0.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.58.3-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-91.2%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/project-open-brightgreen" style="display: inline-block;" />
</p>

## 介绍

fast-compress-cj 是谷歌开发的快速 C++ 压缩/解压程序 [snappy](https://github.com/google/snappy) 的 Cangjie 移植版本。

### 特性

- 🚀 支持snappyy算法压缩解压
- 🚀 支持流式压缩解压
- 🚀 支持帧流式压缩解压

```shell
.
├── doc
├── src
└── test
│   ├── DOC
│   ├── HLT
│   └── LLT
├── CHANGELOG.md
├── LICENSE.txt
├── cjpm.toml
├── README.md
└── README.OpenSource
```

- `doc`  文档目录，用于存API接口文档
- `src`  是库源码目录
- `test` 存放 HLT 测试用例、LLT 自测用例、和文档示例用例

### 接口说明

主要类和函数接口说明详见 [API](./doc/feature_api.md)


## 使用说明

### 编译（win/linux）

需要在fast-compress-cj仓根目录下手动创建lib文件夹，步骤1,2的git clone操作和步骤3需要在fast-compress-cj仓根目录进行。

**linux 编译**

1. 编译snappy依赖：
```shell
git clone https://github.com/google/snappy.git
cd snappy
git checkout 1.1.10
git submodule update --init --recursive
mkdir build
cd build
cmake -DBUILD_SHARED_LIBS=ON ..
make
cp ./libsnappy.so ../../lib/libsnappy.so
cp ./libsnappy.so.1 ../../lib/libsnappy.so.1
cp ./libsnappy.so.1.1.10 ../../lib/libsnappy.so.1.1.10
cp ../snappy.h ../../lib/snappy.h
cp ./snappy-stubs-public.h ../../lib/snappy-stubs-public.h
```

2. 编译shuffle依赖：
```shell
git clone https://github.com/kiyo-masui/bitshuffle.git
cd bitshuffle
git checkout 0.3.4
cd src
gcc -fPIC -shared -o libbitshuffle.so bitshuffle_core.c bitshuffle.c iochain.c -I../lz4 -O3 -lm
cp ./libbitshuffle.so  ../../lib/libbitshuffle.so
cp bitshuffle.h ../../lib/bitshuffle.h
cp bitshuffle_core.h ../../lib/bitshuffle_core.h
cd ../lz4
gcc -fPIC -shared -o liblz4.so lz4.c -O3 -lm
cp ./liblz4.so ../../lib/liblz4.so
```

3. 编译本地代码依赖：
```shell
g++ -shared -o ./libnative.so ./include/native.cc -L./lib -lsnappy -lbitshuffle -l lz4 -I./lib -fPIC
mv ./libnative.so ./lib/libnative.so
```

4. 编译snappy4cj
```shell
cjpm build
```

**windows 编译**

下载msys2和mingw64

msys2：https://github.com/msys2/msys2-installer/releases/download/2023-03-18/msys2-x86_64-20230318.exe

mingw64：https://github.com/niXman/mingw-builds-binaries/releases/download/8.5.0-rt_v10-rev0/x86_64-8.5.0-release-posix-seh-rt_v10-rev0.7z

按默认路径安装msys2后，将mingw64解压到msys2的根目录

下载cmake：https://github.com/Kitware/CMake/releases/download/v3.26.3/cmake-3.26.3-windows-x86_64.zip

将cmake解压到D盘

打开C:\msys64目录下的mingw64.exe，仓库路径以D:\fast-compress-cj 为例

1. 编译snappy依赖：
```shell
cd /d/fast-compress-cj
git clone https://github.com/google/snappy.git
cd snappy
git checkout 1.1.10
git submodule update --init --recursive
mkdir build
cd build
"D:\cmake-3.26.3-windows-x86_64\bin\cmake" -DBUILD_SHARED_LIBS=ON -DCMAKE_BUILD_TYPE=Release -G "MinGW Makefiles" ..
执行make
"C:\msys64\mingw64\bin\mingw32-make.exe"
cp ./libsnappy.dll ../../lib/libsnappy.dll
cp ../snappy.h ../../lib/snappy.h
cp ./snappy-stubs-public.h ../../lib/snappy-stubs-public.h
```

2. 编译shuffle依赖：
```shell
cd /d/fast-compress-cj
git clone https://github.com/kiyo-masui/bitshuffle.git
cd bitshuffle
git checkout 0.3.4
cd lz4
gcc  -shared -o liblz4.dll lz4.c -O3 -lm
cd ../src
gcc -shared -o libbitshuffle.dll bitshuffle_core.c bitshuffle.c iochain.c -I../lz4 -L../lz4 -llz4 -O3 -lm
cp ./libbitshuffle.dll  ../../lib/libbitshuffle.dll
cp bitshuffle.h ../../lib/bitshuffle.h
cp bitshuffle_core.h ../../lib/bitshuffle_core.h
cd ../lz4
cp ./liblz4.dll ../../lib/liblz4.dll
```

3. 编译本地代码依赖：
```shell
cd /d/fast-compress-cj
g++ -shared -o ./lib/libnative.dll ./include/native.cc -L./lib -lsnappy -lbitshuffle -llz4 -I./lib -O3
```

4. 编译snappy4cj
```shell
cmd打开D:\fast-compress-cj
cjpm build
```

### 功能示例
#### snappy压缩解压

示例代码如下：

```cangjie
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example01 {
    @TestCase
    public func Example01Test(): Unit {
        let m = "snappy test"
        let input: Array<UInt8> = m.toArray()
        let output = Snappy.rawCompress(input, UIntNative(input.size))
        let uncompressed = Snappy.uncompress(output)
        let m2 = String.fromUtf8(uncompressed)
        @Assert(m, m2)
    }
}
```

执行结果如下：

```shell
[ PASSED ] CASE: Example01Test
```

#### 流式压缩解压

示例代码如下：

```cangjie
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example02 {
    public static func readFully(input: InputStream): Array<UInt8> {
        try {
            let out = ByteBuffer()
            let buf = Array<UInt8>(4096) {_ => 0}
            var readBytes = 0
            while ((match (0) {
                    case _ =>
                        readBytes = (input.read(buf))
                        readBytes
                }) > 0) {
                out.write(buf[0..readBytes])
            }
            return out.bytes()
        } finally {
        }
    }

    @TestCase
    public func Example02Test(): Unit {
        let compressedBuf = ByteBuffer()
        let snappyOut = SnappyOutputStream(compressedBuf)
        let m = "snappy test STREAM"
        let orig = m.toArray()
        snappyOut.write(orig)
        snappyOut.close()
        let compressed: Array<UInt8> = compressedBuf.bytes()
        let input = SnappyInputStream(ByteBuffer(compressed))
        let uncompressed = readFully(input)
        @Assert(orig.size, uncompressed.size)
        @Assert(orig, uncompressed)
    }
}
```

执行结果如下：

```shell
[ PASSED ] CASE: Example02Test
```

#### 帧流式压缩解压

示例代码如下：

```cangjie
import std.unittest.*
import std.unittest.testmacro.*
import std.io.*
import snappy4cj.*

@Test
public class Example03 {
    @TestCase
    public func Example03Test(): Unit {
        var original = "TESTDATAaaaaaaaaaaaabbbbbbbaaaaaa".toArray();
        var compressed = compress(original);
        var uncompressed = uncompress(compressed);
        @Assert(uncompressed, original)
    }

    protected func compress(original: Array<Byte>): Array<Byte> {
        var out = ByteBuffer();
        var snappyOut = SnappyFramedOutputStream(out);
        snappyOut.write(original);
        snappyOut.close();
        return out.bytes();
    }

    protected func uncompress(compressed: Array<Byte>): Array<Byte> {
        return toByteArray(SnappyFramedInputStream(ByteBuffer(compressed), true)
        );
    }

    private static func toByteArray(createInputStream: InputStream): Array<Byte> {
        let baos = ByteBuffer(64 * 1024);

        let buffer = Array<UInt8>(8 * 1024) {_ => 0}
        var read = 0
        while (true) {
            read = (createInputStream.read(buffer))
            if (read < 0) {
                break
            }
            baos.write(buffer[0..read])
            if (read < 8 * 1024) {
                break
            }
        }
        return baos.bytes();
    }
}
```

执行结果如下：

```shell
[ PASSED ] CASE: Example03Test
```

## 约束与限制

在下述版本验证通过：

    Cangjie Version: 0.58.3
    snappy 1.1.10
    bitshuffle 0.3.4

## 开源协议

本项目基于 [Apache License 2.0](./LICENSE) ，请自由的享受和参与开源。

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。
