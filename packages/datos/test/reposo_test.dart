import 'dart:io';

import 'package:datos/datos.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'remoto_memoria.dart';

class _Contador extends RemotoMemoria {
  int veces = 0;

  @override
  Future<List<Map<String, dynamic>>> descargar(String tabla, String? desde, int limite) {
    if (tabla == 'notes') veces++;
    return super.descargar(tabla, desde, limite);
  }
}

void main() {
  setUpAll(Tiempo.iniciar);

  testWidgets('sin usar la app suelta memoria una vez; al volver, no', (tester) async {
    var veces = 0;
    final antes = Reposo.soltarMemoria;
    Reposo.soltarMemoria = () => veces++;
    addTearDown(() => Reposo.soltarMemoria = antes);
    final n = Nucleo.local(BaseDatos(NativeDatabase.memory()), tablasNotas);
    final r = Reposo(n);
    void estado(AppLifecycleState e) => tester.binding.handleAppLifecycleStateChanged(e);

    estado(AppLifecycleState.resumed);
    estado(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 20));
    estado(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 1));
    expect(veces, 0, reason: 'un momento en otra ventana no cuenta');

    estado(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 31));
    expect(veces, 1);
    estado(AppLifecycleState.hidden);
    await tester.pump(const Duration(seconds: 4));
    expect(veces, 2);
    await tester.pump(const Duration(hours: 1));
    expect(veces, 2, reason: 'sin trabajo no hay nada que soltar');
    estado(AppLifecycleState.inactive);
    estado(AppLifecycleState.resumed);
    r.cerrar();
  });

  testWidgets('el periodo de sincronización se puede alargar', (tester) async {
    final remoto = _Contador();
    final db = BaseDatos(NativeDatabase.memory());
    final m = MotorSync(db, remoto, tablasNotas)..cambiarPeriodo(const Duration(seconds: 1));
    await tester.pump(const Duration(minutes: 5));
    expect(remoto.veces, 0, reason: 'sin iniciar no hace nada');
    await tester.runAsync(() async {
      m.iniciar(periodo: const Duration(milliseconds: 50));
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(remoto.veces, greaterThan(2));
      m.cambiarPeriodo(const Duration(hours: 1));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final van = remoto.veces;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(remoto.veces, van);
      await m.detener();
      await db.close();
    });
  });

  test('contadores por carpeta', () async {
    final db = BaseDatos(NativeDatabase.memory());
    final r = RepoNotas(db);
    final c = await r.crearCarpeta('Casa');
    await r.crearNota(titulo: 'a', carpeta: c);
    await r.crearNota(titulo: 'b', carpeta: c);
    await r.crearNota(titulo: 'c');
    await r.aPapelera(await r.crearNota(titulo: 'd', carpeta: c));
    expect(await r.contadores().first, {'__todas': 3, '__papelera': 1, c: 2});
    await db.close();
  });

  test('en Windows baja de verdad la memoria en uso', () {
    final antes = ProcessInfo.currentRss;
    soltarMemoriaWindows();
    expect(ProcessInfo.currentRss, lessThan(antes ~/ 2));
  }, skip: !Platform.isWindows);
}
