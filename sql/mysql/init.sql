CREATE DATABASE IF NOT EXISTS sgs
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

SET NAMES utf8mb4;
USE sgs;

CREATE TABLE `access_levels` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `access_level` VARCHAR(100) NOT NULL COMMENT 'Name access level',
    `order_level` INT NOT NULL COMMENT 'Hierarchical order of the level',
    `is_default` TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Level assigned to newly registered users',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB
COMMENT='System access levels';

CREATE TABLE `config_emails` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `title` VARCHAR(225) NOT NULL COMMENT 'Title of the setup email',
    `name` VARCHAR(225) NOT NULL COMMENT 'Senders name displayed in emails',
    `email` VARCHAR(225) NOT NULL COMMENT 'Senders email address',
    `host` VARCHAR(225) NOT NULL COMMENT 'SMTP server address',
    `username` VARCHAR(225) NOT NULL COMMENT 'Authentication user on the SMTP server',
    `password` VARCHAR(225) NOT NULL COMMENT 'Authentication password on the SMTP server',
    `smtp_secure` VARCHAR(225) NOT NULL COMMENT 'SMTP security protocol (TLS, SSL)',
    `port` INT NOT NULL COMMENT 'SMTP server connection port',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB 
COMMENT='Email server settings for sending via the system';

CREATE TABLE `colors`(
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `color_name` VARCHAR(100) NOT NULL COMMENT 'Color description',
    `color` VARCHAR(100) NOT NULL COMMENT 'Color code in HEX or other format',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB 
COMMENT='Color palette used in the system';

CREATE TABLE `users_situation`(
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `situation_name` VARCHAR(100) NOT NULL COMMENT 'User situation description',
    `color_id` INT NOT NULL COMMENT 'Fk of colors',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_user_situation_with_color_id`
    FOREIGN KEY (`color_id`) REFERENCES `colors`(`id`) 
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB 
COMMENT='Possible user scenarios';

CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT COMMENT 'Id',
  `name` varchar(100) NOT NULL COMMENT 'Full name user',
  `email` varchar(100) UNIQUE NOT NULL COMMENT 'E-mail of user',
  `user` varchar(100) UNIQUE NOT NULL COMMENT 'Unique login for authentication',
  `password` varchar(255) NOT NULL COMMENT 'Password for login storaged with hash',
  `recover_password` varchar(255) NULL COMMENT 'Field with temporary token for recovery pass',
  `image` varchar(255) NULL COMMENT 'Path image url',
  `confirm_email` VARCHAR(225) NULL COMMENT 'Token for e-mail confirmation (NULL = confirmed)',
  `user_situation_id` INT NOT NULL COMMENT '1 - Confirmed email | 2 - Waiting email confirm | 3 - Inactive',
  `access_level_id` INT NOT NULL COMMENT 'Fk of access_levels',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `fk_users_with_user_situation_id`
  FOREIGN KEY (`user_situation_id`) REFERENCES `users_situation`(`id`) 
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_users_with_access_level_id`
  FOREIGN KEY (`access_level_id`) REFERENCES `access_levels`(`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB 
COMMENT='Principal table for users';

CREATE TABLE `page_types` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `type_name` VARCHAR(225) NOT NULL,
    `order_page_type` INT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY(`id`)
) ENGINE=InnoDB
COMMENT='The type or category to which the page belongs';

CREATE TABLE `page_modules` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `type_module` VARCHAR(225) NOT NULL,
    `name_module` VARCHAR(225) NOT NULL,
    `order_module` INT NOT NULL,
    `obs` TEXT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY(`id`)
) ENGINE=InnoDB
COMMENT='Module or package that the page is part of';

CREATE TABLE `pages` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `controller` VARCHAR(225) NOT NULL,
    `method` VARCHAR(225) NOT NULL,
    `controller_in_the_main` VARCHAR(225) NOT NULL,
    `method_in_the_main` VARCHAR(225) NOT NULL,
    `name_page` VARCHAR(225) NOT NULL,
    `public` INT NOT NULL,
    `enable_in_sidebar` INT NOT NULL,
    `icon` VARCHAR(225) NULL,
    `obs` TEXT NULL, 
    `active_status` INT NOT NULL,
    `page_type_id` INT NOT NULL,
    `page_module_id` INT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY(`id`),
    CONSTRAINT `fk_pages_with_page_type_id`
    FOREIGN KEY (`page_type_id`) REFERENCES `page_types`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_pages_with_page_module_id`
    FOREIGN KEY (`page_module_id`) REFERENCES `page_modules`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Routine flow pages';

CREATE TABLE `page_levels`(
    `id` INT NOT NULL AUTO_INCREMENT,
    `permission` INT NOT NULL,
    `order_level_page` INT NOT NULL,
    `access_level_id` INT NOT NULL,
    `page_id` INT NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY(`id`),
    UNIQUE KEY `uq_page_levels_level_page` (`access_level_id`, `page_id`),
    CONSTRAINT `fk_page_levels_with_access_level_id`
    FOREIGN KEY (`access_level_id`) REFERENCES `access_levels`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_page_levels_with_page_id`
    FOREIGN KEY (`page_id`) REFERENCES `pages`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Pages that the user can access according to their permissions';

CREATE TABLE `courses` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `name` VARCHAR(100) NOT NULL COMMENT 'Course name',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB
COMMENT='Courses offered by the institution';

CREATE TABLE `course_classes` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `name` VARCHAR(100) NOT NULL COMMENT 'Class/group name (turma)',
    `course_id` INT NOT NULL COMMENT 'Fk of courses',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_course_classes_with_course_id`
    FOREIGN KEY (`course_id`) REFERENCES `courses`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Course classes/groups (turmas) linked to a course';

CREATE TABLE `patient_profiles` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `user_id` INT NOT NULL COMMENT 'Fk of users (patient)',
    `student_number` VARCHAR(20) NOT NULL COMMENT 'Student registration',
    `birth_date` DATE NULL COMMENT 'Date of birth',
    `phone` VARCHAR(20) NULL COMMENT 'Phone number',
    `address` VARCHAR(500) NULL COMMENT 'Address',
    `course_id` INT NULL COMMENT 'Fk of courses',
    `course_class_id` INT NULL COMMENT 'Fk of course_classes',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_patient_profiles_user_id` (`user_id`),
    UNIQUE KEY `uq_patient_profiles_student_number` (`student_number`),
    CONSTRAINT `fk_patient_profiles_with_user_id`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_patient_profiles_with_course_id`
    FOREIGN KEY (`course_id`) REFERENCES `courses`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `fk_patient_profiles_with_course_class_id`
    FOREIGN KEY (`course_class_id`) REFERENCES `course_classes`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Extra profile data for users with the Patient access level';

CREATE TABLE `professional_profiles` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `user_id` INT NOT NULL COMMENT 'Fk of users (professional)',
    `council_type` VARCHAR(20) NULL COMMENT 'Council: CRM, COREN, etc',
    `council_number` VARCHAR(30) NULL COMMENT 'Registration number',
    `council_uf` CHAR(2) NULL COMMENT 'State (UF) of the registration',
    `qualification` VARCHAR(50) NULL COMMENT 'Ex: Technician, Bachelor',
    `admission_date` DATE NOT NULL COMMENT 'Contract admission date',
    `dismissal_date` DATE NULL DEFAULT NULL COMMENT 'Contract dismissal date',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_professional_profiles_user_id` (`user_id`),
    CONSTRAINT `fk_professional_profiles_with_user_id`
    FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Employment and professional council data for staff users';

CREATE TABLE `medical_records` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `patient_user_id` INT NOT NULL COMMENT 'Fk of users (patient)',
    `professional_user_id` INT NOT NULL COMMENT 'Fk of users (professional owner)',
    `health_plan` VARCHAR(100) NULL COMMENT 'Health insurance plan',
    `sus_card_number` VARCHAR(50) NULL COMMENT 'SUS card number',
    `allergy_medication` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `allergy_desc` VARCHAR(255) NULL COMMENT 'Allergy description',
    `controlled_medication` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `medication_desc` VARCHAR(255) NULL COMMENT 'Medication description',
    `diabetes` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `high_blood_pressure` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `low_blood_pressure` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `asthma` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `bronchitis` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `anemia` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `anxiety` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `insomnia` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `hemophilia` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `tuberculosis` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `epilepsy` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `fainting` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `smoker` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Yes | 0 = No',
    `other` VARCHAR(255) NULL COMMENT 'Other conditions',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_medical_records_patient` (`patient_user_id`),
    CONSTRAINT `fk_medical_records_with_patient_user_id`
    FOREIGN KEY (`patient_user_id`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_medical_records_with_professional_user_id`
    FOREIGN KEY (`professional_user_id`) REFERENCES `users`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Patient health record (one per patient)';

CREATE TABLE `consultations` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `medical_record_id` INT NOT NULL COMMENT 'Fk of medical_records',
    `professional_user_id` INT NOT NULL COMMENT 'Fk of users (professional)',
    `subjective` TEXT NOT NULL COMMENT 'Subjective (patients complaint)',
    `objective` TEXT NOT NULL COMMENT 'Objective (patients symptoms)',
    `assessment` TEXT NOT NULL COMMENT 'Assessment (evaluation of the patient)',
    `plan` TEXT NOT NULL COMMENT 'Plan (treatment plan)',
    `consultation_date` DATETIME NOT NULL COMMENT 'Date/time of the consultation',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_consultations_with_medical_record_id`
    FOREIGN KEY (`medical_record_id`) REFERENCES `medical_records`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_consultations_with_professional_user_id`
    FOREIGN KEY (`professional_user_id`) REFERENCES `users`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Subjective, Objective, Assessment and Plan consultation notes (many per medical record)';

CREATE TABLE `medical_certificates` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `patient_user_id` INT NOT NULL COMMENT 'Fk of users (patient)',
    `professional_user_id` INT NOT NULL COMMENT 'Fk of users (professional)',
    `issued_at` DATETIME NOT NULL COMMENT 'Issue date/time (data_cadastrada)',
    `description` VARCHAR(250) NOT NULL COMMENT 'Description',
    `reason` VARCHAR(250) NOT NULL COMMENT 'Reason (motivo)',
    `start_date` DATE NOT NULL COMMENT 'Leave start date',
    `end_date` DATE NOT NULL COMMENT 'Leave end date',
    `document` VARCHAR(255) NULL COMMENT 'Uploaded certificate file name',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `fk_medical_certificates_with_patient_user_id`
    FOREIGN KEY (`patient_user_id`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_medical_certificates_with_professional_user_id`
    FOREIGN KEY (`professional_user_id`) REFERENCES `users`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Medical certificates issued to patients';

CREATE TABLE `vaccines` (
    `id` INT NOT NULL AUTO_INCREMENT COMMENT 'Id',
    `name` VARCHAR(100) NOT NULL COMMENT 'Vaccine name',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB
COMMENT='Vaccine catalog';

CREATE TABLE `patient_vaccines` (
    `patient_user_id` INT NOT NULL COMMENT 'Fk of users (patient)',
    `vaccine_id` INT NOT NULL COMMENT 'Fk of vaccines',
    `applied_at` DATETIME NOT NULL COMMENT 'Application date/time',
    `obs` VARCHAR(255) NULL COMMENT 'Observation',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`patient_user_id`, `vaccine_id`, `applied_at`),
    CONSTRAINT `fk_patient_vaccines_with_patient_user_id`
    FOREIGN KEY (`patient_user_id`) REFERENCES `users`(`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_patient_vaccines_with_vaccine_id`
    FOREIGN KEY (`vaccine_id`) REFERENCES `vaccines`(`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB
COMMENT='Vaccines applied to patients';

INSERT INTO `colors`(id, color_name, color, created_at) 
VALUES
    (1, 'Azul', '#0275D8', NOW()),
    (2, 'Cinza', '#868E95', NOW()),
    (3, 'Verde', '#5CB85C', NOW()),
    (4, 'Vermelho', '#D9534F', NOW()),
    (5, 'Laranja', '#F0AD4E', NOW()),
    (6, 'Azul Claro', '#17A2B8', NOW()),
    (7, 'Cinza Claro', '#343140', NOW()),
    (8, 'Branco', '#FFFFFF', NOW());

INSERT INTO `users_situation`(id, situation_name, color_id, created_at) 
VALUES
    (1, 'Confirmado', 3, NOW()), 
    (2, 'Aguardando Confirmação', 5, NOW()), 
    (3, 'Inativo', 4, NOW());

INSERT INTO `page_types`(id, type_name, order_page_type, created_at)
VALUES
    (1, 'Listar', 1, NOW()),
    (2, 'Visualizar', 2, NOW()),
    (3, 'Cadastrar', 3, NOW()),
    (4, 'Editar', 4, NOW()),
    (5, 'Excluir', 5, NOW()),
    (6, 'Acesso', 6, NOW()),
    (7, 'Outros', 7, NOW());

INSERT INTO `access_levels` (access_level, order_level, is_default, created_at)
VALUES
    ('Super Admin', 1, 0, NOW()),
    ('Administrador', 2, 0, NOW()),
    ('Médico', 3, 0, NOW()),
    ('Enfermeiro', 4, 0, NOW()),
    ('Financeiro', 5, 0, NOW()),
    ('Paciente', 6, 1, NOW());

INSERT INTO `page_modules`(id, type_module, name_module, order_module, created_at)
VALUES
    (1, 'Adms', 'Administrativo', 1, NOW()),
    (2, 'Health', 'Saúde', 2, NOW());

INSERT INTO `pages`
    (controller, method, controller_in_the_main, method_in_the_main, name_page, public, enable_in_sidebar, icon, active_status, page_type_id, page_module_id, created_at)
VALUES
    ('Login', 'index', 'login', 'index', 'Login', 1, 0, NULL, 1, 6, 1, NOW()),
    ('Register', 'index', 'new-user', 'index', 'Cadastro', 1, 0, NULL, 1, 6, 1, NOW()),
    ('Logout', 'index', 'logout', 'index', 'Logout', 1, 0, NULL, 1, 6, 1, NOW()),
    ('Error', 'index', 'error', 'index', 'Página de Erro', 1, 0, NULL, 1, 7, 1, NOW()),
    ('ConfirmEmail', 'index', 'confirm-email', 'index', 'Confirmação de Email', 1, 0, NULL, 1, 6, 1, NOW()),
    ('NewConfirmEmail', 'index', 'new-confirm-email', 'index', 'Nova Confirmação de Email', 1, 0, NULL, 1, 6, 1, NOW()),
    ('RecoverPassword', 'index', 'recover-password', 'index', 'Esqueci Minha Senha', 1, 0, NULL, 1, 6, 1, NOW()),
    ('UpdatePassword', 'index', 'update-password', 'index', 'Atualizar Senha', 1, 0, NULL, 1, 6, 1, NOW()),
    ('Permissions', 'index', 'permissions', 'index', 'Permissões de Acesso', 0, 0, NULL, 1, 1, 1, NOW()),
    ('UpdatePermission', 'index', 'update-permission', 'index', 'Atualizar Permissões de Nível de Acesso', 0, 0, NULL, 1, 4, 1, NOW()),
    ('Dashboard', 'index', 'dashboard', 'index', 'Dashboard', 0, 1, 'fa-solid fa-house', 1, 7, 1, NOW()),
    ('SyncPageLevels', 'index', 'sync-page-levels', 'index', 'Sincronizar Página e Nível de Acesso', 0, 0, NULL, 1, 7, 1, NOW()),
    ('ViewProfile', 'index', 'view-profile', 'index', 'Perfil', 0, 1, 'fa-solid fa-user', 1, 2, 1, NOW()),
    ('UpdateProfile', 'index', 'update-profile', 'index', 'Atualizar Perfil de Usuário Logado', 0, 0, NULL, 1, 4, 1, NOW()),
    ('Users', 'index', 'users', 'index', 'Usuários', 0, 1, 'fa-solid fa-users', 1, 1, 1, NOW()),
    ('ViewUser', 'index', 'view-user', 'index', 'Visualizar Usuário', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddUser', 'index', 'add-user', 'index', 'Adicionar Usuário', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdateUser', 'index', 'update-user', 'index', 'Editar Usuário', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeleteUser', 'index', 'delete-user', 'index', 'Excluir Usuário', 0, 0, NULL, 1, 5, 1, NOW()),
    ('AccessLevels', 'index', 'access-levels', 'index', 'Níveis de Acesso', 0, 1, 'fa-solid fa-user-shield', 1, 1, 1, NOW()),
    ('ViewAccessLevel', 'index', 'view-access-level', 'index', 'Visualizar Nível de Acesso', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddAccessLevel', 'index', 'add-access-level', 'index', 'Adicionar Novo Nível de Acesso', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdateAccessLevel', 'index', 'update-access-level', 'index', 'Editar Nível de Acesso', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeleteAccessLevel', 'index', 'delete-access-level', 'index', 'Deletar Nível de Acesso', 0, 0, NULL, 1, 5, 1, NOW()),
    ('ConfigEmails', 'index', 'config-emails', 'index', 'Configurações de Email', 0, 1, 'fa-solid fa-envelope', 1, 1, 1, NOW()),
    ('ViewConfigEmail', 'index', 'view-config-email', 'index', 'Visualizar Configuração de Email', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddConfigEmail', 'index', 'add-config-email', 'index', 'Adicionar Nova Configuração de Email', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdateConfigEmail', 'index', 'update-config-email', 'index', 'Editar Configuração de Email', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeleteConfigEmail', 'index', 'delete-config-email', 'index', 'Remover Configuração de Email', 0, 0, NULL, 1, 5, 1, NOW()),
    ('Pages', 'index', 'pages', 'index', 'Páginas', 0, 1, 'fa-solid fa-file-lines', 1, 1, 1, NOW()),
    ('ViewPage', 'index', 'view-page', 'index', 'Visualizar Página', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddPage', 'index', 'add-page', 'index', 'Cadastrar Nova Página', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdatePage', 'index', 'update-page', 'index', 'Editar Página', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeletePage', 'index', 'delete-page', 'index', 'Deletar Página', 0, 0, NULL, 1, 5, 1, NOW()),
    ('PageTypes', 'index', 'page-types', 'index', 'Tipos de Página', 0, 1, 'fa-solid fa-layer-group', 1, 1, 1, NOW()),
    ('ViewPageType', 'index', 'view-page-type', 'index', 'Visualizar Tipo de Página', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddPageType', 'index', 'add-page-type', 'index', 'Cadastrar Novo Tipo de Página', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdatePageType', 'index', 'update-page-type', 'index', 'Editar Tipo de Página', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeletePageType', 'index', 'delete-page-type', 'index', 'Deletar Tipo de Página', 0, 0, NULL, 1, 5, 1, NOW()),
    ('PageModules', 'index', 'page-modules', 'index', 'Módulos de Página', 0, 1, 'fa-solid fa-cubes', 1, 1, 1, NOW()),
    ('ViewPageModule', 'index', 'view-page-module', 'index', 'Visualizar Módulo', 0, 0, NULL, 1, 2, 1, NOW()),
    ('AddPageModule', 'index', 'add-page-module', 'index', 'Cadastrar Novo Módulo', 0, 0, NULL, 1, 3, 1, NOW()),
    ('UpdatePageModule', 'index', 'update-page-module', 'index', 'Editar Módulo', 0, 0, NULL, 1, 4, 1, NOW()),
    ('DeletePageModule', 'index', 'delete-page-module', 'index', 'Deletar Módulo', 0, 0, NULL, 1, 5, 1, NOW());

-- Grants access permission to the order_level = 1 access level (Super Admin)
-- on the pages below, so the default user can log in already having these permissions.
INSERT INTO `page_levels` (`permission`, `order_level_page`, `access_level_id`, `page_id`, `created_at`)
SELECT
    1 AS permission,
    ROW_NUMBER() OVER (ORDER BY p.id) AS order_level_page,
    al.id AS access_level_id,
    p.id AS page_id,
    NOW() AS created_at
FROM `pages` AS p
CROSS JOIN `access_levels` AS al
WHERE al.order_level = 1
  AND p.controller IN (
        'Dashboard',
        'Permissions',
        'UpdatePermission',
        'SyncPageLevels',
        'AccessLevels',
        'ViewAccessLevel',
        'AddAccessLevel',
        'UpdateAccessLevel'
  );

-- The default SUPERADM user is always linked to the "Super Admin" level and the "Confirmed" situation
-- by searching for the ids by name, ensuring the correct link even if the ids change.
INSERT INTO `users`
(`name`, `email`, `user`, `password`, `user_situation_id`, `access_level_id`, `created_at`)
SELECT -- User password in the hash: Secret123
    'Test User',
    'superadm@teste.com',
    'SUPERADM',
    '$argon2id$v=19$m=65536,t=4,p=1$eE93QlNBaS5mVm9taUR2Tg$fNszblqZo9l6xSdrmyn4+/9qGHDfwvHzH7kVOCzOn/4',
    us.id,
    al.id,
    NOW()
FROM `users_situation` AS us
CROSS JOIN `access_levels` AS al
WHERE us.situation_name = 'Confirmado'
  AND al.access_level = 'Super Admin'
LIMIT 1;

-- Example of email configuration. Select the email configuration that you want to use and insert the data in the table config_emails
-- INSERT INTO `config_emails` (`id`, `title`, `name`, `email`, `host`, `username`, `password`, `smtp_secure`, `port`, `created_at`)
-- VALUES 
-- (1, 'Confirmação', 'Confirmação de Cadastro', 'noreplay@sgs.com.br', 'sandbox.smtp.mailtrap.io', '25dce5d4', '3c58passexample', 'tls', 587, NOW()
-- (2, 'Esqueci minha Senha', 'Recuperação de Senha', 'noreplay@sgs.com.br', 'sandbox.smtp.mailtrap.io', '25dce5d4', '3c58passexample', 'tls', 587, NOW());