# TF 3 — Aula 03: Terraform + IAM Completo

**Aluno:** Thiago Marques Bueno
**RA:** 6325304
**Disciplina:** DevOps - UniFAAT 2026-2
**Aula:** 03
**Projeto:** TechNova — Estrutura IAM com Terraform
**Ambiente:** AWS Academy Learner Lab
**Região AWS:** `us-east-1`

---

## 1. Objetivo

Este projeto tem como objetivo implementar, utilizando **Terraform**, uma estrutura completa de **IAM (Identity and Access Management)** para a empresa fictícia TechNova.

A infraestrutura criada contempla:

* Usuários IAM;
* Grupos IAM;
* Associação de usuários aos grupos;
* Policies customizadas;
* Controle de permissões baseado em princípio de menor privilégio;
* Deny explícito para ações destrutivas;
* IAM Role para instâncias EC2;
* Instance Profile;
* Policies com condições baseadas em tags;
* Padronização de nomes utilizando o RA do aluno;
* Tags para identificação e gerenciamento dos recursos.

A infraestrutura é criada de forma declarativa, permitindo que o ambiente seja reproduzido e versionado por meio de código.

---

## 2. Estrutura do projeto

```text
aula-03/
│
├── providers.tf
├── main.tf
├── policies.tf
├── roles.tf
├── variables.tf
├── outputs.tf
├── terraform-plan-output.txt
├── README.md
└── .gitignore
```

### Descrição dos arquivos

| Arquivo                     | Função                                                 |
| --------------------------- | ------------------------------------------------------ |
| `providers.tf`              | Configuração do Terraform e provider AWS               |
| `main.tf`                   | Criação dos usuários, grupos e memberships             |
| `policies.tf`               | Criação das policies customizadas e attachments        |
| `roles.tf`                  | Criação da IAM Role, policy da role e Instance Profile |
| `variables.tf`              | Variáveis utilizadas no projeto                        |
| `outputs.tf`                | Exibição dos principais recursos criados               |
| `terraform-plan-output.txt` | Evidência do `terraform plan`                          |
| `README.md`                 | Documentação do projeto                                |
| `.gitignore`                | Arquivos que não devem ser versionados                 |

---

## 3. Provider AWS

O projeto utiliza o provider oficial da AWS:

```hcl
source  = "hashicorp/aws"
version = "~> 5.0"
```

A região utilizada é:

```text
us-east-1
```

O projeto também exige uma versão do Terraform igual ou superior a `1.5.0`.

---

## 4. Identificação dos recursos

Todos os recursos principais utilizam o RA `6325304` em seus nomes.

Exemplos:

```text
6325304-technova-developers
6325304-technova-platform-eng

6325304-juliana-dev
6325304-rafael-platform
6325304-lucas-intern

6325304-technova-s3-read
6325304-technova-ec2-s3-full
6325304-technova-deny-destructive

6325304-technova-ec2-role
6325304-technova-ec2-profile
```

Essa padronização facilita a identificação dos recursos pertencentes ao projeto dentro do ambiente AWS Academy.

---

# 5. Estrutura IAM

## 5.1 Grupos

Foram criados dois grupos IAM.

### Developers

```text
6325304-technova-developers
```

Responsável por agrupar os usuários que possuem permissões relacionadas ao desenvolvimento.

Os usuários pertencentes ao grupo são:

```text
6325304-juliana-dev
6325304-rafael-platform
6325304-lucas-intern
```

O grupo recebe:

* Policy de leitura do S3;
* Policy de negação de ações destrutivas.

---

### Platform Engineering

```text
6325304-technova-platform-eng
```

Responsável por usuários que precisam realizar operações de infraestrutura.

O usuário pertencente ao grupo é:

```text
6325304-rafael-platform
```

O grupo recebe uma policy que permite:

* Consultar informações de instâncias EC2;
* Iniciar instâncias EC2;
* Parar instâncias EC2;
* Realizar leitura no S3;
* Realizar escrita no S3.

As operações de Start e Stop são protegidas por uma condição baseada na tag:

```text
Project = TechNova
```

---

# 6. Usuários

Foram criados três usuários IAM.

| Usuário                   | Grupo(s)                          | Função         |
| ------------------------- | --------------------------------- | -------------- |
| `6325304-juliana-dev`     | Developers                        | Desenvolvedora |
| `6325304-rafael-platform` | Developers + Platform Engineering | Plataforma     |
| `6325304-lucas-intern`    | Developers                        | Estagiário     |

### Juliana

Usuária desenvolvedora pertencente ao grupo:

```text
6325304-technova-developers
```

Possui acesso de leitura aos recursos S3 permitidos pela policy do grupo.

---

### Rafael

Usuário pertencente aos dois grupos:

```text
6325304-technova-developers
6325304-technova-platform-eng
```

Dessa forma, Rafael recebe as permissões dos dois grupos.

Além das permissões de leitura do S3, possui permissões relacionadas ao gerenciamento controlado de EC2 e leitura/escrita no S3.

A policy de negação de ações destrutivas também se aplica a Rafael por ele fazer parte do grupo Developers.

---

### Lucas

Usuário estagiário pertencente ao grupo:

```text
6325304-technova-developers
```

Suas permissões são limitadas às operações de leitura do S3 concedidas pelo grupo, seguindo uma abordagem de menor privilégio.

---

# 7. Policies customizadas

Foram criadas três policies customizadas.

## 7.1 S3 Read

Nome:

```text
6325304-technova-s3-read
```

Permite:

```text
s3:GetObject
s3:ListBucket
```

Os recursos são limitados aos buckets que seguem o padrão:

```text
technova-*
```

A policy é anexada ao grupo:

```text
6325304-technova-developers
```

---

## 7.2 EC2 + S3 Full

Nome:

```text
6325304-technova-ec2-s3-full
```

A policy permite consultar informações de EC2:

```text
ec2:DescribeInstances
ec2:DescribeInstanceStatus
ec2:DescribeTags
```

Também permite:

```text
ec2:StartInstances
ec2:StopInstances
```

Porém, as operações de Start e Stop possuem uma condição:

```text
ec2:ResourceTag/Project = TechNova
```

Dessa maneira, as operações são limitadas aos recursos que possuem a identificação correta do projeto.

Para S3, são permitidas:

```text
s3:GetObject
s3:PutObject
s3:ListBucket
```

A policy é anexada ao grupo:

```text
6325304-technova-platform-eng
```

---

## 7.3 Deny Destructive

Nome:

```text
6325304-technova-deny-destructive
```

Essa policy possui um **Deny explícito** para ações destrutivas.

As ações bloqueadas são:

```text
s3:Delete*
ec2:TerminateInstances
```

O objetivo é adicionar uma camada adicional de proteção contra exclusões de objetos S3 e encerramento de instâncias EC2.

A policy é anexada ao grupo:

```text
6325304-technova-developers
```

---

# 8. Princípio de menor privilégio

O projeto foi desenvolvido seguindo o princípio de **Least Privilege (menor privilégio)**.

Cada grupo recebe somente as permissões necessárias para sua função.

### Developers

Possuem acesso de leitura ao S3, sem permissões administrativas sobre EC2.

Além disso, existe uma negação explícita para ações destrutivas.

### Platform Engineering

Possui permissões adicionais para operações de infraestrutura, mas o gerenciamento de EC2 é limitado às ações necessárias:

```text
Describe
Start
Stop
```

As ações de Start e Stop dependem ainda da tag:

```text
Project = TechNova
```

Essa condição evita que as permissões sejam utilizadas indiscriminadamente em recursos que não pertencem ao projeto.

### Instance Role

A Role utilizada pelo EC2 possui acesso somente aos buckets que seguem:

```text
technova-app-data-*
```

Isso evita conceder acesso geral ao S3.

---

# 9. IAM Role para EC2

Foi criada a Role:

```text
6325304-technova-ec2-role
```

A política de confiança permite que o serviço EC2 assuma a Role:

```text
ec2.amazonaws.com
```

A trust policy utiliza:

```text
sts:AssumeRole
```

A Role possui uma policy inline permitindo:

```text
s3:GetObject
s3:PutObject
s3:ListBucket
```

somente para recursos:

```text
technova-app-data-*
```

---

# 10. Instance Profile

Foi criado o Instance Profile:

```text
6325304-technova-ec2-profile
```

O Instance Profile está associado à Role:

```text
6325304-technova-ec2-role
```

A relação pode ser representada da seguinte maneira:

```text
EC2
 │
 ▼
Instance Profile
 │
 ▼
IAM Role
 │
 ▼
S3 permissions
 │
 ▼
technova-app-data-*
```

Isso permite que uma instância EC2 utilize permissões AWS sem precisar armazenar Access Keys diretamente dentro da máquina.

---

# 11. Tags

Os recursos principais utilizam tags padronizadas:

```text
Project    = TechNova
ManagedBy  = Terraform
Aluno      = Thiago Marques Bueno
RA         = 6325304
Disciplina = DevOps - UniFAAT 2026-2
Aula       = 03
```

Também foi utilizada a tag:

```text
Environment = lab
```

para identificar o ambiente utilizado no AWS Academy.

As tags facilitam:

* Identificação dos recursos;
* Organização;
* Auditoria;
* Gerenciamento;
* Aplicação de condições em policies IAM.

---

# 12. Arquitetura IAM

A estrutura de acesso pode ser representada da seguinte forma:

```text
                    ┌───────────────────────────┐
                    │        USUÁRIOS           │
                    ├───────────────────────────┤
                    │ Juliana                    │
                    │ Rafael                     │
                    │ Lucas                      │
                    └─────────────┬─────────────┘
                                  │
                                  ▼
                    ┌───────────────────────────┐
                    │         GRUPOS             │
                    ├───────────────────────────┤
                    │ Developers                  │
                    │ Platform Engineering        │
                    └─────────────┬─────────────┘
                                  │
                                  ▼
                    ┌───────────────────────────┐
                    │         POLICIES           │
                    ├───────────────────────────┤
                    │ S3 Read                    │
                    │ EC2 + S3 Full              │
                    │ Deny Destructive           │
                    └─────────────┬─────────────┘
                                  │
                                  ▼
                    ┌───────────────────────────┐
                    │        RECURSOS AWS        │
                    ├───────────────────────────┤
                    │ S3                         │
                    │ EC2                        │
                    └───────────────────────────┘
```

### Fluxo da Service Role

```text
┌──────────┐
│   EC2    │
└────┬─────┘
     │
     ▼
┌──────────────────┐
│ Instance Profile │
└────────┬─────────┘
         │
         ▼
┌──────────────────────┐
│      IAM Role        │
│ 6325304-technova-    │
│ ec2-role             │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│         S3           │
│ technova-app-data-*  │
└──────────────────────┘
```

---

# 13. Terraform x AWS Console

## Criação manual pelo AWS Console

Utilizando o Console AWS, seria necessário:

1. Criar os grupos;
2. Criar os usuários;
3. Adicionar os usuários aos grupos;
4. Criar cada policy;
5. Configurar os documentos JSON das policies;
6. Associar as policies aos grupos;
7. Criar a Role;
8. Configurar a trust policy;
9. Criar o Instance Profile;
10. Associar a Role ao Instance Profile;
11. Conferir tags e permissões.

Esse processo é mais sujeito a erros manuais e pode ser demorado quando é necessário reproduzir o ambiente.

## Utilizando Terraform

Com Terraform, a infraestrutura é descrita como código.

Os arquivos podem ser versionados no Git e o mesmo código pode ser utilizado para reproduzir o ambiente.

Comandos principais:

```bash
terraform init
terraform validate
terraform fmt
terraform plan
terraform apply
terraform destroy
```

### Comparação

| AWS Console                               | Terraform                              |
| ----------------------------------------- | -------------------------------------- |
| Configuração manual                       | Infraestrutura como código             |
| Maior possibilidade de erro manual        | Configuração reproduzível              |
| Mais difícil de versionar                 | Versionável com Git                    |
| Alterações feitas manualmente             | Alterações declarativas                |
| Repetição de tarefas                      | Automação                              |
| Auditoria depende do histórico do Console | Alterações ficam registradas no código |

O Terraform é mais adequado para ambientes que precisam ser reproduzíveis, documentados e versionados.

---

# 14. Execução do projeto

## 14.1 Inicializar o Terraform

Dentro da pasta do projeto:

```bash
terraform init
```

Esse comando inicializa o diretório e instala o provider AWS necessário.

---

## 14.2 Formatar os arquivos

```bash
terraform fmt
```

O comando padroniza a formatação dos arquivos `.tf`.

---

## 14.3 Validar a configuração

```bash
terraform validate
```

O resultado esperado é:

```text
Success! The configuration is valid.
```

---

## 14.4 Visualizar o plano

```bash
terraform plan
```

O `terraform plan` apresenta quais recursos serão criados, alterados ou destruídos sem modificar a infraestrutura.

A evidência do plano está armazenada no arquivo:

```text
terraform-plan-output.txt
```

---

## 14.5 Aplicar a infraestrutura

Depois da validação e conferência do plano:

```bash
terraform apply
```

O Terraform solicitará confirmação antes de criar os recursos.

Digite:

```text
yes
```

para confirmar.

---

## 14.6 Verificar os outputs

Após a aplicação:

```bash
terraform output
```

Esse comando apresenta os usuários, grupos, ARNs das policies, Role e Instance Profile criados.

---

## 14.7 Destruir os recursos

Após concluir os testes no AWS Academy:

```bash
terraform destroy
```

Confirme digitando:

```text
yes
```

O objetivo é remover os recursos criados pelo Terraform e evitar que permaneçam recursos desnecessários no ambiente de laboratório.

---

# 15. Validações realizadas

Antes da execução, foram realizados os seguintes procedimentos:

```bash
terraform init
terraform fmt
terraform validate
terraform plan
```

O `terraform validate` confirmou que a configuração é válida.

O `terraform plan` apresentou:

```text
Plan: 16 to add, 0 to change, 0 to destroy.
```

Isso indica que o Terraform identificou 16 recursos para criação e nenhuma alteração ou destruição de recursos existentes no momento da geração do plano.

A saída do plano foi registrada em:

```text
terraform-plan-output.txt
```

---

# 16. Segurança

As credenciais temporárias utilizadas no AWS Academy não devem ser armazenadas no projeto.

Também não devem ser adicionados ao Git arquivos contendo:

```text
*.tfstate
*.tfvars
```

O arquivo `.gitignore` possui regras para evitar o versionamento desses arquivos.

O projeto não cria Access Keys para os usuários IAM, evitando a criação desnecessária de credenciais permanentes.

Para workloads executados em EC2, é utilizada uma IAM Role por meio de Instance Profile.

---

# 17. Boas práticas utilizadas

Este projeto utiliza as seguintes boas práticas:

* Infraestrutura como código;
* Versionamento com Git;
* Uso de variáveis;
* Padronização dos nomes com RA;
* Tags para identificação;
* Princípio de menor privilégio;
* Policies customizadas;
* Uso de condições IAM;
* Deny explícito para ações destrutivas;
* IAM Role para acesso de serviços;
* Evita armazenamento de credenciais no código;
* Validação antes da aplicação;
* Uso de `terraform plan` antes do `apply`;
* Destruição do ambiente após os testes.

---

# 18. Conclusão

A implementação demonstra como o Terraform pode ser utilizado para automatizar a criação e o gerenciamento de uma estrutura IAM completa na AWS.

A utilização de grupos, policies, condições, negações explícitas, Roles e Instance Profiles permite organizar as permissões de acordo com as responsabilidades de cada função.

A estrutura também demonstra a aplicação prática do princípio de menor privilégio, evitando conceder permissões administrativas desnecessárias.

A adoção de Infrastructure as Code torna a configuração mais previsível, reproduzível, auditável e adequada para ambientes DevOps.

---

## 19. Identificação da entrega

**Aluno:** Thiago Marques Bueno
**RA:** 6325304
**Disciplina:** DevOps - UniFAAT 2026-2
**Aula:** 03
**Projeto:** Terraform + IAM Completo — TechNova
**Ambiente:** AWS Academy Learner Lab
**Região:** `us-east-1`
