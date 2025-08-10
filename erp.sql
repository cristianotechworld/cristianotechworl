-- Cria banco e tabela (MySQL)
CREATE DATABASE IF NOT EXISTS erp_simple CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE erp_simple;

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  sku VARCHAR(80),
  price DECIMAL(10,2) DEFAULT 0.00,
  quantity INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
-- Database: loja_eletronico

CREATE TABLE produtos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    quantidade_estoque INT NOT NULL,
    categoria VARCHAR(50),
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vendas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    data_venda TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10,2) NOT NULL,
    forma_pagamento VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'finalizada'
);

CREATE TABLE itens_venda (
    id INT AUTO_INCREMENT PRIMARY KEY,
    venda_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (venda_id) REFERENCES vendas(id),
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);-- Tabela adicional para logs de operações prioritárias
CREATE TABLE operacoes_prioritarias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    tipo VARCHAR(50) NOT NULL, -- 'ESTOQUE', 'VENDA', 'PEDIDO'
    operacao VARCHAR(20) NOT NULL, -- 'ENTRADA', 'SAIDA', 'AJUSTE'
    produto_id INT,
    quantidade INT,
    data_solicitacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_processamento TIMESTAMP NULL,
    status VARCHAR(20) DEFAULT 'PENDENTE',
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

-- Tabela para usuários
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(255) NOT NULL,
    perfil VARCHAR(20) NOT NULL -- 'ADMIN', 'GERENTE', 'VENDEDOR'
);

-- Tabela para histórico de vendas (para relatórios)
CREATE VIEW vw_historico_vendas AS
SELECT v.id, v.data_venda, v.total, v.forma_pagamento,
       COUNT(iv.id) as itens, SUM(iv.quantidade) as total_itens
FROM vendas v
LEFT JOIN itens_venda iv ON v.id = iv.venda_id
GROUP BY v.id;-- Criação das tabelas
CREATE TABLE produtos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo TEXT UNIQUE,
    nome TEXT NOT NULL,
    descricao TEXT,
    preco REAL NOT NULL CHECK(preco > 0),
    estoque INTEGER NOT NULL DEFAULT 0 CHECK(estoque >= 0),
    categoria TEXT,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vendas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    data TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total REAL NOT NULL CHECK(total > 0),
    forma_pagamento TEXT NOT NULL,
    status TEXT DEFAULT 'finalizada' CHECK(status IN ('finalizada', 'cancelada'))
);

CREATE TABLE itens_venda (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    venda_id INTEGER NOT NULL,
    produto_id INTEGER NOT NULL,
    quantidade INTEGER NOT NULL CHECK(quantidade > 0),
    preco_unitario REAL NOT NULL CHECK(preco_unitario > 0),
    FOREIGN KEY (venda_id) REFERENCES vendas(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

-- Índices para melhor performance
CREATE INDEX idx_produto_nome ON produtos(nome);
CREATE INDEX idx_produto_categoria ON produtos(categoria);
CREATE INDEX idx_venda_data ON vendas(data);Posso também mostrar como verificar os dados diretamente no banco SQLite se quiser!)

-- Criação das tabelas
CREATE TABLE IF NOT EXISTS produtos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo TEXT UNIQUE NOT NULL,
    nome TEXT NOT NULL,
    descricao TEXT,
    preco REAL NOT NULL CHECK(preco > 0),
    estoque INTEGER NOT NULL DEFAULT 0 CHECK(estoque >= 0),
    categoria TEXT,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vendas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    data TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total REAL NOT NULL CHECK(total > 0),
    forma_pagamento TEXT NOT NULL,
    status TEXT DEFAULT 'finalizada' CHECK(status IN ('finalizada', 'cancelada'))
);

CREATE TABLE IF NOT EXISTS itens_venda (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    venda_id INTEGER NOT NULL,
    produto_id INTEGER NOT NULL,
    quantidade INTEGER NOT NULL CHECK(quantidade > 0),
    preco_unitario REAL NOT NULL CHECK(preco_unitario > 0),
    FOREIGN KEY (venda_id) REFERENCES vendas(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

-- Inserção de produtos eletrônicos (estoque inicial)
INSERT INTO produtos (codigo, nome, descricao, preco, estoque, categoria) VALUES
('TV001', 'Smart TV 55" 4K', 'TV LG 55 polegadas, 4K UHD, Smart TV', 2899.90, 15, 'Eletrônico'),
('CEL002', 'Smartphone Galaxy S21', 'Samsung Galaxy S21 128GB, 5G', 3599.00, 8, 'Eletrônico'),
('NOTE01', 'Notebook Dell i7', 'Dell Inspiron, i7-1165G7, 16GB RAM, 512GB SSD', 4299.00, 5, 'Informática'),
('FONE01', 'Fone Bluetooth Sony', 'Fone WH-CH510, Bluetooth, 30h bateria', 199.90, 20, 'Acessório'),
('MOUSE1', 'Mouse Gamer Logitech', 'Mouse G502 HERO, 16000DPI', 249.90, 12, 'Informática'),
('TECL01', 'Teclado Mecânico Redragon', 'Teclado Kumara, Switch Blue, ABNT2', 299.90, 7, 'Informática'),
('HD001', 'HD Externo 1TB', 'HD Seagate Expansion Portable, USB 3.0', 299.90, 10, 'Armazenamento'),
('IMP001', 'Impressora Multifuncional', 'Epson EcoTank L3150, Tanque de Tinta', 1499.00, 4, 'Escritório');

-- Opcional: Inserir algumas vendas de exemplo
INSERT INTO vendas (total, forma_pagamento) VALUES
(3099.90, 'Cartão de Crédito'),
(449.80, 'PIX');

INSERT INTO itens_venda (venda_id, produto_id, quantidade, preco_unitario) VALUES
(1, 1, 1, 2899.90),  -- 1 TV
(1, 4, 1, 199.90),   -- 1 Fone
(2, 5, 2, 249.90);   -- 2 Mouses

-- Atualizar estoque após as vendas de exemplo
UPDATE produtos SET estoque = estoque - 1 WHERE id = 1;  -- TV
UPDATE produtos SET estoque = estoque - 1 WHERE id = 4;  -- Fone
UPDATE produtos SET estoque = estoque - 2 WHERE id = 5;  -- Mouse-- Listar todos os produtos
SELECT id, codigo, nome, preco, estoque FROM produtos;

-- Ver produtos com estoque baixo
SELECT nome, estoque FROM produtos WHERE estoque <= 5;

-- Ver histórico de vendas
SELECT v.id, v.data, v.total, COUNT(iv.id) as itens
FROM vendas v
LEFT JOIN itens_venda iv ON v.id = iv.venda_id
GROUP BY v.id;-- Criação do banco de dados para loja eletrônica
BEGIN TRANSACTION;

-- Tabela de produtos
CREATE TABLE IF NOT EXISTS produtos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo TEXT UNIQUE NOT NULL,
    nome TEXT NOT NULL,
    descricao TEXT,
    preco REAL NOT NULL CHECK(preco > 0),
    estoque INTEGER NOT NULL DEFAULT 0 CHECK(estoque >= 0),
    categoria TEXT,
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserção dos produtos
INSERT INTO produtos (codigo, nome, descricao, preco, estoque, categoria) VALUES
('TV55-LG4K', 'Smart TV 55" 4K', 'TV LG 55 polegadas OLED, 4K UHD, Smart TV webOS', 2899.90, 15, 'Televisores'),
('CEL-S21', 'Smartphone Galaxy S21', 'Samsung Galaxy S21 128GB, 5G, Tela Dynamic AMOLED', 3599.00, 8, 'Celulares'),
('NB-DELLI7', 'Notebook Dell i7', 'Dell Inspiron 15, i7-1165G7, 16GB RAM, 512GB SSD, MX350', 4299.00, 5, 'Notebooks'),
('FONE-SONY', 'Fone Bluetooth Sony', 'Fone WH-CH510, Bluetooth 5.0, 30h bateria, microfone integrado', 199.90, 20, 'Acessórios'),
('MOUSE-GLOG', 'Mouse Gamer Logitech', 'Mouse G502 HERO, 16000DPI, 11 botões programáveis, RGB', 249.90, 12, 'Periféricos'),
('TEC-RED', 'Teclado Mecânico Redragon', 'Teclado Kumara, Switch Blue, ABNT2, retroiluminação RGB', 299.90, 7, 'Periféricos'),
('HD-SEA1T', 'HD Externo 1TB', 'HD Seagate Expansion Portable, USB 3.0, 2.5", 5400RPM', 299.90, 10, 'Armazenamento'),
('EPS-L3150', 'Impressora Multifuncional', 'Epson EcoTank L3150, Tanque de Tinta, Wi-Fi, Scanner', 1499.00, 4, 'Impressoras');

-- Tabela de vendas (estrutura para uso futuro)
CREATE TABLE IF NOT EXISTS vendas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    data TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total REAL NOT NULL CHECK(total > 0),
    forma_pagamento TEXT NOT NULL,
    status TEXT DEFAULT 'finalizada' CHECK(status IN ('finalizada', 'cancelada'))
);

-- Tabela de itens de venda (estrutura para uso futuro)
CREATE TABLE IF NOT EXISTS itens_venda (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    venda_id INTEGER NOT NULL,
    produto_id INTEGER NOT NULL,
    quantidade INTEGER NOT NULL CHECK(quantidade > 0),
    preco_unitario REAL NOT NULL CHECK(preco_unitario > 0),
    FOREIGN KEY (venda_id) REFERENCES vendas(id) ON DELETE CASCADE,
    FOREIGN KEY (produto_id) REFERENCES produtos(id)
);

COMMIT;

-- Cria índices para melhor performance
CREATE INDEX idx_produto_nome ON produtos(nome);
CREATE INDEX idx_produto_categoria ON produtos(categoria);
INSERT INTO produtos (codigo, nome, preco, estoque, categoria) 
VALUES ('SSD-500', 'SSD Kingston 500GB', 349.90, 8, 'Armazenamento');sql
SELECT id, codigo, nome, preco, estoque FROM produtos ORDER BY categoria, nome;
Ver produtos com estoque baixo:

sql
SELECT nome, estoque FROM produtos WHERE estoque <= 5 ORDER BY estoque ASC;
Buscar por categoria:

sql
SELECT nome, preco FROM produtos WHERE categoria = 'Periféricos';