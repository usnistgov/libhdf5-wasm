// Set up environment variables from process.env for Emscripten
var Module = typeof Module !== 'undefined' ? Module : {};

// Hook into Module initialization to set up environment
Module['preRun'] = Module['preRun'] || [];
Module['preRun'].push(function() {
  if (typeof process === 'undefined') {
    return;
  }

  var defaultPluginPath = null;
  var path = require('path');

  try {
    var searchPaths = [process.cwd()];
    if (typeof __dirname !== 'undefined') {
      searchPaths.push(__dirname);
    }
    var packageJsonPath = require.resolve('h5wasm-plugins/package.json', {
      paths: searchPaths
    });
    defaultPluginPath = path.join(path.dirname(packageJsonPath), 'plugins');
  } catch (error) {
    if (error.code !== 'MODULE_NOT_FOUND') {
      throw error;
    }
  }

  var pluginPath =
    (process.env && process.env.HDF5_PLUGIN_PATH) || defaultPluginPath;

  if (pluginPath) {
    if (typeof ENV !== 'undefined') {
      ENV['HDF5_PLUGIN_PATH'] = pluginPath;
    }

    if (process.env) {
      process.env.HDF5_PLUGIN_PATH = pluginPath;
    }
  }
});

