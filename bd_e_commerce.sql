CREATE TABLE IF NOT EXISTS pessoa(
	idPessoa TINYINT,
    
    CONSTRAINT pk_Pessoa PRIMARY KEY(idPessoa)
);

CREATE TABLE IF NOT EXISTS pf(
	id_pessoa TINYINT,
    cpf char(11) NOT NULL UNIQUE,
    nome VARCHAR(60) NOT NULL,
    data_nasc DATE,
    
    CONSTRAINT pk_Pf PRIMARY KEY (id_pessoa),
    CONSTRAINT fk_idPessoa_Pf FOREIGN KEY (id_pessoa)
    REFERENCES pessoa(idPessoa)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS endereço(
	idEndereço TINYINT,
    rua VARCHAR(45),
    cep VARCHAR(45),
    bairro VARCHAR(45),
    estado VARCHAR(45),
    cidade VARCHAR(45),
    is_ativo boolean,
    
    CONSTRAINT pk_endereço PRIMARY KEY (idEndereço)
);

CREATE TABLE IF NOT EXISTS cliente(
	id_pessoa TINYINT,
    id_endereço TINYINT,
    telefone VARCHAR(10),
    email VARCHAR(50) NOT NULL,
    data_cadastro DATE,
    tipo_cadastro ENUM('PF', 'PJ'),
    
    CONSTRAINT pk_cliente PRIMARY KEY (id_pessoa),
    CONSTRAINT fk_pessoa_cliente FOREIGN KEY (id_pessoa)
    REFERENCES pessoa(idPessoa)
    ON UPDATE CASCADE,
    CONSTRAINT fk_idEndereço_cliente FOREIGN KEY (id_endereço)
    REFERENCES endereço(idEndereço),
    
    CONSTRAINT check_email_format CHECK (email LIKE '%_@__%.__%')
);

CREATE TABLE IF NOT EXISTS pj(
	id_pessoa TINYINT,
    cnpj CHAR(14) NOT NULL,
    razao_social VARCHAR(50),
	inscrição_estadual VARCHAR(50),
    tipo_perfil ENUM('forn', 'terc') NOT NULL,
    
    CONSTRAINT pk_idPessoa_pj PRIMARY KEY(id_pessoa),
	CONSTRAINT fk_idPessoa_pj FOREIGN KEY (id_pessoa)
    REFERENCES pessoa(idPessoa)
    ON UPDATE CASCADE
);

CREATE TABLE IF NOT EXISTS fornecedor(
	id_pj_pessoa TINYINT,
    nome VARCHAR(50),
    
    CONSTRAINT pk_forn_idPj_Pessoa PRIMARY KEY (id_pj_pessoa),
    CONSTRAINT fk_Forn_idPj_Pessoa FOREIGN KEY (id_pj_pessoa)
    REFERENCES pj(id_pessoa)
    
);

CREATE TABLE IF NOT EXISTS terceiro(
	id_pj_pessoa TINYINT,
    nome VARCHAR(50),
    
    CONSTRAINT pk_terc_idPj_Pessoa PRIMARY KEY (id_pj_pessoa),
    CONSTRAINT fk_terc_idPj_Pessoa FOREIGN KEY (id_pj_pessoa)
    REFERENCES pj(id_pessoa)
    
);

CREATE TABLE IF NOT EXISTS produto(
	idProduto TINYINT,
    pj_idPessoa TINYINT,
    nome_produto VARCHAR(45),
    
    CONSTRAINT pk_Produto PRIMARY KEY (idProduto),
    CONSTRAINT fk_produto_idPj FOREIGN KEY (pj_idPessoa)
    REFERENCES pj(id_pessoa)
);

CREATE TABLE IF NOT EXISTS estoque(
	idEstoque TINYINT,
    idEndereço TINYINT,
    
    CONSTRAINT pk_estoque PRIMARY KEY(idEstoque),
    CONSTRAINT fk_estoque_endereçoid FOREIGN KEY(idEndereço)
	REFERENCES endereço(idEndereço)
);

CREATE TABLE IF NOT EXISTS tem_estoque(
	idEstoque TINYINT,
    idProduto TINYINT,
    quantidade INT NOT NULL,
    
    CONSTRAINT pk_tem_estoque PRIMARY KEY (idEstoque, idProduto),
    CONSTRAINT fk_tem_estoque_idProduto FOREIGN KEY(idProduto)
    REFERENCES produto(idProduto),
    CONSTRAINT fk_tem_estoque_idEstoque FOREIGN KEY(idEstoque)
    REFERENCES estoque(idEstoque)
);


CREATE TABLE IF NOT EXISTS pedido(
	idPedido TINYINT,
    Infos_Compra VARCHAR(90),
    Status_Entrega VARCHAR(20),
    Pode_Cancelar ENUM('S', 'N'),
    idCliente_Pessoa TINYINT,
    Frete DECIMAL(10,2),
    idEndereço TINYINt,
    
    CONSTRAINT pk_pedido PRIMARY KEY(idPedido),
    CONSTRAINT fk_idCliente_Pessoa_pedido FOREIGN KEY(idCliente_Pessoa)
    REFERENCES pessoa(idPessoa),
    CONSTRAINT fk_idEndereço_Pedido FOREIGN KEY(idEndereço)
    REFERENCES endereço(idEndereço)
);

CREATE TABLE IF NOT EXISTS produtos_pedido(
	idPedido TINYINT,
    idProduto TINYINT,
    Quantidade INT,
    Valor_Unitario DECIMAL(10,2),
    
    CONSTRAINT PK_Produtos_Pedido PRIMARY KEY (idPedido, idProduto),
    CONSTRAINT FK_id_pedido_produtos_pedido FOREIGN KEY (idPedido)
    REFERENCES pedido(idPedido),
    CONSTRAINT FK_id_produto_produtos_pedido FOREIGN KEY (idProduto)
    REFERENCES produto(idProduto),
    CONSTRAINT check_valor CHECK (Valor_Unitario > 0)
);

CREATE TABLE IF NOT EXISTS pedido_pgt(
	idPedido TINYINT,
    Forma_pgt ENUM('pix', 'credito', 'debito'),
    Valor DECIMAL(10,2),
    
    CONSTRAINT pk_pedido_pgt PRIMARY KEY (idPedido),
    CONSTRAINT fk_idPedido_pedidopgt FOREIGN KEY (idPedido)
    REFERENCES pedido(idPedido)
);

-- 1. Pessoas e Endereços
INSERT INTO pessoa (idPessoa) VALUES (1), (2), (3), (4), (5), (6), (7), (8);

INSERT INTO endereço (idEndereço, rua, cep, bairro, estado, cidade, is_ativo) VALUES 
(1, 'Av. Cabo Branco', '58045-010', 'Cabo Branco', 'PB', 'João Pessoa', 1),
(2, 'Rua Bancário Sérgio Guerra', '58051-000', 'Bancários', 'PB', 'João Pessoa', 1),
(3, 'Av. Paulista', '01310-100', 'Bela Vista', 'SP', 'São Paulo', 1),
(4, 'Rua das Trincheiras', '58011-000', 'Centro', 'PB', 'João Pessoa', 1),
(5, 'Av. Epitácio Pessoa', '58030-000', 'Tambauzinho', 'PB', 'João Pessoa', 1);

-- 2. Especialização (PF e PJ)
INSERT INTO pf (id_pessoa, cpf, nome, data_nasc) VALUES 
(1, '11122233344', 'Rhuan Silva', '2004-05-15'),
(2, '55566677788', 'Beatriz Oliveira', '1998-10-20');

INSERT INTO pj (id_pessoa, cnpj, razao_social, inscrição_estadual, tipo_perfil) VALUES 
(3, '12345678000199', 'Tech Solutions LTDA', '123456', 'forn'),
(4, '98765432000188', 'Logística Rápida SA', '654321', 'terc'),
(5, '11223344000100', 'Distribuidora Nordeste', '112233', 'forn');

-- 3. Clientes e Fornecedores
INSERT INTO cliente (id_pessoa, id_endereço, telefone, email, data_cadastro, tipo_cadastro) VALUES 
(1, 1, '8399998888', 'rhuan@email.com', '2025-01-10', 'PF'),
(2, 2, '8398887777', 'beatriz@email.com', '2025-01-15', 'PF'),
(3, 3, '1133334444', 'contato@techsol.com', '2025-02-01', 'PJ');

INSERT INTO fornecedor (id_pj_pessoa, nome) VALUES (3, 'Tech Solutions'), (5, 'Distribuidora NE');

-- 4. Produtos e Estoque
INSERT INTO produto (idProduto, pj_idPessoa, nome_produto) VALUES 
(1, 3, 'Mouse Gamer'), (2, 3, 'Teclado Mecânico'), (3, 5, 'Monitor 24pol'), (4, 5, 'Cabo HDMI 2m');

INSERT INTO estoque (idEstoque, idEndereço) VALUES (1, 4), (2, 5);

INSERT INTO tem_estoque (idEstoque, idProduto, quantidade) VALUES 
(1, 1, 50), (1, 2, 30), (2, 3, 15), (2, 4, 100);

-- 5. Pedidos e Itens (Simulando vendas em datas diferentes)
INSERT INTO pedido (idPedido, Infos_Compra, Status_Entrega, Pode_Cancelar, idCliente_Pessoa, Frete, idEndereço) VALUES 
(1, 'Compra via Web', 'Entregue', 'N', 1, 15.00, 1),
(2, 'App Mobile', 'Processando', 'S', 1, 10.00, 1),
(3, 'Compra via Web', 'Entregue', 'N', 2, 25.50, 2),
(4, 'App Mobile', 'Enviado', 'S', 3, 0.00, 3);

INSERT INTO produtos_pedido (idPedido, idProduto, Quantidade, Valor_Unitario) VALUES 
(1, 1, 2, 150.00), (1, 2, 1, 350.00), -- Pedido 1: 650.00
(2, 4, 5, 25.00),                     -- Pedido 2: 125.00
(3, 3, 1, 1200.00),                   -- Pedido 3: 1200.00
(4, 1, 10, 140.00);                   -- Pedido 4: 1400.00 (Atacado PJ)

INSERT INTO pedido_pgt (idPedido, Forma_pgt, Valor) VALUES 
(1, 'pix', 665.00), (2, 'debito', 135.00), (3, 'credito', 1225.50), (4, 'pix', 1400.00);

-- qtd de Pedidos por clientes

SELECT c.email, p.nome_produto, SUM(pp.Quantidade) AS Quantidade_produtos
FROM pedido
INNER JOIN cliente AS c ON pedido.idCliente_Pessoa = c.id_pessoa
INNER JOIN produtos_pedido AS pp ON pedido.idPedido = pp.idPedido
INNER JOIN produto AS p ON pp.idProduto = p.idProduto
GROUP BY c.email, p.nome_produto;

-- estoques que tem mais que n produtos

SELECT p.nome_produto, e.quantidade
FROM tem_estoque AS e 
JOIN produto as p USING (idProduto)
where (e.quantidade > 15);

-- receita geral gerada

SELECT c.email, SUM(pp.Quantidade * Valor_Unitario) AS RECEITA,ROUND((SUM(pp.Quantidade * Valor_Unitario)/(COUNT(DISTINCT idPedido))), 2) AS Média_valor_por_pedido
FROM cliente AS c
JOIN pedido AS p ON c.id_pessoa = p.idCliente_Pessoa
JOIN produtos_pedido AS pp USING(idPedido)
GROUP BY c.email
ORDER BY RECEITA DESC;

-- receita GERAL CONDICIONAL

SELECT c.email, SUM(pp.Quantidade * Valor_Unitario) AS RECEITA,ROUND((SUM(pp.Quantidade * Valor_Unitario)/(COUNT(DISTINCT idPedido))), 2) AS Média_valor_por_pedido
FROM cliente AS c
JOIN pedido AS p ON c.id_pessoa = p.idCliente_Pessoa
JOIN produtos_pedido AS pp USING(idPedido)
GROUP BY c.email
HAVING (RECEITA*2) > 2000
ORDER BY RECEITA DESC;

-- métodos mais utilizados por ticket médio

SELECT ROUND((SUM(pp.Quantidade * Valor_Unitario)/(COUNT(DISTINCT idPedido))), 2) AS Média_valor_por_pedido, pgt.Forma_pgt
FROM pedido AS p
JOIN produtos_pedido AS pp USING(idPedido)
JOIN pedido_pgt as pgt USING(idPedido)
GROUP BY pgt.Forma_pgt
ORDER BY Média_valor_por_pedido DESC