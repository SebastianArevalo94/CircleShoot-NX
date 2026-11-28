cmake_minimum_required(VERSION 3.13)

project(zuma-switch LANGUAGES C CXX)

if(NOT NINTENDO_SWITCH)
	message(FATAL_ERROR
		"Zuma-Switch only builds for the Nintendo Switch.\n"
		"Configure it with devkitPro's aarch64-none-elf-cmake (see scripts/build.sh).")
endif()

if(NOT CMAKE_BUILD_TYPE)
	set(CMAKE_BUILD_TYPE Release)
endif()

set(APP_TITLE   "Zuma Deluxe" CACHE STRING "Title shown in the Homebrew Menu")
set(APP_AUTHOR  "Sebastian" CACHE STRING "Author shown in the Homebrew Menu")
set(APP_VERSION "1.0.0" CACHE STRING "Version shown in the Homebrew Menu")
set(APP_ICON "${PROJECT_SOURCE_DIR}/icon.jpg" CACHE FILEPATH "256x256 JPEG icon shown in the Homebrew Menu")

# --- libopenmpt (needed for the game's MO3 music) ---------------------------
# devkitPro doesn't ship it; scripts/build-libopenmpt.sh builds it into deps/.
set(OPENMPT_PREFIX "${PROJECT_SOURCE_DIR}/deps/libopenmpt" CACHE PATH "libopenmpt install prefix")
set(OpenMPT_INCLUDE_DIR "${OPENMPT_PREFIX}/include" CACHE PATH "")
set(OpenMPT_LIBRARY "${OPENMPT_PREFIX}/lib/libopenmpt.a" CACHE FILEPATH "")
if(NOT EXISTS "${OpenMPT_LIBRARY}")
	message(FATAL_ERROR
		"libopenmpt not found at ${OpenMPT_LIBRARY}.\n"
		"Run scripts/build-libopenmpt.sh first (scripts/build.sh does it for you).")
endif()

find_package(Threads REQUIRED)
find_package(ZLIB REQUIRED)
find_package(JPEG REQUIRED)
find_package(PNG REQUIRED)
find_package(SDL2 REQUIRED)

# --- SDL-Mixer-X (vendored audio library) -----------------------------------
set(SDL_MIXER_X_STATIC ON  CACHE BOOL "" FORCE)
set(SDL_MIXER_X_SHARED OFF CACHE BOOL "" FORCE)
set(USE_OGG_VORBIS_STB OFF CACHE BOOL "" FORCE)
set(USE_MIDI    OFF CACHE BOOL "" FORCE)
set(USE_MODPLUG OFF CACHE BOOL "" FORCE)
set(USE_XMP     OFF CACHE BOOL "" FORCE)
set(USE_OPUS    OFF CACHE BOOL "" FORCE)
set(USE_DRFLAC  OFF CACHE BOOL "" FORCE)
set(USE_PXTONE  OFF CACHE BOOL "" FORCE)
set(USE_OPENMPT ON  CACHE BOOL "" FORCE)
add_subdirectory(src/SexyAppFramework/sound/SDL-Mixer-X)

# --- Flat framework includes ------------------------------------------------
# The game code includes framework headers as <SexyAppFramework/Name.h>, while
# the framework keeps them in subfolders. Generate one forwarding header per
# framework header so both layouts work without symlinks.
set(FLAT_INCLUDE_DIR "${CMAKE_BINARY_DIR}/flat-include")
file(GLOB_RECURSE FRAMEWORK_HEADERS
	"${PROJECT_SOURCE_DIR}/src/SexyAppFramework/*.h")
list(FILTER FRAMEWORK_HEADERS EXCLUDE REGEX "/(platform|sound/SDL-Mixer-X|glad)/")
foreach(header IN LISTS FRAMEWORK_HEADERS)
	get_filename_component(name "${header}" NAME)
	set(forward "${FLAT_INCLUDE_DIR}/SexyAppFramework/${name}")
	set(content "#include \"${header}\"\n")
	if(EXISTS "${forward}")
		file(READ "${forward}" old)
	else()
		set(old "")
	endif()
	if(NOT old STREQUAL content)
		file(WRITE "${forward}" "${content}")
	endif()
endforeach()

# --- Game -------------------------------------------------------------------
file(GLOB SOURCES
	src/CircleShoot/*.cpp
	src/SexyAppFramework/*.cpp
	src/SexyAppFramework/graphics/*.cpp
	src/SexyAppFramework/imagelib/*.cpp
	src/SexyAppFramework/misc/*.cpp
	src/SexyAppFramework/paklib/*.cpp
	src/SexyAppFramework/sound/*.cpp
	src/SexyAppFramework/widget/*.cpp
	src/SexyAppFramework/fcaseopen/*.c
	src/SexyAppFramework/platform/switch/*.cpp
)

add_executable(zuma-switch ${SOURCES})

target_compile_features(zuma-switch PRIVATE cxx_std_20)

target_include_directories(zuma-switch PRIVATE
	${PROJECT_SOURCE_DIR}/src/SexyAppFramework/platform/switch
	${PROJECT_SOURCE_DIR}/src
	${PROJECT_SOURCE_DIR}/src/SexyAppFramework
	${FLAT_INCLUDE_DIR}
	${PROJECT_SOURCE_DIR}/src/SexyAppFramework/sound/SDL-Mixer-X/include
	${SDL2_INCLUDE_DIRS}
)

target_compile_definitions(zuma-switch PRIVATE
	IMG_DOWNSCALE=1
	RELEASEFINAL # disable the game's debug commands
)

target_link_libraries(zuma-switch PRIVATE
	SDL2_mixer_ext_Static
	${OpenMPT_LIBRARY}
	mpg123
	vorbisfile vorbis ogg
	PNG::PNG
	JPEG::JPEG
	ZLIB::ZLIB
	SDL2::SDL2main
	SDL2::SDL2
	Threads::Threads
	GLESv2 EGL glapi drm_nouveau
)

nx_generate_nacp(zuma-switch.nacp
	NAME    "${APP_TITLE}"
	AUTHOR  "${APP_AUTHOR}"
	VERSION "${APP_VERSION}"
)

nx_create_nro(zuma-switch
	NACP zuma-switch.nacp
	ICON ${APP_ICON}
)
