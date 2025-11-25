import 'package:flutter/material.dart';

class TelaResultados extends StatelessWidget {
  final String texto;

  const TelaResultados({super.key, required this.texto});

  Map<String, dynamic> _calcularMetricas(String texto) {
    final charCountComEspacos = texto.length;
    final charCountSemEspacos = texto.replaceAll(RegExp(r'\s'), '').length;

    final palavrasLista = texto.trim().split(RegExp(r'\s+'));
    final wordCount = texto.trim().isEmpty ? 0 : palavrasLista.length;

    final frases = texto
        .split(RegExp(r'[.!?]+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
    final sentenceCount = frases.length;

    final tempoDeLeituraMinutos = wordCount / 250;

    final stopWords = {
      'a',
      'as',
      'o',
      'os',
      'que',
      'de',
      'do',
      'da',
      'dos',
      'das',
      'para',
      'com',
      'sem',
      'mas',
      'e',
      'ou',
      'em',
      'no',
      'na',
      'nos',
      'nas',
      'por',
      'um',
      'uma',
      'uns',
      'umas',
      'é',
      'são',
      'foi',
      'ser',
      'se',
      'eu',
      'você',
      'ele',
      'ela',
      'meu',
      'seu',
      'isso',
      'aquilo',
      'entre',
      'até'
    };

    final frequencyMap = <String, int>{};
    final textoLimpo = texto
        .toLowerCase()
        .replaceAll(RegExp(r'[^\p{L}\s]', unicode: true), '');

    for (var palavra in textoLimpo.split(RegExp(r'\s+'))) {
      if (palavra.isNotEmpty && !stopWords.contains(palavra)) {
        frequencyMap[palavra] = (frequencyMap[palavra] ?? 0) + 1;
      }
    }

    final sortedWords = frequencyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'charCountComEspacos': charCountComEspacos,
      'charCountSemEspacos': charCountSemEspacos,
      'wordCount': wordCount,
      'sentenceCount': sentenceCount,
      'tempoDeLeitura': tempoDeLeituraMinutos,
      'topWords': sortedWords.take(5).toList(),
    };
  }

  String _formatarTempo(double minutos) {
    if (minutos == 0) return "~0 seg";
    if (minutos < 1) return "~${(minutos * 60).ceil()} seg";
    return "~${minutos.ceil()} min";
  }

  Widget _buildCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitulo(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resultados = _calcularMetricas(texto);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 4,
        shadowColor: Colors.black26,
        centerTitle: true,
        title: const Text(
          "Resultados da Análise",
          style: TextStyle(color: Colors.black87),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitulo("Estatísticas"),
            _buildCard(
              "Caracteres (com espaços)",
              "${resultados['charCountComEspacos']}",
              Icons.text_fields,
              Colors.blue,
            ),
            const SizedBox(height: 14),
            _buildCard(
              "Caracteres (sem espaços)",
              "${resultados['charCountSemEspacos']}",
              Icons.space_bar,
              Colors.orange,
            ),
            const SizedBox(height: 14),
            _buildCard(
              "Total de Palavras",
              "${resultados['wordCount']}",
              Icons.format_list_numbered,
              Colors.green,
            ),
            const SizedBox(height: 14),
            _buildCard(
              "Total de Frases",
              "${resultados['sentenceCount']}",
              Icons.list_alt_outlined,
              Colors.purple,
            ),
            const SizedBox(height: 14),
            _buildCard(
              "Tempo de Leitura",
              _formatarTempo(resultados['tempoDeLeitura']),
              Icons.timer_outlined,
              Colors.red,
            ),
            const SizedBox(height: 25),
            _buildTitulo("Palavras Mais Frequentes"),
            if ((resultados['topWords'] as List).isNotEmpty)
              ...((resultados['topWords'] as List).map((entry) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Text(
                    "\"${entry.key}\" — ${entry.value}x",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                );
              }))
            else
              const Text(
                "Nenhuma palavra relevante encontrada.",
                style: TextStyle(
                    color: Colors.black54, fontStyle: FontStyle.italic),
              ),
            const SizedBox(height: 35),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Voltar",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
