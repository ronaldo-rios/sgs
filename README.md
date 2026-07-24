# SGS

## PT-BR

O **SGS** é um sistema que visa facilitar o controle e gestão de saúde criado para uma instituição de ensino técnico e superior. Possui áreas administrativas e de atendimento para alunos dos cursos da instituição, usuários, níveis de acesso, registros de saúde, atestado, etc.

**Controle de acesso:** o sistema utiliza **RBAC (Role-Based Access Control / Controle de Acesso Baseado em Papéis)**, de forma hierárquica. Cada usuário recebe um **nível de acesso** (papel, ex.: Administrador, Médico, Enfermeiro, Paciente) e as permissões são liberadas por papel, página a página. Papéis com maior privilégio podem gerenciar os de menor privilégio.

## EN-US

**SGS** is a system that aims to simplify health control and management, built for a technical and higher education institution. It provides administrative and care areas for students enrolled in the institution's courses, users, access levels, health records, medical certificates, etc.

**Access control:** the system uses **RBAC (Role-Based Access Control)** in a hierarchical way. Each user is assigned an **access level** (role, e.g., Administrator, Doctor, Nurse, Patient) and permissions are granted per role, page by page. Higher-privilege roles manage lower-privilege ones.

---

## Setup

### Copiar o .env.examplo e realizar configuração das variáveis de ambiente
`cp .env.example .env`

### Instalação e inicialização dos containers:
`docker compose up -d`

### Instalação do composer e suas dependências:
`composer install --ignore-platform-reqs`
`composer dump-autoload`

### Importação do dump de banco de dados via Docker:
`docker exec -i sgs-mysql-db mysql -U root -d sgs < dum_sgs.sql`

