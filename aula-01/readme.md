# Aula 01 — Fundamentos de Git e Docker

## O que aprendi

### Git

- Aprendi a inicializar um repositório utilizando `git init`.
- Aprendi a trabalhar com branches para separar o desenvolvimento de funcionalidades.
- Aprendi a registrar alterações utilizando commits.
- Aprendi a utilizar mensagens de commit seguindo o padrão Conventional Commits.
- Aprendi a realizar merge de uma branch de desenvolvimento na branch `main`.

### Docker

- Aprendi a diferença entre imagem e container.
- Aprendi a criar um `Dockerfile`.
- Aprendi a construir uma imagem utilizando `docker build`.
- Aprendi a executar um container utilizando `docker run`.
- Aprendi a mapear portas entre o computador e o container.

## Comandos Git praticados

```bash
git init
git status
git add
git commit
git branch
git checkout
git merge
git log
git push

Comandos Docker praticados

docker build
docker run
docker ps
docker logs
docker stop
docker rm
Como executar
cd aula-01/app


docker build -t portfolio-aula01:1.0 .


docker run -d --name portfolio-test -p 3000:3000 portfolio-aula01:1.0

Depois acessar:

http://localhost:3000

E:

http://localhost:3000/health
Dificuldades encontradas

Durante a atividade, tive dificuldades principalmente com a criação da estrutura do projeto e com o processo de construção e execução do container.

A resolução foi feita analisando as mensagens apresentadas pelo Git e pelo Docker e conferindo cada etapa da configuração.

Resultado

Ao final da atividade, consegui criar uma aplicação Express, gerar uma imagem Docker e executar a aplicação dentro de um container.