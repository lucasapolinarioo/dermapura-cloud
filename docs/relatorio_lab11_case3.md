# LAB11 Projeto Cloud: Relatório de Entrega

Curso: Devops-LAB (UNISENAI)
Turma: Turma A (rev2)
Período: Nov/2026

## Identificação do grupo e do case

Integrante:
1. Lucas Siqueira Apolinário (RA: 26175364)

Case atribuído (Final RA 4-5): Case 3, DermaPura Cosméticos (Cosméticos e Higiene Pessoal).
Foco analítico principal: conformidade regulatória, validação de sistemas computadorizados (CSV) e governança em ambientes regulados.

Link do repositório GitHub: https://github.com/lucasapolinarioo/dermapura-cloud
Endereço público da aplicação (EC2): `http://34.227.228.0`
Instância EC2: `ec2-dermapura-01` (`i-0d7919ecb2ab9a7dc`, `t3.micro`, Ubuntu Server 24.04 LTS, `us-east-1`)

## Resumo da arquitetura implementada

A publicação da one-page da DermaPura Cosméticos foi estruturada com quatro serviços: Amazon EC2 para hospedagem da máquina virtual, GitHub para versionamento e rastreabilidade do código, GitHub Actions para automação de CI/CD e Docker para empacotamento da aplicação em container Nginx Alpine.

Essa escolha atende às restrições do Case 3. O histórico do Git registra quem alterou cada arquivo e quando a mudança ocorreu, o que apoia auditorias e práticas de validação de sistemas (CSV). O `Dockerfile` padroniza o ambiente de execução entre o teste no pipeline e o servidor na AWS. O deploy automático evita edições manuais diretamente na máquina de produção, e o container leve simplifica replicação ou ajuste de capacidade quando o tráfego varia em campanhas.

## Fase 1: Infraestrutura base (EC2 e publicação da página)

Objetivo: colocar a one-page da DermaPura Cosméticos no ar em uma instância Amazon EC2.

Configuração aplicada:
- Instância Amazon EC2 provisionada com Docker instalado via `infra/ec2-user-data.sh`.
- Security Group liberando porta 80 (HTTP) para acesso web e porta 22 (SSH) para deploy.
- Container `dermapura-web` publicado na porta 80 exibindo o rótulo `ec2-dermapura-01` no rodapé da página.

Evidência (captura de tela):
[INSERIR PRINT DA ONE-PAGE NO NAVEGADOR MOSTRANDO O IP PÚBLICO NA BARRA DE ENDEREÇO E O RÓTULO DA INSTÂNCIA NO RODAPÉ]

## Fase 2: GitHub

Objetivo: disponibilizar e evidenciar o repositório de código versionado.

Configuração aplicada:
- Repositório criado no GitHub contendo `index.html`, `Dockerfile`, `nginx.conf`, `docker-entrypoint.sh`, `.github/workflows/ci-cd.yml`, `infra/ec2-user-data.sh` e `README.md`.
- Secrets `EC2_HOST`, `EC2_USER` e `EC2_SSH_KEY` configurados nas definições de Actions do repositório, mantendo credenciais fora do código-fonte.

Link do repositório: https://github.com/lucasapolinarioo/dermapura-cloud

Evidência (captura de tela):
[INSERIR PRINT DA PÁGINA PRINCIPAL DO REPOSITÓRIO NO GITHUB MOSTRANDO ARQUIVOS, BRANCH E URL]

## Fase 3: GitHub Actions (Pipeline de CI/CD)

Objetivo: construir e executar um pipeline automático de integração contínua (CI) e entrega contínua (CD).

Configuração aplicada no arquivo `.github/workflows/ci-cd.yml`:
- Gatilhos configurados para `push` na branch `main`, `pull_request` para `main` e execução manual (`workflow_dispatch`).
- Job `ci` (Validação, Build Docker e Teste): confere a presença dos arquivos obrigatórios e do conteúdo da DermaPura, constrói a imagem Docker a partir do `Dockerfile`, sobe um container temporário na porta 8080 e valida com `curl` tanto a rota `/health` quanto a injeção do `INSTANCE_LABEL`.
- Job `cd` (Deploy Docker na AWS EC2): depende do sucesso do job `ci`, copia os arquivos da aplicação para a instância EC2 via SSH/SCP, reconstrói a imagem `dermapura-onepage:latest`, substitui o container `dermapura-web` na porta 80 e executa nova verificação HTTP local antes de encerrar.

Evidência (captura de tela):
[INSERIR PRINT DO PIPELINE NO GITHUB ACTIONS E DO HISTÓRICO DE EXECUÇÕES CONCLUÍDAS COM SUCESSO]

## Fase 4: IaaS e Docker (Dockerfile no pipeline)

Objetivo: elaborar o `Dockerfile` para suportar a implantação do projeto e comprovar seu uso no pipeline.

Configuração aplicada:
- Imagem base `nginx:1.27-alpine`, escolhida pelo tamanho reduzido e inicialização rápida.
- Cópia dos arquivos `nginx.conf`, `index.html` e `docker-entrypoint.sh` para dentro da imagem.
- Definição da variável `INSTANCE_LABEL`, exposição da porta 80 e instrução `HEALTHCHECK` consultando `/health` a cada 30 segundos.
- Utilização direta do `Dockerfile` no job `ci` (build e teste do container) e no job `cd` (build e execução do container na instância EC2).

Evidência (captura de tela):
[INSERIR PRINT DO ARQUIVO DOCKERFILE E DOS LOGS DO PIPELINE EXECUTANDO DOCKER BUILD E DOCKER RUN]

## Relação com os pilares de arquitetura

- Confiabilidade e disponibilidade: o container roda com `--restart unless-stopped` e healthcheck ativo em `/health`, permitindo detectar falhas rapidamente e reiniciar o serviço sem intervenção manual.
- Excelência operacional e governança (CSV): toda mudança passa por commit versionado, validação automática no CI e implantação padronizada no CD, preservando trilha de auditoria compatível com ambientes regulados.
- Segurança: chaves SSH e endereços do servidor ficam armazenados como GitHub Secrets e nunca são versionados no repositório; o Nginx desativa `server_tokens` e expõe apenas a porta necessária.
- Otimização de custos: a aplicação roda em imagem Alpine enxuta em instância EC2 de baixo porte (`t2.micro` ou `t3.micro`), com possibilidade de desligar ou escalar conforme a demanda.
