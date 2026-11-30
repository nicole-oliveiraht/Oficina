create table if not exists clientes(id uuid primary key default gen_random_uuid(),nome text not null,telefone text,endereco text,cidade text,estado text,criado_em timestamptz default now());
create table if not exists itens(id uuid primary key default gen_random_uuid(),tipo text not null default 'peca' check(tipo in('peca','mao_obra')),codigo text,nome text not null,preco numeric not null default 0);
create table if not exists ordens(id uuid primary key default gen_random_uuid(),num bigint generated always as identity,cliente_id uuid not null references clientes(id),data date not null default current_date,ref text,pecas jsonb not null default '[]',mao_obra jsonb not null default '[]',criado_em timestamptz default now());
create table if not exists config(id int primary key default 1 check(id=1),dados jsonb not null default '{}');
insert into config(id) values(1) on conflict do nothing;
insert into itens(tipo,nome,preco) values('mao_obra','Tirar e colocar bomba',150),('mao_obra','Regulagem da bomba',600);
do $$ declare t text; begin foreach t in array array['clientes','itens','ordens','config'] loop
 execute format('alter table %I enable row level security',t);
 execute format('create policy "autenticados" on %I for all to authenticated using (true) with check (true)',t);
 execute format('alter publication supabase_realtime add table %I',t);
end loop; end $$;
