# Gmsh 4.15.2 C++ SDK 与 OCCT 8.0.2

配对发布标识为 `sdk-occt-gmsh-8.0.2-4.15.2-openmp.1`。原 `sdk-occt-gmsh-8.0.2-4.15.2` 发布继续供已固定的消费者使用。Linux x86_64 依赖系统 `libgomp.so.1`（Ubuntu 24.04 的 `libgomp1`）。macOS arm64 随包交付 `lib/libomp.dylib`，Windows x86_64 随包交付 `bin/libomp.dll`。两者使用固定的 LLVM 21.1.8 源码并附带许可证。Windows 以 ClangCL 构建 Gmsh 并保持与 MSVC OCCT 的 C++ ABI 配对。元数据声明运行库和源码。三平台自检通过打包后重定位的 SDK 验证 Gmsh 运行时能力及实际使用第二个 OpenMP 线程的 HXT 小例。默认网格算法和线程数由消费端配置。

归档按平台成对生成、验证和发布。Gmsh 共享库使用同一次构建安装的 OCCT 8.0.2，供独立的网格 worker 调用 C++ API。OCCT 仍可单独构建和发布。

自检从打包后重新解压的 SDK 链接 C++ 测试程序。程序用 OCCT 读取 BinTools V4 二进制 B-rep，在同一进程调用 Gmsh 的 `importShapesNativePointer`，核对盒体、六个 CAD 面、线性四面体和边界三角形。另一组自检通过 C++ API 分类闭合的离散三角面并生成体网格。传给 Gmsh 的 `TopoDS_Shape` 只存在于加载这套配对库的进程中。

发行保留 OCC、尺寸场、离散面重参数化和网格算法，供型腔、流道、浇口、冷却和薄壁验证。禁用 FLTK、OpenGL 绘图、后处理及内置 Netgen。OCCT 8.0.2 需要的兼容补丁与源码 SHA-256 一同记录在构建配置中。上游正在开发的 5.0 已列出 OCCT 8 支持。等支持该版本的稳定版发布，再用配对 SDK 自检和 Panta 的二进制 B-rep 样例复验三平台后移除补丁。[Gmsh 开发版版本记录](https://gmsh.info/dev/doc/texinfo/gmsh.html#Version-history)

Release 同时提供修改后的 Gmsh 完整源码、配对 OCCT 源码、固定构建配方和各自的 SHA-256。Gmsh、OCCT 及随库使用的组件各自保留许可证，Gmsh 的链接例外适用于上游许可证列明的库。C++ 消费者使用同一制品配对中的 OCCT。

将配对归档解压到同一前缀可让 Unix 共享库在同目录加载。每次解包后先将根目录的 `panta-sdk.json` 保存至 `share/panta-sdk/gmsh-4.15.2.json` 或 `share/panta-sdk/occt-8.0.2.json`，再解压另一归档，保留两份制品来源记录。

Windows 开发机可在启动消费者前将配对前缀下的 `lib`、`bin` 和 `win64/vc14/bin` 加入 `PATH`。发行包也可以按应用自身的 DLL 部署规则放置所需运行库。
