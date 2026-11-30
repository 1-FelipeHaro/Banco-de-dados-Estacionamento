drop database if exists db_estacionamento;
create database db_estacionamento;
use db_estacionamento;

create table cliente (
    id_cliente int auto_increment primary key,
    nome varchar(100) not null,
    tipo varchar(20) not null check (tipo in ('regular', 'juridico', 'avulso')),
    documento varchar(20) unique not null,
    endereco varchar(150),
    cep varchar(10),
    telefone varchar(20),
    email varchar(100)
);

create table convenio (
    id_convenio int auto_increment primary key,
    nome_empresa varchar(100) not null,
    desconto_percentual decimal(5,2) not null check (desconto_percentual >= 0 and desconto_percentual <= 100)
);

create table vaga (
    id_vaga int auto_increment primary key,
    numero_vaga int unique not null,
    periodo_preferencial varchar(20) not null check (periodo_preferencial in ('diurno', 'pernoite', 'ambos')),
    status varchar(20) not null default 'disponivel' check (status in ('disponivel', 'ocupada', 'manutencao'))
);

create table preco_vaga (
    id_preco int auto_increment primary key,
    periodo varchar(20) not null check (periodo in ('diurno', 'pernoite')),
    valor decimal(10,2) not null check (valor >= 0),
    data_vigencia datetime not null default current_timestamp
);

create table contrato (
    id_contrato int auto_increment primary key,
    id_cliente int not null,
    tipo_contrato varchar(20) not null check (tipo_contrato in ('regular', 'juridico', 'temporario')),
    qtd_vagas int not null check (qtd_vagas > 0),
    data_inicio date not null,
    data_fim date not null,
    forma_pagamento varchar(20) not null check (forma_pagamento in ('a_vista', 'parcelado')),
    status_contrato varchar(20) not null default 'ativo' check (status_contrato in ('ativo', 'quitado', 'cancelado')),
    constraint fk_contrato_cliente foreign key (id_cliente) references cliente(id_cliente),
    constraint chk_datas check (data_fim >= data_inicio)
);

create table mensalidade (
    id_mensalidade int auto_increment primary key,
    id_contrato int not null,
    numero_parcela int not null,
    valor_parcela decimal(10,2) not null check (valor_parcela >= 0),
    data_vencimento date not null,
    data_pagamento date null,
    status_pagamento varchar(20) not null default 'pendente' check (status_pagamento in ('pendente', 'pago', 'atrasado')),
    constraint fk_mensalidade_contrato foreign key (id_contrato) references contrato(id_contrato) on delete cascade
);

create table movimento_avulso (
    id_movimento int auto_increment primary key,
    id_cliente int null,
    id_vaga int not null,
    id_convenio int null,
    data_entrada datetime not null default current_timestamp,
    data_saida datetime null,
    comprovante_apresentado boolean default false,
    valor_cobrado decimal(10,2),
    constraint fk_mov_cliente foreign key (id_cliente) references cliente(id_cliente),
    constraint fk_mov_vaga foreign key (id_vaga) references vaga(id_vaga),
    constraint fk_mov_convenio foreign key (id_convenio) references convenio(id_convenio)
);

create table historico_precos (
    id_historico int auto_increment primary key,
    id_preco int not null,
    periodo varchar(20) not null,
    preco_antigo decimal(10,2) not null,
    preco_novo decimal(10,2) not null,
    data_alteracao datetime not null default current_timestamp,
    usuario varchar(100) not null
);

create table contratos_finalizados (
    id_contrato int primary key,
    id_cliente int not null,
    tipo_contrato varchar(20) not null,
    qtd_vagas int not null,
    data_inicio date not null,
    data_fim date not null,
    forma_pagamento varchar(20) not null,
    data_arquivamento datetime default current_timestamp
);

insert into cliente (nome, tipo, documento, endereco, cep, telefone, email) values
('joao da silva', 'regular', '12345678901', 'rua a, 100', '11740-000', '13999998888', 'joao@email.com'),
('tech solutions ltda', 'juridico', '12345678000199', 'av. central, 500', '11740-050', '1333334444', 'contato@tech.com'),
('carlos pereira', 'avulso', '98765432109', 'rua b, 200', '11740-100', '13988887777', 'carlos@email.com');

insert into convenio (nome_empresa, desconto_percentual) values
('hospital santa casa', 15.00),
('universidade metropolitana', 20.00);

insert into vaga (numero_vaga, periodo_preferencial, status) values
(1, 'diurno', 'disponivel'),
(2, 'diurno', 'disponivel'),
(3, 'pernoite', 'disponivel'),
(4, 'ambos', 'disponivel'),
(5, 'ambos', 'ocupada');

insert into preco_vaga (periodo, valor) values
('diurno', 15.00),
('pernoite', 25.00);

delimiter //

drop procedure if exists sp_inserir_contrato//
create procedure sp_inserir_contrato(
    in p_id_cliente int,
    in p_tipo_contrato varchar(20),
    in p_qtd_vagas int,
    in p_data_inicio date,
    in p_data_fim date,
    in p_forma_pagamento varchar(20),
    in p_valor_total decimal(10,2),
    in p_qtd_parcelas int
)
begin
    declare v_id_contrato int;
    declare v_valor_parcela decimal(10,2);
    declare v_i int default 1;
    declare v_data_venc date;

    insert into contrato (id_cliente, tipo_contrato, qtd_vagas, data_inicio, data_fim, forma_pagamento, status_contrato)
    values (p_id_cliente, p_tipo_contrato, p_qtd_vagas, p_data_inicio, p_data_fim, p_forma_pagamento, 'ativo');
    
    set v_id_contrato = last_insert_id();

    if p_forma_pagamento = 'a_vista' then
        insert into mensalidade (id_contrato, numero_parcela, valor_parcela, data_vencimento, data_pagamento, status_pagamento)
        values (v_id_contrato, 1, p_valor_total, p_data_inicio, curdate(), 'pago');
    
    elseif p_forma_pagamento = 'parcelado' then
        set v_valor_parcela = p_valor_total / p_qtd_parcelas;
        
        while v_i <= p_qtd_parcelas do
            set v_data_venc = date_add(p_data_inicio, interval (v_i - 1) month);
            
            insert into mensalidade (id_contrato, numero_parcela, valor_parcela, data_vencimento, status_pagamento)
            values (v_id_contrato, v_i, v_valor_parcela, v_data_venc, 'pendente');
            
            set v_i = v_i + 1;
        end while;
    end if;
end//

drop procedure if exists sp_total_recebimento//
create procedure sp_total_recebimento(
    in p_mes int,
    in p_ano int
)
begin
    select 
        status_pagamento,
        sum(valor_parcela) as total_geral
    from mensalidade
    where month(data_vencimento) = p_mes
      and year(data_vencimento) = p_ano
    group by status_pagamento;
end//

drop procedure if exists sp_gerar_inadimplentes_mes_anterior//
create procedure sp_gerar_inadimplentes_mes_anterior()
begin
    declare v_mes_ant int;
    declare v_ano_ant int;

    set v_mes_ant = month(date_sub(curdate(), interval 1 month));
    set v_ano_ant = year(date_sub(curdate(), interval 1 month));

    drop temporary table if exists temp_inadimplentes;
    
    create temporary table temp_inadimplentes as
    select 
        c.id_cliente,
        cl.nome,
        cl.endereco,
        cl.cep,
        m.id_mensalidade,
        m.valor_parcela,
        m.data_vencimento
    from mensalidade m
    join contrato c on m.id_contrato = c.id_contrato
    join cliente cl on c.id_cliente = cl.id_cliente
    where m.status_pagamento = 'pendente'
      and m.data_vencimento < curdate()
      and month(m.data_vencimento) = v_mes_ant
      and year(m.data_vencimento) = v_ano_ant;
end//

drop procedure if exists sp_arquivar_contratos_quitados//
create procedure sp_arquivar_contratos_quitados()
begin
    insert into contratos_finalizados (id_contrato, id_cliente, tipo_contrato, qtd_vagas, data_inicio, data_fim, forma_pagamento)
    select id_contrato, id_cliente, tipo_contrato, qtd_vagas, data_inicio, data_fim, forma_pagamento
    from contrato
    where status_contrato = 'quitado'
      and id_contrato not in (select id_contrato from contratos_finalizados);

    delete from contrato
    where status_contrato = 'quitado';
end//

drop trigger if exists trg_auditoria_preco//
create trigger trg_auditoria_preco
after update on preco_vaga
for each row
begin
    if old.valor <> new.valor then
        insert into historico_precos (id_preco, periodo, preco_antigo, preco_novo, usuario)
        values (old.id_preco, old.periodo, old.valor, new.valor, user());
    end if;
end//

delimiter ;