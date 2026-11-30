CREATE TABLE `follows` (
  `following_user_id` integer NOT NULL,
  `followed_user_id` integer NOT NULL,
  `created_at` timestamp
);

CREATE TABLE `users` (
  `id` integer PRIMARY KEY,
  `username` varchar(255),
  `role` varchar(255),
  `created_at` timestamp
);

CREATE TABLE `posts` (
  `id` integer PRIMARY KEY,
  `title` varchar(255),
  `body` text COMMENT 'Content of the post',
  `user_id` integer NOT NULL,
  `status` varchar(255),
  `created_at` timestamp
);

CREATE TABLE `cliente` (
  `id_cliente` INT PRIMARY KEY AUTO_INCREMENT,
  `nome` VARCHAR(150) NOT NULL,
  `tipo` ENUM ('PF', 'PJ') NOT NULL COMMENT 'Pessoa Física ou Jurídica',
  `documento` VARCHAR(20) NOT NULL,
  `endereco` VARCHAR(255),
  `cep` VARCHAR(10),
  `telefone` VARCHAR(20),
  `email` VARCHAR(100)
);

CREATE TABLE `convenio` (
  `id_convenio` INT PRIMARY KEY AUTO_INCREMENT,
  `nome_empresa` VARCHAR(150) NOT NULL,
  `desconto_percentual` DECIMAL(5,2) NOT NULL DEFAULT 0
);

CREATE TABLE `vaga` (
  `id_vaga` INT PRIMARY KEY AUTO_INCREMENT,
  `numero_vaga` VARCHAR(20) NOT NULL,
  `periodo_preferencial` ENUM ('DIURNO', 'NOTURNO', 'INTEGRAL') DEFAULT 'INTEGRAL',
  `status` ENUM ('LIVRE', 'OCUPADA', 'RESERVADA', 'MANUTENCAO') NOT NULL DEFAULT 'LIVRE'
);

CREATE TABLE `contrato` (
  `id_contrato` INT PRIMARY KEY AUTO_INCREMENT,
  `id_cliente` INT NOT NULL,
  `tipo_contrato` ENUM ('MENSAL', 'SEMESTRAL', 'ANUAL') NOT NULL,
  `qtd_vagas` INT NOT NULL DEFAULT 1,
  `data_inicio` DATE NOT NULL,
  `data_fim` DATE,
  `forma_pagamento` ENUM ('BOLETO', 'PIX', 'CARTAO', 'DINHEIRO') NOT NULL,
  `status_contrato` ENUM ('ATIVO', 'SUSPENSO', 'CANCELADO', 'FINALIZADO') NOT NULL DEFAULT 'ATIVO'
);

CREATE TABLE `mensalidade` (
  `id_mensalidade` INT PRIMARY KEY AUTO_INCREMENT,
  `id_contrato` INT NOT NULL,
  `num_parcela` INT NOT NULL,
  `valor_parcela` DECIMAL(10,2) NOT NULL,
  `data_vencimento` DATE NOT NULL,
  `data_pagamento` DATE,
  `status_pagamento` ENUM ('PENDENTE', 'PAGO', 'ATRASADO', 'CANCELADO') NOT NULL DEFAULT 'PENDENTE'
);

CREATE TABLE `movimento_avulso` (
  `id_movimento` INT PRIMARY KEY AUTO_INCREMENT,
  `id_cliente` INT,
  `id_vaga` INT NOT NULL,
  `id_convenio` INT,
  `data_entrada` DATETIME NOT NULL,
  `data_saida` DATETIME,
  `comprovante_apresentado` BOOLEAN NOT NULL DEFAULT false,
  `valor_cobrado` DECIMAL(10,2)
);

CREATE TABLE `preco_vaga` (
  `id_preco` INT PRIMARY KEY AUTO_INCREMENT,
  `periodo` ENUM ('HORA', 'DIARIA', 'MENSAL') NOT NULL,
  `valor` DECIMAL(10,2) NOT NULL,
  `data_vigencia` DATE NOT NULL
);

CREATE TABLE `historico_precos` (
  `id_historico` INT PRIMARY KEY AUTO_INCREMENT,
  `id_preco` INT,
  `periodo` VARCHAR(30),
  `preco_antigo` DECIMAL(10,2),
  `preco_novo` DECIMAL(10,2),
  `data_alteracao` DATETIME NOT NULL DEFAULT (CURRENT_TIMESTAMP),
  `usuario` VARCHAR(100)
);

CREATE TABLE `contratos_finalizados` (
  `id_contrato` INT PRIMARY KEY,
  `id_cliente` INT,
  `tipo_contrato` VARCHAR(30),
  `qtd_vagas` INT,
  `data_inicio` DATE,
  `data_fim` DATE,
  `forma_pagamento` VARCHAR(30),
  `data_arquivamento` DATETIME NOT NULL DEFAULT (CURRENT_TIMESTAMP)
);

CREATE UNIQUE INDEX `uk_cliente_documento` ON `cliente` (`documento`);

CREATE UNIQUE INDEX `uk_vaga_numero` ON `vaga` (`numero_vaga`);

CREATE INDEX `idx_contrato_status` ON `contrato` (`status_contrato`);

CREATE INDEX `idx_mensalidade_status` ON `mensalidade` (`status_pagamento`);

CREATE INDEX `idx_mensalidade_vencimento` ON `mensalidade` (`data_vencimento`);

CREATE INDEX `idx_movimento_data_entrada` ON `movimento_avulso` (`data_entrada`);

CREATE INDEX `idx_movimento_data_saida` ON `movimento_avulso` (`data_saida`);

ALTER TABLE `posts` ADD CONSTRAINT `user_posts` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

ALTER TABLE `follows` ADD FOREIGN KEY (`following_user_id`) REFERENCES `users` (`id`);

ALTER TABLE `follows` ADD FOREIGN KEY (`followed_user_id`) REFERENCES `users` (`id`);

ALTER TABLE `contrato` ADD CONSTRAINT `fk_contrato_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE `mensalidade` ADD CONSTRAINT `fk_mensalidade_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE `movimento_avulso` ADD CONSTRAINT `fk_movimento_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE `movimento_avulso` ADD CONSTRAINT `fk_movimento_vaga` FOREIGN KEY (`id_vaga`) REFERENCES `vaga` (`id_vaga`) ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE `movimento_avulso` ADD CONSTRAINT `fk_movimento_convenio` FOREIGN KEY (`id_convenio`) REFERENCES `convenio` (`id_convenio`) ON DELETE SET NULL ON UPDATE CASCADE;

-- Disable foreign key checks for INSERT
SET FOREIGN_KEY_CHECKS = 0;

INSERT INTO `users` (`id`, `username`, `role`)
VALUES
  (0, 'Alice', 'admin'),
  (1, 'Bob', 'moderator'),
  (2, 'Candice', 'moderator'),
  (3, 'David', 'member');
INSERT INTO `follows` (`following_user_id`, `followed_user_id`, `created_at`)
VALUES
  (1, 0, '2026-01-01'),
  (3, 2, '2026-02-28');
INSERT INTO `posts` (`id`, `title`, `user_id`)
VALUES
  (0, 'Welcome to the forum!', 0),
  (1, 'Guidelines', 1),
  (2, 'Hello all!', 3);

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;