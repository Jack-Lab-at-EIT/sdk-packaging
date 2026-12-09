# OCCT 8.0.2 制品构建描述：三平台统一从固定上游源码自行构建，避免
# 消费平台专用官方二进制归档。
#
# 源码固定：tag V8_0_2 → commit
# 83f9abe9477af36e4ca218e1468068aed052779f（官方 GitHub Release commit）。
# 模块冻结：保留 Foundation、Modeling Data/Algorithms、DataExchange 与
# ApplicationFramework（STEP/XCAF、修复/缝合、布尔和偏移操作），关闭
# Visualization（渲染归 VTK）、Draw、DETools。许可证：LGPL-2.1 + OCCT 例外。

set(PANTA_OCCT_VERSION 8.0.2)
set(PANTA_OCCT_TAG V8_0_2)
set(PANTA_OCCT_COMMIT 83f9abe9477af36e4ca218e1468068aed052779f)
set(PANTA_OCCT_INSTALL_DIR "${PANTA_SDK_OUT_ROOT}/occt/${PANTA_OCCT_VERSION}/${PANTA_SDK_TRIPLE}")

include(ExternalProject)
set(_occt_runtime_location)
if(CMAKE_HOST_SYSTEM_NAME STREQUAL "Linux")
  # Transitive OCCT toolkit dependencies resolve within the deployed library directory.
  list(APPEND _occt_runtime_location
       "-DCMAKE_INSTALL_RPATH=$ORIGIN"
       "-DCMAKE_INSTALL_RPATH_USE_LINK_PATH=OFF")
endif()
ExternalProject_Add(
  occt_sdk
  GIT_REPOSITORY https://github.com/Open-Cascade-SAS/OCCT.git
  GIT_TAG ${PANTA_OCCT_COMMIT}
  GIT_PROGRESS TRUE
  BUILD_COMMAND ${CMAKE_COMMAND} --build . --config Release
  CMAKE_ARGS -DCMAKE_BUILD_TYPE=Release
             ${PANTA_SDK_PLATFORM_CMAKE_ARGS}
             ${_occt_runtime_location}
             -DBUILD_LIBRARY_TYPE=Shared
             -DBUILD_MODULE_Draw=OFF
             -DBUILD_MODULE_Visualization=OFF
             -DBUILD_MODULE_DETools=OFF
             # Linux/Windows 上 OCCT 默认启用 Freetype/Xlib 并因缺系统头文件而
             # configure 失败；渲染归 VTK 后两者均无用，显式关闭保持制品零系统
             # 第三方依赖（渲染归 VTK，避免系统 FreeType/Xlib 依赖）。
             -DUSE_FREETYPE=OFF
             -DUSE_XLIB=OFF
             -DCMAKE_INSTALL_PREFIX=${PANTA_OCCT_INSTALL_DIR}
  INSTALL_COMMAND ${CMAKE_COMMAND} --install . --config Release
  COMMAND ${CMAKE_COMMAND} -E make_directory ${PANTA_OCCT_INSTALL_DIR}/share/licenses/OCCT
  COMMAND ${CMAKE_COMMAND} -E copy_if_different <SOURCE_DIR>/LICENSE_LGPL_21.txt
          ${PANTA_OCCT_INSTALL_DIR}/share/licenses/OCCT/LICENSE_LGPL_21.txt
  COMMAND ${CMAKE_COMMAND} -E copy_if_different <SOURCE_DIR>/OCCT_LGPL_EXCEPTION.txt
          ${PANTA_OCCT_INSTALL_DIR}/share/licenses/OCCT/OCCT_LGPL_EXCEPTION.txt
  USES_TERMINAL_DOWNLOAD TRUE
  USES_TERMINAL_BUILD TRUE)

file(
  WRITE "${CMAKE_BINARY_DIR}/occt-panta-sdk.json.in"
  [=[
{
  "name": "occt",
  "version": "@PANTA_OCCT_VERSION@",
  "triple": "@PANTA_SDK_TRIPLE@",
  "source": {
    "repository": "https://github.com/Open-Cascade-SAS/OCCT.git",
    "tag": "@PANTA_OCCT_TAG@",
    "commit": "@PANTA_OCCT_COMMIT@"
  },
  "build_type": "Release",
  "macos_deployment_target": @PANTA_SDK_MACOS_DEPLOYMENT_TARGET_JSON@,
  "shared": true,
  "modules_off": ["Draw", "Visualization", "DETools"],
  "options_off": ["USE_FREETYPE", "USE_XLIB"],
  "modules_highlights": ["FoundationClasses", "ModelingData", "ModelingAlgorithms", "DataExchange", "ApplicationFramework"],
  "cmake_package": "OpenCASCADEConfig.cmake",
  "license": "share/licenses/OCCT/ (LGPL-2.1 + OCCT exception)"
}
]=])
configure_file("${CMAKE_BINARY_DIR}/occt-panta-sdk.json.in"
               "${CMAKE_BINARY_DIR}/occt-panta-sdk-configure.json" @ONLY)
ExternalProject_Add_Step(
  occt_sdk metadata
  COMMAND ${CMAKE_COMMAND} -E copy_if_different ${CMAKE_BINARY_DIR}/occt-panta-sdk-configure.json
          ${PANTA_OCCT_INSTALL_DIR}/panta-sdk.json
  DEPENDEES install)
