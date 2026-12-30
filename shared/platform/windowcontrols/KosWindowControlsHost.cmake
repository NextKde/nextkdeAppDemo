# Register only on a host QML module. Keep the optional protocol outside
# qmlcachegen so non-NextKde hosts start with the same fallback.
function(kos_add_window_controls target)
    set(dir "${CMAKE_CURRENT_FUNCTION_LIST_DIR}")
    set_source_files_properties("${dir}/KosWindowControlsHost.qml" PROPERTIES
        QT_RESOURCE_ALIAS "qml/KosWindowControlsHost.qml")
    qt_target_qml_sources(${target} QML_FILES "${dir}/KosWindowControlsHost.qml")
    qt_add_resources(${target} kos_window_controls_platform PREFIX "/kos/platform"
        BASE "${dir}" FILES "${dir}/NativeWindowControls.qml")
endfunction()
