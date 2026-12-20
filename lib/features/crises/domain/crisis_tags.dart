/// Tags rapides de déclencheurs et symptômes sérialisés proprement en tête
/// du champ `note` (sans migration de schéma SQLite ni rupture du backup v1).
///
/// Format : `[Aura, Stress] Note libre optionnelle`
abstract final class CrisisTags {
  static const List<String> defaultTags = <String>[
    'Aura',
    'Photophobie',
    'Phonophobie',
    'Nausées',
    'Stress',
    'Sommeil',
    'Écrans',
    'Météo',
    'Hydratation',
    'Cycle',
  ];

  static final RegExp _headerPattern = RegExp(r'^\[([^\]]+)\](?:\s+(.*))?$');

  /// Extrait les tags éventuels placés en tête de `rawNote` et le texte libre restant.
  static ({List<String> tags, String freeNote}) parse(String? rawNote) {
    final String trimmed = rawNote?.trim() ?? '';
    if (trimmed.isEmpty) {
      return (tags: const <String>[], freeNote: '');
    }

    final RegExpMatch? match = _headerPattern.firstMatch(trimmed);
    if (match == null) {
      return (tags: const <String>[], freeNote: trimmed);
    }

    final String rawTagList = match.group(1) ?? '';
    final List<String> tags = <String>[];
    final Set<String> seen = <String>{};
    for (final String part in rawTagList.split(',')) {
      final String clean = part.trim();
      if (clean.isNotEmpty && seen.add(clean)) {
        tags.add(clean);
      }
    }

    final String freeNote = (match.group(2) ?? '').trim();
    return (
      tags: List<String>.unmodifiable(tags),
      freeNote: freeNote,
    );
  }

  /// Sérialise les tags sélectionnés et la note libre dans un texte unique lisible.
  static String format({
    required Iterable<String> tags,
    required String freeNote,
  }) {
    final Set<String> uniqueTags = <String>{};
    for (final String tag in tags) {
      final String clean = tag.trim();
      if (clean.isNotEmpty) {
        uniqueTags.add(clean);
      }
    }

    // Ordonne les tags standards de façon déterministe, suivis des tags perso.
    final List<String> orderedTags = <String>[
      for (final String t in defaultTags)
        if (uniqueTags.remove(t)) t,
      ...uniqueTags,
    ];

    final String cleanNote = freeNote.trim();
    if (orderedTags.isEmpty) {
      return cleanNote;
    }
    final String header = '[${orderedTags.join(', ')}]';
    if (cleanNote.isEmpty) {
      return header;
    }
    return '$header $cleanNote';
  }
}
