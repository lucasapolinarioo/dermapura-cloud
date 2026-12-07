# LAB11 Projeto Cloud: DermaPura Cosméticos (Case 3)

Repositório da atividade prática LAB11 (Devops-LAB, Turma A, rev2) da UNISENAI. O projeto publica a one-page da DermaPura Cosméticos em uma instância Amazon EC2 usando Docker e um pipeline de CI/CD no GitHub Actions.

## Contexto do Case 3

O Case 3 corresponde ao final de RA 4-5, no setor de Cosméticos e Higiene Pessoal, com foco em conformidade regulatória, validação de sistemas computadorizados (CSV) e governança em ambientes regulados.

A empresa do case é a DermaPura Cosméticos, sediada em Cabreúva (SP), com 24 anos de atuação, 95 produtos no portfólio, 540 colaboradores, exportação para 9 países e receita anual de R$ 540 milhões. A operação segue as Boas Práticas de Fabricação da Anvisa, tem 140 POPs ativos, disponibilidade do MES em 98,1% e uma planta com R$ 70 milhões investidos, equipada com 48 PLCs.

Na atividade, a publicação da página precisa atender a três exigências de governança: rastreabilidade de alterações em código, implantação repetível em ambiente controlado e disponibilidade sob variação de acesso sem manter custo fixo alto em períodos de baixo tráfego.

## Arquitetura da solução

A solução conecta quatro componentes definidos no roteiro do LAB11:

- Amazon EC2 hospeda o servidor web e executa o container da one-page na porta 80.
- GitHub armazena o código-fonte (`index.html`), a definição de container (`Dockerfile`, `nginx.conf`, `docker-entrypoint.sh`) e o workflow do pipeline, mantendo histórico de commits e revisões.
- GitHub Actions (`.github/workflows/ci-cd.yml`) valida os arquivos, constrói a imagem Docker, executa um teste HTTP em container temporário e faz o deploy automático na instância EC2 via SSH.
- Docker empacota o Nginx Alpine com a página estática e injeta o valor da variável `INSTANCE_LABEL` no rodapé do `index.html` ao iniciar o container, identificando qual instância respondeu à requisição.

## Estrutura do repositório

- `index.html`: página estática da DermaPura Cosméticos com indicador de instância no rodapé (`INSTANCE_LABEL`).
- `Dockerfile`: imagem baseada em `nginx:1.27-alpine` com healthcheck em `/health`.
- `nginx.conf`: configuração do Nginx na porta 80 com rota `/health` para checagem de disponibilidade.
- `docker-entrypoint.sh`: script de inicialização que atualiza `INSTANCE_LABEL` no `index.html` conforme a variável de ambiente do container.
- `.github/workflows/ci-cd.yml`: pipeline de integração contínua (CI) e entrega contínua (CD).
- `infra/ec2-user-data.sh`: script de boot (User Data) para instalar e ativar o Docker na instância EC2 (Ubuntu ou Amazon Linux 2023).
- `docs/relatorio_lab11_case3.md`: base do relatório final em PDF com espaços para as evidências das quatro fases.
- `docs/roteiro_video_lab11.md`: roteiro objetivo para a gravação do vídeo de entrega.

## Como implantar na AWS EC2

1. Crie uma instância EC2 (Ubuntu 24.04 LTS ou Amazon Linux 2023, tipo `t2.micro` ou `t3.micro`) com um par de chaves `.pem`.
2. No Security Group da instância, libere entrada TCP nas portas 22 (SSH) e 80 (HTTP).
3. Em User Data (Detalhes avançados), cole o conteúdo de `infra/ec2-user-data.sh` para instalar o Docker automaticamente na inicialização.
4. No repositório do GitHub, abra Settings > Secrets and variables > Actions e cadastre os secrets:
   - `EC2_HOST`: IP público da instância EC2.
   - `EC2_USER`: usuário SSH da instância (`ubuntu` no Ubuntu ou `ec2-user` no Amazon Linux).
   - `EC2_SSH_KEY`: conteúdo completo da chave privada `.pem`.
5. Opcionalmente, na aba Variables, defina `INSTANCE_LABEL` (por exemplo, `ec2-dermapura-01`). Se não definir, o pipeline usa `ec2-dermapura-01`.
6. Faça um push na branch `main` ou dispare o workflow manualmente em Actions > `CI/CD - DermaPura One-Page (AWS EC2)` > Run workflow.
7. Acesse `http://<IP_PUBLICO_EC2>` no navegador e confirme o carregamento da página e o rótulo da instância no rodapé.

## Relação com os pilares de arquitetura

Em ambientes regulados como o de cosméticos, a validação de sistemas (CSV) exige saber exatamente qual versão está em produção, quem alterou o código e quais testes passaram antes da publicação. O repositório Git registra a autoria e o histórico de cada mudança. O Dockerfile garante que a imagem testada no CI tem o mesmo servidor web e a mesma configuração da imagem executada na EC2. O pipeline automatizado reduz alterações manuais no servidor, enquanto a instância enxuta com container leve facilita desligar, redimensionar ou replicar nós conforme a demanda.
