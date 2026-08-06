-- Schema: Esquadria Analytics
-- Banco de dados fictício inspirado em um ERP de esquadrias de alumínio
-- Autor: Nucci

CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    tipo_cliente VARCHAR(30) NOT NULL CHECK (tipo_cliente IN ('construtora', 'revenda', 'pessoa_fisica', 'arquiteto')),
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    regiao VARCHAR(20) NOT NULL CHECK (regiao IN ('Norte', 'Nordeste', 'Centro-Oeste', 'Sudeste', 'Sul')),
    data_cadastro DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE fabricas (
    fabrica_id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    capacidade_mensal_kg NUMERIC(10,2)
);

CREATE TABLE cores (
    cor_id SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE produtos (
    produto_id SERIAL PRIMARY KEY,
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('perfil', 'vidro', 'ferragem')),
    nome VARCHAR(150) NOT NULL,
    cor_id INT REFERENCES cores(cor_id),
    unidade_medida VARCHAR(10) NOT NULL CHECK (unidade_medida IN ('m', 'm2', 'un', 'kg')),
    peso_kg_por_unidade NUMERIC(10,3) DEFAULT 0,
    preco_unitario NUMERIC(10,2) NOT NULL
);

CREATE TABLE orcamentos (
    orcamento_id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL REFERENCES clientes(cliente_id),
    data_orcamento DATE NOT NULL,
    data_validade DATE,
    status VARCHAR(20) NOT NULL CHECK (status IN ('pendente', 'aprovado', 'recusado', 'expirado')),
    valor_total NUMERIC(12,2) NOT NULL DEFAULT 0,
    vendedor VARCHAR(100)
);

CREATE TABLE itens_orcamento (
    item_id SERIAL PRIMARY KEY,
    orcamento_id INT NOT NULL REFERENCES orcamentos(orcamento_id),
    produto_id INT NOT NULL REFERENCES produtos(produto_id),
    quantidade NUMERIC(10,2) NOT NULL,
    valor_unitario NUMERIC(10,2) NOT NULL,
    valor_total NUMERIC(12,2) NOT NULL,
    peso_kg NUMERIC(10,2) DEFAULT 0,
    area_m2 NUMERIC(10,2) DEFAULT 0
);

-- Só existe obra quando o orçamento vinculado tem status = 'aprovado'
-- Essa regra é aplicada na camada de ETL/aplicação, não no banco
CREATE TABLE obras (
    obra_id SERIAL PRIMARY KEY,
    orcamento_id INT NOT NULL UNIQUE REFERENCES orcamentos(orcamento_id),
    fabrica_id INT NOT NULL REFERENCES fabricas(fabrica_id),
    nome_obra VARCHAR(150) NOT NULL,
    endereco VARCHAR(200),
    cidade VARCHAR(100) NOT NULL,
    estado CHAR(2) NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('em_andamento', 'concluida', 'atrasada', 'cancelada')),
    data_inicio DATE,
    data_prevista_entrega DATE,
    data_entrega_real DATE,
    area_total_m2 NUMERIC(10,2) DEFAULT 0,
    peso_total_kg NUMERIC(10,2) DEFAULT 0
);

CREATE TABLE producao (
    producao_id SERIAL PRIMARY KEY,
    obra_id INT NOT NULL REFERENCES obras(obra_id),
    fabrica_id INT NOT NULL REFERENCES fabricas(fabrica_id),
    etapa VARCHAR(50) NOT NULL CHECK (etapa IN ('corte', 'usinagem', 'montagem', 'expedicao')),
    data_inicio TIMESTAMP,
    data_fim TIMESTAMP,
    peso_produzido_kg NUMERIC(10,2) DEFAULT 0,
    status VARCHAR(20) NOT NULL CHECK (status IN ('em_andamento', 'concluida', 'atrasada'))
);

CREATE TABLE custos (
    custo_id SERIAL PRIMARY KEY,
    obra_id INT NOT NULL REFERENCES obras(obra_id),
    tipo_custo VARCHAR(30) NOT NULL CHECK (tipo_custo IN ('materia_prima', 'mao_de_obra', 'logistica', 'outros')),
    descricao VARCHAR(200),
    valor NUMERIC(12,2) NOT NULL,
    data_custo DATE NOT NULL
);

-- Índices para acelerar os agrupamentos mais usados no dashboard
CREATE INDEX idx_orcamentos_cliente ON orcamentos(cliente_id);
CREATE INDEX idx_orcamentos_status ON orcamentos(status);
CREATE INDEX idx_itens_orcamento_produto ON itens_orcamento(produto_id);
CREATE INDEX idx_obras_fabrica ON obras(fabrica_id);
CREATE INDEX idx_obras_status ON obras(status);
CREATE INDEX idx_producao_obra ON producao(obra_id);
CREATE INDEX idx_custos_obra ON custos(obra_id);
