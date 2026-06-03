import 'package:flutter/material.dart';

import '../models/participante.dart';

class TarjetaParticipante extends StatelessWidget {
  final Participante participante;
  final int posicion;
  final bool mostrarPuntos;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;

  const TarjetaParticipante({
    super.key,
    required this.participante,
    required this.posicion,
    this.mostrarPuntos = false,
    this.onEditar,
    this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFE4E9F2)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Text(
            '$posicion',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          participante.nombre,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: mostrarPuntos
            ? Text(
                'Puntos: ${participante.puntos}',
                style: const TextStyle(color: Colors.blueGrey),
              )
            : null,
        trailing: onEditar != null || onEliminar != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onEditar != null)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Color(0xFF64748B)),
                      tooltip: 'Editar participante',
                      onPressed: onEditar,
                    ),
                  if (onEliminar != null)
                    IconButton(
                      icon: const Icon(Icons.person_remove, color: Colors.redAccent),
                      tooltip: 'Eliminar participante',
                      onPressed: onEliminar,
                    ),
                ],
              )
            : null,
      ),
    );
  }
}
