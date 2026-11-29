# Pokémon Omega Ruby / Alpha Sapphire — RG DS Port (ROCKNIX)

**Português** | [English](README.en.md)

Porte **nativo** de *Pokémon Omega Ruby* e *Alpha Sapphire* para o **Anbernic RG DS** com **ROCKNIX**, com as duas telas, toque, som e
controles.

Não é um emulador: o código do jogo é traduzido para código nativo ARM64 pelo
[3dsrecomp](https://github.com/nathsou/3dsrecomp), e este repositório traz as adaptações que fazem isso funcionar
e rodar bem no RG DS (GPU Mali-G52, duas telas de 640×480, CPU RK3568).

> **Este repositório não contém nenhum arquivo do jogo.** Você precisa do seu próprio cartucho de Pokémon Omega Ruby ou Alpha Sapphire
> e de um dump dele feito por você. Não distribua dumps, executáveis compilados nem os arquivos gerados a partir do jogo.

> [!WARNING]
> **Ainda podem acontecer travamentos (freezes) espontâneos, principalmente em batalhas.** Eles foram reduzidos ao
> máximo, mas não eliminados. Salve com frequência e mantenha backup dos seus saves. Se acontecer, abra uma issue com o
> `log.txt` da pasta do save.

---

## Destaques

| | |
|---|---|
| **Desempenho** | 30 FPS na velocidade original do 3DS em cidades e rotas; batalhas e cenas pesadas assistidas por pulo de quadros + geração de quadros |
| **Duas telas** | tela de cima no painel de cima, tela de baixo (com toque) no painel de baixo |
| **Geração de quadros** | própria do porte: preenche os quadros pulados com movimento interpolado, até 32 imagens/s (ajustável) sem tirar CPU dos quadros reais |
| **Velocidade do 3DS** | a lógica do jogo roda a 30 FPS mesmo quando nem todo quadro é desenhado |
| **Vértices nativos (AOT)** | os programas de vértices do jogo são traduzidos para código nativo enquanto você joga (passo 7) |
| **Menu do porte** | botão Home: cores (saturação, contraste, gama, temperatura, nitidez), turbo no L2, contador de FPS, hora e bateria |
| **Estabilidade** | proteção de memória, gravação segura das configurações, música sem travar nem dobrar nas cenas pesadas e proteção contra um travamento raro do som |

## Requisitos

**Aparelho**
- Anbernic **RG DS** com **ROCKNIX** instalado (testado com a versão `next` de 01/10/2026), conectado ao Wi-Fi.
- ~2,5 GB livres no cartão (`/storage`).

**Computador** (para compilar, uma vez)
- Windows 10/11 com **WSL 2**, ou Linux x86-64.
- ~15 GB livres e conexão com a internet.

**Jogo**
- A ROM do **seu** cartucho de *Pokémon Omega Ruby* (ID `000400000011C400`) ou *Alpha Sapphire*
  (ID `000400000011C500`), **obrigatoriamente no formato `.3ds`, descriptografada**. Ela pode ser feita num 3DS com
  homebrew usando o GodMode9 (opção de dump de cartucho descriptografado, salvando como `.3ds`).
  - **Não servem:** `.cia`, `.cxi`, ROMs criptografadas nem arquivos compactados (`.zip`, `.7z`): extraia antes.
  - O jogo (OR ou AS) e a região são **detectados automaticamente** pelo passo 3. Qualquer região serve (EUA,
    Europa, Japão, Coreia). **Testado de verdade só com o Omega Ruby EUA Rev 2**; as outras versões devem funcionar,
    mas não foram testadas.
  - O idioma segue a região: ROMs do **Japão** abrem em japonês e as da **Coreia** em coreano, com o **menu do
    porte traduzido** para a mesma língua. As outras abrem em inglês (outro idioma: `RECOMP_LANGUAGE` no atalho).
  - No Alpha Sapphire, a cor de destaque do menu do porte é azul (`#206DD6`); no Omega Ruby, vermelho-rosê (`#FF003B`).

---

## Instalação

Os comandos abaixo rodam **no Ubuntu do WSL como root**. Os scripts usam a pasta de trabalho `/root/oras-rgds`, que
pode ser trocada com a variável `ORAS_WORK`.

### 1. Preparar o RG DS

1. No ROCKNIX, abra **Network Settings**, ligue o Wi-Fi e o **SSH** (*Enable SSH*).
2. Anote o **IP** do aparelho (aparece nas configurações de rede, por exemplo `192.168.0.50`).

### 2. Instalar o Ubuntu no WSL (Windows)

No PowerShell:

```powershell
wsl --install -d Ubuntu-24.04
```

Depois, abra o Ubuntu como root:

```powershell
wsl -d Ubuntu-24.04 -u root
```

### 3. Dar acesso do PC ao RG DS (chave SSH)

No Ubuntu, troque `IP_DO_RGDS` pelo IP anotado:

```sh
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
ssh-copy-id root@IP_DO_RGDS
```

A senha root padrão do ROCKNIX é `rocknix`. Depois disso, os scripts acessam o aparelho sem pedir senha.

### 4. Baixar este repositório

```sh
cd /root
git clone https://github.com/DHollanda/Pokemon-ORAS-Anbernic-RGDS-Rocknix.git
cd Pokemon-ORAS-Anbernic-RGDS-Rocknix
```

### 5. Compilar e instalar

Rode os scripts em ordem:

| Passo | Comando | O que faz | Tempo aprox. |
|---|---|---|---|
| 1 | `sh scripts/01_preparar_ambiente.sh` | compiladores, 3dsrecomp, Vulkan, SDL 3 | 10–20 min |
| 2 | `sh scripts/02_aplicar_patch.sh` | aplica as adaptações do porte ao 3dsrecomp | segundos |
| 3 | `sh scripts/03_extrair_jogo.sh "/mnt/c/Users/VOCE/Downloads/Pokemon Omega Ruby.3ds"` | extrai o **seu** dump e os arquivos de sistema | 2–5 min |
| 4 | `sh scripts/04_preparar_rgds.sh IP_DO_RGDS` | copia as bibliotecas do RG DS para a compilação cruzada | 1 min |
| 5 | `sh scripts/05_compilar.sh` | traduz o jogo para C e compila para o RG DS | 15–25 min |
| 6 | `sh scripts/06_instalar.sh IP_DO_RGDS` | envia o porte (~1,8 GB) e cria o atalho | 5–60 min (depende do Wi-Fi) |

> **A ROM precisa ser `.3ds`** (descriptografada). No WSL, os arquivos do Windows ficam em `/mnt/c/...`. Por exemplo,
> `C:\Users\Maria\Downloads\jogo.3ds` vira `/mnt/c/Users/Maria/Downloads/jogo.3ds`.

### 6. Jogar

1. No RG DS, atualize a lista de jogos (*Start → Game Settings → Update Gamelists*) ou reinicie o aparelho.
2. Abra **Ports → Omega Ruby RGDS Port** (ou **Alpha Sapphire RGDS Port**).

Na primeira vez, o jogo prepara os efeitos visuais conforme eles aparecem, e pode haver pequenas engasgadas. Elas
ficam guardadas e não se repetem.

### 7. Mais desempenho (recomendado)

Enquanto você joga, o porte registra os programas de vértices do jogo que ainda não foram traduzidos para código
nativo. De tempos em tempos, principalmente depois de visitar lugares novos, batalhas e golpes, rode:

```sh
sh scripts/07_atualizar_aot.sh IP_DO_RGDS
```

O script busca os programas registrados, traduz para código nativo, recompila e atualiza o executável no aparelho.
Feche e abra o jogo para usar a versão nova. Cada rodada deixa mais partes do jogo mais rápidas.

---

## Controles

| RG DS | 3DS |
|---|---|
| Botões, D-pad, analógico | os mesmos do 3DS (analógico = Circle Pad) |
| Tela de baixo | tela de toque |
| **X** | X do 3DS (abre o menu do jogo); **Y** é o Y do 3DS |
| **Botão de trocar telas** (ao lado do botão da Anbernic) ou **Select + Start** | abre/fecha o menu do porte (o jogo fica pausado enquanto ele está aberto). O botão da Anbernic não abre o menu |
| **L2** | liga/desliga o **turbo** (velocidade escolhida no menu) |

## Menu do porte

Abra com o **botão de trocar telas** (ou Select + Start). O menu aparece na tela de baixo, e a de cima continua mostrando o jogo. Navegue com o D-pad, **A** escolhe, **←/→** mudam um valor, **B** volta. No topo
aparecem a hora e a bateria. Tudo fica salvo no `settings.ini` e vale na próxima vez que o jogo abrir.

| Página | Opções |
|---|---|
| Principal | **FPS counter** (contador de FPS: `30 FPS`, ou `20 FPS \| 30 FPS FG` com a geração de quadros: reais \| na tela), **Volume**, **Restart game** |
| Saves | backup agora, backup a cada abertura (guarda as 3 últimas cópias automáticas), restaurar ou apagar backups |
| **Image & colors** | predefinições **Original**, **3DS screen**, **Vivid**, **Extra Vivid** (as duas com brilho +2), **Cool** e **Custom**; saturação, contraste, brilho, gama, temperatura de cor (quente/fria) e nitidez. Enquanto esta página está aberta, o menu fica só na tela de baixo e a de cima mostra a mudança na hora |
| Graphics | anti-aliasing (o resto fica fixo nos valores feitos para o RG DS) |
| Controls | L2 = turbo de 150% (desligado: L2 vira o ZL), sensibilidade, **suavização** e zona morta do analógico |

## Onde ficam os arquivos

| | Caminho no RG DS |
|---|---|
| Porte | `/storage/roms/ports/omega-ruby-rgds/` (Alpha Sapphire: `alpha-sapphire-rgds/`) |
| Saves e configurações | `.../save/000400000011c400/` (Alpha Sapphire: `.../save/000400000011c500/`) |
| Backups automáticos do save | `.../save/<ID>/backups/` |
| Registro (para diagnóstico) | `.../log.txt` |
| Atalho | `/storage/roms/ports/Omega Ruby RGDS Port.sh` (ou `Alpha Sapphire RGDS Port.sh`) |

## Ajustes (no atalho)

O atalho (`Omega Ruby RGDS Port.sh` ou `Alpha Sapphire RGDS Port.sh`) traz as opções comentadas. A geração de quadros e o analógico também podem ser
ajustados no menu: as variáveis abaixo dão só o valor inicial, e depois vale o que foi escolhido no menu. As principais:

| Variável | Efeito |
|---|---|
| `GPU_FRAMESKIP=1` / `RECOMP_VBLANK_CATCHUP=1` / `RECOMP_FRAMEGEN=1` | velocidade do 3DS e 30 imagens/s nas cenas pesadas. Apague a linha para desligar |
| `RECOMP_FRAMEGEN_STRICT=0.055` | quão incerto um quadro gerado pode ser antes de ser trocado pelo real (menor = menos distorção, menos suave) |
| `RECOMP_FG_FPS=32` | limite de imagens por segundo da geração de quadros (reais + geradas). Com o jogo a 30 reais quase não gera; nas cenas pesadas completa até o limite. Valores maiores (ex.: 45) ficam mais fluidos, mas a geração usa mais CPU e tira ~2-3 quadros reais. `0` = ritmo antigo de 30/20 |
| `RECOMP_FG_DOWN_MS=46` / `RECOMP_FG_UP_MS=40` | (só com `RECOMP_FG_FPS=0`) limites do ritmo antigo: cai de 30 para 20 imagens/s quando o jogo passa de 46 ms por quadro e volta abaixo de 40 ms |
| `RECOMP_VBLANK_THREAD=1` | o VBlank do jogo numa thread própria: engasgos da imagem não deixam o jogo mais lento. `0` = jeito antigo |
| `GPU_SUBMIT_LISTS=6` | listas de comandos enviadas à GPU de 6 em 6 (menos tempo no driver da Mali). `1` = uma por lista |
| `GPU_TEX_TRUST=1` | texturas decodificadas pela CPU conferidas só quando o jogo avisa que as escreveu (não a cada quadro) |
| `GPU_UI_WAIT_MS=12` | quanto a tela espera a GPU por uma imagem nova antes de mostrar a anterior de novo (evita a imagem parada) |
| `GPU_SHADER_WAIT_MS=40` | quanto um desenho espera por um shader novo (compilado em segundo plano) antes de ser pulado: limita as engasgadas da primeira vez de cada efeito. `0` = espera a compilação inteira |
| `RECOMP_DSP_WAIT_MS=25` | (padrão, não precisa estar no atalho) quanto o som espera o jogo atrasado antes de seguir: evita a música travando ou tocando dobrada nas cenas pesadas. `0` = desliga |
| `RECOMP_DOOR_WIPE=0` | volta ao círculo original nas portas (o padrão é uma cortina preta que desce com borda suave) |
| `RECOMP_STICK_GAIN` / `RECOMP_STICK_DEADZONE` | sensibilidade e zona morta do analógico |
| `MODO_DESEMPENHO=1` | CPU e GPU na frequência máxima durante o jogo (restaurada ao sair) |

## Solução de problemas

- **Ao sair do jogo, a tela do EmulationStation fica preta:** aperte qualquer botão.
- **O jogo fecha sozinho:** veja o fim do `log.txt`. Se aparecer `guarda_memoria`, o jogo passou de 1,5 GB de RAM e
  foi fechado para proteger o aparelho.
- **Travadas de vários segundos e carregamentos lentos:** o jogo lê o código e os dados do cartão SD. Confira se nada
  mais está lendo o cartão ao mesmo tempo (por exemplo, um teste `dd if=/dev/mmcblk1 ...` esquecido: `pidof dd`) e se
  o cartão não tem erros (`dmesg | grep -i mmc`). Um cartão com setores ruins causa as mesmas travadas.
- **A música trava ou toca dobrada (com eco atrasado):** corrigido na v1.1.1. Se ainda acontecer, procure no `log.txt`
  as linhas `voices ... out of step` e `DSP waited for the game` e abra uma issue com elas.
- **O atalho não aparece:** atualize a lista de jogos ou reinicie o RG DS.
- **O patch não se aplica (passo 2):** o 3dsrecomp precisa estar no commit `1649de2`, sem outras mudanças. Apague a
  pasta `/root/oras-rgds/3dsrecomp` e rode o passo 1 de novo.

---

## Como funciona

1. O **3dsrecomp** traduz o código ARM do jogo (e dos seus módulos `.cro`) para C, compilado para ARM64. Os serviços
   do 3DS, a GPU PICA200 e o DSP de áudio são reimplementados pelo runtime.
2. O patch deste repositório (`patch/rgds-port.patch`) adapta o runtime ao RG DS:
   - **Vulkan na Mali-G52** sem *push descriptors*, *depth clamp* e *clip distances*, e imagens para as telas pela CPU;
   - layout **"Two displays"** para os dois painéis;
   - **otimizações**:
     - profundidade lida como textura na GPU;
     - vértices escritos direto no lote;
     - limpezas de tela anotadas, sem conferir a memória a cada quadro;
     - tradução dos programas de vértices para C++ (AOT);
     - listas de comandos agrupadas num envio só à GPU; cache de texturas indexado por página e sem re-hash a cada
       quadro; limpezas de tela sem reler a memória;
   - **pulo de quadros proporcional**, **VBlank sem perdas numa thread própria** e **geração de quadros** (estimativa
     de movimento por blocos, numa thread própria, com limite de imagens por segundo) para manter a velocidade e a
     fluidez do 3DS; a tela nunca espera a GPU por muito tempo nem segurando travas que a GPU usa;
   - **menu do porte**: ajuste de cores na CPU ao enviar a imagem para a tela (curva por canal + matriz de cor 3×3 +
     nitidez leve, depois da geração de quadros), botão Home lido direto do `/dev/input` (`adc-keys-home`), turbo,
     hora e bateria (`/sys/class/power_supply`);
   - correções: aviso de "SD corrompido" a cada início, `settings.ini` vazio após desligar com o jogo aberto, proteção
     contra o laço infinito na fila de som.

## Créditos e licença

- [3dsrecomp](https://github.com/nathsou/3dsrecomp), por nathsou: recompilador e runtime (EUPL-1.2).
- [Azahar](https://github.com/azahar-emu/azahar): substitutos de código aberto dos arquivos de sistema do 3DS.
- O patch e os scripts deste repositório são distribuídos sob a **EUPL-1.2**, a mesma licença do 3dsrecomp (veja
  `LICENSE.md`).

*Pokémon* e *Pokémon Omega Ruby* são marcas da Nintendo, Creatures Inc. e GAME FREAK inc. Este projeto não tem relação
com elas, não contém nenhum material delas e serve apenas para jogar uma cópia do jogo que você possui legalmente.
