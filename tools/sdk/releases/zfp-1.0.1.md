ZFP 1.0.1 SDK，提供独立的静态和动态库归档，以及上游 CMake 包 `zfp::zfp`。

- 源码：<https://github.com/LLNL/zfp>，commit `f40868a6a1c190c802e7d8b5987064f044bf7812`。
- Release 构建；关闭 OpenMP、CUDA 和工具；静态库启用 PIC。Windows 使用 MSVC 默认的动态 CRT。
- macOS arm64 最低版本 13.0；Linux x86_64 在 Ubuntu 24.04 上构建；Windows x86_64 使用 Visual Studio 2022。
- 每个归档含许可证、NOTICE 和 SHA-256 校验文件。CI 解压归档后进行可逆模式压缩与解压自检。
