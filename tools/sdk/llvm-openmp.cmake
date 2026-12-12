# Build the redistributable LLVM host runtime from pinned upstream source.
set(PANTA_LLVM_OPENMP_VERSION 21.1.8)
set(PANTA_LLVM_OPENMP_SOURCE_URL
    "https://github.com/llvm/llvm-project/releases/download/llvmorg-${PANTA_LLVM_OPENMP_VERSION}/llvm-project-${PANTA_LLVM_OPENMP_VERSION}.src.tar.xz")
set(PANTA_LLVM_OPENMP_SOURCE_SHA256
    4633a23617fa31a3ea51242586ea7fb1da7140e426bd62fc164261fe036aa142)
set(PANTA_LLVM_OPENMP_ROOT "${CMAKE_BINARY_DIR}/llvm-openmp")
if(APPLE)
  set(_llvm_openmp_platform_args "-DCMAKE_INSTALL_NAME_DIR=@rpath")
endif()

include(ExternalProject)
if(POLICY CMP0135)
  cmake_policy(SET CMP0135 NEW)
endif()
ExternalProject_Add(
  llvm_openmp_sdk
  URL "${PANTA_LLVM_OPENMP_SOURCE_URL}"
  URL_HASH "SHA256=${PANTA_LLVM_OPENMP_SOURCE_SHA256}"
  SOURCE_SUBDIR openmp
  CMAKE_ARGS -DCMAKE_BUILD_TYPE=Release
             ${PANTA_SDK_PLATFORM_CMAKE_ARGS}
             ${_llvm_openmp_platform_args}
             "-DCMAKE_INSTALL_PREFIX=${PANTA_LLVM_OPENMP_ROOT}"
             -DCMAKE_INSTALL_BINDIR=bin
             -DCMAKE_INSTALL_INCLUDEDIR=include
             -DOPENMP_INSTALL_LIBDIR=lib
             -DOPENMP_MSVC_NAME_SCHEME=OFF
             -DOPENMP_ENABLE_LIBOMPTARGET=OFF
             -DOPENMP_ENABLE_OMPT_TOOLS=OFF
             -DLIBOMP_OMPD_SUPPORT=OFF
  BUILD_COMMAND ${CMAKE_COMMAND} --build . --config Release
  INSTALL_COMMAND ${CMAKE_COMMAND} --install . --config Release
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/openmp/LICENSE.TXT "${PANTA_LLVM_OPENMP_ROOT}/LICENSE.TXT"
  USES_TERMINAL_DOWNLOAD TRUE
  USES_TERMINAL_BUILD TRUE)
