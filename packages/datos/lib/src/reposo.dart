import 'dart:async';
import 'dart:ffi';
import 'dart:io' show Platform;

import 'package:ffi/ffi.dart';
import 'package:flutter/widgets.dart';

import 'nucleo.dart';

/// Gasta lo mínimo mientras no se usa la app: con la ventana minimizada o detrás de otras,
/// sincroniza de tarde en tarde (los cambios de otros dispositivos siguen llegando al momento por
/// Realtime) y en Windows devuelve la memoria que no necesita. Al volver, todo sigue igual.
class Reposo {
  Reposo(this.nucleo) {
    _ciclo = AppLifecycleListener(onStateChange: _alCambiar);
    nucleo.addListener(_alTrabajar);
  }

  final Nucleo nucleo;
  late final AppLifecycleListener _ciclo;
  Timer? _espera;
  bool _enReposo = false;

  static const activa = Duration(minutes: 1);
  static const descansando = Duration(minutes: 10);

  void _alCambiar(AppLifecycleState estado) {
    _enReposo = estado != AppLifecycleState.resumed;
    _espera?.cancel();
    nucleo.motor?.cambiarPeriodo(_enReposo ? descansando : activa);
    if (!_enReposo) return;
    final oculta = estado != AppLifecycleState.inactive;
    // Solo sin foco se espera más: puede ser un momento, para copiar algo de otra ventana.
    _soltarEn(Duration(seconds: oculta ? 3 : 30), imagenes: oculta);
  }

  /// Una sincronización en reposo vuelve a ocupar memoria: se suelta al acabar.
  void _alTrabajar() {
    if (!_enReposo || (_espera?.isActive ?? false)) return;
    _soltarEn(const Duration(seconds: 10));
  }

  void _soltarEn(Duration cuanto, {bool imagenes = false}) => _espera = Timer(cuanto, () {
        if (imagenes) PaintingBinding.instance.imageCache.clear();
        soltarMemoria();
      });

  void cerrar() {
    _espera?.cancel();
    _ciclo.dispose();
    nucleo.removeListener(_alTrabajar);
  }

  /// Devuelve a Windows la memoria que no se está usando (los tests ponen otra).
  @visibleForTesting
  static void Function() soltarMemoria = soltarMemoriaWindows;
}

final class _OptimizarMonton extends Struct {
  @Uint32()
  external int version;
  @Uint32()
  external int opciones;
}

/// Lo que solo hizo falta al arrancar sale de la memoria; lo que se vuelva a usar entra solo.
void soltarMemoriaWindows() {
  if (!Platform.isWindows) return;
  try {
    final k = DynamicLibrary.open('kernel32.dll');
    final ajustarMonton = k.lookupFunction<Int32 Function(IntPtr, Int32, Pointer<_OptimizarMonton>, IntPtr),
        int Function(int, int, Pointer<_OptimizarMonton>, int)>('HeapSetInformation');
    final ajustarMemoria = k.lookupFunction<Int32 Function(IntPtr, IntPtr, IntPtr), int Function(int, int, int)>(
        'SetProcessWorkingSetSize');
    final proceso = k.lookupFunction<IntPtr Function(), int Function()>('GetCurrentProcess');
    final datos = calloc<_OptimizarMonton>()..ref.version = 1;
    ajustarMonton(0, 3 /* HeapOptimizeResources */, datos, sizeOf<_OptimizarMonton>());
    calloc.free(datos);
    ajustarMemoria(proceso(), -1, -1);
  } catch (e) {
    debugPrint('No se pudo soltar memoria: $e');
  }
}
