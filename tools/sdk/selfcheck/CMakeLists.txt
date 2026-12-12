# SDK 制品自检：以真实 configure 消费安装树，
# find_package(CONFIG) 必须可用、关键 imported target/模块、许可证与元数据
# 齐备；任一缺失立即失败——制品不完整就不发布。
#
# 用法（project 模式；VTK WebGPU 硬件窗口制品不依赖 Qt staging）：
#   cmake -S tools/sdk/selfcheck -B <build> -DPSDK_ROOT=<安装树>
#     -DPSDK_PACKAGE=VTK
#     -DPSDK_REQUIRED_TARGETS="VTK::RenderingWebGPU VTK::RenderingUI"
# 注：不能用 cmake -P 脚本模式——VTK 的 config 会执行 add_library(IMPORTED)，
# 脚本模式不可脚本化该命令，无法真实验证导入。

cmake_minimum_required(VERSION 3.22)
# VTK 的 config 会执行 add_library(IMPORTED) 并调用 FindThreads 等
# 编译探测模块：自检工程必须启用 CXX（运行环境本来就有编译器）。
project(sdk_selfcheck LANGUAGES CXX)

if(NOT DEFINED PSDK_ROOT OR NOT DEFINED PSDK_PACKAGE)
  message(FATAL_ERROR "selfcheck 需要 -DPSDK_ROOT 与 -DPSDK_PACKAGE")
endif()

foreach(_required IN ITEMS panta-sdk.json share/licenses)
  if(NOT EXISTS "${PSDK_ROOT}/${_required}")
    message(FATAL_ERROR "${PSDK_PACKAGE} 制品缺少 ${_required}：${PSDK_ROOT}/${_required}")
  endif()
endforeach()

# VTK 的可搬迁安装会在自身 config 中按普通 CMake 前缀查找 Dawn；把当前
# 制品根加入依赖搜索路径，确保 selfcheck 验证的是归档内的 Dawn，而不是
# runner 上偶然存在的系统/构建树 package。
list(PREPEND CMAKE_PREFIX_PATH "${PSDK_ROOT}")
find_package(${PSDK_PACKAGE} CONFIG REQUIRED PATHS "${PSDK_ROOT}" NO_DEFAULT_PATH)
message(STATUS "selfcheck：${PSDK_PACKAGE} 配置入口可用（prefix=${PSDK_ROOT}）")

if(DEFINED PSDK_REQUIRED_TARGETS)
  separate_arguments(_targets UNIX_COMMAND "${PSDK_REQUIRED_TARGETS}")
  foreach(_target IN LISTS _targets)
    if(NOT TARGET "${_target}")
      message(FATAL_ERROR "${PSDK_PACKAGE} 制品缺少 imported target ${_target}；" "模块集与构建描述不符")
    endif()
  endforeach()
  message(STATUS "selfcheck：必需 target 齐备（${PSDK_REQUIRED_TARGETS}）")
endif()

message(STATUS "selfcheck：${PSDK_ROOT} 通过")

if(PSDK_PACKAGE STREQUAL "VTK" AND TARGET VTK::IOHDF)
  foreach(_license IN ITEMS COPYING COPYING_LBNL_HDF5 mercury-LICENSE.txt)
    if(NOT EXISTS "${PSDK_ROOT}/share/licenses/HDF5/${_license}")
      message(FATAL_ERROR "VTK 制品缺少 HDF5 许可文件 ${_license}：${PSDK_ROOT}")
    endif()
  endforeach()

  enable_testing()
  add_executable(vtkhdf_round_trip vtkhdf-round-trip.cpp)
  target_link_libraries(vtkhdf_round_trip PRIVATE VTK::CommonCore VTK::CommonDataModel VTK::IOHDF)
  target_compile_features(vtkhdf_round_trip PRIVATE cxx_std_20)
  add_test(NAME SDK.VtkHdfRoundTrip
           COMMAND vtkhdf_round_trip "${CMAKE_CURRENT_BINARY_DIR}/round-trip.vtkhdf")
  if(WIN32)
    set_tests_properties(SDK.VtkHdfRoundTrip PROPERTIES
                         ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:${PSDK_ROOT}/bin")
  endif()
endif()

if(PSDK_PACKAGE STREQUAL "VTK")
  enable_testing()
  add_executable(vtk_smp vtk-smp.cpp)
  target_link_libraries(vtk_smp PRIVATE VTK::CommonCore)
  target_compile_features(vtk_smp PRIVATE cxx_std_20)
  add_test(NAME SDK.VtkSmp COMMAND vtk_smp)
  set_tests_properties(SDK.VtkSmp PROPERTIES TIMEOUT 15)
  if(WIN32)
    set_tests_properties(SDK.VtkSmp PROPERTIES
                         ENVIRONMENT_MODIFICATION "PATH=path_list_prepend:${PSDK_ROOT}/bin")
  endif()
elseif(PSDK_PACKAGE STREQUAL "OpenCASCADE")
  enable_testing()
  add_executable(occt_thread_pool occt-thread-pool.cpp)
  target_include_directories(occt_thread_pool SYSTEM PRIVATE "${OpenCASCADE_INCLUDE_DIR}")
  target_link_libraries(occt_thread_pool PRIVATE TKernel)
  target_compile_features(occt_thread_pool PRIVATE cxx_std_20)
  add_test(NAME SDK.OcctThreadPool COMMAND occt_thread_pool)
  set_tests_properties(SDK.OcctThreadPool PROPERTIES TIMEOUT 15)
  if(WIN32)
    set_tests_properties(
      SDK.OcctThreadPool PROPERTIES
      ENVIRONMENT_MODIFICATION
      "PATH=path_list_prepend:${PSDK_ROOT}/win64/vc14/bin;PATH=path_list_prepend:${PSDK_ROOT}/bin")
  endif()
endif()
