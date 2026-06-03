import 'package:flutter/material.dart';

import '../models/participante.dart';
import '../models/torneo.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/tarjeta_participante.dart';

class DetalleTorneoScreen extends StatefulWidget {
  final Torneo torneo;

  const DetalleTorneoScreen({super.key, required this.torneo});

  @override
  State<DetalleTorneoScreen> createState() => _DetalleTorneoScreenState();
}

class _DetalleTorneoScreenState extends State<DetalleTorneoScreen> {
  final TextEditingController _controladorNombre = TextEditingController();

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  void _agregarParticipante() {
    final String nombre = _controladorNombre.text.trim();

    if (nombre.isEmpty) {
      AppFeedback.show(
        context,
        message: 'Ingresá un nombre para el participante.',
        type: AppFeedbackType.error,
      );
      return;
    }

    final bool agregado = widget.torneo.agregarParticipante(nombre);

    if (agregado) {
      setState(() {});
      _controladorNombre.clear();
      AppFeedback.show(
        context,
        message: '$nombre fue agregado.',
        type: AppFeedbackType.success,
      );
    } else {
      AppFeedback.show(
        context,
        message: 'El torneo ya está lleno (${widget.torneo.maxParticipantes} participantes).',
        type: AppFeedbackType.error,
      );
    }
  }

  void _mostrarDialogoEditarParticipante(int index) {
    if (widget.torneo.iniciado) {
      AppFeedback.show(
        context,
        message: 'No se pueden editar participantes después de iniciar el torneo.',
        type: AppFeedbackType.info,
      );
      return;
    }

    final TextEditingController nombreController = TextEditingController(
      text: widget.torneo.participantes[index].nombre,
    );
    String? errorNombre;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void guardar() {
              final String nombre = nombreController.text.trim();
              setStateDialog(() {
                errorNombre = nombre.isEmpty ? 'Ingresá un nombre.' : null;
              });

              if (errorNombre != null) {
                AppFeedback.show(
                  context,
                  message: 'Revisá el nombre del participante.',
                  type: AppFeedbackType.error,
                );
                return;
              }

              setState(() {
                widget.torneo.editarParticipante(index, nombre);
              });

              nombreController.dispose();
              Navigator.pop(dialogContext);
              AppFeedback.show(
                context,
                message: 'Participante actualizado.',
                type: AppFeedbackType.success,
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: const Text(
                'Editar participante',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              content: AppTextField(
                controller: nombreController,
                label: 'Nombre del participante',
                icon: Icons.person_outline,
                errorText: errorNombre,
                onSubmitted: (_) => guardar(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    nombreController.dispose();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Guardar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _eliminarParticipante(int index) async {
    final String nombre = widget.torneo.participantes[index].nombre;
    final bool confirmado = await AppDialogs.confirm(
      context,
      title: 'Eliminar participante',
      message: '¿Querés eliminar a "$nombre" del torneo?',
      confirmLabel: 'Eliminar',
      icon: Icons.person_remove_outlined,
      accentColor: Colors.redAccent,
      destructive: true,
    );

    if (!confirmado) return;

    setState(() {
      widget.torneo.eliminarParticipante(index);
    });
    AppFeedback.show(
      context,
      message: '$nombre eliminado.',
      type: AppFeedbackType.info,
    );
  }

  Future<void> _confirmarInicio() async {
    if (widget.torneo.formato.esVacio) {
      AppFeedback.show(
        context,
        message: 'Elegí un formato desde editar torneo antes de iniciar.',
        type: AppFeedbackType.error,
      );
      return;
    }

    final bool confirmado = await AppDialogs.confirm(
      context,
      title: 'Iniciar torneo',
      message: 'Una vez iniciado no se podrán editar participantes, formato ni cantidad máxima.',
      confirmLabel: 'Iniciar',
      icon: Icons.play_arrow_rounded,
      accentColor: Colors.green,
    );

    if (confirmado) {
      _simularSiguienteFase();
    }
  }

  void _simularSiguienteFase() {
    final List<Participante> grupoActual = widget.torneo.grupoActual;

    if (widget.torneo.formato.esVacio) {
      AppFeedback.show(
        context,
        message: 'El torneo todavía no tiene formato.',
        type: AppFeedbackType.error,
      );
      return;
    }

    if (grupoActual.length < 2) {
      AppFeedback.show(
        context,
        message: 'Se necesitan al menos 2 participantes para simular.',
        type: AppFeedbackType.error,
      );
      return;
    }

    setState(() {
      widget.torneo.simularFase(grupoActual);
    });

    if (widget.torneo.finalizado) {
      _mostrarDialogoGanador(widget.torneo.ganador?.nombre ?? 'Desconocido');
    } else if (widget.torneo.formato.esPorPuntos) {
      AppFeedback.show(
        context,
        message: 'Ronda ${widget.torneo.fases.length} simulada. Los puntos fueron acumulados.',
        type: AppFeedbackType.info,
      );
    } else {
      AppFeedback.show(
        context,
        message: 'Fase ${widget.torneo.fases.length} simulada. Avanzaron ${widget.torneo.grupoActual.length}.',
        type: AppFeedbackType.info,
      );
    }
  }

  Future<void> _finalizarPorPuntos() async {
    final bool confirmado = await AppDialogs.confirm(
      context,
      title: 'Finalizar torneo',
      message: 'Se declarará ganador al participante con más puntos acumulados.',
      confirmLabel: 'Finalizar',
      icon: Icons.emoji_events_outlined,
      accentColor: Colors.amber.shade700,
    );

    if (!confirmado) return;

    setState(() {
      widget.torneo.finalizarPorPuntos();
    });
    _mostrarDialogoGanador(widget.torneo.ganador?.nombre ?? 'Desconocido');
  }

  void _mostrarDialogoGanador(String nombre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Torneo finalizado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: Colors.amber),
            const SizedBox(height: 12),
            Text(
              'El ganador es $nombre',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Genial'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Torneo torneo = widget.torneo;
    final bool torneoEnCurso = torneo.iniciado;
    final bool torneoFinalizado = torneo.finalizado;
    final bool porPuntos = torneo.formato.esPorPuntos;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: Text(
          torneo.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoChip(Icons.group, '${torneo.participantes.length}/${torneo.maxParticipantes}', 'Participantes'),
                  _infoChip(Icons.tune, torneo.formato.etiqueta, 'Formato'),
                  _infoChip(
                    torneoFinalizado ? Icons.check_circle : Icons.pending,
                    torneoFinalizado ? 'Finalizado' : _estadoActual(torneo),
                    'Estado',
                  ),
                ],
              ),
            ),
            if (!torneoEnCurso) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'Inscripción de participantes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _controladorNombre,
                        label: 'Nombre del participante',
                        icon: Icons.person_outline,
                        onSubmitted: (_) => _agregarParticipante(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _agregarParticipante,
                      icon: const Icon(Icons.person_add),
                      label: const Text('Agregar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
              if (torneo.formato.esVacio)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _notice(
                    icon: Icons.info_outline,
                    text: 'Este torneo todavía no tiene formato. Editalo desde la pantalla principal para elegir uno.',
                  ),
                ),
              const SizedBox(height: 12),
              if (torneo.participantes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Todavía no hay participantes inscriptos.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: torneo.participantes.length,
                  itemBuilder: (context, index) {
                    return TarjetaParticipante(
                      participante: torneo.participantes[index],
                      posicion: index + 1,
                      onEditar: () => _mostrarDialogoEditarParticipante(index),
                      onEliminar: () => _eliminarParticipante(index),
                    );
                  },
                ),
              const SizedBox(height: 16),
              Center(
                child: ElevatedButton.icon(
                  onPressed: torneo.participantes.length >= 2 && !torneo.formato.esVacio ? _confirmarInicio : null,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(porPuntos ? 'Iniciar torneo (simular ronda 1)' : 'Iniciar torneo (simular fase 1)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              if (torneo.participantes.length < 2 || torneo.formato.esVacio)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: Text(
                      torneo.formato.esVacio
                          ? 'Elegí un formato antes de iniciar.'
                          : 'Necesitás al menos 2 participantes para iniciar.',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
            if (torneoEnCurso) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  porPuntos ? 'Tabla por puntos' : 'Historial de fases',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              if (porPuntos)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: torneo.participantesOrdenadosPorPuntos.length,
                  itemBuilder: (context, index) {
                    return TarjetaParticipante(
                      participante: torneo.participantesOrdenadosPorPuntos[index],
                      posicion: index + 1,
                      mostrarPuntos: true,
                    );
                  },
                )
              else
                for (int f = 0; f < torneo.fases.length; f++) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      f == torneo.fases.length - 1 && torneoFinalizado ? 'Final' : 'Fase ${f + 1} - Clasificados',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: torneo.fases[f].length,
                    itemBuilder: (context, index) {
                      return TarjetaParticipante(
                        participante: torneo.fases[f][index],
                        posicion: index + 1,
                        mostrarPuntos: true,
                      );
                    },
                  ),
                ],
              const SizedBox(height: 16),
              if (!torneoFinalizado)
                Center(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _simularSiguienteFase,
                        icon: Icon(porPuntos ? Icons.add_chart : Icons.skip_next),
                        label: Text(porPuntos ? 'Simular ronda ${torneo.fases.length + 1}' : 'Simular fase ${torneo.fases.length + 1}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      if (porPuntos && torneo.fases.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: _finalizarPorPuntos,
                          icon: const Icon(Icons.emoji_events_outlined),
                          label: const Text('Finalizar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade700,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                    ],
                  ),
                ),
              if (torneoFinalizado && torneo.ganador != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      border: Border.all(color: Colors.amber, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.emoji_events, size: 48, color: Colors.amber),
                        const SizedBox(height: 8),
                        Text(
                          'Campeón: ${torneo.ganador!.nombre}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  String _estadoActual(Torneo torneo) {
    if (torneo.formato.esVacio) return 'Sin formato';
    if (torneo.fases.isEmpty) return 'Inscripción';
    if (torneo.formato.esPorPuntos) return 'Ronda ${torneo.fases.length}';
    return 'Fase ${torneo.fases.length}';
  }

  Widget _notice({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF365A8C), height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icono, String valor, String etiqueta) {
    return Flexible(
      child: Column(
        children: [
          Icon(icono, color: Colors.blueAccent, size: 28),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
