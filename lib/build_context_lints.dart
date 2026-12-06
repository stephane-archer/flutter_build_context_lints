import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/avoid_async_build_context_parameters.dart';
import 'src/avoid_storing_build_contexts.dart';

/// The entry point the analysis server loads.
final plugin = BuildContextLintsPlugin();

class BuildContextLintsPlugin extends Plugin {
  @override
  String get name => 'build_context_lints';

  @override
  void register(PluginRegistry registry) {
    registry
      ..registerLintRule(AvoidAsyncBuildContextParameters())
      ..registerLintRule(AvoidStoringBuildContexts());
  }
}
