# SDK 打包仓库

本仓库只负责构建、自检、打包和发布第三方预编译 SDK，不包含应用程序或 SDK 消费端构建。

## GitHub Actions

在 Actions 页面手动运行对应 workflow：

| Workflow | SDKs | Release tag |
|---|---|---|
| SDK artifacts (VTK) | VTK 9.7.2 with Dawn and IOHDF | `sdk-vtk-9.7.2-webgpu` |
| SDK artifacts (OCCT) | OCCT 8.0.2 | `sdk-occt-8.0.2` |
| SDK artifacts (Gmsh C++ API) | Gmsh 4.15.2 C++ API with OCCT 8.0.2, OpenMP | `sdk-occt-gmsh-8.0.2-4.15.2-openmp.1` |
| SDK artifacts (GoogleTest) | GoogleTest 1.18.0 | `sdk-googletest-1.18.0` |
| SDK artifacts (ZFP) | ZFP 1.0.1 | `sdk-zfp-1.0.1` |
| SDK artifacts (LZMA SDK) | LZMA SDK 26.06 | `sdk-lzma-sdk-26.06` |

每条 workflow 都会构建并自检 macOS arm64、Linux x86_64 和 Windows x86_64 归档。Linux SDK 使用 Ubuntu 24.04 / GCC 13，运行环境要求 glibc 2.39 或更新版本。每个归档都附带同名 `.sha256` 校验文件。`tools/sdk/releases/` 记录源码版本、构建选项和许可证。

Gmsh 与同一次构建的 OCCT 成对交付。可从 `main` 触发配对 workflow。

```sh
gh workflow run sdk-gmsh.yml --ref main
gh workflow run sdk-gmsh.yml --ref main -f publish=true
```

第一条命令将结果保存在 Actions 制品中。第二条命令在三个平台均通过后创建版本标签和 GitHub Release，同时附上修改后的 Gmsh 完整源码、配对 OCCT 源码和构建配方。OCCT 和 Gmsh 的发布流程保留现有版本标签与归档，重跑构建可继续使用默认的 `publish=false`。消费方按同一发布标签和平台下载两个归档，并分别校验 SHA-256。解包与元数据保留方式见 [Gmsh 发布说明](tools/sdk/releases/gmsh-4.15.2.md)。

## 本地 CMake 入口

为当前平台配置 SDK superbuild：

```sh
cmake -S tools/sdk -B build/sdk -G Ninja
cmake --build build/sdk
```

GitHub Actions 是正式生产入口。VTK 验证 STDThread 后端实际用两个线程完成工作，构建默认值仍为 Sequential，应用可在初始化时选择 STDThread。OCCT 的内建线程池已有并行能力，自检验证两个线程参与工作。`tools/sdk/package.cmake` 生成归档。`tools/sdk/selfcheck/` 检查 SDK 的可消费性，其中 Gmsh 配对流程先重新解压两份归档、移走原安装树，再链接和运行 C++ 自检。

Gmsh 默认跳过。启用时用 `-DPANTA_SDK_ENABLE_GMSH=ON -DPANTA_SDK_ENABLE_VTK=OFF` 配置，再构建 `gmsh_sdk`。该目标先构建配对的 OCCT，再构建无界面的 Gmsh 共享库。使用 `-DPANTA_SDK_GMSH_OPENMP=ON` 开启 OpenMP。Linux 使用 GCC 与系统 `libgomp.so.1`（Ubuntu 的 `libgomp1`）。macOS 使用 Apple Clang，Windows 的 OpenMP 构建使用 `-G "Visual Studio 17 2022" -A x64` 配置 superbuild，并为 Gmsh 选择 Visual Studio 的 ClangCL 工具集。macOS 和 Windows 从固定源码构建并随包交付 LLVM OpenMP runtime；构建该 runtime 需要 Python 3。切换 OpenMP 配置时使用新的构建目录和安装根，避免复用另一套工具集缓存或保留旧运行库。

## 目录

- `.github/workflows/sdk-*.yml`：构建、自检、归档和 Release workflow。
- `tools/sdk/`：固定源码构建描述、制品元数据、自检与发布说明。
- `tools/sdk/platform.cmake`：主机平台到归档 triple 的映射。

消费仓库在各自代码库中维护下载 URL、SHA256 固定值和集成验证。

ZFP 分别提供静态和动态 SDK；LZMA SDK 提供单线程静态库和 C 源码子集。接口与构建选项见 [ZFP 发布说明](tools/sdk/releases/zfp-1.0.1.md)和 [LZMA 发布说明](tools/sdk/releases/lzma-sdk-26.06.md)。
