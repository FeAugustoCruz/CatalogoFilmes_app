/// O TMDB devolve países e idiomas em inglês (ou no nome nativo) e não traduz
/// personagens. Aqui ficam as traduções feitas no próprio app.
/// Para acrescentar um país ou idioma, basta incluir uma linha na tabela.

const _paises = <String, String>{
  'US': 'Estados Unidos', 'GB': 'Reino Unido', 'FR': 'França', 'DE': 'Alemanha',
  'IT': 'Itália', 'ES': 'Espanha', 'PT': 'Portugal', 'BR': 'Brasil',
  'CA': 'Canadá', 'MX': 'México', 'AR': 'Argentina', 'CL': 'Chile',
  'CO': 'Colômbia', 'PE': 'Peru', 'UY': 'Uruguai', 'VE': 'Venezuela', 'CU': 'Cuba',
  'JP': 'Japão', 'KR': 'Coreia do Sul', 'KP': 'Coreia do Norte', 'CN': 'China',
  'HK': 'Hong Kong', 'TW': 'Taiwan', 'IN': 'Índia', 'PK': 'Paquistão',
  'BD': 'Bangladesh', 'TH': 'Tailândia', 'VN': 'Vietnã', 'ID': 'Indonésia',
  'PH': 'Filipinas', 'MY': 'Malásia', 'SG': 'Singapura',
  'AU': 'Austrália', 'NZ': 'Nova Zelândia',
  'RU': 'Rússia', 'UA': 'Ucrânia', 'BY': 'Bielorrússia', 'PL': 'Polônia',
  'CZ': 'Tchéquia', 'SK': 'Eslováquia', 'HU': 'Hungria', 'RO': 'Romênia',
  'BG': 'Bulgária', 'RS': 'Sérvia', 'HR': 'Croácia', 'SI': 'Eslovênia',
  'BA': 'Bósnia e Herzegovina', 'EE': 'Estônia', 'LV': 'Letônia', 'LT': 'Lituânia',
  'SE': 'Suécia', 'NO': 'Noruega', 'DK': 'Dinamarca', 'FI': 'Finlândia', 'IS': 'Islândia',
  'NL': 'Países Baixos', 'BE': 'Bélgica', 'LU': 'Luxemburgo', 'CH': 'Suíça',
  'AT': 'Áustria', 'IE': 'Irlanda', 'GR': 'Grécia', 'MT': 'Malta', 'CY': 'Chipre',
  'TR': 'Turquia', 'IL': 'Israel', 'LB': 'Líbano', 'IR': 'Irã', 'IQ': 'Iraque',
  'SA': 'Arábia Saudita', 'AE': 'Emirados Árabes Unidos', 'QA': 'Catar',
  'EG': 'Egito', 'MA': 'Marrocos', 'DZ': 'Argélia', 'TN': 'Tunísia',
  'ZA': 'África do Sul', 'NG': 'Nigéria', 'KE': 'Quênia', 'SN': 'Senegal',
  'KZ': 'Cazaquistão', 'GE': 'Geórgia', 'AM': 'Armênia', 'MN': 'Mongólia',
  // Países que não existem mais
  'SU': 'União Soviética', 'YU': 'Iugoslávia', 'XC': 'Tchecoslováquia', 'DD': 'Alemanha Oriental',
};

const _idiomas = <String, String>{
  'en': 'Inglês', 'pt': 'Português', 'es': 'Espanhol', 'fr': 'Francês',
  'de': 'Alemão', 'it': 'Italiano', 'ja': 'Japonês', 'ko': 'Coreano',
  'zh': 'Mandarim', 'cn': 'Cantonês', 'ru': 'Russo', 'hi': 'Hindi',
  'ar': 'Árabe', 'tr': 'Turco', 'pl': 'Polonês', 'nl': 'Holandês',
  'sv': 'Sueco', 'no': 'Norueguês', 'nb': 'Norueguês', 'da': 'Dinamarquês',
  'fi': 'Finlandês', 'is': 'Islandês', 'cs': 'Tcheco', 'sk': 'Eslovaco',
  'hu': 'Húngaro', 'ro': 'Romeno', 'el': 'Grego', 'he': 'Hebraico',
  'fa': 'Persa', 'th': 'Tailandês', 'vi': 'Vietnamita', 'id': 'Indonésio',
  'ms': 'Malaio', 'tl': 'Tagalo', 'uk': 'Ucraniano', 'bg': 'Búlgaro',
  'sr': 'Sérvio', 'hr': 'Croata', 'sl': 'Esloveno', 'bs': 'Bósnio',
  'mk': 'Macedônio', 'et': 'Estoniano', 'lv': 'Letão', 'lt': 'Lituano',
  'be': 'Bielorrusso', 'sq': 'Albanês', 'ka': 'Georgiano', 'hy': 'Armênio',
  'az': 'Azeri', 'kk': 'Cazaque', 'mn': 'Mongol', 'la': 'Latim',
  'ca': 'Catalão', 'eu': 'Basco', 'gl': 'Galego', 'ga': 'Irlandês', 'cy': 'Galês',
  'ta': 'Tâmil', 'te': 'Telugu', 'bn': 'Bengali', 'ur': 'Urdu', 'pa': 'Punjabi',
  'ml': 'Malaiala', 'kn': 'Canarim', 'mr': 'Marata', 'ne': 'Nepalês', 'si': 'Cingalês',
  'sw': 'Suaíli', 'af': 'Africâner', 'yi': 'Iídiche', 'ku': 'Curdo', 'ps': 'Pachto',
  'am': 'Amárico', 'my': 'Birmanês', 'km': 'Khmer', 'lo': 'Laosiano',
  'sa': 'Sânscrito', 'eo': 'Esperanto',
  'xx': 'Sem diálogos', // o TMDB usa "xx" para "No Language"
};

/// [iso] = código do país (ex.: "US"); [nomeIngles] só é usado se o país não estiver na tabela.
String nomePais(String? iso, String? nomeIngles) =>
    _paises[iso?.toUpperCase()] ?? (nomeIngles ?? iso ?? '');

/// [iso] = código do idioma (ex.: "en"); [nomeIngles] só é usado se o idioma não estiver na tabela.
String nomeIdioma(String? iso, String? nomeIngles) =>
    _idiomas[iso?.toLowerCase()] ?? (nomeIngles ?? iso ?? '');

/// Traduz só as palavras comuns que o TMDB escreve em inglês nos créditos.
/// Nomes próprios de personagens (Cooper, Han Solo...) são mantidos como estão.
String traduzirPersonagem(String s) {
  var t = s.trim();
  if (t.isEmpty) return t;

  t = t.replaceAll(RegExp(r'\(voice\)', caseSensitive: false), '(voz)');
  t = t.replaceAll(RegExp(r'\(uncredited\)', caseSensitive: false), '(não creditado)');
  t = t.replaceAll(RegExp(r'\(archive footage\)', caseSensitive: false), '(imagens de arquivo)');
  t = t.replaceAll(RegExp(r'\(cameo\)', caseSensitive: false), '(participação especial)');
  t = t.replaceAll(RegExp(r'\bHimself\b'), 'Ele mesmo');
  t = t.replaceAll(RegExp(r'\bHerself\b'), 'Ela mesma');
  t = t.replaceAll(RegExp(r'\bThemselves\b'), 'Eles mesmos');
  t = t.replaceAll(RegExp(r'\bAdditional Voices\b'), 'Vozes adicionais');

  if (t == 'Self') return 'Ele(a) mesmo(a)';
  if (t == 'Narrator') return 'Narrador(a)';

  // "Young Han Solo" -> "Han Solo (jovem)"
  if (t.startsWith('Young ')) t = '${t.substring(6)} (jovem)';

  return t;
}