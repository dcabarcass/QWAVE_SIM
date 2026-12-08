CXX = g++
CC = gcc
CXXFLAGS = -std=c++20 -Wall -Wextra -O2
TARGET = numeric.exe
BUILD_DIR = src/cpp/libraries/build
H5CPP_DIR = src/cpp/libraries/h5cpp
H5CPP_LIB = $(BUILD_DIR)/lib/libh5cpp.a
H5CPP_CXXFLAGS = -Isrc/cpp/libraries/h5cpp/src $(shell pkg-config --cflags hdf5_hl)
H5CPP_LIBS = $(shell pkg-config --libs hdf5_hl zlib) -lsz
export PATH := /ucrt64/bin:$(PATH)

SOURCES = src/cpp/main.cpp src/cpp/utils.cpp
OBJECTS = $(SOURCES:.cpp=.o)

.PHONY: all clean h5cpp

all: $(TARGET)

$(TARGET): $(OBJECTS) h5cpp
	$(CXX) $(CXXFLAGS) $(OBJECTS) $(H5CPP_LIB) $(H5CPP_LIBS) -o $@

%.o: %.cpp src/headers/headers.h
	$(CXX) $(CXXFLAGS) $(H5CPP_CXXFLAGS) -c $< -o $@

h5cpp:
	cmake -S $(H5CPP_DIR) -B $(BUILD_DIR) -G "MinGW Makefiles" -DH5CPP_CONAN=DISABLE -DH5CPP_BUILD_SHARED=OFF -DH5CPP_BUILD_DOCS=OFF -DH5CPP_DISABLE_TESTS=ON -DH5CPP_BUILD_EXAMPLES=OFF
	cmake --build $(BUILD_DIR) --target h5cpp

clean:
	cmake -E rm -f $(TARGET) $(OBJECTS)