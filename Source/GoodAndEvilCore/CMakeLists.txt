cmake_minimum_required(VERSION 3.16)
project(GoodAndEvilCore LANGUAGES CXX)

add_library(GoodAndEvilCore
    src/SaveStore.cpp
    src/GestureRecognizer.cpp
    src/InputIntent.cpp
    src/InputDeviceState.cpp
)
target_include_directories(GoodAndEvilCore PUBLIC include)
target_compile_features(GoodAndEvilCore PUBLIC cxx_std_17)

if(MSVC)
    target_compile_options(GoodAndEvilCore PRIVATE /W4 /permissive-)
else()
    target_compile_options(GoodAndEvilCore PRIVATE -Wall -Wextra -Wpedantic)
endif()

include(CTest)
if(BUILD_TESTING)
    add_executable(GoodAndEvilCoreTests tests/SaveStoreTests.cpp)
    target_link_libraries(GoodAndEvilCoreTests PRIVATE GoodAndEvilCore)
    add_test(NAME GoodAndEvilCoreTests COMMAND GoodAndEvilCoreTests)

    add_executable(GestureRecognizerTests tests/GestureRecognizerTests.cpp)
    target_link_libraries(GestureRecognizerTests PRIVATE GoodAndEvilCore)
    add_test(NAME GestureRecognizerTests COMMAND GestureRecognizerTests)

    add_executable(InputIntentTests tests/InputIntentTests.cpp)
    target_link_libraries(InputIntentTests PRIVATE GoodAndEvilCore)
    add_test(NAME InputIntentTests COMMAND InputIntentTests)

    add_executable(InputDeviceStateTests tests/InputDeviceStateTests.cpp)
    target_link_libraries(InputDeviceStateTests PRIVATE GoodAndEvilCore)
    add_test(NAME InputDeviceStateTests COMMAND InputDeviceStateTests)

    add_executable(InputTuningTests tests/InputTuningTests.cpp)
    target_link_libraries(InputTuningTests PRIVATE GoodAndEvilCore)
    add_test(NAME InputTuningTests COMMAND InputTuningTests)

    add_executable(VehicleInputTests tests/VehicleInputTests.cpp)
    target_link_libraries(VehicleInputTests PRIVATE GoodAndEvilCore)
    add_test(NAME VehicleInputTests COMMAND VehicleInputTests)
endif()
