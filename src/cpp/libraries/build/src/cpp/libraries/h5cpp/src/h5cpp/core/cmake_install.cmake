# Install script for directory: C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core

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
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/h5cpp/core" TYPE FILE FILES
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/object_handle.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/windows.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/types.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/path.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/iterator_config.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/iterator.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/object_id.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/hdf5_capi.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/version.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/variable_length_string.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/fixed_length_string.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/filesystem.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/with_boost.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/core/utilities.hpp"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/core/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
