# Install script for directory: C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node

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
  file(INSTALL DESTINATION "${CMAKE_INSTALL_PREFIX}/include/h5cpp/node" TYPE FILE FILES
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/dataset.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/group_view.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/group.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/link_view.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/link.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/node.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/node_iterator.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/link_iterator.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/node_view.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/functions.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/types.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/virtual_dataset.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/chunked_dataset.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/recursive_node_iterator.hpp"
    "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/h5cpp/src/h5cpp/node/recursive_link_iterator.hpp"
    )
endif()

string(REPLACE ";" "\n" CMAKE_INSTALL_MANIFEST_CONTENT
       "${CMAKE_INSTALL_MANIFEST_FILES}")
if(CMAKE_INSTALL_LOCAL_ONLY)
  file(WRITE "C:/Users/Daniel/Documents/Code/Mixed/QWAVE_SIM/src/cpp/libraries/build/src/cpp/libraries/h5cpp/src/h5cpp/node/install_local_manifest.txt"
     "${CMAKE_INSTALL_MANIFEST_CONTENT}")
endif()
