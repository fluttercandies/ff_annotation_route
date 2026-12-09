import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:ff_annotation_route/src/utils/convert.dart';
import 'package:ff_annotation_route/src/utils/dart_type_auto_import.dart';
import 'package:test/test.dart';

Expression _parseInitializer(String expr) {
  final unit = parseString(content: 'const x = $expr;').unit;
  final decl = unit.declarations.single as TopLevelVariableDeclaration;
  return decl.variables.variables.single.initializer!;
}

void main() {
  test('writeImports', () {
    final buffer = StringBuffer();
    writeImports(
      <String>{
        "import '/test_b.dart",
        "import '../test_c.dart",
        "import '/test_a.dart",
        "import './test_e.dart",
        "import 'test_d.dart",
      },
      buffer,
    );
    expect(
      buffer.toString(),
      [
        "import '/test_a.dart",
        "import '/test_b.dart",
        "import '../test_c.dart",
        "import './test_e.dart",
        "import 'test_d.dart",
      ].join('\n'),
    );
  });

  group('stripImportPrefixes', () {
    test('strips matching PrefixedIdentifier and keeps non-matching', () {
      expect(
        stripImportPrefixes(_parseInitializer('p.value'), const <String>['p']),
        'value',
      );
      expect(
        stripImportPrefixes(_parseInitializer('p.MyEnum.a'), const <String>[
          'p',
        ]),
        'MyEnum.a',
      );
      expect(
        stripImportPrefixes(_parseInitializer('other.value'), const <String>[
          'p',
        ]),
        'other.value',
      );
    });

    test(
      'strips matching ImportPrefixReference in constructor and type args',
      () {
        expect(
          stripImportPrefixes(
            _parseInitializer('const p.Foo(p.Bar.a, <p.Baz>[p.x])'),
            const <String>['p'],
          ),
          'const Foo(Bar.a, <Baz>[x])',
        );
        expect(
          stripImportPrefixes(
            _parseInitializer('const p.Foo.named(a: p.Bar.b)'),
            const <String>['p'],
          ),
          'const Foo.named(a: Bar.b)',
        );
        expect(
          stripImportPrefixes(
            _parseInitializer("const <String, p.Foo>{'k': p.Bar.a}"),
            const <String>['p'],
          ),
          "const <String, Foo>{'k': Bar.a}",
        );
      },
    );

    test('returns original source when prefixes is empty or unused', () {
      expect(
        stripImportPrefixes(
          _parseInitializer('const Foo(1, 2)'),
          const <String>[],
        ),
        'const Foo(1, 2)',
      );
      expect(
        stripImportPrefixes(
          _parseInitializer('const Foo(1, 2)'),
          const <String>['p'],
        ),
        'const Foo(1, 2)',
      );
    });
  });
}
