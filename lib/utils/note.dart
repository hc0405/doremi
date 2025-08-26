enum Note {
  doNote('Do', 'C', 261.63),
  re('Re', 'D', 293.66),
  mi('Mi', 'E', 329.63),
  fa('Fa', 'F', 349.23),
  sol('Sol', 'G', 392.00),
  la('La', 'A', 440.00),
  si('Si', 'B', 493.88);

  const Note(this.displayName, this.scientificName, this.frequency);

  final String displayName;
  final String scientificName;
  final double frequency;

  static Note fromIndex(int index) {
    return Note.values[index % Note.values.length];
  }

  int get noteIndex => Note.values.indexOf(this);
}

enum NoteType {
  normal,
  sharp,  // 升音
  flat,   // 降音
  high,   // 高音
  low,    // 低音
}

class GameNote {
  final Note note;
  final NoteType type;
  final double frequency;

  GameNote({
    required this.note,
    this.type = NoteType.normal,
  }) : frequency = _calculateFrequency(note, type);

  static double _calculateFrequency(Note note, NoteType type) {
    double baseFreq = note.frequency;
    switch (type) {
      case NoteType.normal:
        return baseFreq;
      case NoteType.sharp:
        return baseFreq * 1.059463; // 半音上升
      case NoteType.flat:
        return baseFreq / 1.059463; // 半音下降
      case NoteType.high:
        return baseFreq * 2; // 高八度
      case NoteType.low:
        return baseFreq / 2; // 低八度
    }
  }

  String get displayName {
    String name = note.displayName;
    switch (type) {
      case NoteType.normal:
        return name;
      case NoteType.sharp:
        return '$name#';
      case NoteType.flat:
        return '$name♭';
      case NoteType.high:
        return '$name↑';
      case NoteType.low:
        return '$name↓';
    }
  }
}
