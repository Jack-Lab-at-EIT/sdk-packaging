cmake_minimum_required(VERSION 3.22)
project(gmsh_sdk_smoke LANGUAGES CXX)

if(NOT IS_DIRECTORY "${PSDK_ROOT}")
  message(FATAL_ERROR "Set PSDK_ROOT to the relocated SDK pair")
endif()
find_package(OpenCASCADE 8.0.2 EXACT CONFIG REQUIRED PATHS "${PSDK_ROOT}" NO_DEFAULT_PATH)
find_package(gmsh CONFIG REQUIRED PATHS "${PSDK_ROOT}" NO_DEFAULT_PATH)

option(PSDK_EXPECT_GMSH_OPENMP "Require OpenMP in the relocated Gmsh SDK" OFF)
add_executable(gmsh_sdk_smoke main.cpp)
target_compile_definitions(gmsh_sdk_smoke PRIVATE
  PSDK_EXPECT_GMSH_OPENMP=$<BOOL:${PSDK_EXPECT_GMSH_OPENMP}>)
target_compile_features(gmsh_sdk_smoke PRIVATE cxx_std_20)
target_include_directories(gmsh_sdk_smoke SYSTEM PRIVATE "${OpenCASCADE_INCLUDE_DIR}")
target_link_libraries(gmsh_sdk_smoke PRIVATE gmsh::shared TKPrim TKBRep TKMath TKernel)
enable_testing()
add_test(NAME sdk.cad_to_tet4 COMMAND gmsh_sdk_smoke)
set_tests_properties(sdk.cad_to_tet4 PROPERTIES TIMEOUT 60)
