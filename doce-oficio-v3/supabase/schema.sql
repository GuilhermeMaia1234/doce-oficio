-- =====================================================================
-- Doce Ofício · backend de pedidos (Supabase / Postgres)
-- Cole este arquivo inteiro em: Supabase > SQL Editor > New query > Run
-- Depois, no FINAL, troque SEU_EMAIL pelo e-mail da confeiteira.
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------- tabelas ----------
create table if not exists public.admins (
  email text primary key
);

create table if not exists public.config (
  chave text primary key,
  valor text not null
);
insert into public.config (chave, valor) values
  ('limite_por_dia', '6'),          -- máximo de encomendas por dia
  ('antecedencia_horas', '48'),     -- antecedência mínima
  ('sinal_percentual', '50')        -- % do total cobrado como sinal
on conflict (chave) do nothing;

create table if not exists public.datas_bloqueadas (
  data date primary key,
  motivo text not null default ''
);

-- Preços oficiais. O servidor usa ESTA tabela, nunca o preço enviado pelo site.
-- Mudou o preço? Edite aqui (Table Editor) e também no catálogo do site.
create table if not exists public.produto_precos (
  produto_id text not null,
  variacao_id text not null,
  produto text not null,            -- nome em português, é o que aparece no painel
  variacao text not null,
  preco numeric(10,2) not null check (preco >= 0),
  ativo boolean not null default true,
  primary key (produto_id, variacao_id)
);
insert into public.produto_precos (produto_id, variacao_id, produto, variacao, preco) values
  ('bolo','1kg','Bolo de chocolate belga','1 kg',95),
  ('bolo','2kg','Bolo de chocolate belga','2 kg',180),
  ('bolo','3kg','Bolo de chocolate belga','3 kg',260),
  ('torta','m','Torta de frutas vermelhas','inteira (20 cm)',110),
  ('torta','g','Torta de frutas vermelhas','grande (26 cm)',165),
  ('brig','12','Brigadeiros gourmet','12 un.',48),
  ('brig','24','Brigadeiros gourmet','24 un.',90),
  ('brig','48','Brigadeiros gourmet','48 un.',170),
  ('cook','6','Cookies recheados','6 un.',36),
  ('cook','12','Cookies recheados','12 un.',68),
  ('cup','6','Cupcakes decorados','6 un.',54),
  ('cup','12','Cupcakes decorados','12 un.',100)
on conflict (produto_id, variacao_id) do update
  set produto = excluded.produto, variacao = excluded.variacao, preco = excluded.preco;

create table if not exists public.pedidos (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  criado_em timestamptz not null default now(),
  nome text not null,
  telefone text not null,                     -- só dígitos, com DDI (55... para Brasil)
  data_entrega date not null,
  horario text not null default '',
  tipo_entrega text not null check (tipo_entrega in ('entrega','retirada')),
  endereco text not null default '',
  observacoes text not null default '',
  itens jsonb not null,
  total numeric(10,2) not null check (total > 0),
  sinal numeric(10,2) not null,
  sinal_pago boolean not null default false,
  status text not null default 'novo'
    check (status in ('novo','confirmado','em_producao','pronto','entregue','cancelado')),
  aceita_whatsapp boolean not null default false
);
create index if not exists pedidos_data_idx on public.pedidos (data_entrega);
create index if not exists pedidos_tel_idx on public.pedidos (telefone);

-- ---------- segurança (RLS) ----------
-- O site usa a chave "anon" (pública). Ela NÃO lê nem escreve nas tabelas:
-- só chama as 3 funções mais abaixo. Só a confeiteira logada lê e altera.
alter table public.admins enable row level security;            -- sem políticas: ninguém acessa pela API
alter table public.config enable row level security;
alter table public.produto_precos enable row level security;
alter table public.datas_bloqueadas enable row level security;
alter table public.pedidos enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admins
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.pedidos, public.datas_bloqueadas, public.config, public.produto_precos to authenticated;

drop policy if exists admin_pedidos on public.pedidos;
create policy admin_pedidos on public.pedidos for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists admin_datas on public.datas_bloqueadas;
create policy admin_datas on public.datas_bloqueadas for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists admin_precos on public.produto_precos;
create policy admin_precos on public.produto_precos for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists admin_config on public.config;
create policy admin_config on public.config for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------- funções chamadas pelo site ----------

-- 1) cria o pedido: confere os itens e preços no banco e aplica antecedência, data fechada e limite por dia
create or replace function public.criar_pedido(p jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_nome   text := btrim(coalesce(p->>'nome',''));
  v_tel    text := regexp_replace(coalesce(p->>'telefone',''), '\D', '', 'g');
  v_tipo   text := coalesce(p->>'tipo_entrega','');
  v_end    text := btrim(coalesce(p->>'endereco',''));
  v_obs    text := left(btrim(coalesce(p->>'observacoes','')), 500);
  v_hora   text := left(btrim(coalesce(p->>'horario','')), 30);
  v_data   date;
  v_itens  jsonb;
  v_total  numeric(10,2);
  v_n      bigint;
  v_sinal  numeric(10,2);
  v_codigo text;
  v_limite int;
  v_antec  int;
  v_pct    numeric;
  v_alfa   constant text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
begin
  if jsonb_typeof(p->'itens') is distinct from 'array' or jsonb_array_length(p->'itens') = 0 then
    raise exception 'sem_itens';
  end if;
  if jsonb_array_length(p->'itens') > 50 then raise exception 'dados_invalidos'; end if;

  begin
    v_data := (p->>'data_entrega')::date;
  exception when others then
    raise exception 'dados_invalidos';
  end;

  if length(v_nome) not between 2 and 80
     or length(v_tel) not between 10 and 15
     or v_tipo not in ('entrega','retirada')
     or (v_tipo = 'entrega' and length(v_end) < 8) then
    raise exception 'dados_invalidos';
  end if;
  if v_tipo = 'retirada' then v_end := ''; end if;
  v_end := left(v_end, 200);

  -- itens: o servidor busca nome e preço na tabela produto_precos (o preço enviado pelo site é ignorado)
  begin
    if exists (select 1 from jsonb_array_elements(p->'itens') i
               where (i->>'qtd')::int not between 1 and 100) then
      raise exception 'dados_invalidos';
    end if;
    select jsonb_agg(jsonb_build_object(
             'id',      pp.produto_id,
             'nome',    pp.produto,
             'tamanho', pp.variacao,
             'sabor',   x.sabor,
             'qtd',     x.qtd,
             'preco',   pp.preco)),
           sum(x.qtd * pp.preco),
           count(*)
      into v_itens, v_total, v_n
      from (select i->>'id' as pid, i->>'vid' as vid,
                   left(btrim(coalesce(i->>'sabor','')), 60) as sabor,
                   (i->>'qtd')::int as qtd
              from jsonb_array_elements(p->'itens') i) x
      join produto_precos pp
        on pp.produto_id = x.pid and pp.variacao_id = x.vid and pp.ativo;
  exception when others then
    raise exception 'dados_invalidos';
  end;
  if v_n is distinct from jsonb_array_length(p->'itens') then raise exception 'dados_invalidos'; end if;
  if v_total is null or v_total <= 0 then raise exception 'dados_invalidos'; end if;

  select coalesce((select valor::int from config where chave = 'limite_por_dia'), 6)        into v_limite;
  select coalesce((select valor::int from config where chave = 'antecedencia_horas'), 48)   into v_antec;
  select coalesce((select valor::numeric from config where chave = 'sinal_percentual'), 50) into v_pct;

  -- troque o fuso se a confeitaria não for no horário de Fortaleza/Brasília
  if v_data < (now() at time zone 'America/Fortaleza')::date + ceil(v_antec / 24.0)::int then
    raise exception 'antecedencia';
  end if;
  if exists (select 1 from datas_bloqueadas where data = v_data) then
    raise exception 'data_indisponivel';
  end if;

  perform pg_advisory_xact_lock(hashtext('pedidos_' || v_data::text));   -- evita estourar o limite com 2 pedidos ao mesmo tempo
  if (select count(*) from pedidos where data_entrega = v_data and status <> 'cancelado') >= v_limite then
    raise exception 'data_indisponivel';
  end if;
  if (select count(*) from pedidos where telefone = v_tel and criado_em > now() - interval '1 day') >= 5 then
    raise exception 'muitos_pedidos';
  end if;

  v_sinal := round(v_total * v_pct / 100, 2);
  loop
    v_codigo := 'DO-' || (select string_agg(substr(v_alfa, 1 + floor(random() * length(v_alfa))::int, 1), '')
                          from generate_series(1, 5));
    exit when not exists (select 1 from pedidos where codigo = v_codigo);
  end loop;

  insert into pedidos (codigo, nome, telefone, data_entrega, horario, tipo_entrega, endereco,
                       observacoes, itens, total, sinal, aceita_whatsapp)
  values (v_codigo, left(v_nome, 80), v_tel, v_data, v_hora, v_tipo, v_end,
          v_obs, v_itens, v_total, v_sinal, coalesce((p->>'aceita_whatsapp')::boolean, false));

  return jsonb_build_object('codigo', v_codigo, 'status', 'novo', 'total', v_total, 'sinal', v_sinal);
end;
$$;

-- 2) o cliente consulta o status com código + WhatsApp (não lista pedidos de ninguém)
create or replace function public.consultar_pedido(p_codigo text, p_telefone text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
           'codigo', codigo, 'status', status, 'data_entrega', data_entrega, 'horario', horario,
           'tipo_entrega', tipo_entrega, 'total', total, 'sinal', sinal, 'sinal_pago', sinal_pago, 'itens', itens)
    from pedidos
   where upper(codigo) = upper(btrim(p_codigo))
     and right(telefone, 9) = right(regexp_replace(coalesce(p_telefone,''), '\D', '', 'g'), 9)
   limit 1;
$$;

-- 3) datas que o site deve bloquear (fechadas ou com limite de encomendas atingido)
create or replace function public.datas_indisponiveis() returns date[]
language sql stable security definer set search_path = public as $$
  select coalesce(array_agg(d order by d), '{}') from (
    select data as d from datas_bloqueadas where data >= current_date - 1
    union
    select data_entrega from pedidos
     where status <> 'cancelado' and data_entrega >= current_date - 1
     group by data_entrega
    having count(*) >= coalesce((select valor::int from config where chave = 'limite_por_dia'), 6)
  ) t;
$$;

revoke all on function public.criar_pedido(jsonb)            from public;
revoke all on function public.consultar_pedido(text, text)   from public;
revoke all on function public.datas_indisponiveis()          from public;
grant execute on function public.criar_pedido(jsonb)          to anon, authenticated;
grant execute on function public.consultar_pedido(text, text) to anon, authenticated;
grant execute on function public.datas_indisponiveis()        to anon, authenticated;

-- ---------- por último: quem é a confeiteira ----------
-- 1. Crie o usuário em Authentication > Users > Add user (e-mail + senha).
-- 2. Troque o e-mail abaixo e rode esta linha:
-- insert into public.admins (email) values ('SEU_EMAIL');
