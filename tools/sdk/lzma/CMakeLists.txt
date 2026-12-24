cmake_minimum_required(VERSION 3.22)
project(LzmaSdk VERSION 26.06 LANGUAGES C)
include(GNUInstallDirs)
include(CMakePackageConfigHelpers)
if(NOT IS_DIRECTORY "${LZMA_SOURCE_DIR}/C")
  message(FATAL_ERROR "Set LZMA_SOURCE_DIR to the 7-Zip source checkout")
endif()
add_library(lzma_sdk STATIC
  "${LZMA_SOURCE_DIR}/C/CpuArch.c"
  "${LZMA_SOURCE_DIR}/C/LzFind.c"
  "${LZMA_SOURCE_DIR}/C/LzmaEnc.c"
  "${LZMA_SOURCE_DIR}/C/LzmaDec.c")
add_library(LzmaSdk::LzmaSdk ALIAS lzma_sdk)
set_target_properties(lzma_sdk PROPERTIES EXPORT_NAME LzmaSdk POSITION_INDEPENDENT_CODE ON)
target_compile_definitions(lzma_sdk PRIVATE Z7_ST)
target_include_directories(lzma_sdk PUBLIC
  $<BUILD_INTERFACE:${LZMA_SOURCE_DIR}/C>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/lzma-sdk>)
install(TARGETS lzma_sdk EXPORT LzmaSdkTargets ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR})
set(_headers 7zTypes.h 7zWindows.h Compiler.h CpuArch.h LzFind.h LzHash.h
    LzmaDec.h LzmaEnc.h Precomp.h RotateDefs.h)
set(_sources CpuArch.c LzFind.c LzmaDec.c LzmaEnc.c)
foreach(_file IN LISTS _headers)
  install(FILES "${LZMA_SOURCE_DIR}/C/${_file}" DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/lzma-sdk)
endforeach()
foreach(_file IN LISTS _headers _sources)
  install(FILES "${LZMA_SOURCE_DIR}/C/${_file}" DESTINATION share/lzma-sdk/C)
endforeach()
install(EXPORT LzmaSdkTargets NAMESPACE LzmaSdk:: DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/LzmaSdk)
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/LzmaSdkConfig.cmake"
  "include(\"\${CMAKE_CURRENT_LIST_DIR}/LzmaSdkTargets.cmake\")\n")
write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/LzmaSdkConfigVersion.cmake"
  VERSION ${PROJECT_VERSION} COMPATIBILITY SameMajorVersion)
install(FILES "${CMAKE_CURRENT_BINARY_DIR}/LzmaSdkConfig.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/LzmaSdkConfigVersion.cmake"
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/LzmaSdk)
