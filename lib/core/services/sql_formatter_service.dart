class SqlFormatterService {
  const SqlFormatterService();

  static const _keywords = {
    'SELECT',
    'FROM',
    'WHERE',
    'AND',
    'OR',
    'JOIN',
    'LEFT',
    'RIGHT',
    'INNER',
    'OUTER',
    'ON',
    'INSERT',
    'INTO',
    'VALUES',
    'UPDATE',
    'SET',
    'DELETE',
    'CREATE',
    'TABLE',
    'ALTER',
    'DROP',
    'ORDER',
    'BY',
    'GROUP',
    'HAVING',
    'LIMIT',
    'OFFSET',
    'UNION',
    'AS',
    'DISTINCT',
    'BETWEEN',
    'IN',
    'NOT',
    'NULL',
    'IS',
    'EXISTS',
    'CASE',
    'WHEN',
    'THEN',
    'ELSE',
    'END',
    'LIKE',
  };

  static const _majorClauses = [
    'SELECT',
    'FROM',
    'WHERE',
    'JOIN',
    'LEFT JOIN',
    'RIGHT JOIN',
    'INNER JOIN',
    'ORDER BY',
    'GROUP BY',
    'HAVING',
    'LIMIT',
    'INSERT INTO',
    'VALUES',
    'UPDATE',
    'SET',
    'DELETE FROM',
    'UNION',
  ];

  static const _indentAfterClauses = {'SELECT', 'SET', 'VALUES'};

  String format(String input) {
    final tokens = <_SqlToken>[];
    final buffer = StringBuffer();
    var inString = false;
    var stringChar = '';

    void flush() {
      if (buffer.isNotEmpty) {
        final text = buffer.toString();
        buffer.clear();
        tokens.add(_SqlToken(text, _identifyTokenType(text)));
      }
    }

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];

      if (inString) {
        buffer.write(ch);
        if (ch == stringChar) {
          if (i + 1 < input.length && input[i + 1] == stringChar) {
            continue;
          }
          flush();
          inString = false;
        }
        continue;
      }

      if (ch == "'" || ch == '"') {
        flush();
        inString = true;
        stringChar = ch;
        buffer.write(ch);
        continue;
      }

      if (ch == '(' || ch == ')') {
        flush();
        tokens.add(_SqlToken(ch, _SqlTokenType.paren));
        continue;
      }

      if (ch == ',') {
        flush();
        tokens.add(_SqlToken(',', _SqlTokenType.comma));
        continue;
      }

      if (ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r') {
        flush();
        continue;
      }

      buffer.write(ch);
    }
    flush();

    final lines = <String>[];
    var currentLine = StringBuffer();
    var indentLevel = 0;

    var i = 0;
    while (i < tokens.length) {
      final token = tokens[i];

      if (token.type == _SqlTokenType.paren && token.text == '(') {
        currentLine.write(token.text);
        i++;
        continue;
      }

      if (token.type == _SqlTokenType.paren && token.text == ')') {
        currentLine.write(token.text);
        i++;
        continue;
      }

      if (token.type == _SqlTokenType.comma) {
        currentLine.write(',');
        lines.add('  ' * indentLevel + currentLine.toString().trim());
        currentLine.clear();
        i++;
        continue;
      }

      if (token.type == _SqlTokenType.word && _isMajorClause(tokens, i)) {
        final clauseLen = _majorClauseLength(tokens, i);
        final clauseName = _majorClauseName(tokens, i);

        if (currentLine.isNotEmpty) {
          lines.add('  ' * indentLevel + currentLine.toString().trim());
          currentLine.clear();
        }

        if (_indentAfterClauses.contains(clauseName) && indentLevel == 0) {
          indentLevel = 1;
        } else if (!_indentAfterClauses.contains(clauseName)) {
          indentLevel = 0;
        }

        final clauseWords = <String>[];
        for (var j = 0; j < clauseLen; j++) {
          clauseWords.add(tokens[i + j].text.toUpperCase());
        }
        currentLine.write(clauseWords.join(' '));
        i += clauseLen;
        continue;
      }

      if (token.type == _SqlTokenType.word) {
        final upper = token.text.toUpperCase();
        currentLine.write(
          _keywords.contains(upper) ? ' $upper' : ' ${token.text}',
        );
        i++;
        continue;
      }

      currentLine.write(' ${token.text}');
      i++;
    }

    if (currentLine.isNotEmpty) {
      lines.add('  ' * indentLevel + currentLine.toString().trim());
    }

    return lines.where((line) => line.trim().isNotEmpty).join('\n');
  }

  bool _isMajorClause(List<_SqlToken> tokens, int index) {
    return _majorClauseName(tokens, index).isNotEmpty;
  }

  int _majorClauseLength(List<_SqlToken> tokens, int index) {
    for (final clause in _majorClauses) {
      final words = clause.split(' ');
      if (_matchesClause(tokens, index, words)) return words.length;
    }
    return 1;
  }

  String _majorClauseName(List<_SqlToken> tokens, int index) {
    for (final clause in _majorClauses) {
      final words = clause.split(' ');
      if (_matchesClause(tokens, index, words)) return clause;
    }
    return '';
  }

  bool _matchesClause(List<_SqlToken> tokens, int index, List<String> words) {
    if (index + words.length > tokens.length) return false;
    for (var j = 0; j < words.length; j++) {
      if (tokens[index + j].type != _SqlTokenType.word ||
          tokens[index + j].text.toUpperCase() != words[j]) {
        return false;
      }
    }
    return true;
  }
}

enum _SqlTokenType { word, paren, comma, other }

class _SqlToken {
  final String text;
  final _SqlTokenType type;

  const _SqlToken(this.text, this.type);
}

_SqlTokenType _identifyTokenType(String text) {
  if (text == '(' || text == ')') return _SqlTokenType.paren;
  if (text == ',') return _SqlTokenType.comma;
  if (RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(text)) {
    return _SqlTokenType.word;
  }
  return _SqlTokenType.other;
}
