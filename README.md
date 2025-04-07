<div align="center">
<h1>fast-compress-cj</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v1.0.1-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/build-pass-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.59.6-brightgreen" style="display: inline-block;" />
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

下载snappy，shuffle的git clone操作需要在fast-compress-cj仓根目录进行。

**linux 编译**

1. 下载snappy依赖：
```shell
git clone https://github.com/google/snappy.git
cd snappy
git checkout 1.1.10
git submodule update --init --recursive
```

2. 下载shuffle依赖：
```shell
git clone https://github.com/kiyo-masui/bitshuffle.git
cd bitshuffle
git checkout 0.3.4
```

3. 执行linux编译：
```shell
./build_linux.sh
```

**windows 编译**

下载msys2和mingw64

msys2：https://github.com/msys2/msys2-installer/releases/download/2023-03-18/msys2-x86_64-20230318.exe

mingw64：https://github.com/niXman/mingw-builds-binaries/releases/download/8.5.0-rt_v10-rev0/x86_64-8.5.0-release-posix-seh-rt_v10-rev0.7z

按默认路径安装msys2后，将mingw64解压到msys2的根目录

下载cmake：https://github.com/Kitware/CMake/releases/download/v3.26.3/cmake-3.26.3-windows-x86_64.zip

将cmake解压到D盘

1. 下载snappy依赖：
```shell
git clone https://github.com/google/snappy.git
cd snappy
git checkout 1.1.10
git submodule update --init --recursive
```

2. 下载shuffle依赖：
```shell
git clone https://github.com/kiyo-masui/bitshuffle.git
cd bitshuffle
git checkout 0.3.4
```

3. 执行windows编译：
```shell
build_win.bat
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

    Cangjie Version: 0.59.6
    snappy 1.1.10
    bitshuffle 0.3.4

## 开源协议

本项目基于 [Apache License 2.0](./LICENSE) ，请自由的享受和参与开源。

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。
