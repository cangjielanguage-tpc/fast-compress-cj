# fast-compress-cj 库

### 介绍

fast-compress-cj 是谷歌开发的快速 C++ 压缩/解压程序 [snappy](https://github.com/google/snappy) 的 Cangjie 移植版本。

### 1 snappy算法压缩解压

需求来源：三方库
用户：仓颉开发者
场景：snappy算法压缩解压
目标：使用snappy算法进行数据的压缩解压
验收标准：正确实现snappy算法进行数据的压缩解压

##### 1.1 主要接口

```cangjie
public open class Snappy {
    /*
     * 获取 snappy 本地库版本
     * 返回值 String - 当前版本，当前版本为"1.1.10"
     */
    public static func getNativeLibraryVersion(): String
    
    /*
     * 数组拷贝，等同于标准库 src.copyTo(dest, offset, dest_offset, byteLength)
     * 参数 src - 源数组
     * 参数 offset - 从源数组的 offset 下标开始拷贝，取值范围为 [0, src.size)。
     * 参数 byteLength - 拷贝数组的长度
     * 参数 dest - 目标数组
     * 参数 dest_offset - 从目标数组的 dest_offset 下标开始写入，取值范围为 [0, dest.size)。
     */
    public static func arrayCopy(src: Array<UInt8>, offset: Int64, byteLength: Int64, dest: Array<UInt8>,dest_offset: Int64): Unit
    
    /*
     * 数据压缩
     * 参数 src - 源数据数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<UInt8>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 uncompressed - 源数据数组
     * 参数 compressed - 压缩后的数据
     * 返回值 Int64 - 压缩后的数据大小
     */
    public static func compress(uncompressed: Array<UInt8>, compressed: Array<UInt8>): Int64
    
    /*
     * 数据压缩
     * 参数 input - 源数据数组
     * 参数 inputOffset - 从源数组的 inputOffset 下标开始压缩
     * 参数 inputLength - 要压缩的长度
     * 参数 output - 压缩后的数据数组
     * 参数 outputOffset - 从压缩后的数据数组的 outputOffset 下标开始写入
     * 返回值 Int64 - 压缩后的数据大小
     */
    public static func compress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,output: Array<UInt8>, outputOffset: UIntNative): Int64
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Rune 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Rune>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Float64 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Float64>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Float32 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Float32>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Int32 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Int32>): Array<UInt8>
    
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Int64 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Int64>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据 Int16 数组
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(input: Array<Int16>): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据字符串
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(s: String): Array<UInt8>
     
    /*
     * 数据压缩
     * 参数 src - 源数据字符串
     * 参数 encoding - 源数据字符Charset编码
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(s: String, encoding: String): Array<UInt8>
    
    /*
     * 数据压缩
     * 参数 src - 源数据字符串
     * 参数 encoding - 源数据字符Charset编码
     * 返回值 Array<UInt8> - 压缩后的数据
     */
    public static func compress(s: String, encoding: Charset): Array<UInt8>
     
     
    /*
     * 判断数组是否是合法的压缩数据
     * 参数 input - 被压缩过的数据数组
     * 返回值 Bool - 是否合法
     */
    public static func isValidCompressedBuffer(input: Array<UInt8>): Bool
     
    /*
     * 判断数组是否是合法的压缩数据
     * 参数 inputAddr - 被压缩过的数据数组
     * 参数 offset - 从数组的 offset 下标开始判断
     * 参数 length - 要判断数据的长度
     * 返回值 Bool - 是否合法
     */
    public static func isValidCompressedBuffer(inputAddr: Array<UInt8>, offset: UIntNative, length: UIntNative): Bool
     
    /*
     * 判断数组压缩数据后的最大长度
     * 参数 byteSize - 字节长度
     * 返回值 Int64 - 最大可能长度
     */
    public static func maxCompressedLength(byteSize: UIntNative): Int64
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Byte>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Rune 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Rune>, byteSize: UIntNative): Array<UInt8>
    
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Float64 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Float64>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Float32 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Float32>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Int64 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Int64>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Int32 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Int32>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 data - 源数据 Int16 数组
     * 参数 byteSize - 要压缩的长度
     * 返回值 Array<UInt8> - 压缩后的数组
     */
    public static func rawCompress(data: Array<Int16>, byteSize: UIntNative): Array<UInt8>
     
    /*
     * 原始压缩函数
     * 参数 input - 源数据数组
     * 参数 inputOffset - 从源数组的 inputOffset 下标开始压缩
     * 参数 inputLength - 要压缩的长度
     * 参数 output - 压缩后的数据数组
     * 参数 outputOffset - 从压缩后的数据数组的 outputOffset 下标开始写入
     * 返回值 Int64 - 压缩后的数据大小
     */
    public static func rawCompress(input: Array<Byte>, inputOffset: UIntNative, inputLength: UIntNative,output: Array<UInt8>, outputOffset: UIntNative): Int64
       
    /*
     * 原始解压函数
     * 参数 input - 源数据数组
     * 参数 inputOffset - 从源数组的 inputOffset 下标开始解压
     * 参数 inputLength - 要解压的长度
     * 参数 output - 解压后的数据数组
     * 参数 outputOffset - 从解压后数据数组的 outputOffset 下标开始写入
     * 返回值 Int64 - 解压后的数据大小
     */   
    public static func rawUncompress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,output: Array<UInt8>, outputOffset: UIntNative): Int64
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值  Array<UInt8> - 解压后的数据数组
     */   
    public static func uncompress(input: Array<UInt8>): Array<UInt8>
    
    /*
     * 解压
     * 参数 compressed - 源数据数组
     * 参数 uncompressed - 解压后的数据数组
     * 返回值 Int32 - 解压后的数据大小
     */   
    public static func uncompress(compressed: Array<UInt8>, uncompressed: Array<UInt8>): Int32
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 inputOffset - 从源数组的 inputOffset 下标开始解压
     * 参数 inputLength - 要解压的长度
     * 参数 output - 解压后的数据数组
     * 参数 outputOffset - 从解压后数据数组的 outputOffset 下标开始写入
     * 返回值 Int64 - 解压后的数据大小
     */  
    public static func uncompress(input: Array<UInt8>, inputOffset: UIntNative, inputLength: UIntNative,output: Array<UInt8>, outputOffset: UIntNative): Int64
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Rune数组
     */  
    public static func uncompressCharArray(input: Array<UInt8>): Array<Rune>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Rune数组
     */  
    public static func uncompressCharArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Rune>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Float64数组
     */  
    public static func uncompressDoubleArray(input: Array<UInt8>): Array<Float64>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Float64数组
     */  
    public static func uncompressDoubleArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Float64>
    
    /*
     * 判断解压后长度
     * 参数 input - 源数据数组
     * 返回值 Int64 - 解压后的数据长度
     */  
    public static func uncompressedLength(input: Array<UInt8>): Int64
    
    /*
     * 判断解压后长度
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Int64 - 解压后的数据长度
     */  
    public static func uncompressedLength(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Int64
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Float32数组
     */
    public static func uncompressFloatArray(input: Array<UInt8>): Array<Float32>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Float32数组
     */  
    public static func uncompressFloatArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Float32>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Int32数组
     */
    public static func uncompressIntArray(input: Array<UInt8>): Array<Int32>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Int32数组
     */  
    public static func uncompressIntArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int32>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Int64数组
     */
    public static func uncompressLongArray(input: Array<UInt8>): Array<Int64>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Int64数组
     */
    public static func uncompressLongArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int64>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的Int16数组
     */
    public static func uncompressShortArray(input: Array<UInt8>): Array<Int16>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的Int16数组
     */
    public static func uncompressShortArray(input: Array<UInt8>, offset: UIntNative, length: UIntNative): Array<Int16>
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 返回值 Array<Rune> - 解压后的字符串
     */
    public static func uncompressString(input: Array<UInt8>): String
    
     /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 返回值 Array<Rune> - 解压后的字符串
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative): String
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 参数 encoding -字符串编码
     * 返回值 Array<Rune> - 解压后的指定编码字符串
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative, encoding: String): String
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 offset - 从源数组的 offset 下标开始解压
     * 参数 length - 要解压的长度
     * 参数 encoding -字符串编码
     * 返回值 Array<Rune> - 解压后的指定编码字符串
     */
    public static func uncompressString(input: Array<UInt8>, offset: UIntNative, length: UIntNative, encoding: Charset): String
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 encoding -字符串编码
     * 返回值 Array<Rune> - 解压后的指定编码字符串
     */
    public static func uncompressString(input: Array<UInt8>, encoding: String): String
    
    /*
     * 解压
     * 参数 input - 源数据数组
     * 参数 encoding -字符串编码
     * 返回值 Array<Rune> - 解压后的指定编码字符串
     */
    public static func uncompressString(input: Array<UInt8>, encoding: Charset): String
}

public open class SnappyOutputStream <: OutputStream {
    /*
     * 构造函数
     * 参数 out - 输出流
     */
    public init(out: OutputStream)
    
    /*
     * 构造函数
     * 参数 out - 输出流
     * 参数 blockSize - 块大小
     */
    public init(out: OutputStream, blockSize: Int64)
    
    /*
     * 构造函数
     * 参数 out - 输出流
     * 参数 blockSize - 块大小
     * 参数 bufferAllocatorFactory - 缓存
     */
    public init(out: OutputStream, blockSize: Int64, bufferAllocatorFactory: BufferAllocatorFactory)
    
    /*
     * 写入数据
     * 参数 b - 写入Array<UInt8>数组
     */
    public func write(b: Array<UInt8>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<UInt8>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(b: Array<UInt8>, byteOffset: Int64, byteLength: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Float64>数组
     */
    public func write(d: Array<Float64>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Float64>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(d: Array<Float64>, off: Int64, len: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Float32>数组
     */
    public func write(d: Array<Float32>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Float32>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(d: Array<Float32>, off: Int64, len: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int64>数组
     */
    public func write(d: Array<Int64>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int64>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(d: Array<Int64>, off: Int64, len: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int32>数组
     */
    public func write(d: Array<Int32>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int32>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(d: Array<Int32>, off: Int64, len: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int16>数组
     */
    public func write(d: Array<Int16>): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Array<Int16>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     */
    public func write(d: Array<Int16>, off: Int64, len: Int64): Unit
    
    /*
     * 写入数据
     * 参数 b - 写入Int32数
     */
    public func write(b: Int32): Unit
    
    /*
     * 刷新流
     */
    public func flush(): Unit
    
    /*
     * 关闭流
     */
    public open func close(): Unit
}

public class SnappyInputStream <: InputStream {
    /*
     * 构造函数
     * 参数 input - 输入流
     */
    public init(input: InputStream)
    
    /*
     * 构造函数
     * 参数 input - 输入流
     * 参数 maxChunkSize - 最大块大小
     */
    public init(input: InputStream, maxChunkSize: Int32)
    
    /*
     * 关闭流
     */
    public func close(): Unit
    
    /*
     * 读取数据
     * 参数 b - 读取到Array<UInt8>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(b: Array<Byte>): Int64
    
    /*
     * 读取数据
     * 参数 b - 读取到Array<Int16>数组
     * 参数 byteOffset - 从数组的 byteOffset 下标开始写入
     * 参数 byteLength - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(b: Array<UInt8>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float32>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Float32>): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float32>数组
     * 参数 off - 从数组的 off 下标开始写入
     * 参数 len - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Float32>, off: Int64, len: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float32>数组
     * 参数 byteOffset - 从数组的 byteOffset 字节下标开始写入
     * 参数 byteLength - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func rawRead(array: Array<Float32>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float64>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Float64>): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float64>数组
     * 参数 off - 从数组的 off 下标开始写入
     * 参数 len - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Float64>, off: Int64, len: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Float64>数组
     * 参数 byteOffset - 从数组的 byteOffset 字节下标开始写入
     * 参数 byteLength - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func rawRead(array: Array<Float64>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int64>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int64>): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int64>数组
     * 参数 off - 从数组的 off 下标开始写入
     * 参数 len - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int64>, off: Int64, len: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int64>数组
     * 参数 byteOffset - 从数组的 byteOffset 字节下标开始写入
     * 参数 byteLength - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func rawRead(array: Array<Int64>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int32>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int32>): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int32>数组
     * 参数 off - 从数组的 off 下标开始写入
     * 参数 len - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int32>, off: Int64, len: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int32>数组
     * 参数 byteOffset - 从数组的 byteOffset 字节下标开始写入
     * 参数 byteLength - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func rawRead(array: Array<Int32>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int16>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int16>): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int16>数组
     * 参数 off - 从数组的 off 下标开始写入
     * 参数 len - 要写入的长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(d: Array<Int16>, off: Int64, len: Int64): Int64
    
    /*
     * 读取数据
     * 参数 d - 读取到Array<Int16>数组
     * 参数 byteOffset - 从数组的 byteOffset 字节下标开始写入
     * 参数 byteLength - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func rawRead(array: Array<Int16>, byteOffset: Int64, byteLength: Int64): Int64
    
    /*
     * 读取数据
     * 返回值 Int64 - 读取一个数
     */
    public func read(): Int64
    
    /*
     * 读取数据
     * 返回值 Int64 - 返回剩余数据
     */
    public func available(): Int64

}

public class SnappyFramedOutputStream <: OutputStream {
    /*
     * 构造函数
     * 参数 out - ByteBuffer对象
     */
    public init(out: ByteBuffer)
    
    /*
     * 构造函数
     * 参数 out - ByteBuffer对象
     * 参数 bufferPool - 缓冲池
     */
    public init(out: ByteBuffer, bufferPool: BufferPool)
    
    /*
     * 构造函数
     * 参数 out - ByteBuffer对象
     * 参数 blockSize - 块大小
     * 参数 minCompressionRatio - 最小压缩比
     * 参数 bufferPool - 缓冲池
     */
    public init(out: ByteBuffer, blockSize: Int32, minCompressionRatio: Float64)
    
    /*
     * 构造函数
     * 参数 out - ByteBuffer对象
     * 参数 blockSize - 块大小
     * 参数 minCompressionRatio - 最小压缩比
     */
    public init(out: ByteBuffer, blockSize: Int32, minCompressionRatio: Float64, bufferPool: BufferPool)
    
    /*
     * 流是否开启
     * 返回值 Bool - 是否开启
     */
    public func isOpen(): Bool
    
    /*
     * 写入数据
     * 参数 b - 写入Int32数字
     */
    public func write(b: Int32): Unit
    
    /*
     * 写入数据
     * 参数 input - 写入Array<UInt8>数组
     * 参数 offset - 从数组的 offset 下标开始写入
     * 参数 length - 要写入的长度
     */
    public func write(input: Array<UInt8>, offset: Int64, length: Int64): Unit
    
    /*
     * 写入数据
     * 参数 input - 写入Array<UInt8>数组
     */
    public func write(src: Array<Byte>): Unit
    
    /*
     * 写入数据
     * 参数 input - 从InputStream中写入数据
     */
    public func transferFrom(isTrue: InputStream): Int64
    
    /*
     * 写入数据
     * 参数 input - 从ByteBuffer中写入数据
     */
    public func transferFrom(rbc: ByteBuffer): Int64
    /*
     * 刷新流
     */
    public func flush(): Unit
    
    /*
     * 关闭流
     */
    public func close(): Unit
}

public class SnappyFramedInputStream <: InputStream {
    /*
     * 构造函数
     * 参数 input - ByteBuffer对象
     * 参数 bufferPool - 缓冲池
     */
    public init(input: ByteBuffer, bufferPool: BufferPool)
    
    /*
     * 构造函数
     * 参数 input - ByteBuffer对象
     * 参数 bufferPool - 缓冲池
     */
    public init(input: ByteBuffer)
    
    /*
     * 构造函数
     * 参数 input - ByteBuffer对象
     * 参数 verifyChecksums - 是否启用校验
     */
    public init(input: ByteBuffer, verifyChecksums: Bool)
    
    /*
     * 构造函数
     * 参数 input - ByteBuffer对象
     * 参数 bufferPool - 缓冲池=
     * 参数 verifyChecksums - 是否启用校验
     */
    public init(input: ByteBuffer, verifyChecksums: Bool, bufferPool: BufferPool)
    
    /*
     * 读取数据
     * 返回值 Int64 - 读取一个数
     */
    public func read(): Int32
    
    /*
     * 读取数据
     * 参数 output - 读取到Array<Int16>数组
     * 参数 offset - 从数组的 byteOffset 字节下标开始写入
     * 参数 length - 要写入字节长度
     * 返回值 Int64 - 读取数据大小
     */
    public func read(output: Array<UInt8>, offset: Int64, length: Int64): Int64
    
    /*
     * 判断流剩余可读数据量
     * 返回值 Int64 - 数据量
     */
    public func available(): Int32
    
    /*
     * 判断流是否可用
     * 返回值 Bool - 是否可用
     */
    public func isOpen(): Bool
    
    /*
     * 读取数据
     * 参数 dst - 读取到Array<Int16>数组
     * 返回值 Int64 - 读取数据大小
     */
    public func read(dst: Array<Byte>): Int64
    
    /*
     * 传送数据到数组
     * 参数 dst - 传送到Array<Byte>数组
     * 返回值 Int64 - 传送数据大小
     */
    public func transferTo(wbc: ByteBuffer): Int64
    
    /*
     * 关闭流
     */
    public func close(): Unit
}

public class SnappyFramedInputStream_FrameData {
    /*
     * 构造函数
     * 参数 checkSum - crc校验值
     * 参数 offset - 当前位置
     */
    public init(checkSum: Int32, offset: Int32)
}

public open class BitShuffle {
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 Type - 数据类型
     * 参数 shuffled - 重排后数组
     * 返回值 Int64 - 排序字节长度
     */
    public static func shuffle(input: Array<Byte>, Type: BitShuffleType, shuffled: Array<Byte>): Int64
    
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 shuffled - 重排后数组
     * 返回值 Array<UInt8> - 重排后数组
     */
    public static func shuffle(input: Array<Int16>): Array<UInt8>
    
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 shuffled - 重排后数组
     * 返回值 Array<UInt8> - 重排后数组
     */
    public static func shuffle(input: Array<Int32>): Array<UInt8>
    
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 shuffled - 重排后数组
     * 返回值 Array<UInt8> - 重排后数组
     */
    public static func shuffle(input: Array<Int64>): Array<UInt8>
    
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 shuffled - 重排后数组
     * 返回值 Array<UInt8> - 重排后数组
     */
    public static func shuffle(input: Array<Float32>): Array<UInt8>
    
    /*
     * 字节顺序重排
     * 参数 input - 原数组
     * 参数 shuffled - 重排后数组
     * 返回值 Array<UInt8> - 重排后数组
     */
    public static func shuffle(input: Array<Float64>): Array<UInt8>
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 参数 Type - 数据类型
     * 参数 shuffled - 还原后数组
     * 返回值 Int64 - 还原数组长度
     */
    public static func unshuffle(shuffled: Array<Byte>, Type: BitShuffleType, output: Array<Byte>): Int64
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 返回值 Array<Int16> - 还原后数组
     */
    public static func unshuffleShortArray(input: Array<UInt8>): Array<Int16>
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 返回值 Array<Int32> - 还原后数组
     */
    public static func unshuffleIntArray(input: Array<UInt8>): Array<Int32>
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 返回值 Array<Int64> - 还原后数组
     */
    public static func unshuffleLongArray(input: Array<UInt8>): Array<Int64>
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 返回值 Array<Float32> - 还原后数组
     */
    public static func unshuffleFloatArray(input: Array<UInt8>): Array<Float32>
    
    /*
     * 字节顺序还原
     * 参数 input - 要还原的数组
     * 返回值 Array<Float64> - 还原后数组
     */
    public static func unshuffleDoubleArray(input: Array<UInt8>): Array<Float64>
}

public open class BitShuffleType <: Enum<BitShuffleType> {
    /* Byte类型 */
    public static let BYTE
    /* Int16类型 */
    public static let SHORT
    /* Int32类型 */
    public static let INT 
    /* Int64类型 */
    public static let LONG
    /* Float32类型 */
    public static let FLOAT
    /* Float64类型 */
    public static let DOUBLE
    
    /*
     * 获取所有类型集合
     * 返回值 Array<BitShuffleType> - 所有类型数组
     */
    public static func values(): Array<BitShuffleType>
   
    /*
     * 获取当前类型字节大小
     * 返回值 Int32 - 字节大小
     */
    public open func getTypeSize(): Int32
}

public class SnappyHadoopCompatibleOutputStream <: SnappyOutputStream {
    /*
     * 构造函数
     * 参数 out - 输出流
     */
    public init(out: OutputStream)
    
    /*
     * 构造函数
     * 参数 out - 输出流
     * 参数 blockSize - 块大小
     */
    public init(out: OutputStream, blockSize: Int64)
}
```

##### 1.2 其他接口

```cangjie
public open class SnappyIOException <: Exception {
    /*
     * 构造函数
     * 参数 errorCode - Snappy错误类型
     * 参数 message - 错误信息
     */
    public init(errorCode: SnappyErrorCode, message: String)
    
    /*
     * 获取错误信息
     * 返回值 String - 错误信息
     */
    public open func getMessage(): String
    
    /*
     * 获取错误类型
     * 返回值 SnappyErrorCode - Snappy错误类型
     */
    public open func getErrorCode(): SnappyErrorCode
    
    /*
     * 获取异常类名
     * 返回值 String - 返回“SnappyIOException”
     */
    public override func getClassName(): String
}

public open class SnappyError <: Exception {
    /*
     * 构造函数
     * 参数 errorCode - Snappy错误类型
     * 参数 message - 错误信息
     */
    public init(code: SnappyErrorCode)
    
    /*
     * 构造函数
     * 参数 errorCode - Snappy错误类型
     * 参数 e - 异常
     */
    public init(code: SnappyErrorCode, e: Exception)
    
    /*
     * 构造函数
     * 参数 errorCode - Snappy错误类型
     * 参数 message - 错误信息
     */
    public init(code: SnappyErrorCode, message: String)
    
     /*
     * 获取错误信息
     * 返回值 String - 错误信息
     */
    public open func getMessage(): String
    
    /*
     * 获取异常类名
     * 返回值 String - 返回“SnappyError”
     */
    public func getClassName(): String
}

public class SnappyErrorCode <: Enum<SnappyErrorCode> {
    /* 未知错误 */
    public static let UNKNOWN
    /* 加载本地库失败 */
    public static let FAILED_TO_LOAD_NATIVE_LIBRARY
    /* 解析失败 */
    public static let PARSING_ERROR
    /* 不是一个直接Buffer */
    public static let NOT_A_DIRECT_BUFFER
    /* 内存溢出 */
    public static let OUT_OF_MEMORY
    /* 解压失败 */
    public static let FAILED_TO_UNCOMPRESS
    /* 空输入 */
    public static let EMPTY_INPUT
    /* 版本不适配 */
    public static let INCOMPATIBLE_VERSION
    /* 非法块大小 */
    public static let INVALID_CHUNK_SIZE
    /* 平台不适配 */
    public static let UNSUPPORTED_PLATFORM
    /* 输入数据过大 */
    public static let TOO_LARGE_INPUT 
    
    /*
     * 获取所有SnappyErrorCode类型的集合
     * 返回值 Array<SnappyErrorCode> - 返回Array<SnappyErrorCode>
     */
    public static func values(): Array<SnappyErrorCode>
    
    /*
     * 获取异常类名
     * 参数 id - Snappy错误id
     * 返回值 SnappyErrorCode - 返回对应SnappyErrorCode
     */
    public static func getErrorCode(id: Int32): SnappyErrorCode
     
     /*
     * 获取异常类名
     * 参数 id - Snappy错误id
     * 返回值 SnappyErrorCode - 返回对应SnappyErrorCode信息
     */
    public static func getErrorMessage(id: Int32): String
}

public open class SnappyCodec {
    /*
     * 获取Snappy头数据
     * 返回值 Array<UInt8> - 头数据数组
     */
    public static func getMagicHeader(): Array<UInt8>

    /*
     * 获取Snappy头数据大小
     * 返回值 Array<UInt8> - 头数据大小
     */
    public static func headerSize(): Int32

    /*
     * 判断数据是否包含Snappy头数据
     * 返回值 Array<UInt8> - 要判断的数据数组
     * 返回值 Bool - 是否包含
     */
    public static func hasMagicHeaderPrefix(b: Array<UInt8>): Bool

    /*
     * 读取Snappy头数据
     * 参数 input - 输入流
     * 返回值 SnappyCodec - SnappyCodec对象
     */
    public static func readHeader(input: InputStream): SnappyCodec

    /*
     * 转换字符串
     * 返回值 String - 转换字符串
     */
    public open func toString(): String

    /*
     * 向数组中写入头数据
     * 参数 dst - 要写入的数组
     * 参数 dstOffset - 写入数组位置
     * 返回值 Int32 - 写入的大小
     */
    public open func writeHeader(dst: Array<UInt8>, dstOffset: Int32): Int32

    /*
     * 向流中写入头数据
     * 参数 out - 要写入的OutputStream
     * 返回值 Int32 - 写入的大小
     */
    public open func writeHeader(out: OutputStream): Int32

    /*
     * 判断头数据是否是合法snappy数据头
     * 返回值 Bool - 是否合法
     */
    public open func isValidMagicHeader(): Bool
}

public class PureJavaCrc32C {
    /*
     * 构造函数
     */
    public init()
    
    /*
     * 获取校验值
     * 返回值 Int32 - 校验值
     */
    public func getIntegerValue(): Int32
    
    /*
     * 重置校验值
     */
    public func reset(): Unit
    
    /*
     * 计算校验值
     * 参数 b - 要计算的数据
     * 参数 off - 数据开始位置
     * 参数 len - 数据长度
     */
    public func update(b: Array<UInt8>, off: Int32, len: Int32): Unit
    
    /*
     * 计算校验值
     * 参数 Int32 - 计算值
     */
    public func update(b: Int32): Unit
}

public interface BufferAllocatorFactory {
    /*
     * 获取缓存对象
     * 参数 minSize - 缓存大小
     * 参数 BufferAllocator - BufferAllocator对象
     */
    func getBufferAllocator(minSize: Int64): BufferAllocator
}

public interface BufferAllocator {
    /*
     * 获取缓存
     * 参数 size - 缓存大小
     * 返回值 Array<UInt8> - Array<UInt8>缓存
     */
    func allocate(size: Int64): Array<UInt8>

    /*
     * 释放缓存
     * 参数 Array<UInt8> - Array<UInt8>缓存
     */
    func release(buffer: Array<UInt8>): Unit
}

public interface BufferPool {
    /*
     * 获取缓存
     * 参数 size - 缓存大小
     * 返回值 ByteBuffer -ByteBuffer缓存
     */
    func allocateArray(size: Int32): ByteBuffer

    /*
     * 释放缓存
     * 参数 ByteBuffer> - ByteBuffer缓存
     */
    func releaseArray(buffer: ByteBuffer): Unit
}

public open class CachedBufferAllocator <: BufferAllocator {
    /*
     * 设置缓存工厂
     * 参数 factory - BufferAllocatorFactory对象
     */
    public static func setBufferAllocatorFactory(factory: BufferAllocatorFactory): Unit
    
    /*
     * 获取缓存工厂
     * 参数 BufferAllocatorFactory - BufferAllocatorFactory对象
     */
    public static func getBufferAllocatorFactory(): BufferAllocatorFactory
    
    /*
     * 构造函数
     * 参数 bufferSize - 缓存大小
     */
    public init(bufferSize: Int64)
    
    /*
     * 获取缓存
     * 参数 bufferSize - 缓存大小
     * 返回值 CachedBufferAllocator -CachedBufferAllocator缓存
     */
    public static func getAllocator(bufferSize: Int64): CachedBufferAllocator
    
    /*
     * 获取缓存
     * 参数 size - 缓存大小
     * 返回值 Array<UInt8> - Array<UInt8>缓存
     */
    public open func allocate(size: Int64): Array<UInt8>
    
    /*
     * 释放缓存
     * 参数 Array<UInt8> - Array<UInt8>缓存
     */
    public open override func release(buffer: Array<UInt8>): Unit
}

public open class CachingBufferPool <: BufferPool {
    /*
     * 获取缓存池
     * 返回值 BufferPool - BufferPool对象
     */
    public static func getInstance(): BufferPool
    
    /*
     * 获取缓存
     * 参数 size - 缓存大小
     * 返回值 ByteBuffer -ByteBuffer缓存
     */
    public open override func allocateArray(size: Int32): ByteBuffer
    
    /*
     * 释放缓存
     * 参数 ByteBuffer> - ByteBuffer缓存
     */
    public open override func releaseArray(buffer: ByteBuffer): Unit
}

public class DefaultBufferAllocator <: BufferAllocator {
    /*
     * 获取缓存
     * 参数 size - 缓存大小
     * 返回值 Array<UInt8> - Array<UInt8>缓存
     */
    public func allocate(size: Int64): Array<UInt8>
    
    /*
     * 释放缓存
     * 参数 Array<UInt8> - Array<UInt8>缓存
     */
    public func release(_: Array<UInt8>): Unit
}

public class DefaultPoolFactory {
    /*
     * 获取缓存池
     * 返回值 BufferPool - BufferPool对象
     */
    public static func getDefaultPool(): BufferPool
    
    /*
     * 设置缓存池
     * 参数 pool - BufferPool对象
     */
    public static func setDefaultPool(pool: BufferPool): Unit
}
```


