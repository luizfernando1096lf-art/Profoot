# Profoot - Gerenciador de Futebol Brasileiro

[![Testes](https://github.com/luizfernando1096lf-art/Profoot/actions/workflows/tests.yml/badge.svg)](https://github.com/luizfernando1096lf-art/Profoot/actions/workflows/tests.yml)
[![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-blue)](LICENSE)

Profoot é um jogo de gerenciamento de futebol (manager) no estilo Brasfoot/Elifoot/Football Manager, focado no cenário brasileiro. Construído com Godot Engine 4.7 (GDScript).

## Screenshots

| Menu Principal | Seleção de Clube |
|---|---|
| ![Menu Principal](docs/screenshots/main_menu.png) | ![Seleção de Clube](docs/screenshots/club_selection.png) |
| **Painel Principal** | **Copa do Brasil** |
| ![Painel Principal](docs/screenshots/dashboard.png) | ![Copa do Brasil](docs/screenshots/copa_do_brasil.png) |
| **Elenco e Tática** | **Classificação** |
| ![Elenco e Tática](docs/screenshots/squad.png) | ![Classificação](docs/screenshots/standings.png) |
| **Transferências** | **Finanças** |
| ![Transferências](docs/screenshots/transfers.png) | ![Finanças](docs/screenshots/finances.png) |

## Como Jogar

1. Baixe a versão mais recente em [Releases](../../releases) (ou gere o executável localmente — veja [Build](#build)). Extraia o zip ou mantenha `Profoot.exe` e `Profoot.pck` na mesma pasta e execute `Profoot.exe`
2. **Menu Principal**: Novo Jogo > Selecione um clube brasileiro (Série A, B ou C)
3. **Montagem do Elenco**: Escolha formação (4-4-2, 4-3-3, etc.) e defina os 11 titulares
4. **Dashboard**: Central de comando com sidebar de navegação

## Rodando do Código-Fonte

Pré-requisitos: [Godot Engine 4.7](https://godotengine.org/download) (versão padrão, sem .NET).

```bash
# Abrir o editor
godot --path .

# Executar o jogo diretamente
godot --path . res://scenes/main_menu.tscn
```

## Testes Automatizados

Suite de integracao headless cobrindo criacao do mundo, Copa do Brasil, liga, detalhes de partida, save/load, UI e transicao de temporada:

```bash
godot --headless --path . res://tests/test_runner.tscn
```

A suite usa apenas o slot de teste 98 (reservado) e remove o arquivo ao final. O codigo de saida e `0` em caso de sucesso e `1` em caso de falha.

## Funcionalidades

### Copa do Brasil
- **60 clubes** (20 Série A + 20 Série B + 20 Série C)
- **15 grupos de 4** (máx 2 times da Série A por grupo)
- Fase de grupos: 3 rodadas (round-robin), 2 partidas por grupo por rodada
- **16 times no mata-mata**: 15 líderes de grupo + melhor 2º lugar
- **4 rodadas eliminatórias**: Oitavas, Quartas, Semi, Final
- Partidas únicas (ida única); empates no mata-mata dão +1 gol ao mandante
- Copa acontece **antes** do Campeonato Brasileiro a cada temporada
- Classificação dos 15 grupos visível durante a fase de grupos
- Página dedicada "Copa do Brasil" na sidebar com resultados + classificação
- Campeão registrado no histórico de campeões
- Geração dinâmica dos confrontos do mata-mata (cabeças de chave vs melhores)

### Ciclo de Jogo
- Simulação de rodadas de campeonato (pontos corridos, turno e returno)
- Temporadas anuais (ex: 2026 → 2027 → ...), sem "game over"
- Promoção/rebaixamento: 4 últimos caem, 4 primeiros da série inferior sobem
- Estatísticas individuais (gols, assistências, cartões, minutos)
- Lesões e recuperação; condição física após cada partida
- Evolução de jogadores por idade (crescem até 27, declinam após 31)
- Jogadores da base evoluem/regridem a cada temporada; promoção automática aos 21

### Elenco & Tática
- Tela de elenco com posição (Goleiro/Defensor/Meio-Campo/Atacante), OVR, condição, moral, forma, lesão
- 7 formações táticas (4-4-2, 4-3-3, 3-5-2, 4-2-3-1, 4-1-4-1, 5-3-2, 4-2-2-2)
- Auto-seleção dos 11 melhores conforme posições por formação
- Jogador lesionado não pode ser escalado
- Cores por atributo: verde (bom), amarelo (médio), vermelho (ruim)
- Detalhes do jogador: atributos, nacionalidade, estatísticas da temporada e carreira
- Renovação de contrato (custo: 4× salário) e venda de jogadores

### Transferências
- Mercado com filtros: posição, OVR mínimo e máximo
- Nacionalidade visível na tabela
- **Agentes livres estrangeiros**: 30-60 jogadores sem clube, contratáveis sem taxa
- Negociação com clubes: oferta → contraproposta → aceite/rejeição
- Jogador pode recusar transferência
- Limite de 35 jogadores no elenco; vendedor precisa ter >16 para liberar

### Comissão Técnica
- 5 funções: Técnico, Assistente, Olheiro, Fisioterapeuta, Preparador Físico
- **Mercado de profissionais**: até 20 candidatos por vez, baseados na reputação do clube
- Filtro por função; ordenado por habilidade
- **Regra do técnico único**: para contratar novo técnico, o atual é demitido automaticamente
- **Influência no desempenho**: técnico (+15% max), assistente (+5%), preparador físico (+3%) sobre as ratings em campo
- **Evolução sazonal**: habilidades sobem/descem conforme posição na liga; aposentadoria aos 66

### Patrocinadores
- 103 empresas em 20 setores
- 1 patrocinador master + 4 secundários
- Ofertas baseadas em reputação e posição na liga
- Receita anual exibida em Finanças

### Estádio
- **4 upgrades**: Geral, VIP, Suíte, Estacionamento (níveis 0-5)
- Capacidade total calculada por nível
- Custo de upgrade aumenta conforme nível
- Receita de bilheteria (capacidade × R$ 0,75 × 30 por temporada)
- Upgrade disponível quando saldo é suficiente

### Categoria de Base
- Até 20 jovens separados do elenco principal
- Revelar jovem (R$ 5.000): cria jogador 16-20 anos
- Promover ao elenco principal ou vender
- Evolução/regressão anual; promoção automática ao completar 21 anos

### Treinamento
- 3 intensidades: Leve, Moderado, Intenso
- Impacta forma e condição dos jogadores
- Intenso pula lesionados

### Partidas
- Resultados com eventos (gols, cartões, lesões, substituições)
- Estatísticas: posse, finalizações, escanteios, faltas, etc.
- Melhor em campo (MOTM) por partida
- Clique nos resultados para ver detalhes completos
- Realismo brasileiro: BASE_GOAL_RATE 1.6, meio-campo influencia gols, fator aleatório 0.7-1.5x
- Jogos do clube do jogador destacados com fundo diferenciado

### Classificação
- Cores: 1º verde, 2º-8º amarelo, 4 últimos vermelho
- Time do jogador sempre destacado com fundo `table_highlight` (#1f3a2e)
- Seletor de divisão (Série A/B/C) para ver classificação de qualquer liga

### Torcida & Diretoria
- Humor da torcida: Euforico → Revoltado (baseado na posição)
- Pressão da diretoria baixa/média/alta

### Save/Load
- Múltiplos slots (0-9) com nome personalizado

## Estrutura do Projeto

```
ProfootGodot/
├── .github/
│   ├── workflows/
│   │   ├── tests.yml           # CI: executa os testes headless
│   │   └── release.yml         # Publica a release ao enviar uma tag v*
│   ├── ISSUE_TEMPLATE/         # Templates de bug e sugestão
│   └── PULL_REQUEST_TEMPLATE.md
├── assets/              # Fontes e recursos visuais
├── docs/screenshots/    # Capturas de tela usadas no README
├── scenes/
│   ├── main_menu.tscn
│   └── ui/              # Telas do jogo (tscn)
├── scripts/
│   ├── data/            # Clubes brasileiros
│   ├── game/
│   │   ├── entities/    # Club, Player, Match, Staff, Season, etc.
│   │   ├── services/
│   │   │   ├── cup_engine.gd           # Geração de grupos + mata-mata da Copa do Brasil
│   │   │   ├── match_simulation_engine.gd
│   │   │   ├── league_engine.gd
│   │   │   ├── transfer_service.gd
│   │   │   └── sponsor_service.gd
│   │   ├── enums.gd
│   │   ├── game_data_context.gd
│   │   └── save_system.gd
│   └── ui/              # Controladores + telas
│       ├── game_manager.gd         # Singleton central (liga + copa)
│       ├── dashboard.gd            # Hub multi-página (inclui página da Copa)
│       ├── squad_screen.gd         # Gerenciamento de elenco
│       ├── player_detail.gd        # Popup de detalhes
│       ├── match_detail.gd         # Popup de partida
│       └── new_game_manager.gd     # Geração inicial
├── tests/               # Suite de testes headless (test_runner)
├── theme/               # Tema visual global
├── .gitignore
├── .gitattributes
├── .editorconfig
├── CONTRIBUTING.md
├── LICENSE              # GPL-3.0
├── export_presets.cfg
└── project.godot
```

> As pastas `build/` e `saves/` e o cache `.godot/` são ignorados pelo Git e não fazem parte do repositório.

## Diagrama de Fluxo

```
Menu Principal
  ├── Novo Jogo → Selecionar Clube → Montar Elenco
  └── Carregar Jogo ──────────────────┐
                                      ▼
                              DASHBOARD (Hub Central)
  ┌──────────────────────────────────────┬──────────────────────────────┐
  │ Sidebar (18 itens):                  │ Conteudo por pagina:         │
  │  • Painel Principal                  │  • Proximos jogos + msgs     │
  │  • Classificacao                     │  • Tabela colorida           │
  │  • Elenco/Tatica   → SquadScreen     │  • Formacao + titulares      │
  │  • Comissao Tecnica                  │  • Staff + mercado           │
  │  • Categoria de Base                 │  • Jovens (promover/vender)  │
  │  • Partidas                          │  • Rodada (click=det.)       │
  │  • Artilheiros                       │  • Artilheiros da temporada  │
  │  • Copa do Brasil                    │  • Grupos + mata-mata        │
  │  • Campeoes                          │  • Historico de campeoes     │
  │  • Transferencias                    │  • Mercado + filtros         │
  │  • Patrocinadores                    │  • Ofertas + contratos       │
  │  • Financas                          │  • Demonstrativo             │
  │  • Estadio                           │  • Upgrades de estadio       │
  │  • Treinamento                       │  • Intensidade               │
  │  • Lesionados                        │  • Jogadores lesionados      │
  │  • Historico                         │  • Msgs + resultados         │
  │  • Salvar Jogo                       │  • Slot + nome               │
  │  • Sair           → Menu Principal   │  • Botao: [AVANCAR]          │
  └──────────────────────────────────────┴──────────────────────────────┘

  Fluxo da Temporada:
  ┌─────────────────────────────────────────────────────────────────┐
  │  [Início] → Copa do Brasil (3 rodadas grupo + mata-mata)       │
  │       ↓                                                         │
  │  [Após Copa] → Campeonato Brasileiro (38 rodadas)              │
  │       ↓                                                         │
  │  [Fim] → Transições, renew, próxima temporada                  │
  │       ↓                                                         │
  │  [Nova Temporada] → Copa (novos grupos) + Brasileirão          │
  └─────────────────────────────────────────────────────────────────┘
```

## Tecnologias

- Godot Engine 4.7 (GDScript)
- Single-thread, autoload Singleton (GameManager)
- Dados gerados proceduralmente (clubes brasileiros reais, jogadores, comissão)
- Persistência via JSON
- 3 divisões (Série A, B, C) com 20 clubes cada

## Build

Os executáveis são gerados em `build/` (ignorada pelo Git) e distribuídos nas [Releases](../../releases) do repositório.

Pré-requisito: templates de exportação da Godot 4.7 instalados (Editor > Gerenciar Templates de Exportação).

```
Godot_v4.7-stable_win64.exe --headless --export-release "Windows Desktop" --path .
```

### Release automática

Ao enviar uma tag `v*`, o workflow [release.yml](.github/workflows/release.yml) roda os testes, exporta o jogo para Windows e publica a release com `Profoot.exe`, `Profoot.pck` e um zip pronto para download:

```bash
git tag v0.1.1
git push origin v0.1.1
```

## Contribuindo

Contribuições são bem-vindas! Leia o [CONTRIBUTING.md](CONTRIBUTING.md) antes de abrir uma issue ou pull request.

## Licença

Este projeto está licenciado sob a **GNU General Public License v3.0 (GPL-3.0)**. Veja o arquivo [LICENSE](LICENSE) para o texto completo.
