include(CMakeFindDependencyMacro)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_LIST_DIR}")
if(CMAKE_VERSION VERSION_LESS 3.19)
    list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_LIST_DIR}/hdf5")
endif()

#
# add some additional information via cached variables
#

set(H5CPP_MPI_ENABLED OFF CACHE BOOL "h5cpp was built with MPI support")
set(H5CPP_SWMR_ENABLED ON CACHE BOOL "h5cpp was built with SMWR support")
set(H5CPP_VDS_ENABLED ON CACHE BOOL "h5cpp was built with VDS support")
set(H5CPP_BOOST_ENABLED OFF CACHE BOOL "h5cpp was built against boost")

#
# checking for the Boost library
#
if(H5CPP_BOOST_ENABLED)
  set(BOOST_COMPONENTS)

  if(NOT TARGET Boost::filesystem)
    list(APPEND BOOST_COMPONENTS filesystem)
  endif()

  if(NOT TARGET Boost::system)
    list(APPEND BOOST_COMPONENTS system)
  endif()
  find_dependency(Boost ${BOOST_VERSION} ${BOOST_EXACT} COMPONENTS ${BOOST_COMPONENTS})
  if(NOT Boost_FOUND)
    message(FATAL_ERROR "Could not find Boost filesystem library - cannot load h5cpp targets")
  endif()

endif()

find_dependency(Threads)
find_package(SZIP) # optional dependency so use find_package
find_dependency(ZLIB)

#
# checking for hdf5
#
set(HDF5_PREFER_PARALLEL OFF)
find_dependency(HDF5 2.2.0 EXACT COMPONENTS C HL)

if(H5CPP_MPI_ENABLED AND (NOT HDF5_IS_PARALLEL))
    message(FATAL_ERROR "HDF5 library with MPI support required!")
endif()

#
# load targets
#
include(${CMAKE_CURRENT_LIST_DIR}/h5cpp_targets.cmake)
