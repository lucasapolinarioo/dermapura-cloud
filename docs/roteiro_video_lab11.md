# Roteiro do Vídeo de Entrega (LAB11 Projeto Cloud)

Duração sugerida: 3 a 5 minutos.
Formato: gravação de tela mostrando o navegador (página na EC2, repositório no GitHub, aba Actions) e o editor de código (ou o próprio GitHub) com o `Dockerfile` e o `ci-cd.yml`.

## Parte 1: Identificação do Case e participantes (30 a 45 segundos)

O que mostrar na tela: capa do relatório ou página inicial do repositório no GitHub.

Fala sugerida:
"Olá, eu sou Lucas Siqueira Apolinário, RA 26175364, da Turma A de Devops-LAB. Meu case é o Case 3, da DermaPura Cosméticos, do setor de cosméticos e higiene pessoal. Como a empresa atua em um ambiente regulado pela Anvisa e precisa de conformidade e validação de sistemas (CSV), o objetivo da minha entrega foi colocar a one-page no ar na AWS com rastreabilidade de código, ambiente padronizado em Docker e deploy automático por pipeline de CI/CD."

## Parte 2: Apresentação da arquitetura (1 minuto)

O que mostrar na tela: estrutura de arquivos no GitHub, `Dockerfile` e resumo da arquitetura no `README.md`.

Fala sugerida:
"A arquitetura usa quatro componentes. O código fica versionado no GitHub, o que garante histórico de alterações e rastreabilidade. O `Dockerfile` empacota a one-page em uma imagem `nginx:1.27-alpine`, inclui uma rota `/health` para checagem de disponibilidade e um script de entrada (`docker-entrypoint.sh`) que injeta a variável `INSTANCE_LABEL` no rodapé da página para identificar qual servidor respondeu. A aplicação roda em container Docker dentro de uma instância Amazon EC2 com a porta 80 aberta, e o GitHub Actions conecta tudo isso de forma automática."

## Parte 3: Demonstração das funcionalidades de CI/CD (2 a 3 minutos)

O que mostrar na tela:
1. Abrir `.github/workflows/ci-cd.yml` no GitHub e apontar os dois jobs (`ci` e `cd`).
2. Mostrar uma alteração pequena no `index.html` (ou disparar o workflow manualmente em Actions > Run workflow) e acompanhar a execução.
3. Abrir os logs do job `ci` mostrando a validação dos arquivos, o `docker build` e o teste com `curl` no container temporário.
4. Abrir os logs do job `cd` mostrando o envio dos arquivos via SSH/SCP para a EC2, o build e restart do container `dermapura-web` e o healthcheck passando.
5. Abrir a aba do navegador com `http://<IP_PUBLICO_EC2>`, dar F5 e rolar até o rodapé para mostrar o IP público na barra de endereço, o status ativo e o rótulo da instância (`ec2-dermapura-01`).

Fala sugerida:
"Aqui no arquivo `ci-cd.yml`, o pipeline está dividido em duas etapas. Primeiro, o job de CI valida se o `index.html` e os arquivos do container existem, faz o build usando nosso `Dockerfile`, sobe um container de teste e verifica com `curl` se a rota `/health` responde 200 e se o rótulo da instância foi aplicado. Só depois que o CI passa é que o job de CD roda. Ele usa os secrets configurados no GitHub (`EC2_HOST`, `EC2_USER` e `EC2_SSH_KEY`), envia os arquivos para a instância EC2 por SSH, reconstrói a imagem Docker, substitui o container em execução na porta 80 e faz um novo teste HTTP. Agora, abrindo o IP público da EC2 no navegador, vemos a página da DermaPura no ar e, aqui no rodapé, o rótulo da instância confirmando qual servidor atendeu a requisição."

## Encerramento (15 segundos)

Fala sugerida:
"Com isso, concluímos as quatro fases do LAB11: publicação na EC2, versionamento no GitHub, pipeline de CI/CD no GitHub Actions e containerização com Dockerfile. Obrigado."
