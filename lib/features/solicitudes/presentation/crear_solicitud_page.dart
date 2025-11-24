import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:servicios_ya/features/direcciones/data/direcciones_providers.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitud_create_model.dart';
import 'package:servicios_ya/features/solicitudes/data/solicitudes_providers.dart';

class CrearSolicitudPage extends ConsumerStatefulWidget {
  const CrearSolicitudPage({super.key});

  @override
  ConsumerState<CrearSolicitudPage> createState() => _CrearSolicitudPageState();
}

class _CrearSolicitudPageState extends ConsumerState<CrearSolicitudPage> {
  final _formKey = GlobalKey<FormState>();
  int? _direccionId;
  int? _oficioId;
  final _descripcionCtrl = TextEditingController();

  DateTime? _fecha;
  TimeOfDay? _hora;
  DateTime? _fechaFin;
  TimeOfDay? _horaFin;

  @override
  void dispose() {
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFechaInicio() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _fecha = picked;
        if (_fechaFin == null || _fechaFin!.isBefore(picked)) {
          _fechaFin = picked;
        }
      });
    }
  }

  Future<void> _pickHoraInicio() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _hora = picked;
        _horaFin ??= picked.replacing(hour: (picked.hour + 1) % 24);
      });
    }
  }

  Future<void> _pickFechaFin() async {
    if (_fecha == null) {
      await _pickFechaInicio();
      if (_fecha == null) return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? _fecha!,
      firstDate: _fecha!,
      lastDate: _fecha!.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _fechaFin = picked;
      });
    }
  }

  Future<void> _pickHoraFin() async {
    if (_hora == null) {
      await _pickHoraInicio();
      if (_hora == null) return;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: _horaFin ?? _hora!,
    );
    if (picked != null) {
      setState(() {
        _horaFin = picked;
      });
    }
  }

  String _fmtFecha(DateTime? d) =>
      d == null ? '' : '${d.day}/${d.month}/${d.year}';

  String _fmtHora(TimeOfDay? t) => t == null
      ? ''
      : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    final crearAsync = ref.read(crearSolicitudProvider);
    if (crearAsync.isLoading) return;

    if (_formKey.currentState?.validate() != true) return;
    if (_direccionId == null || _oficioId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una dirección y un tipo de servicio'),
        ),
      );
      return;
    }
    if (_fecha == null || _hora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona fecha y hora de inicio')),
      );
      return;
    }
    if (_fechaFin == null || _horaFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una ventana horaria de llegada'),
        ),
      );
      return;
    }

    // Construir DateTime completos
    final inicio = DateTime(
      _fecha!.year,
      _fecha!.month,
      _fecha!.day,
      _hora!.hour,
      _hora!.minute,
    );
    final fin = DateTime(
      _fechaFin!.year,
      _fechaFin!.month,
      _fechaFin!.day,
      _horaFin!.hour,
      _horaFin!.minute,
    );

    if (!fin.isAfter(inicio)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La hora estimada de llegada debe ser posterior a la hora de inicio.',
          ),
        ),
      );
      return;
    }

    final req = SolicitudTrabajoCreateRequest(
      direccionId: _direccionId!,
      oficioId: _oficioId!,
      descripcion: _descripcionCtrl.text.trim(),
      fecha: inicio,
      hora: inicio,
      fechaLlegadaEstimada: fin,
      horaLlegadaEstimada: fin,
    );

    await ref.read(crearSolicitudProvider.notifier).crear(req);

    final state = ref.read(crearSolicitudProvider);
    state.when(
      data: (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitud creada correctamente')),
        );
        Navigator.of(context).pop(true);
      },
      loading: () {},
      error: (e, _) => Text(
        e.toString(),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final direccionesAsync = ref.watch(direccionesNotifierProvider);
    final oficiosAsync = ref.watch(oficiosProvider);
    final crearAsync = ref.watch(crearSolicitudProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva solicitud de servicio')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: direccionesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(
              'Error cargando direcciones: $e',
              textAlign: TextAlign.center,
            ),
          ),
          data: (direcciones) {
            final principales = direcciones
                .where((d) => d.esPrincipal)
                .toList();
            _direccionId ??= principales.isNotEmpty
                ? principales.first.id
                : (direcciones.isNotEmpty ? direcciones.first.id : null);

            if (direcciones.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Necesitas registrar al menos una dirección para solicitar un servicio.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed('/direcciones');
                      },
                      child: const Text('Ir a mis direcciones'),
                    ),
                  ],
                ),
              );
            }

            return Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Dirección
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    value: _direccionId,
                    decoration: const InputDecoration(
                      labelText: 'Dirección',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                    items: direcciones
                        .map(
                          (d) => DropdownMenuItem(
                            value: d.id,
                            child: Text(
                              '${d.titulo} - ${d.direccionFormateada}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => _direccionId = v);
                    },
                    validator: (v) =>
                        v == null ? 'Selecciona una dirección' : null,
                  ),
                  const SizedBox(height: 16),

                  // Oficio
                  oficiosAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error cargando oficios: $e'),
                    data: (oficios) {
                      if (oficios.isNotEmpty && _oficioId == null) {
                        _oficioId = oficios.first.id;
                      }
                      return DropdownButtonFormField<int>(
                        isExpanded: true,
                        value: _oficioId,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de servicio',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                        ),
                        items: oficios
                            .map(
                              (o) => DropdownMenuItem(
                                value: o.id,
                                child: Text(o.nombre),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() => _oficioId = v);
                        },
                        validator: (v) =>
                            v == null ? 'Selecciona un oficio' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Descripción
                  TextFormField(
                    controller: _descripcionCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Describe el problema o necesidad',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                    validator: (v) => v == null || v.trim().length < 10
                        ? 'Describe con al menos 10 caracteres'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Fecha/hora inicio
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickFechaInicio,
                          child: Text(
                            _fecha == null ? 'Fecha' : _fmtFecha(_fecha),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickHoraInicio,
                          child: Text(_hora == null ? 'Hora' : _fmtHora(_hora)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fecha y hora en que deseas el servicio.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  // Ventana horaria llegada
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickFechaFin,
                          child: Text(
                            _fechaFin == null
                                ? 'Fecha máx. llegada'
                                : _fmtFecha(_fechaFin),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickHoraFin,
                          child: Text(
                            _horaFin == null
                                ? 'Hora máx. llegada'
                                : _fmtHora(_horaFin),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ventana horaria estimada para la llegada del técnico.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: crearAsync.isLoading ? null : _submit,
                      child: crearAsync.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Confirmar solicitud'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
