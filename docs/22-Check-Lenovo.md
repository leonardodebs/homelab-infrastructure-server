# 22 — Checador do Lenovo (automation)

Script que roda no Dell para detectar quando o Lenovo (`192.168.15.3`, servidor `automation`) fica inacessível na rede — incluindo desligado.

## Por que rodar aqui, e não no próprio Lenovo

O Prometheus do HomeLab roda dentro do Lenovo. Se o Lenovo desligar, o Prometheus desliga junto e não tem como avisar sobre a própria queda. A checagem precisa vir de fora — daí rodar no Dell.

## Como funciona

`scripts/check-lenovo.sh`, chamado pelo timer systemd `check-lenovo.timer` a cada 2 minutos:

1. Faz `ping -c 2 -W 3` no Lenovo.
2. Se falhar 5 vezes seguidas (~10 minutos), manda `🔴 ALERTA ATIVO` no Telegram e marca o estado como `down`.
3. Quando voltar a responder, manda `🟢 RESOLVIDO` uma única vez.

Estado persistido em `~/.config/homelab-alerts/lenovo-check-state` (contagem de falhas + estado atual), para não repetir o aviso a cada checagem.

## Dependências

- `~/.config/homelab-alerts/telegram-bot-token` — mesmo bot usado pelos alertas do Alertmanager no Lenovo; copiado uma vez, direto entre os dois servidores.
- Chat ID fixo no script (`1502666572`).

## Instalação

```bash
cd ~/homelab-infrastructure-server
sudo cp scripts/check-lenovo.service scripts/check-lenovo.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now check-lenovo.timer
```

## Validação

```bash
systemctl list-timers check-lenovo.timer --no-pager
cat ~/.config/homelab-alerts/lenovo-check-state
bash scripts/check-lenovo.sh   # roda uma checagem manual
```

## Segurança

- Token do bot fica em `~/.config/homelab-alerts/`, fora do repositório, `chmod 600`.
- Nunca commitar o conteúdo desse arquivo.
