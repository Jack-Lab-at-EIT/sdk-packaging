# VTK 9.7.2 WebGPU 与 IOHDF SDK

提供 macOS arm64 的 Cocoa、Linux x86_64 的 Wayland 和 Windows x86_64 的 Win32 原生窗口，保留现有 WebGPU 与 Dawn，加入压缩 VTKHDF 读写依赖。Linux 制品由 Ubuntu 24.04 / GCC 13 生产，兼容基线为 glibc 2.39。macOS arm64 部署基线为 macOS 13.0。

## 源码与构建

- VTK 标签 `v9.7.2` 的 GitLab 上游和 Kitware GitHub 镜像指向提交 `0558d4d4e4bc86c4b4bf7af2f2488011a4de9e0f`。构建按提交固定源码。[VTK 9.7.2 发布说明](https://docs.vtk.org/en/v9.7.2/release_details/9.7.html)
- Dawn 仍为上游要求的 `v20260421.125655`，提交 `b073946efbf0de690e2aeec16ef0d5c68362c951`。归档包含启用 RTTI 的 Dawn 头、CMake 配置及动态库。[上游 WebGPU 构建选项](https://docs.vtk.org/en/v9.7.2/build_instructions/build_settings.html)
- 构建采用 Release、C++20、共享库及可搬迁安装。模块包括 RenderingWebGPU、RenderingUI、RenderingAnnotation、FiltersGeometry、IOXML、IOXMLParser 和 IOHDF，以及其传递依赖。IOHDF 使用 VTK 源码内置 HDF5 1.14.6。Qt 和语言包装保持关闭。Linux 仍随归档提供 Wayland 与 XKBCOMMON 的 CMake 查找模块。
- 每个制品以本身的安装树作为消费前缀，检查必需的 imported targets、许可证与元数据，并读写一个含点场、单元场和坐标比例的压缩 VTKHDF 四面体。该回环覆盖 C++ SDK 数据通路。

## 校验和许可证

发布工作流在三平台构建、自检和打包均通过后上传三个归档和各自的 `.sha256`。归档包含 `panta-sdk.json` 及 VTK、Dawn 和内置 HDF5 的许可证入口。消费仓库应核对归档摘要并验证实际构建。

每个 VTK 版本使用独立的 Release 标签。此版本的标签为 `sdk-vtk-9.7.2-webgpu`，一次重产会全量替换该版本的资产。
