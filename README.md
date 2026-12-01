# Sertão Veredas

**Sertão Veredas** é um jogo estratégico por turnos desenvolvido no **Godot 4 (GDScript)** e ambientado na **Caatinga**. Em um tabuleiro 3×3, o jogador gerencia créditos ambientais para plantar e combinar árvores nativas do semiárido brasileiro, buscando zerar a poluição de CO₂ antes que o ecossistema entre em colapso.

---

## Temática e Objetivos de Desenvolvimento Sustentável (ODS)

O projeto conecta mecânicas de estratégia à educação ambiental, com foco em dois Objetivos de Desenvolvimento Sustentável da ONU:

### ODS 15 — Vida terrestre *(foco principal)*
O jogo valoriza a conservação, a recuperação e a biodiversidade da **Caatinga**, bioma exclusivamente brasileiro ameaçado pelo desmatamento e pela desertificação.
- **Espécies nativas reais**: todas as árvores jogáveis (**Aroeira**, **Umburana** e **Baraúna**) são espécies nativas da Caatinga ameaçadas ou vulneráveis, acompanhadas de nome científico, descrição real e curiosidades em tooltips educativos.
- **Conscientização baseada em dados**: a tela de abertura apresenta um texto educativo com dados reais sobre perda de vegetação nativa, regeneração e risco de desertificação no Brasil (fontes: **MapBiomas, Coleção 11** e **INSA/Sudene**).

### ODS 13 — Ação contra a mudança global do clima *(foco complementar)*
A mecânica central do jogo gira em torno do **acúmulo progressivo de CO₂** gerado continuamente a cada rodada (representado pela fábrica no cenário) e da necessidade de mitigação ativa por meio do sequestro de carbono.
- **Urgência climática**: a emissão de poluentes cresce a cada turno; adiar o reflorestamento aumenta o CO₂ acumulado e amplifica o dano sofrido por todo o ecossistema.
- **Mitigação contínua**: quanto mais poluição as árvores conseguem purificar, menor é o dano residual sobre o próprio reflorestamento, ilustrando a importância de agir rápido e em escala.

---

## Como Jogar

### Fluxo da partida
1. **Tela Inicial**: menu principal com opções para iniciar a jornada ou sair do jogo.
2. **Abertura Educativa**: introdução com animação de digitação contextualizando a situação atual da Caatinga e o papel do reflorestamento.
3. **Tabuleiro Principal**: onde ocorrem as rodadas de plantio, purificação e gestão de sinergias.

### Objetivo
Levar a **Poluição de CO₂** a `0` antes que todas as árvores morram ou que não seja mais possível replantar.

### Loop de cada rodada
1. **Escolher semente**: selecione uma espécie disponível na loja (respeitando seus créditos ambientais atuais).
2. **Plantar no tabuleiro**: clique em uma célula vazia do **tabuleiro 3×3**; o custo é descontado no momento do plantio.
3. **Avançar rodada**: clique em **Avançar rodada** para resolver a emissão de CO₂, a purificação das árvores, o dano ambiental e os créditos ganhos.

### Condições de fim de jogo
- **Vitória**: a poluição final da rodada chega a `0` (não há aplicação de dano na rodada em que a poluição é zerada).
- **Derrota**: após o jogador já ter plantado ao menos uma árvore, todas morrem e o tabuleiro fica vazio; ou não há árvores vivas e os créditos disponíveis são menores que o custo da semente mais barata.

---

## Sistemas do Jogo

### 1. Simulação de Poluição e Dano (`SistemaPoluicao`)
A poluição começa em **`150`** e evolui a cada rodada `n` (iniciando em `1`) na seguinte ordem:
1. **Geração de CO₂**: `10 + 1 × (rodada - 1)` (aumenta `1` ponto por rodada).
2. **Purificação**: soma da purificação de todas as árvores vivas no tabuleiro, multiplicada pelos bônus de sinergia ativos.
3. **Poluição restante**: `poluição_anterior + geração - purificação` (limitada ao mínimo de `0`).
4. **Dano proporcional**: se ainda houver poluição após a purificação, cada árvore sofre dano base de `poluição_restante × 0,06`, ajustado pelas reduções de dano das sinergias. Árvores com vida `<= 0` morrem e liberam a célula.

**Feedback visual dinâmico**: o céu e a tonalidade da fábrica alternam entre 4 níveis visuais conforme a proporção de poluição restante, enquanto cada árvore exibe sprites distintos para os estados **saudável**, **ferida** e **morrendo**.

### 2. Economia (Créditos Ambientais)
- **Créditos iniciais**: `30`.
- **Ganho por rodada**: `5` (base fixa) + `int(poluição_removida × 0,2)` + bônus de sinergias.

### 3. Espécies Nativas (Catálogo de Árvores)
As informações completas (incluindo nome científico, descrição ecológica e curiosidades) podem ser consultadas nos tooltips da loja e das árvores plantadas:

| Espécie | Nome científico | Custo | Vida máxima | Purificação/rodada | Papel estratégico |
|---|---|---:|---:|---:|---|
| **Aroeira** | *Myracrodruon urundeuva* | 10 | 28 | 5,0 | Versátil e econômica; ideal para estabilizar o início da partida. |
| **Umburana** | *Amburana cearensis* | 15 | 60 | 5,5 | Alta resistência; suporta poluição elevada por muitas rodadas. |
| **Baraúna** | *Schinopsis brasiliensis* | 20 | 18 | 14,0 | Altíssima purificação por espaço, porém frágil sem proteção. |

### 4. Sistema de Sinergias (`SistemaSinergias`)
Plantar múltiplas árvores da mesma espécie ou combinar espécies diferentes ativa **bônus acumuláveis** exibidos em tempo real no painel de sinergias (com detalhes completos no modal informativo). A redução total de dano por sinergias é limitada a **`65%`** (multiplicador mínimo de dano de `0,35`).

| Sinergia | Condição | Alcance | Efeitos por patamar |
|---|---|---|---|
| **Colheita da Aroeira** | 2 ou 4 Aroeiras | Global | `2`: `+1` crédito/rodada · `4`: `+3` créditos/rodada |
| **Muralha de Umburana** | 2 ou 4 Umburanas | Todo o tabuleiro | `2`: `-12%` de dano · `4`: `-25%` de dano |
| **Vigor da Baraúna** | 2 ou 4 Baraúnas | Própria espécie | `2`: `+15%` purificação · `4`: `+35%` purificação |
| **Abrigo da Caatinga** | Umburana + Baraúna | Apenas Baraúna | `-25%` de dano nas Baraúnas |
| **Vereda Viva** | Aroeira + Umburana + Baraúna | Todo o tabuleiro | `+12%` purificação, `-10%` dano e `+2` créditos/rodada |

---

## Estrutura do Projeto

O projeto adota arquitetura **orientada a dados** (recursos `.tres` para balanceamento, espécies e sinergias) e **comunicação desacoplada via sinais** entre módulos:

```text
Sertao-Veredas/
├── assets/
│   ├── arte/          # Sprites em pixel art (árvores, cenário, ícones, tabuleiro)
│   ├── fontes/        # Fontes utilizadas na interface (BoldPixels e BridgeParapet)
│   └── temas/         # Tema visual principal da UI
├── dados/
│   ├── arvores/       # Recursos .tres das espécies e catálogo de árvores
│   ├── sinergias/     # Recursos .tres das sinergias e catálogo de sinergias
│   └── config_jogo.tres # Parâmetros globais de balanceamento da simulação
├── docs/              # Texto de abertura com fontes e documentação do MVP
├── ferramentas/       # Script Python para geração dos sprites em pixel art
├── src/
│   ├── arvores/       # DadosArvore, CatalogoArvores e instância ArvorePlantada
│   ├── interface/     # HUD principal, rodapé, modal de sinergias e tela de fim de jogo
│   ├── loja/          # Painel da loja e cartões de sementes
│   ├── nucleo/        # Estado, configuração, simulação de poluição, sinergias e gerenciador
│   ├── principal/     # Tela inicial, abertura educativa e cena principal de integração
│   └── tabuleiro/     # Grade 3×3 e comportamento individual das células
└── testes/            # Cenas e scripts de testes unitários e de integração
```

---

## Como Executar e Testar
### Método mais rápido
1. Instale o executável na aba de releases desse repositório.
2. Abra o executável.

### Executando o jogo
1. Instale o **Godot 4** (projeto configurado com o renderizador `GL Compatibility`).
2. Clone o repositório e importe o arquivo `project.godot` no Godot.
3. Execute o projeto pressionando **`F5`** (a cena inicial é `src/principal/tela_inicial.tscn`).

### Testes automatizados
A pasta `testes/` reúne cenas e scripts dedicados para validar cada módulo isoladamente e os fluxos principais:
- `teste_sistema_poluicao.tscn` / `.gd` — regras de geração, remoção de CO₂ e dano proporcional.
- `teste_sistema_sinergias.tscn` / `.gd` — cálculo de patamares, multiplicadores e limite de redução de dano.
- `teste_tabuleiro.tscn` / `.gd` — plantio, aplicação de dano e remoção de árvores mortas.
- `teste_painel_loja.tscn` / `.gd` — exibição do catálogo, disponibilidade por créditos e seleção.
- `teste_principal_interface.tscn` / `.gd` e `teste_principal_fim_de_jogo.tscn` / `.gd` — integração de HUD, vitória, derrota e reinício.
- `teste_fluxo_abertura.gd` — navegação do menu inicial até a cena principal passando pela introdução.

### Geração de sprites (opcional)
Os sprites em pixel art em `assets/arte/` são gerados pelo script `ferramentas/gerar_sprites.py` (requer Python 3 com `pillow` e `numpy`):

```bash
python3 ferramentas/gerar_sprites.py
```

---

## Documentação e Contribuição

- [Guia de contribuição](CONTRIBUTING.md) — padrão de commits, branches e fluxo de pull requests.
- [Texto de abertura e fontes](docs/texto-abertura.md) — texto completo da introdução e referências dos dados sobre a Caatinga.
- [Especificação do MVP](docs/tarefas-mvp.md) — contratos entre módulos e arquitetura base do projeto.
