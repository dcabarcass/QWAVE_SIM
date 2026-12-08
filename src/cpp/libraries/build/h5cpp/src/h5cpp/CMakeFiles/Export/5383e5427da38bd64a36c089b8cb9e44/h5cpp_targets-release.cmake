#----------------------------------------------------------------
# Generated CMake target import file for configuration "Release".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "h5cpp::h5cpp" for configuration "Release"
set_property(TARGET h5cpp::h5cpp APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(h5cpp::h5cpp PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CXX"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libh5cpp.a"
  )

list(APPEND _cmake_import_check_targets h5cpp::h5cpp )
list(APPEND _cmake_import_check_files_for_h5cpp::h5cpp "${_IMPORT_PREFIX}/lib/libh5cpp.a" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
