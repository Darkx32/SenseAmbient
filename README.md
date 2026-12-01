# SenseAmbient

**Português** | [English](README.en.md)

Aplicação interativa sensorial desenvolvida na **Godot Engine 4.7** com foco em dispositivos móveis. O projeto reúne telas temáticas que exploram diferentes estados emocionais por meio de visuais procedurais, partículas, áudio ambiente e interações por toque.

---

## Telas e Experiências

O usuário navega entre as telas deslizando horizontalmente pela tela:

1. **Joy (`joyScreen`)**
   - Terreno de grama gerado proceduralmente em `TileMapLayer` com variações de flores e pedras.
   - Toques na tela criam explosões de flores (`GPUParticles2D`) acompanhadas de efeito sonoro e música ambiente.

2. **Sad (`sadScreen`)**
   - Cenário noturno com luzes oscilantes da cidade, música e som contínuo de chuva.
   - Ao tocar na tela, um relâmpago procedural (`Line2D`) corta o céu com clarão, seguido pelo som de trovão com atraso aleatório e resposta de vibração.

3. **Anxiety (`anxietyScreen`)**
   - Fundo estilo papel onde cada toque gera um emaranhado procedural de linhas desenhadas progressivamente em tempo real, acompanhado de som de papel e vibração.

4. **Relax (`relaxScreen`)**
   - Bolhas suaves surgem dentro de uma área segura (evitando cantos arredondados de celulares) para serem estouradas com som e partículas.
   - Após estourar entre 30 e 50 bolhas, um evento caótico preenche a tela com várias bolhas de uma só vez até que todas sejam estouradas, retornando então ao ritmo normal.

---

## Arquitetura

- **`scripts/main.gd`**: gerencia o carrossel horizontal (`ScreenContainer`), detecta gestos de deslize (`InputEventScreenDrag`) com resistência nas extremidades, transições suaves via `Tween`, ativação de áudio/estado (`selected`) e despacho de toques (`on_tap`) apenas para a tela ativa.
- **Telas independentes**: cada tela implementa `on_tap(local_position)`, `selected(is_selected)` e `clear()`, permitindo limpar partículas, áudios e animações ao trocar de página.

### Estrutura de Pastas

```text
├── addons/      # Plugins do projeto
├── assets/      # Sprites, áudios, fontes e recursos visuais
├── prefabs/     # Cenas reutilizáveis (partículas, luzes e sons)
├── scenes/      # Cena principal (main.tscn) e telas temáticas
├── scripts/     # Scripts GDScript das telas e efeitos
└── shaders/     # Shaders customizados
```

---

## Como Executar

1. Abra o projeto na **Godot Engine 4.7** (ou superior compatível).
2. Execute a cena principal (`scenes/main.tscn`) — o suporte a mouse emulando toque já está habilitado no `project.godot` para testes no desktop.
3. Para gerar o APK Android, utilize o preset **Android** configurado em `export_presets.cfg`.
