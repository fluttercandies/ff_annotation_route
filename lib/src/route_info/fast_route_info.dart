import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:ff_annotation_route_core/ff_annotation_route_core.dart';

import '/src/arg/args.dart';
import 'route_info_base.dart';

class FastRouteInfo extends RouteInfoBase {
  FastRouteInfo({
    required super.ffRoute,
    required super.className,
    this.routePath,
    required this.classDeclaration,
    required super.fileInfo,
  }) : constructors = classDeclaration.body.members
           .whereType<ConstructorDeclaration>()
           .toList(),
       fields = classDeclaration.body.members
           .whereType<FieldDeclaration>()
           .toList();

  final List<ConstructorDeclaration> constructors;
  final List<FieldDeclaration> fields;

  final String? routePath;
  final Map<String?, List<String>> constructorsMap = <String?, List<String>>{};
  final ClassDeclaration classDeclaration;

  @override
  String? get constructorsString {
    if (constructorsMap.isNotEmpty) {
      String temp = '';
      constructorsMap.forEach((String? key, List<String> value) {
        temp += '\n /// \n /// $key : $value';
      });
      return temp;
    }

    return null;
  }

  @override
  String get constructor {
    final String arguments = Args().isGoRouterOutputTemplate
        ? 'Map<String, dynamic> safeArguments'
        : '';
    // remove private constructor
    constructors.removeWhere((element) => element.name?.toString() == '_');
    if (constructors.isNotEmpty) {
      if (constructors.length > 1) {
        String switchCase = '';
        String defaultCtor = '';
        for (final ConstructorDeclaration rawConstructor in constructors) {
          final String ctorName = rawConstructor.name?.toString() ?? '';
          if (ctorName.isEmpty) {
            defaultCtor =
                '''
case '':
default:
return ${getConstructorString(rawConstructor)};
''';
          } else {
            switchCase +=
                '''
              case '$ctorName':
              return ${getConstructorString(rawConstructor)};
           ''';
          }

          // keyValues +=
          //     '\'${rawConstructor.name ?? ''}\': ${getConstructorString(rawConstructor)}';
          // keyValues += ',';
        }

        switchCase += defaultCtor;

        switchCase =
            '''
         (){
      final String ctorName =
              safeArguments[constructorName${Args().argumentsIsCaseSensitive ? '' : '.toLowerCase()'}]?.toString() ?? '';
         switch (ctorName) {
            $switchCase
          }
         }
        ''';

        return switchCase;
      } else {
        return ' ($arguments) =>  ${getConstructorString(constructors.first)}';
      }
    }
    return '($arguments) =>$classNameConflictPrefixText$className()';
  }

  String getIsOptional(
    String name,
    FormalParameter parameter,
    ConstructorDeclaration rawConstructor,
  ) {
    String value =
        'safeArguments'
        '[\'${Args().argumentsIsCaseSensitive ? name : name.toLowerCase()}\']';

    final String type = getParameterType(name, parameter, rawConstructor);

    value = 'asT<$type>($value';

    final Object? defaultValue = _defaultValue(parameter);
    if (defaultValue != null) {
      value += ',$defaultValue';
    }

    value += ',)';
    if (Args().enableNullSafety && !type.endsWith('?')) {
      value += '!';
    }

    if (!parameter.isPositional) {
      value = '$name:$value';
    }
    return value;
  }

  String getConstructorString(ConstructorDeclaration rawConstructor) {
    String constructorString = '';

    constructorString = getConstructor(rawConstructor);

    constructorString += '(';
    bool hasParameters = false;

    //final List<FormalParameter> optionals = <FormalParameter>[];

    for (final FormalParameter item in rawConstructor.parameters.parameters) {
      final String? name = item.name?.toString();
      if (name != null) {
        hasParameters = true;
        if (item.isOptional || item.isRequiredNamed) {
          constructorString += getIsOptional(name, item, rawConstructor);
          // if (!item.isRequired) {
          //   optionals.add(item);
          // }
        } else {
          final String type = getParameterType(name, item, rawConstructor);

          constructorString +=
              'asT<$type>(safeArguments[\''
              '${Args().argumentsIsCaseSensitive ? name : name.toLowerCase()}'
              '\'],)';
          if (Args().enableNullSafety && !type.endsWith('?')) {
            constructorString += '!';
          }
        }

        constructorString += ',';
      }
    }

    constructorString += ')';
    if (!hasParameters) {
      constructorsMap[getConstructor(rawConstructor)] ??= <String>[];
    }

    if (rawConstructor.constKeyword != null && !hasParameters) {
      constructorString = 'const $constructorString';
    }
    return constructorString;
  }

  String getParameterType(
    String name,
    FormalParameter parameter,
    ConstructorDeclaration rawConstructor,
  ) {
    String? typeString;
    if (parameter.toString().contains('this.')) {
      for (final FieldDeclaration item in fields) {
        if (item.fields.endToken.toString() == name) {
          final TypeAnnotation? type = item.fields.type;
          typeString = type.toString();
          //getTypeImport();
          break;
        }
      }
    } else if (parameter.toString() == 'super.key') {
      return 'Key?';
    } else if (_isDefaultFormalParameter(parameter) &&
        _isSimpleFormalParameter(_normalParameter(parameter))) {
      final dynamic normalParameter = _normalParameter(parameter);
      final TypeAnnotation? type = normalParameter.type as TypeAnnotation?;
      typeString = type.toString();
      //getTypeImport();
    }
    typeString ??= _parameterTypeAnnotation(parameter)?.toString();
    typeString ??= parameter.childEntities.first.toString();
    // if (ffRoute.argumentImports == null) {
    //   alertType(typeString);
    // }

    String display = typeString;
    if (!parameter.isOptional || parameter.toString().contains('required')) {
      display = '$display(required)';
    }

    constructorsMap[getConstructor(rawConstructor)] ??= <String>[];
    constructorsMap[getConstructor(rawConstructor)]!.add('$display $name');
    return typeString;
  }

  bool _isDefaultFormalParameter(Object? parameter) {
    return parameter.runtimeType.toString().contains('DefaultFormalParameter');
  }

  bool _isSimpleFormalParameter(Object? parameter) {
    return parameter.runtimeType.toString().contains('SimpleFormalParameter');
  }

  Object? _defaultValue(FormalParameter parameter) {
    final dynamic value = parameter;
    try {
      return value.defaultValue;
    } on NoSuchMethodError {
      final Object? defaultClause = _defaultClause(parameter);
      if (defaultClause == null) {
        return null;
      }
      final dynamic clause = defaultClause;
      return clause.value;
    }
  }

  Object? _normalParameter(FormalParameter parameter) {
    final dynamic value = parameter;
    try {
      return value.parameter;
    } on NoSuchMethodError {
      return null;
    }
  }

  Object? _defaultClause(FormalParameter parameter) {
    final dynamic value = parameter;
    try {
      return value.defaultClause;
    } on NoSuchMethodError {
      return null;
    }
  }

  TypeAnnotation? _parameterTypeAnnotation(FormalParameter parameter) {
    final dynamic value = parameter;
    try {
      return value.type as TypeAnnotation?;
    } on NoSuchMethodError {
      return null;
    }
  }

  void getTypeImport() {
    final CompilationUnit compilationUnit =
        classDeclaration.parent as CompilationUnit;
    for (final SyntacticEntity item in compilationUnit.childEntities) {
      if (item is ImportDirective) {
        if (item.toString().contains('package:flutter') ||
            item.toString().contains('package:ff_annotation_route')) {
          continue;
        }
      }
    }
  }

  String getConstructor(ConstructorDeclaration rawConstructor) {
    String ctor = className;
    if (rawConstructor.name != null) {
      ctor += '.${rawConstructor.name.toString()}';
    }
    return classNameConflictPrefixText + ctor;
  }

  @override
  String? getArgumentsClass() {
    constructors.removeWhere(
      (ConstructorDeclaration element) => element.name?.toString() == '_',
    );
    if (constructors.isNotEmpty) {
      final StringBuffer sb = StringBuffer();
      for (final ConstructorDeclaration rawConstructor in constructors) {
        final String? name = rawConstructor.name?.toString();
        final FormalParameterList parameters = rawConstructor.parameters;
        if (name == null && parameters.parameters.isEmpty) {
          continue;
        }
        String args = parameters.toString();
        String nameMap = '';
        final List<String> parameterNames = <String>[];
        for (final FormalParameter parameter in parameters.parameters) {
          final String parameterS = parameter.toString();
          final String? name = parameter.name?.toString();
          if (parameterS.contains('this.')) {
            for (final FieldDeclaration item in fields) {
              if (item.fields.endToken.toString() == name) {
                args = args.replaceFirst(
                  parameterS,
                  parameterS.replaceAll(
                    'this.',
                    '${item.fields.type.toString()} ',
                  ),
                );
                break;
              }
            }
          } else if (parameter.toString() == 'super.key') {
            args = args.replaceFirst(
              parameterS,
              parameterS.replaceAll(
                'super.',
                'Key? ',
              ),
            );
          }
          if (!Args().enableNullSafety) {
            args = args.replaceAll('?', '');
          }
          nameMap += ''''$name':$name,''';
          parameterNames.add('\'$name\'');
        }
        if (name != null) {
          nameMap += ''''$constructorName':'$name',''';
        }
        if (Args().enableSuperArguments && Args().enableArgumentNames) {
          nameMap += ''''$argumentNames':<String>$parameterNames,''';
        }

        if (args.isNotEmpty && parameters.parameters.isNotEmpty) {
          if (args.endsWith('})')) {
            args = args.replaceAll('})', ',})');
          } else if (args.endsWith('])')) {
            args = args.replaceAll('])', ',])');
          } else {
            args = args.replaceAll(')', ',)');
          }
        }

        sb.write(
          routeConstClassMethodTemplate
              .replaceAll('{0}', (name ?? 'd') + args)
              .replaceAll('{1}', nameMap)
              .replaceAll(
                '{2}',
                rawConstructor.parameters.parameters.isEmpty ? 'const' : '',
              ),
        );
      }

      if (sb.isNotEmpty) {
        argumentsClass = sb.toString();
        return argumentsClass;
      }
    }

    return null;
  }
}
