set(_WASM_TOOLS_DIR "${CMAKE_CURRENT_LIST_DIR}")

function(configure_wasm_hdf5_tools)
  if(NOT HDF5_BUILD_TOOLS)
    return()
  endif()

  include("${_WASM_TOOLS_DIR}/plugin_symbols.cmake")

  set(HDF5_TOOLS
    h5dump h5repack h5diff h5ls h5stat h5copy h5mkgrp h5repart
    h5jam h5unjam h5clear h5debug h5format_convert h5perf_serial h5watch
  )
  list(APPEND HDF5_PLUGIN_SYMBOLS main)
  format_exported_functions(HDF5_PLUGIN_SYMBOLS HDF5_PLUGIN_SYMBOLS_STRING)

  foreach(tool ${HDF5_TOOLS})
    if(TARGET ${tool})
      target_link_options(${tool} PRIVATE
        -sALLOW_MEMORY_GROWTH=1
        -sALLOW_TABLE_GROWTH=1
        -sMAIN_MODULE=1
        -Wl,--allow-multiple-definition
        -sENVIRONMENT=node
        "--pre-js=${_WASM_TOOLS_DIR}/env-setup.js"
      )
    endif()
  endforeach()
  message(STATUS "Added Emscripten linker options to HDF5 tools")
endfunction()

cmake_language(DEFER DIRECTORY "${CMAKE_SOURCE_DIR}" CALL configure_wasm_hdf5_tools)