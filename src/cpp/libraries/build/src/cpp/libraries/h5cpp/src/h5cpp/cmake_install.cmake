# Install script for directory: C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp

# Set the install prefix
if(NOT DEFINED CMAKE_INSTALL_PREFIX)
  set(CMAKE_INSTALL_PREFIX "C:/Program Files (x86)/QWAVE_SIM")
endif()
string(REGEX REPLACE "/$" "" CMAKE_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")

# Set the install configuration name.
if(NOT DEFINED CMAKE_INSTALL_CONFIG_NAME)
  if(BUILD_TYPE)
    string(REGEX REPLACE "^[^A-Za-z0-9_]+" ""
           CMAKE_INSTALL_CONFIG_NAME "${BUILD_TYPE}")
  else()
    set(CMAKE_INSTALL_CONFIG_NAME "Release")
  endif()
  message(STATUS "Install configuration: \"${CMAKE_INSTALL_CONFIG_NAME}\"")
endif()

# Set the component getting installed.
if(NOT CMAKE_INSTALL_COMPONENT)
  if(COMPONENT)
    message(STATUS "Install component: \"${COMPONENT}\"")
    set(CMAKE_INSTALL_COMPONENT "${COMPONENT}")
  else()
    set(CMAKE_INSTALL_COMPONENT)
  endif()
endif()

# Is this installation the result of a crosscompile?
if(NOT DEFINED CMAKE_CROSSCOMPILING)
  set(CMAKE_CROSSCOMPILING "FALSE")
endif()

# Set path to fallback-tool for dependency-resolution.
if(NOT DEFINED CMAKE_OBJDUMP)
  set(CMAKE_OBJDUMP "C:/msys64/ucrt64/bin/objdump.exe")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/h5cpp" TYPE FILE FILES
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/hdf5.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/h5cpp.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/nexus.hpp"
    )
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "Unspecified" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib" TYPE STATIC_LIBRARY FILES "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/lib/libh5cpp.a")
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "development" OR NOT CMAKE_INSTALL_COMPONENT)
  if(EXISTS "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8/h5cpp_targets.cmake")
    file(DIFFERENT _cmake_export_file_changed FILES
         "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8/h5cpp_targets.cmake"
         "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/CMakeFiles/Export/5383e5427da38bd64a36c089b8cb9e44/h5cpp_targets.cmake")
    if(_cmake_export_file_changed)
      file(GLOB _cmake_old_config_files "$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8/h5cpp_targets-*.cmake")
      if(_cmake_old_config_files)
        string(REPLACE ";" ", " _cmake_old_config_files_text "${_cmake_old_config_files}")
        message(STATUS "Old export file \"$ENV{DESTDIR}${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8/h5cpp_targets.cmake\" will be replaced.  Removing files [${_cmake_old_config_files_text}].")
        unset(_cmake_old_config_files_text)
        file(REMOVE ${_cmake_old_config_files})
      endif()
      unset(_cmake_old_config_files)
    endif()
    unset(_cmake_export_file_changed)
  endif()
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8" TYPE FILE FILES "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/CMakeFiles/Export/5383e5427da38bd64a36c089b8cb9e44/h5cpp_targets.cmake")
  if(CMAKE_INSTALL_CONFIG_NAME MATCHES "^([Rr][Ee][Ll][Ee][Aa][Ss][Ee])$")
    file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/cmake/h5cpp-0.8" TYPE FILE FILES "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/CMakeFiles/Export/5383e5427da38bd64a36c089b8cb9e44/h5cpp_targets-release.cmake")
  endif()
endif()

if(CMAKE_INSTALL_COMPONENT STREQUAL "development" OR NOT CMAKE_INSTALL_COMPONENT)
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/lib/pkgconfig" TYPE FILE FILES "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/h5cpp.pc")
endif()

if(NOT CMAKE_INSTALL_LOCAL_ONLY)
  # Include the install script for each subdirectory.
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/contrib/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/core/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/attribute/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/dataspace/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/datatype/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/error/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/file/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/filter/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/node/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/property/cmake_install.cmake")
  include("C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/utilities/cmake_install.cmake")

endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
