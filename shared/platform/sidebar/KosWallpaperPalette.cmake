# Explicit host integration. The Kos.Ui QML module has no D-Bus dependency.
function(kos_add_wallpaper_palette target)
    find_package(Qt6 6.8 REQUIRED COMPONENTS DBus)
    set(dir "${CMAKE_CURRENT_FUNCTION_LIST_DIR}")
    target_sources(${target} PRIVATE "${dir}/KosWallpaperPalette.cpp" "${dir}/KosWallpaperPalette.h")
    target_include_directories(${target} PRIVATE "${dir}")
    target_link_libraries(${target} PRIVATE Qt6::DBus)
endfunction()
