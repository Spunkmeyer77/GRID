cmake_minimum_required(VERSION 3.22)

# must come before project(), or CMake ignores it and uses the build machine's macOS
set(CMAKE_OSX_DEPLOYMENT_TARGET "10.13" CACHE STRING "Minimum macOS version")

project(GRID VERSION 0.9.5)

# shown in the About window
string(TIMESTAMP TSEQ_BUILD_DATE "%d %b %Y" UTC)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# JUCE: use a local checkout if -DJUCE_DIR=... is given, otherwise download it
if(DEFINED JUCE_DIR)
    add_subdirectory(${JUCE_DIR} JUCE)
else()
    include(FetchContent)
    FetchContent_Declare(JUCE
        GIT_REPOSITORY https://github.com/juce-framework/JUCE.git
        GIT_TAG 8.0.9
        GIT_SHALLOW TRUE)
    FetchContent_MakeAvailable(JUCE)
endif()

if(APPLE)
    set(TSEQ_FORMATS AU VST3)
elseif(WIN32)
    set(TSEQ_FORMATS VST3)
else()
    set(TSEQ_FORMATS VST3 LV2)
endif()

# Copy the built plug-ins into the user's plug-in folders (turned off on the build servers)
option(TSEQ_COPY_PLUGINS "Copy plug-ins to the plug-in folders after building" ON)

# An instrument with MIDI out: loads on an instrument/MIDI track in every host. Notes go to the
# host's MIDI out and/or straight to a MIDI port picked in the plug-in.
juce_add_plugin(GRID
    COMPANY_NAME "Transistor Labs"
    PLUGIN_MANUFACTURER_CODE Tcro
    PLUGIN_CODE TSeq
    FORMATS ${TSEQ_FORMATS}
    LV2URI "urn:transistorlabs:grid"
    PRODUCT_NAME "GRID"
    BUNDLE_ID com.transistorlabs.grid
    IS_SYNTH TRUE
    NEEDS_MIDI_INPUT TRUE
    NEEDS_MIDI_OUTPUT TRUE
    IS_MIDI_EFFECT FALSE
    EDITOR_WANTS_KEYBOARD_FOCUS FALSE
    AU_MAIN_TYPE kAudioUnitType_MusicDevice
    VST3_CATEGORIES Instrument Drum
    MICROPHONE_PERMISSION_ENABLED FALSE
    COPY_PLUGIN_AFTER_BUILD ${TSEQ_COPY_PLUGINS})

# the manual travels inside the plug-in: the About window's OPEN THE MANUAL opens this copy
juce_add_binary_data(GRIDData SOURCES "docs/GRID Manual.pdf" assets/brand/tl_logo_ink.svg)

target_sources(GRID PRIVATE
    Source/PluginProcessor.cpp
    Source/PluginEditor.cpp)

target_compile_definitions(GRID PUBLIC
    JUCE_WEB_BROWSER=0
    JUCE_USE_CURL=0
    JUCE_VST3_CAN_REPLACE_VST2=0
    TSEQ_BUILD_DATE="${TSEQ_BUILD_DATE}")

target_link_libraries(GRID
    PRIVATE
        GRIDData
        juce::juce_audio_utils
    PUBLIC
        juce::juce_recommended_config_flags
        juce::juce_recommended_lto_flags
        juce::juce_recommended_warning_flags)

# Optional: headless test app (sequencer timing, swing, pattern queueing, recording, learn, state, editor snapshot)
option(TSEQ_BUILD_TESTS "Build the plugin test app" OFF)
if(TSEQ_BUILD_TESTS)
    juce_add_console_app(GRIDTest PRODUCT_NAME "GRIDTest")
    target_sources(GRIDTest PRIVATE tools/plugin_test.cpp Source/PluginProcessor.cpp Source/PluginEditor.cpp)
    target_compile_definitions(GRIDTest PRIVATE
        JucePlugin_Name="GRID" JucePlugin_VersionString="${PROJECT_VERSION}" JUCE_WEB_BROWSER=0 JUCE_USE_CURL=0
        TSEQ_BUILD_DATE="${TSEQ_BUILD_DATE}")
    target_link_libraries(GRIDTest PRIVATE GRIDData juce::juce_audio_utils juce::juce_recommended_config_flags)
endif()
