# Sertão Veredas — Texto de abertura

Texto exibido no início do jogo, com animação de digitação. Este arquivo reúne o texto final, as fontes de cada dado e as notas de uso.

Última verificação dos dados: dezembro de 2026.

## Texto final

A Caatinga só existe no Brasil. Resistiu à seca por milênios.

Mas não resiste à constante destruição causada por nós.

Em 1985, a vegetação nativa cobria 74% do bioma. Hoje, restam 63%. Em 40 anos, perdemos quase 10 milhões de hectares, quase um Pernambuco inteiro. Quase tudo virou pasto e lavoura.

Só em 2025, derrubamos 880 mil hectares. Mais de 2 mil por dia.

Sem vegetação, o solo seca, e o sertão vira deserto. No Brasil, a área atingida pela desertificação cresceu 170 mil km² em 20 anos. 39 milhões de pessoas vivem em áreas ameaçadas.

Mas a Caatinga sabe se recuperar. Onde paramos de destruir, 4,4 milhões de hectares já voltaram a ser vegetação nativa.

**Ela se salvaria sozinha, se a gente deixasse. Agora, cada semente é a chance de consertar o que fizemos.**

*Fontes: MapBiomas (Coleção 11, 2026) e INSA/Sudene.*

## Fontes de cada dado

| Dado no texto | Valor original | Fonte |
| --- | --- | --- |
| 74% em 1985 e 63% hoje | Vegetação nativa de 74,1% para 62,7% do bioma, entre 1985 e 2025 | MapBiomas, Coleção 11 (Factsheet Caatinga, 18/11/2026) |
| Quase 10 milhões de hectares | Perda líquida de 9,8 milhões de hectares (15,4%) entre 1985 e 2025 | MapBiomas, Coleção 11 (Factsheet Caatinga) |
| Quase tudo virou pasto e lavoura | Agropecuária ocupa 30,1 milhões de hectares, cerca de 97% das áreas que deixaram de ser vegetação nativa | MapBiomas, Coleção 11, conforme reportagem do Agrolink |
| 880 mil hectares em 2025 | 880,7 mil hectares de Caatinga suprimidos em 2025 | MapBiomas, Coleção 11, conforme reportagem do Agrolink |
| 170 mil km² em 20 anos | Área afetada pela desertificação no Brasil passou de 1,35 para 1,51 milhão de km² entre 2000 e 2020 | INSA/Sudene (Boletim Temático sobre Desertificação) e Agência Brasil |
| 39 milhões de pessoas | Cerca de 39 milhões de brasileiros vivem em áreas ameaçadas pela desertificação | INSA/Sudene e Agência Brasil |
| 4,4 milhões de hectares | Área que era agropecuária e voltou a ser vegetação nativa entre 1985 e 2025 | MapBiomas, Coleção 11, conforme reportagem do Agrolink |

### Links consultados

- MapBiomas, Factsheet Caatinga, Coleção 11: https://brasil.mapbiomas.org/wp-content/uploads/sites/3/2026/11/Factsheet-Caatinga-Colecao-11-18112026.pdf
- Agrolink, reportagem sobre usinas solares e a vegetação da Caatinga (dados da Coleção 11): https://www.agrolink.com.br/noticias/usinas-solares-avancam-sobre-a-vegetacao-nativa-da-caatinga_521247.html
- INSA/Sudene, Boletim Temático sobre Desertificação: https://www.gov.br/sudene/pt-br/assuntos/boletins-tematicos/arquivos/blt-sdn-desert.pdf
- Agência Brasil, risco de desertificação no Brasil (ago/2026): https://agenciabrasil.ebc.com.br/meio-ambiente/noticia/2026-08/risco-de-desertificacao-no-brasil-ameaca-seguranca-hidrica-e-alimentar

## Contas que não estão nas fontes

- **"Mais de 2 mil por dia":** 880,7 mil hectares divididos por 365 dão cerca de 2.400 hectares por dia.
- **"Quase um Pernambuco":** 9,8 milhões de hectares são 98 mil km², praticamente a área do estado (cerca de 98 mil km²).

## Pontos de atenção

- **Conferir antes de publicar:** os números de 97%, 880 mil hectares e 4,4 milhões de hectares foram lidos em uma reportagem que cita a Coleção 11 do MapBiomas, e não no relatório original. Vale confirmar no material completo do MapBiomas.
- **"Ela se salvaria sozinha":** os dados sustentam a ideia, porque a vegetação volta onde a pressão cessa. Mas a recuperação é lenta, e o coordenador do MapBiomas na Caatinga alerta que contar hectares não diz quanta Caatinga ainda funciona como Caatinga. A frase final é um fechamento forte, não uma promessa de recuperação imediata.
- **Desertificação:** os 170 mil km² e os 39 milhões valem para o Brasil inteiro, não só para a Caatinga. Por isso o texto diz "no Brasil".
- **Atualização:** esses números mudam todo ano. Ao atualizar, revisar também a data de verificação no topo deste arquivo e a linha de fontes que aparece na tela.

## Notas para a implementação

- Manter o texto em uma constante ou em um arquivo de texto separado, para ajustar sem mexer na lógica.
- Animação: `RichTextLabel` com `visible_characters` aumentando aos poucos, ou `visible_ratio` animado por um `Tween`.
- Fazer uma pausa entre os parágrafos e deixar o jogador pular a animação com clique ou espaço.
- Mostrar a linha de fontes ao final e manter o texto na tela por um instante antes do botão para começar.
- Todo o texto visível ao jogador fica em português.
