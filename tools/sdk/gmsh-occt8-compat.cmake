# Apply the pinned source patch outside the SDK packaging repository.
get_filename_component(_source_parent "${PANTA_GMSH_SOURCE_DIR}" DIRECTORY)
set(_apply "${CMAKE_COMMAND}" -E env
    --unset=GIT_DIR --unset=GIT_WORK_TREE --unset=GIT_INDEX_FILE
    "GIT_CEILING_DIRECTORIES=${_source_parent}"
    "${GIT_EXECUTABLE}" -c core.autocrlf=false apply --whitespace=error)
execute_process(
  COMMAND ${_apply} --reverse --check "${PANTA_GMSH_PATCH}"
  WORKING_DIRECTORY "${PANTA_GMSH_SOURCE_DIR}"
  RESULT_VARIABLE _already_applied
  OUTPUT_QUIET ERROR_QUIET)
if(NOT _already_applied EQUAL 0)
  execute_process(
    COMMAND ${_apply} "${PANTA_GMSH_PATCH}"
    WORKING_DIRECTORY "${PANTA_GMSH_SOURCE_DIR}"
    COMMAND_ERROR_IS_FATAL ANY)
endif()
