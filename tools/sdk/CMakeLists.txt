# SDK 制品生产 superbuild。
#
# 这是可审计构建描述的载体：以 ExternalProject 固定源码 commit、冻结配置
# 开关与依赖版本，产出统一布局的预编译 SDK。只在受信 CI/维护者环境中运行。
#
# 入口约定：
#   cmake -S tools/sdk -B <build> -G Ninja
#   cmake --build <build> [--target <name>_sdk]
# VTK 制品只生产 WebGPU/平台硬件窗口和所需核心模块，不依赖 Qt 或
# GUISupportQtQuick；OCCT/Gmsh 描述同样不消费 Qt。
# 用 -DPANTA_SDK_ENABLE_VTK=OFF 跳过 VTK 描述。
# 产物：<build>/out/<name>/<version>/<triple>/（安装树）；
# 自检见 selfcheck/，打包见 package.cmake。

cmake_minimum_required(VERSION 3.22)
project(sdk_production NONE)

# 空的 GIT_SUBMODULES 明确表示不初始化 Dawn 的递归 submodule；依赖由
# DAWN_FETCH_DEPENDENCIES 的选择性脚本处理。CMP0097=NEW 才保留该语义。
if(POLICY CMP0097)
  cmake_policy(SET CMP0097 NEW)
endif()

# 平台标识属于归档命名约定，由生产仓库独立维护。
include(${CMAKE_CURRENT_SOURCE_DIR}/platform.cmake)
sdk_platform_triple(PANTA_SDK_TRIPLE)

set(PANTA_SDK_MACOS_DEPLOYMENT_TARGET "")
set(PANTA_SDK_MACOS_DEPLOYMENT_TARGET_JSON null)
set(PANTA_SDK_PLATFORM_CMAKE_ARGS)
if(PANTA_SDK_TRIPLE STREQUAL "macos-arm64")
  set(PANTA_SDK_MACOS_DEPLOYMENT_TARGET "13.0")
  set(PANTA_SDK_MACOS_DEPLOYMENT_TARGET_JSON "\"13.0\"")
  list(APPEND PANTA_SDK_PLATFORM_CMAKE_ARGS
       "-DCMAKE_OSX_DEPLOYMENT_TARGET=${PANTA_SDK_MACOS_DEPLOYMENT_TARGET}")
endif()

set(PANTA_SDK_OUT_ROOT
    "${CMAKE_BINARY_DIR}/out"
    CACHE PATH "SDK 安装树根")
message(STATUS "SDK 生产：triple=${PANTA_SDK_TRIPLE} out=${PANTA_SDK_OUT_ROOT}")

# 各制品 workflow 显式关闭不属于自身的 ExternalProject，避免重复构建。
option(PANTA_SDK_ENABLE_OCCT "Configure the OpenCASCADE SDK description" ON)
option(PANTA_SDK_ENABLE_VTK "Configure the VTK WebGPU hardware-window SDK description" ON)
option(PANTA_SDK_ENABLE_GMSH "Configure the Gmsh C++ SDK description" OFF)
if(PANTA_SDK_ENABLE_OCCT)
  include(${CMAKE_CURRENT_SOURCE_DIR}/occt.cmake)
endif()
if(PANTA_SDK_ENABLE_VTK)
  include(${CMAKE_CURRENT_SOURCE_DIR}/vtk.cmake)
endif()
option(PANTA_SDK_GMSH_OPENMP "Enable OpenMP in the Gmsh C++ SDK" OFF)
if(PANTA_SDK_ENABLE_GMSH)
  if(WIN32 AND PANTA_SDK_GMSH_OPENMP AND NOT CMAKE_GENERATOR MATCHES "^Visual Studio")
    message(FATAL_ERROR "Gmsh OpenMP on Windows requires a Visual Studio generator with ClangCL")
  endif()
  if(NOT PANTA_SDK_ENABLE_OCCT)
    message(FATAL_ERROR "PANTA_SDK_ENABLE_GMSH requires the paired OCCT SDK")
  endif()
  set(PANTA_GMSH_OCCT_ROOT "${PANTA_OCCT_INSTALL_DIR}")
  set(PANTA_GMSH_OCCT_VERSION "${PANTA_OCCT_VERSION}")
  include(${CMAKE_CURRENT_SOURCE_DIR}/gmsh.cmake)
endif()
