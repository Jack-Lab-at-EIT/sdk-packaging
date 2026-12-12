file(STRINGS "${GMSH_BINARY_DIR}/src/common/GmshConfig.h"
     _gmsh_openmp REGEX "^#define GMSH_CONFIG_OPTIONS .* OpenMP( |\")")
if(NOT _gmsh_openmp)
  message(FATAL_ERROR "Gmsh was configured without the requested OpenMP support")
endif()

if(GMSH_REQUIRES_GOMP)
  foreach(_language IN ITEMS C CXX)
    file(STRINGS "${GMSH_BINARY_DIR}/CMakeCache.txt" _gmsh_gomp
         REGEX "^OpenMP_${_language}_LIB_NAMES:STRING=gomp(;|$)")
    if(NOT _gmsh_gomp)
      message(FATAL_ERROR "Gmsh Linux SDK requires GNU OpenMP for ${_language}")
    endif()
  endforeach()
endif()
