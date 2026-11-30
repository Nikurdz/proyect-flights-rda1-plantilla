import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ram_alliance_app/core/api/api_endpoints.dart';
import 'package:yaml/yaml.dart';

/// Contrato de la app Flutter con la API (decisión del plan, opción a): el Pact
/// de React sigue hasta el cambio; aquí se comprueba que cada (método, ruta)
/// que llaman los repositorios existe en
/// `contracts/vuelos-ecommerce-openapi.yaml` (generado desde la API en marcha;
/// no se edita a mano).

const _contractPath = '../contracts/vuelos-ecommerce-openapi.yaml';

/// `/admin/vuelos/{vueloId}/asientos` y `admin/vuelos/{id}/asientos` son la
/// misma ruta: cada variable se reduce a `{}`.
String _normalize(String path) => path
    .replaceFirst(RegExp('^/+'), '')
    .replaceFirst(RegExp('^api/v1/'), '')
    .replaceAll(RegExp(r'\{[^}]*\}'), '{}');

/// Una ruta del contrato (con `{}`) acepta la de la app si cada segmento es
/// igual o alguno de los dos es una variable (`clientes/me` encaja con
/// `clientes/{id}`).
bool _matches(String contract, String app) {
  final a = contract.split('/');
  final b = app.split('/');
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] == b[i] || a[i] == '{}' || b[i] == '{}') continue;
    return false;
  }
  return true;
}

Set<String> _operations(YamlMap paths, String path) {
  final item = paths[path];
  if (item is! YamlMap) return {};
  const verbs = {'get', 'post', 'put', 'patch', 'delete'};
  return {
    for (final key in item.keys)
      if (verbs.contains(key)) (key as String).toUpperCase(),
  };
}

/// La ruta de un literal de Dart: `ofertas/$id/compra` → `ofertas/{}/compra`.
String _template(String raw) => raw
    .replaceAll(RegExp(r'\$\{[^}]*\}'), '{}')
    .replaceAll(RegExp(r'\$[A-Za-z_]\w*'), '{}');

/// Las llamadas que de verdad hacen los repositorios: el primer argumento de
/// `_api.get/post/getText('…')` y de `_api.request('MÉTODO', '…')`, solo en los
/// archivos `data/` (los únicos que hablan con la API).
Set<String> _calledByRepositories() {
  final calls = <String>{};
  final shortcut = RegExp(
    '\\b_api\\.(get|post|getText)\\(\\s*([\'"])((?:\\\\.|(?!\\2).)*)\\2',
  );
  final generic = RegExp(
    '\\b_api\\.request\\(\\s*([\'"])([A-Z]+)\\1\\s*,\\s*'
    '([\'"])((?:\\\\.|(?!\\3).)*)\\3',
  );
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (!f.path.replaceAll(r'\', '/').contains('/data/')) continue;
    final source = f.readAsStringSync();
    for (final m in shortcut.allMatches(source)) {
      final verb = m.group(1)! == 'post' ? 'POST' : 'GET';
      calls.add('$verb ${_normalize(_template(m.group(3)!))}');
    }
    for (final m in generic.allMatches(source)) {
      calls.add('${m.group(2)} ${_normalize(_template(m.group(4)!))}');
    }
  }
  return calls;
}

void main() {
  final spec = loadYaml(File(_contractPath).readAsStringSync()) as YamlMap;
  final paths = spec['paths'] as YamlMap;

  test('el contrato existe y trae las rutas de la API', () {
    expect(paths.length, greaterThan(50));
  });

  test('cada operación que usa la app existe en el contrato', () {
    final missing = <String>[];
    for (final e in kApiEndpoints) {
      final want = _normalize(e.path);
      final found = paths.keys.any((p) {
        final contractPath = _normalize(p as String);
        return _matches(contractPath, want) &&
            _operations(paths, p).contains(e.method);
      });
      if (!found) missing.add('$e');
    }
    expect(
      missing,
      isEmpty,
      reason:
          'La app llama a rutas que el contrato no tiene (el contrato se '
          'genera desde la API: corrige el backend o la app): $missing',
    );
  });

  test('el registro coincide con lo que llaman los repositorios', () {
    final registered = {
      for (final e in kApiEndpoints) '${e.method} ${_normalize(e.path)}',
    };
    final called = _calledByRepositories();
    expect(
      called.difference(registered),
      isEmpty,
      reason: 'Llamadas de repositorios que faltan en kApiEndpoints',
    );
    expect(
      registered.difference(called),
      isEmpty,
      reason: 'Rutas de kApiEndpoints que ningún repositorio llama',
    );
  });

  test('el registro no repite operaciones', () {
    expect(kApiEndpoints.toSet().length, kApiEndpoints.length);
  });
}
