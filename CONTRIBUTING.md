# Contribuindo com o Profoot

Obrigado pelo interesse em contribuir! Este documento descreve o fluxo de trabalho e as convenções do projeto.

## Pré-requisitos

- [Godot Engine 4.7](https://godotengine.org/download) (versão padrão, sem .NET)
- [Git](https://git-scm.com/)
- (Opcional) Um editor com suporte a GDScript, como o próprio editor da Godot ou o VS Code

## Configurando o ambiente

```bash
git clone https://github.com/luizfernando1096lf-art/Profoot.git
cd Profoot
godot --path .   # abre o projeto no editor
```

O projeto é executado com Godot 4.7 (veja `project.godot`). O `.gitignore` já exclui o cache `.godot/`, builds em `build/` e saves locais em `saves/`.

## Executando os testes

Antes de abrir um pull request, rode a suíte de testes headless:

```bash
godot --headless --path . res://tests/test_runner.tscn
```

- Código de saída `0` = todos os testes passaram; `1` = alguma falha.
- A suíte usa apenas o slot de save 98 (reservado) e o remove ao final.

## Como contribuir

1. Abra uma **issue** descrevendo o bug ou a funcionalidade (use os templates disponíveis).
2. Faça um **fork** do repositório.
3. Crie uma branch a partir da `main`:
   ```bash
   git checkout -b feat/minha-funcionalidade
   # ou
   git checkout -b fix/meu-bug
   ```
4. Faça suas alterações, mantendo o estilo do código ao redor.
5. Rode os testes e certifique-se de que tudo passa.
6. Abra um **pull request** para a branch `main`, preenchendo o template.

## Estilo de código

- **GDScript**: use tabs para indentação (padrão da Godot), nomes em `snake_case` para arquivos/variáveis/funções e `PascalCase` para classes (`class_name`).
- Mantenha a estrutura existente: entidades em `scripts/game/entities/`, lógica de jogo em `scripts/game/services/` e telas/controladores em `scripts/ui/` e `scenes/ui/`.
- Textos da interface e mensagens voltadas ao jogador em português.
- Arquivos de texto com fim de linha **LF** e UTF-8 (o `.editorconfig` e o `.gitattributes` cuidam disso).
- Não commite arquivos gerados (`.godot/`, `build/`, `saves/`).

## Commits

Use mensagens claras e curtas, de preferência no padrão [Conventional Commits](https://www.conventionalcommits.org/pt-br/):

- `feat: adiciona negociação de empréstimo`
- `fix: corrige cálculo de saldo após promoção`
- `docs: atualiza instruções de build`
- `test: cobre transição de temporada`

## Issues

- **Bug**: descreva o que aconteceu, o que era esperado e o passo a passo para reproduzir; inclua versão do jogo/SO e, se possível, prints ou logs.
- **Sugestão**: explique o problema que a ideia resolve e como ela se encaixa no jogo.
- Verifique se já existe uma issue semelhante antes de abrir uma nova.

## Publicando uma release

Mantenedores publicam uma nova versão enviando uma tag `v*` a partir da `main`:

```bash
git tag v0.1.1
git push origin v0.1.1
```

O workflow [`.github/workflows/release.yml`](.github/workflows/release.yml) roda os testes, exporta o jogo para Windows e cria a release no GitHub com o zip e os executáveis anexados. Também é possível disparar o workflow manualmente pela aba **Actions** (útil para gerar um rascunho antes de publicar).

## Código de Conduta

Ao participar do projeto, você concorda em seguir o [Código de Conduta](CODE_OF_CONDUCT.md).
