import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pantallas/src/notas/controlador.dart';
import 'package:pantallas/src/notas/documento.dart';
import 'package:pantallas/src/notas/markdown.dart';
import 'package:pruebas/pruebas.dart';

import 'notas_mejoras_test.dart' show abrirReceta;
import 'notas_test.dart' show abrir, contenido, controlador, cuerpo;

const _md = '| Plato | Precio |\n| --- | ---: |\n| **Lentejas** | 9 € |\n| Café |  |';

Finder _celda(int f, int c) => find.byKey(ValueKey('celda-$f-$c'));

void main() {
  setUpAll(() async {
    prepararTiempo();
    if (conCapturas) await cargarFuentes();
  });

  group('Markdown', () {
    String vuelta(String md) => Documento.desdeMarkdown(md).aMarkdown();

    test('se lee y se escribe igual', () {
      for (final md in [
        _md,
        'antes\n$_md\ndespués',
        '$_md\n\\| no es una fila',
        '$_md\n$_md',
        r'| a \| b | `x\|y` |' '\n| :---: | --- |\n| \\--- | \\--- |',
        '| sola |\n| --- |',
      ]) {
        expect(vuelta(md), md);
        expect(vuelta(vuelta(md)), md);
      }
      expect(Documento.desdeMarkdown('$_md\n$_md').lineas.length, 2);
    });

    test('sin barras a los lados y con filas desiguales no se pierde nada', () {
      expect(vuelta('a | b\n--|:-:\n1 | 2 | 3'), '| a | b |  |\n| -- | :-: | --- |\n| 1 | 2 | 3 |');
    });

    test('lo que no es una tabla sigue siendo texto', () {
      for (final md in ['a | b', '| a | b |\n| c | d |', '---', '```\n| a |\n| --- |\n```']) {
        expect(vuelta(md), md);
        expect(Documento.desdeMarkdown(md).lineas.any((l) => l.tipo == TipoLinea.tabla), isFalse);
      }
      // Escrito a mano, al guardarse no se convierte.
      final c = ControladorNota();
      addTearDown(c.dispose);
      c.value = const TextEditingValue(text: '| a |');
      c.value = const TextEditingValue(text: '| a |\n');
      c.value = const TextEditingValue(text: '| a |\n-');
      for (final t in ['-', '-', '|']) {
        c.value = TextEditingValue(text: c.text + t);
      }
      expect(Documento.desdeMarkdown(c.markdown).texto, '| a |\n---|');
    });

    test('vista previa', () => expect(vistaPrevia(_md), 'Plato Precio Lentejas 9 € Café'));
  });

  group('controlador', () {
    ControladorNota con(String md) {
      final c = ControladorNota()..cargarMarkdown(md);
      addTearDown(c.dispose);
      return c;
    }

    test('borrar debajo de una tabla: primero el cursor, después la tabla; y deshacer', () {
      final c = con('$_md\n');
      c.value = TextEditingValue(text: marca, selection: const TextSelection.collapsed(offset: 1));
      expect(c.markdown, '$_md\n');
      expect(c.selection.baseOffset, 1);
      c.value = const TextEditingValue(text: '\n', selection: TextSelection.collapsed(offset: 0));
      expect(c.markdown, '');
      c.deshacer();
      expect(c.markdown, '$_md\n');
    });

    test('pegar una tabla detrás de un texto o de otra tabla', () {
      final c = con('hola')..pegar(_md);
      expect(c.markdown, 'hola\n$_md');
      final d = con(_md)..pegar(_md);
      expect(d.markdown, contains('$_md\n'));
      expect(_md.allMatches(d.markdown).length, 2);
    });

    test('una celda es una sola línea y no se convierte en lista', () {
      final c = ControladorNota(enLinea: true)..cargarMarkdown('');
      addTearDown(c.dispose);
      c.value = const TextEditingValue(text: '-', selection: TextSelection.collapsed(offset: 1));
      c.value = const TextEditingValue(text: '- ', selection: TextSelection.collapsed(offset: 2));
      c.pegar('uno\n**dos**');
      expect(c.text, '- uno dos');
      expect(c.markdown, '- uno **dos**');
    });
  });

  testWidgets('en el ordenador: crear con «/», rellenar con Tab e Intro y volver a abrir', (tester) async {
    final n = await abrir(tester);
    await abrirReceta(tester);
    await tester.enterText(cuerpo, 'Notas\n/tab');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await asentar(tester);
    await tester.enterText(_celda(0, 0), 'Plato');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await asentar(tester);
    expect(tester.widget<TextField>(_celda(0, 1)).focusNode!.hasFocus, isTrue);
    await tester.enterText(_celda(0, 1), 'Precio | €');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await asentar(tester);
    expect(tester.widget<TextField>(_celda(1, 1)).focusNode!.hasFocus, isTrue);
    await tester.enterText(_celda(1, 1), '9');
    await tester.enterText(_celda(2, 1), '12');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await asentar(tester);
    expect(_celda(3, 0), findsOneWidget, reason: 'Tab en la última celda pone otra fila');
    await tester.tap(find.byKey(const ValueKey('tabla-menos-fila')));
    await asentar(tester);
    await tester.tap(find.byKey(const ValueKey('tabla-mas-columna')));
    await asentar(tester);
    if (conCapturas) await capturar('tablas_1440_panel');
    await tester.tap(find.byKey(const ValueKey('tabla-menos-columna')));
    await asentar(tester);
    await tester.tap(find.byKey(const ValueKey('tabla-hecho')));
    await asentar(tester);
    const md = 'Notas\n| Plato | Precio \\| € |\n| --- | --- |\n|  | 9 |\n|  | 12 |\n';
    expect(await contenido(tester, n, 'Receta de lentejas'), md);
    if (conCapturas) await capturar('tablas_1440_nota');

    await tester.tap(find.text('Plato'));
    await asentar(tester);
    await tester.enterText(_celda(1, 0), 'Lentejas');
    await asentar(tester);
    await tester.tapAt(const Offset(5, 5));
    await asentar(tester);
    expect(_celda(0, 0), findsNothing);
    expect(await contenido(tester, n, 'Receta de lentejas'), contains('| Lentejas | 9 |'));

    await tester.tap(find.text('Plato'));
    await asentar(tester);
    await tester.tap(find.byKey(const ValueKey('tabla-eliminar')));
    await asentar(tester);
    expect(await contenido(tester, n, 'Receta de lentejas'), 'Notas\n');
    sinErrores(tester);
  });

  testWidgets('en el móvil: botón de la barra, tabla ancha y tabla vacía', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await abrir(tester, ancho: 390, alto: 844, oscuro: true);
    await tester.tap(find.text('Todas las notas'));
    await asentar(tester);
    await abrirReceta(tester);
    final c = controlador(tester);
    final antes = c.markdown;
    await tester.showKeyboard(cuerpo);
    await asentar(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('barra-tabla')));
    await asentar(tester);
    await tester.tap(find.byKey(const ValueKey('barra-tabla')));
    await asentar(tester);
    expect(_celda(0, 0), findsOneWidget);
    if (conCapturas) await capturar('tablas_390_panel');
    await tester.tap(find.byKey(const ValueKey('tabla-hecho')));
    await asentar(tester);
    expect(c.markdown.trimRight(), antes, reason: 'vacía no se queda');

    c.cargarMarkdown('Semana\n| Lunes | Martes | Miércoles | Jueves | Viernes |\n| --- | --- | --- | --- | --- |\n'
        '| Un texto bastante largo que tiene que bajar de línea | b | c | d | e |\nfin');
    await asentar(tester);
    if (conCapturas) await capturar('tablas_390_ancha');
    final antesX = tester.getTopLeft(find.text('Viernes')).dx;
    await tester.drag(find.text('Martes'), const Offset(-200, 0));
    await asentar(tester);
    expect(_celda(0, 0), findsNothing, reason: 'deslizar no la abre');
    expect(tester.getTopLeft(find.text('Viernes')).dx, lessThan(antesX));
    await tester.ensureVisible(find.text('Jueves'));
    await asentar(tester);
    await tester.tap(find.text('Jueves'));
    await asentar(tester);
    expect(_celda(0, 4), findsOneWidget);
    sinErrores(tester);
    debugDefaultTargetPlatformOverride = null;
  });
}
