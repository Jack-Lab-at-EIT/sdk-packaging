LZMA SDK 26.06 提供单线程 LZMA 编码、解码的 C 静态库和源码子集。

- 源码：<https://github.com/ip7z/7zip>，commit `d3296e39e1f1f92c7b41c0c3848e65640428d42d`。
- CMake 包：`find_package(LzmaSdk 26.06 EXACT CONFIG REQUIRED)`，链接 `LzmaSdk::LzmaSdk`。
- 静态库使用 `Z7_ST`，启用 PIC；Windows 使用 MSVC 默认的动态 CRT。归档的 `share/lzma-sdk/C` 保留所用源码。
- 仅包含 LZMA 编码器、解码器及其依赖；不提供 LZMA2、7z 归档或完整 7-Zip 程序。
- macOS arm64 最低版本 13.0；Linux x86_64 在 Ubuntu 24.04 上构建；Windows x86_64 使用 Visual Studio 2022。
- 归档含上游许可证说明和源码版权声明；附 SHA-256 文件。CI 解压归档后编译、链接和运行压缩解压自检。
