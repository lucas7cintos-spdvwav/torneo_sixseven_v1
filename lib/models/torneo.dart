import 'participante.dart';

enum FormatoTorneo {
  vacio,
  mejorDe3,
  mejorDe5,
  porPuntos,
}

extension FormatoTorneoTexto on FormatoTorneo {
  String get etiqueta {
    switch (this) {
      case FormatoTorneo.vacio:
        return 'Vacio';
      case FormatoTorneo.mejorDe3:
        return 'Mejor de 3';
      case FormatoTorneo.mejorDe5:
        return 'Mejor de 5';
      case FormatoTorneo.porPuntos:
        return 'Por puntos';
    }
  }

  bool get esVacio => this == FormatoTorneo.vacio;
  bool get esPorPuntos => this == FormatoTorneo.porPuntos;
  bool get esEliminatorio => this == FormatoTorneo.mejorDe3 || this == FormatoTorneo.mejorDe5;

  int get puntosMaximos {
    switch (this) {
      case FormatoTorneo.mejorDe5:
        return 5;
      case FormatoTorneo.porPuntos:
        return 10;
      case FormatoTorneo.vacio:
      case FormatoTorneo.mejorDe3:
        return 3;
    }
  }
}

class Torneo {
  String nombre;
  int maxParticipantes;
  FormatoTorneo formato;
  List<Participante> participantes;
  List<List<Participante>> fases;
  bool finalizado;

  Torneo({
    required this.nombre,
    required this.maxParticipantes,
    this.formato = FormatoTorneo.vacio,
  })  : participantes = [],
        fases = [],
        finalizado = false;

  bool get iniciado => fases.isNotEmpty || finalizado;

  bool agregarParticipante(String nombre) {
    if (participantes.length >= maxParticipantes) return false;
    participantes.add(Participante(nombre: nombre));
    return true;
  }

  void eliminarParticipante(int index) {
    participantes.removeAt(index);
  }

  void editarParticipante(int index, String nombre) {
    participantes[index].nombre = nombre;
  }

  void editar({
    required String nombre,
    int? maxParticipantes,
    FormatoTorneo? formato,
  }) {
    this.nombre = nombre;
    if (!iniciado) {
      if (maxParticipantes != null) {
        this.maxParticipantes = maxParticipantes;
      }
      if (formato != null) {
        this.formato = formato;
      }
    }
  }

  void simularFase(List<Participante> grupo) {
    if (formato.esVacio) return;

    if (formato.esPorPuntos) {
      for (Participante participante in participantes) {
        participante.puntos += _puntosAleatorios(formato.puntosMaximos);
      }
      fases.add(_copiarParticipantes(participantesOrdenadosPorPuntos));
      return;
    }

    for (Participante participante in grupo) {
      participante.puntos = _puntosAleatorios(formato.puntosMaximos);
    }

    List<Participante> ordenados = List.from(grupo);
    ordenados.sort((a, b) => b.puntos.compareTo(a.puntos));

    int clasificados = (ordenados.length / 2).floor();
    List<Participante> siguienteFase = ordenados.sublist(0, clasificados);

    fases.add(_copiarParticipantes(siguienteFase));

    if (siguienteFase.length <= 1) {
      finalizado = true;
    }
  }

  void finalizarPorPuntos() {
    if (formato.esPorPuntos && fases.isNotEmpty) {
      finalizado = true;
    }
  }

  int _puntosAleatorios(int max) {
    int semilla = DateTime.now().microsecondsSinceEpoch;
    return semilla % (max + 1);
  }

  Participante? get ganador {
    if (!finalizado) return null;
    if (formato.esPorPuntos && participantes.isNotEmpty) {
      return participantesOrdenadosPorPuntos.first;
    }
    if (fases.isNotEmpty && fases.last.isNotEmpty) {
      return fases.last.first;
    }
    return null;
  }

  List<Participante> get grupoActual {
    if (fases.isEmpty || formato.esPorPuntos) return participantes;
    return fases.last;
  }

  List<Participante> get participantesOrdenadosPorPuntos {
    List<Participante> ordenados = List.from(participantes);
    ordenados.sort((a, b) => b.puntos.compareTo(a.puntos));
    return ordenados;
  }

  List<Participante> _copiarParticipantes(List<Participante> origen) {
    return origen.map((participante) => participante.copia()).toList();
  }
}
