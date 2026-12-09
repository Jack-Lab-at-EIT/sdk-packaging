# Gmsh 4.15.2 shared C++ SDK, paired with the separately produced OCCT 8.0.2 SDK.

set(PANTA_GMSH_VERSION 4.15.2)
set(PANTA_GMSH_SOURCE_SHA256 be3f66f225d27ba9fa014f07e83169285da8a051b0e8ab7103d88066b39bdd3e)
set(PANTA_GMSH_SOURCE_URL "https://gmsh.info/src/gmsh-${PANTA_GMSH_VERSION}-source.tgz")
if(PANTA_GMSH_SOURCE_ARCHIVE)
  set(_gmsh_source_location "${PANTA_GMSH_SOURCE_ARCHIVE}")
else()
  set(_gmsh_source_location "${PANTA_GMSH_SOURCE_URL}")
endif()
if(NOT PANTA_GMSH_OCCT_VERSION STREQUAL "8.0.2")
  message(FATAL_ERROR "Gmsh 4.15.2 compatibility patch is pinned to OCCT 8.0.2; got ${PANTA_GMSH_OCCT_VERSION}")
endif()

set(PANTA_GMSH_INSTALL_DIR
    "${PANTA_SDK_OUT_ROOT}/gmsh/${PANTA_GMSH_VERSION}/${PANTA_SDK_TRIPLE}")
if(APPLE)
  set(_gmsh_install_rpath "@loader_path")
elseif(UNIX)
  set(_gmsh_install_rpath "$ORIGIN")
else()
  set(_gmsh_install_rpath "")
endif()

set(_gmsh_ep_dependencies)
if(TARGET occt_sdk)
  list(APPEND _gmsh_ep_dependencies occt_sdk)
elseif(NOT PANTA_GMSH_OCCT_ROOT OR
       NOT EXISTS "${PANTA_GMSH_OCCT_ROOT}/include/opencascade/Standard_Version.hxx")
  message(FATAL_ERROR "Gmsh SDK requires an installed paired OCCT 8.0.2 SDK when occt_sdk is not a configured target")
endif()

include(ExternalProject)
if(POLICY CMP0135)
  cmake_policy(SET CMP0135 NEW)
endif()
find_package(Git REQUIRED)
set(_gmsh_compat_patch "${CMAKE_CURRENT_LIST_DIR}/gmsh-occt8-compat.patch")
file(SHA256 "${_gmsh_compat_patch}" _gmsh_compat_sha256)
ExternalProject_Add(
  gmsh_sdk
  DEPENDS ${_gmsh_ep_dependencies}
  URL "${_gmsh_source_location}"
  URL_HASH "SHA256=${PANTA_GMSH_SOURCE_SHA256}"
  PATCH_COMMAND ${CMAKE_COMMAND}
                -DPANTA_GMSH_SOURCE_DIR=<SOURCE_DIR>
                "-DPANTA_GMSH_PATCH=${_gmsh_compat_patch}"
                "-DGIT_EXECUTABLE=${GIT_EXECUTABLE}"
                -P "${CMAKE_CURRENT_LIST_DIR}/gmsh-occt8-compat.cmake"
  CMAKE_ARGS -DCMAKE_BUILD_TYPE=Release
             ${PANTA_SDK_PLATFORM_CMAKE_ARGS}
             -DCMAKE_PREFIX_PATH=${PANTA_GMSH_OCCT_ROOT}
             -DCMAKE_INSTALL_PREFIX=${PANTA_GMSH_INSTALL_DIR}
             -DCMAKE_INSTALL_RPATH=${_gmsh_install_rpath}
             -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=OFF
             -DCMAKE_BUILD_RPATH_USE_ORIGIN=ON
             -DGMSH_RELEASE=ON
             -DDEFAULT=OFF
             -DENABLE_BUILD_SHARED=ON
             -DENABLE_MESH=ON
             -DENABLE_PARSER=ON
             -DENABLE_HXT=ON
             -DENABLE_EIGEN=ON
             -DENABLE_TINYOBJLOADER=ON
             -DENABLE_OCC=ON
             -DENABLE_OCC_CAF=OFF
             -DENABLE_NETGEN=OFF
             -DENABLE_FLTK=OFF
             -DENABLE_GRAPHICS=OFF
             -DENABLE_POST=OFF
             -DENABLE_TESTS=OFF
             -DENABLE_OS_SPECIFIC_INSTALL=OFF
             -DENABLE_OPENMP=OFF
  BUILD_COMMAND ${CMAKE_COMMAND} --build . --config Release --target shared
  INSTALL_COMMAND ${CMAKE_COMMAND} --install . --config Release
  COMMAND ${CMAKE_COMMAND} -E make_directory
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/LICENSE.txt
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh/LICENSE.txt"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/contrib/hxt/LICENSE.txt
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh/HXT-LICENSE.txt"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/contrib/eigen/COPYING.MPL2
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh/Eigen-COPYING.MPL2"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/contrib/eigen/COPYING.LGPL
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh/Eigen-COPYING.LGPL"
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          <SOURCE_DIR>/contrib/tinyobjloader/LICENSE
          "${PANTA_GMSH_INSTALL_DIR}/share/licenses/Gmsh/tinyobjloader-LICENSE"
  USES_TERMINAL_DOWNLOAD TRUE
  USES_TERMINAL_BUILD TRUE)

file(WRITE "${CMAKE_BINARY_DIR}/gmsh-panta-sdk.json"
  "{\n  \"name\": \"gmsh\",\n  \"version\": \"${PANTA_GMSH_VERSION}\",\n  \"triple\": \"${PANTA_SDK_TRIPLE}\",\n  \"source\": {\"url\": \"${PANTA_GMSH_SOURCE_URL}\", \"sha256\": \"${PANTA_GMSH_SOURCE_SHA256}\"},\n  \"compat_patch_sha256\": \"${_gmsh_compat_sha256}\",\n  \"requires\": {\"occt\": \"${PANTA_GMSH_OCCT_VERSION}\", \"cmake_target\": \"gmsh::shared\"},\n  \"options\": {\"DEFAULT\": false, \"BUILD_SHARED\": true, \"MESH\": true, \"PARSER\": true, \"HXT\": true, \"EIGEN\": true, \"TETGEN_BR\": true, \"TINYOBJLOADER\": true, \"OCC\": true, \"OCC_CAF\": false, \"NETGEN\": false, \"FLTK\": false, \"GRAPHICS\": false, \"POST\": false, \"TESTS\": false},\n  \"license_files\": [\"share/licenses/Gmsh/LICENSE.txt\", \"share/licenses/Gmsh/HXT-LICENSE.txt\", \"share/licenses/Gmsh/Eigen-COPYING.MPL2\", \"share/licenses/Gmsh/Eigen-COPYING.LGPL\", \"share/licenses/Gmsh/tinyobjloader-LICENSE\"],\n  \"license\": \"Gmsh GPL-2.0-or-later with upstream named-library linking exception; HXT GPL-2.0-or-later with Gmsh exception; Eigen uses the included MPL2 and LGPL license texts; tinyobjloader MIT; OCCT LGPL-2.1 with OCCT exception via paired SDK\"\n}\n")
ExternalProject_Add_Step(
  gmsh_sdk panta_metadata
  COMMAND ${CMAKE_COMMAND} -E copy_if_different
          "${CMAKE_BINARY_DIR}/gmsh-panta-sdk.json"
          "${PANTA_GMSH_INSTALL_DIR}/panta-sdk.json"
  DEPENDEES install)
