import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../services/tareas_service.dart';
import 'nueva_tarea_page.dart';

class ListaTareasPage extends StatefulWidget {
  const ListaTareasPage({super.key});

  @override
  State<ListaTareasPage> createState() => _ListaTareasPageState();
}

class _ListaTareasPageState extends State<ListaTareasPage> {
  final _servicio = TareasService();
  late Future<List<Tarea>> _tareas;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _tareas = _servicio.obtenerTareas();
    _cargarVersion();
  }

  void _recargar() {
    setState(() {
      _tareas = _servicio.obtenerTareas();
    });
  }

  Future<void> _cargarVersion() async {
    try {
      final info = await _servicio.obtenerInfo();
      if (!mounted) return;
      setState(() => _version = info.version);
    } catch (_) {
      // Si la API no responde, la versión simplemente no se muestra.
    }
  }

  Future<void> _abrirFormulario() async {
    final creada = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NuevaTareaPage(servicio: _servicio)),
    );
    if (creada == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusTareas'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh),
            onPressed: _recargar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      bottomNavigationBar: _version.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text('API $_version', textAlign: TextAlign.center),
              ),
            ),
      body: FutureBuilder<List<Tarea>>(
        future: _tareas,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo cargar: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _recargar,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }
          final tareas = snapshot.data ?? [];
          if (tareas.isEmpty) {
            return const Center(child: Text('No hay tareas'));
          }
          // Estado 4: con datos
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: tareas.length,
            itemBuilder: (context, i) => TareaTile(tarea: tareas[i]),
          );
        },
      ),
    );
  }
}

/// Fila de la lista.
/// VARIANTE (supuesta, ajustar a su tarjeta): las tareas completadas se ven
/// tachadas y atenuadas, y la fecha vencida de una tarea pendiente va en rojo.
class TareaTile extends StatelessWidget {
  const TareaTile({super.key, required this.tarea});

  final Tarea tarea;

  static String formatoFecha(DateTime fecha) =>
      fecha.toIso8601String().substring(0, 10);

  @override
  Widget build(BuildContext context) {
    final fecha = tarea.fechaEntrega;
    final hoy = DateTime.now();
    final vencida = !tarea.completada &&
        fecha != null &&
        fecha.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
    return ListTile(
      leading: Icon(
        tarea.completada ? Icons.check_circle : Icons.radio_button_unchecked,
      ),
      title: Text(
        tarea.titulo,
        style: tarea.completada
            ? const TextStyle(
                decoration: TextDecoration.lineThrough,
                color: Colors.grey,
              )
            : null,
      ),
      subtitle: fecha == null
          ? null
          : Text(
              'Entrega: ${formatoFecha(fecha)}${vencida ? ' · vencida' : ''}',
              style: vencida ? TextStyle(color: Colors.red.shade700) : null,
            ),
    );
  }
}
