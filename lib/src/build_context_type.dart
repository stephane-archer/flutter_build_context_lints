import 'package:analyzer/dart/element/type.dart';

final _frameworkLibrary = Uri.parse(
  'package:flutter/src/widgets/framework.dart',
);

/// Whether [type] is Flutter's `BuildContext` or a subtype of it, such as
/// `Element`, nullable or not.
///
/// A type parameter counts when its bound does.
bool isBuildContextType(DartType? type) => switch (type) {
  InterfaceType() => [type, ...type.allSupertypes].any(_isBuildContext),
  TypeParameterType(:final bound) => isBuildContextType(bound),
  _ => false,
};

bool _isBuildContext(InterfaceType type) =>
    type.element.name == 'BuildContext' &&
    type.element.library.uri == _frameworkLibrary;
