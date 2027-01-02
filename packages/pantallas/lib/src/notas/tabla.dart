import 'dart:math' as math;

import 'package:diseno/diseno.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'controlador.dart';
import 'documento.dart';

class _Celda {
  _Celda(String md, VoidCallback alCambiar, VoidCallback alEnfocar) {
    texto.cargarMarkdown(md);
    texto.addListener(alCambiar);
    foco.addListener(() {
      if (foco.hasFocus) alEnfocar();
    });
  }

  final texto = ControladorNota(enLinea: true);
  final foco = FocusNode();

  void soltar() {
    texto.dispose();
    foco.dispose();
  }
}

/// Editor de una tabla: una casilla por celda y botones para las filas y columnas.
/// Se cierra con `true` si hay que quitar la tabla de la nota.
class PanelTabla extends StatefulWidget {
  const PanelTabla({super.key, required this.tabla, required this.onCambio});

  final Tabla tabla;
  final ValueChanged<Tabla> onCambio;

  @override
  State<PanelTabla> createState() => _PanelTablaState();
}

class _PanelTablaState extends State<PanelTabla> {
  late final List<List<_Celda>> _celdas;
  late final List<String> _alineacion = [...widget.tabla.alineacion];
  late Tabla _ultima = widget.tabla;
  final _horizontal = ScrollController();

  /// Última celda en la que se ha estado: las filas y columnas se ponen y quitan ahí.
  _Celda? _activa;

  int get _columnas => _celdas.first.length;

  (int, int) get _posicion {
    for (final (f, fila) in _celdas.indexed) {
      final c = fila.indexWhere((x) => identical(x, _activa));
      if (c >= 0) return (f, c);
    }
    return (_celdas.length - 1, _columnas - 1);
  }

  @override
  void initState() {
    super.initState();
    _celdas = [
      for (final f in widget.tabla.filas) [for (final c in f) _nueva(c)],
    ];
  }

  @override
  void dispose() {
    for (final c in _celdas.expand((f) => f)) {
      c.soltar();
    }
    _horizontal.dispose();
    super.dispose();
  }

  _Celda _nueva([String md = '']) {
    late final _Celda celda;
    return celda = _Celda(md, _avisar, () => _activa = celda);
  }

  void _avisar() {
    final t = Tabla([
      for (final f in _celdas) [for (final c in f) c.texto.markdown],
    ], _alineacion);
    if (t == _ultima) return;
    _ultima = t;
    widget.onCambio(t);
  }

  void _enfocar(int f, int c) {
    final celda = _activa = _celdas[f.clamp(0, _celdas.length - 1)][c.clamp(0, _columnas - 1)];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) celda.foco.requestFocus();
    });
  }

  /// Las celdas quitadas se sueltan cuando sus casillas ya no están en pantalla.
  void _soltar(Iterable<_Celda> quitadas) {
    final l = quitadas.toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in l) {
        c.soltar();
      }
    });
  }

  void _cambiar(VoidCallback f) {
    setState(f);
    _avisar();
  }

  void _ponerFila() {
    final (f, _) = _posicion;
    _cambiar(() => _celdas.insert(f + 1, [for (var i = 0; i < _columnas; i++) _nueva()]));
    _enfocar(f + 1, 0);
  }

  void _ponerColumna() {
    final (f, c) = _posicion;
    _cambiar(() {
      for (final fila in _celdas) {
        fila.insert(c + 1, _nueva());
      }
      _alineacion.insert(c + 1, '---');
    });
    _enfocar(f, c + 1);
  }

  void _quitarFila() {
    final (f, c) = _posicion;
    _cambiar(() => _soltar(_celdas.removeAt(f)));
    _enfocar(f, c);
  }

  void _quitarColumna() {
    final (f, c) = _posicion;
    _cambiar(() {
      _soltar([for (final fila in _celdas) fila.removeAt(c)]);
      _alineacion.removeAt(c);
    });
    _enfocar(f, c);
  }

  /// Tab: a la celda siguiente; en la última, a una fila nueva.
  void _mover(int delta) {
    final (f, c) = _posicion;
    final n = f * _columnas + c + delta;
    if (n < 0) return;
    if (n >= _celdas.length * _columnas) {
      _ponerFila();
    } else {
      _enfocar(n ~/ _columnas, n % _columnas);
    }
  }

  /// Intro: a la celda de abajo; en la última fila, a una nueva.
  void _bajar() {
    final (f, c) = _posicion;
    if (f == _celdas.length - 1) _ponerFila();
    _enfocar(f + 1, c);
  }

  @override
  Widget build(BuildContext context) {
    final p = Paleta.de(context);
    Widget boton(String clave, IconData i, String texto, VoidCallback? f, {Color? color}) => ExcludeFocus(
          child: TextButton.icon(
            key: ValueKey(clave),
            onPressed: f,
            style: TextButton.styleFrom(foregroundColor: color ?? p.texto),
            icon: Icon(i, size: 18),
            label: Text(texto),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(Esp.x4, Esp.x3, Esp.x4, Esp.x3),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text('Tabla', style: Tipo.seccion.copyWith(color: p.texto, fontWeight: FontWeight.w700, fontSize: 20)),
          ),
          IconButton.filled(
            key: const ValueKey('tabla-hecho'),
            tooltip: 'Hecho',
            style: IconButton.styleFrom(
                backgroundColor: p.acento, foregroundColor: p.sobreAcento, shape: const CircleBorder()),
            icon: const Icon(LucideIcons.check, size: 20),
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ]),
        const SizedBox(height: Esp.x3),
        Flexible(
          child: LayoutBuilder(
            builder: (context, medidas) => SingleChildScrollView(
              child: Scrollbar(
                controller: _horizontal,
                child: SingleChildScrollView(
                  controller: _horizontal,
                  scrollDirection: Axis.horizontal,
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.tab): () => _mover(1),
                      const SingleActivator(LogicalKeyboardKey.tab, shift: true): () => _mover(-1),
                    },
                    child: Table(
                      defaultColumnWidth: FixedColumnWidth(math.max(132, (medidas.maxWidth - 2) / _columnas)),
                      defaultVerticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
                      border: TableBorder.all(color: p.linea),
                      children: [
                        for (final (f, fila) in _celdas.indexed)
                          TableRow(
                            decoration: f == 0 ? BoxDecoration(color: p.lateral) : null,
                            children: [for (final (c, celda) in fila.indexed) _casilla(celda, f, c, p)],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Esp.x2),
        // TextFieldTapRegion: los botones no cierran el teclado.
        TextFieldTapRegion(
          child: Wrap(spacing: Esp.x1, children: [
            boton('tabla-mas-fila', LucideIcons.plus, 'Fila', _ponerFila),
            boton('tabla-mas-columna', LucideIcons.plus, 'Columna', _ponerColumna),
            boton('tabla-menos-fila', LucideIcons.minus, 'Fila', _celdas.length > 1 ? _quitarFila : null),
            boton('tabla-menos-columna', LucideIcons.minus, 'Columna', _columnas > 1 ? _quitarColumna : null),
            boton('tabla-eliminar', LucideIcons.trash2, 'Eliminar tabla', () => Navigator.of(context).pop(true),
                color: rojo),
          ]),
        ),
      ]),
    );
  }

  Widget _casilla(_Celda celda, int f, int c, Paleta p) => CallbackShortcuts(
        key: ObjectKey(celda),
        bindings: Portapapeles.atajos(celda.texto),
        child: TextField(
          key: ValueKey('celda-$f-$c'),
          controller: celda.texto,
          focusNode: celda.foco,
          autofocus: f == 0 && c == 0 && widget.tabla.estaVacia,
          // El texto largo baja de línea, pero Intro pasa a la celda de abajo.
          maxLines: null,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          onEditingComplete: _bajar,
          textCapitalization: TextCapitalization.sentences,
          style: Tipo.texto.copyWith(color: p.texto, fontWeight: f == 0 ? FontWeight.w600 : null),
          decoration: InputDecoration(
            hintText: f == 0 ? 'Columna ${c + 1}' : null,
            filled: false,
            isDense: true,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero, borderSide: BorderSide(color: p.acento, width: 2)),
            contentPadding: const EdgeInsets.symmetric(horizontal: Esp.x3, vertical: Esp.x3),
          ),
        ),
      );
}
