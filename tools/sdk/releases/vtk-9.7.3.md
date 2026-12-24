# VTK 9.7.3 WebGPU 与 IOHDF SDK

提供 macOS arm64 的 Cocoa、Linux x86_64 的 Wayland 和 Windows x86_64 的 Win32 原生窗口，以及 WebGPU、Dawn 和压缩 VTKHDF 读写支持。Linux 制品由 Ubuntu 24.04 / GCC 13 生产，兼容基线为 glibc 2.39；macOS arm64 部署基线为 macOS 13.0。

- VTK 标签 `v9.7.3` 固定到提交 `27c4cc347d3946cd24c548de046eb04e02d24480`。[上游发布公告](https://discourse.vtk.org/t/vtk-9-7-3-release/16680)
- 按该版本上游文档使用 Dawn `v20260421.125655`，提交 `b073946efbf0de690e2aeec16ef0d5c68362c951`。归档包含启用 RTTI 的 Dawn 头文件、CMake 配置及动态库。[上游 WebGPU 构建说明](https://github.com/Kitware/VTK/blob/v9.7.3/Rendering/WebGPU/README.md)
- 构建采用 Release、C++20、共享库和可搬迁安装。模块包括 RenderingWebGPU、RenderingUI、RenderingAnnotation、FiltersGeometry、IOXML、IOXMLParser 和 IOHDF，以及传递依赖；IOHDF 使用 VTK 内置 HDF5。关闭 Qt 和语言包装。Linux 归档包含 Wayland 与 XKBCOMMON 的 CMake 查找模块。
- 每份归档解压并移走原安装树后，检查必需的 imported targets、许可证与元数据，运行 STDThread 并行测试以及包含网格、点场和单元场的压缩 VTKHDF 读写回环。
- 三个平台构建和自检通过后发布归档及各自的 `.sha256`；归档包含 VTK、Dawn 和内置 HDF5 的许可证。标签为 `sdk-vtk-9.7.3-webgpu`。
