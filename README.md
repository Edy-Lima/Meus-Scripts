

# ⚠️ Atenção!
Ao instalar os **Codecs de multimídia**, será necessário confirmar uma ação durante o processo. Use a tecla **TAB** para navegar até a opção correta e pressione **ENTER** para prosseguir.

---

## 🟢 Scripts Disponíveis

### 1. `Meu-Ubuntu-config-pessoal.sh`
Script pessoal para configuração do Ubuntu Desktop, focado em ajustes e personalizações do sistema.

Opções principais:

- `--profile <pessoal|trabalho|both>`: seleciona o conjunto de pacotes a instalar (padrão: `pessoal`).
- `--remove-snap`: remove `snapd` (opção destrutiva; pede confirmação).
- `--remove-swap`: desativa/mascara swap (opção destrutiva; pede confirmação).
- `--token <token>`: anexa Ubuntu Pro com token.
- `--dry-run`: mostra as ações sem executá-las.
- `--yes`: assume respostas afirmativas para todas as confirmações.
- `--reboot`: reinicia automaticamente ao final (requer `--yes`).

---

### 2. `Meu-Fedora43-config-pessoal.sh`
Script para configurar um sistema Fedora 43 otimizado para jogos e para remover swap com segurança.

**Uso rápido:**

```bash
sudo bash Meu-Fedora43-config-pessoal.sh
```

Opções disponíveis:
- `--yes` ou `-y`: assume "sim" para todas as confirmações (não interativo)
- `--no-reboot`: não reinicia automaticamente ao final

Resumo do que o script realiza: habilitação do RPM Fusion e Flathub, instalação de Steam/Lutris/Wine/vulkan/mangohud/gamemode, detecção de GPU (e instalação de drivers) e remoção segura de swap (backup do `/etc/fstab` antes de alterações).

### 3. `setup-fedora-gaming.sh`
Script para preparar o Fedora para jogos, configurando repositórios, drivers de GPU, codecs multimídia e ferramentas de desempenho.

**Uso rápido:**

```bash
chmod +x setup-fedora-gaming.sh
sudo ./setup-fedora-gaming.sh
```

Resumo do que o script realiza: atualização do sistema, habilitação do RPM Fusion e do Flathub, instalação de drivers NVIDIA, AMD ou Intel conforme o hardware detectado, codecs multimídia, Steam, Lutris, GameMode, MangoHud, Gamescope, Wine e ProtonUp-Qt.

### 4. `otimizar-intel-gpu.sh`
Script voltado a sistemas Fedora com GPU Intel. Ele instala os componentes Mesa/Vulkan, aceleração de vídeo VA-API, suporte a OpenCL e configura parâmetros para melhorar o desempenho em jogos e monitoramento.

**Uso rápido:**

```bash
chmod +x otimizar-intel-gpu.sh
sudo ./otimizar-intel-gpu.sh
```

Resumo do que o script realiza: instalação dos drivers Mesa, Vulkan, aceleração de vídeo Intel, OpenCL/Level Zero e ferramentas de diagnóstico; criação das configurações de cache de shaders e de permissões de monitoramento da GPU.

> **Atenção:** este script reinicia o computador automaticamente ao concluir.

## 🟢 Como Executar os Scripts

1. Faça o download do arquivo `.zip` deste repositório.
2. Extraia o conteúdo em um diretório de sua preferência.
3. Abra a pasta extraída, clique com o botão direito em um espaço vazio e selecione **"Abrir terminal aqui"**.
4. No terminal, torne o script executável (caso necessário):
	```bash
	chmod +x Meu-Ubuntu-config-pessoal.sh Meu-Fedora45-config-pessoal.sh setup-fedora-gaming.sh otimizar-intel-gpu.sh
	```
5. Execute o script desejado:
	```bash
	./Meu-Ubuntu-config-pessoal.sh
	```
6. Siga as instruções exibidas no terminal. Será solicitada a senha do usuário para continuar; digite-a e pressione **ENTER**.
7. Selecione a opção desejada para execução.

---

## 🟢 Observações Importantes
- Os scripts utilizam **PPAs** (Personal Package Archives). Execute por sua conta e risco.
- Recomenda-se ler o código antes de executar para entender as alterações realizadas no sistema.
- Sempre faça backup dos seus dados antes de executar scripts de automação.

---

## 🟢 Suporte e Contato
- 🌎 Blog: [edylimatutoriais.blogspot.com](https://edylimatutoriais.blogspot.com/)
- Dúvidas ou sugestões? Entre em contato pelo blog ou abra uma issue neste repositório.





