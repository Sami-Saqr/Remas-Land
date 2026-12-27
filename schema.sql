-- ===== Preserve existing tables in legacy schema =====
create schema if not exists legacy;

alter table if exists public.product_recommendations set schema legacy;
alter table if exists public.product_reviews set schema legacy;
alter table if exists public.product_offers set schema legacy;
alter table if exists public.home_banners set schema legacy;
alter table if exists public.products set schema legacy;
alter table if exists public.categories set schema legacy;

-- ===== Catalog =====
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_ar text,
  image_url text,
  sort_order int not null default 0,
  is_active boolean not null default true
);

create table public.brands (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_ar text,
  logo_url text,
  is_active boolean not null default true
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id),
  brand_id uuid references public.brands(id),
  name_en text not null,
  name_ar text,
  description_en text,
  description_ar text,
  image_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Sizes and prices (250g, 1kg, ...). Every product needs at least one.
create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  label text not null,
  price numeric(10,2) not null check (price >= 0),
  old_price numeric(10,2) check (old_price >= 0),
  stock int not null default 0 check (stock >= 0),
  is_active boolean not null default true
);

create table public.collections (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_ar text,
  banner_url text,
  is_active boolean not null default true
);

create table public.collection_products (
  collection_id uuid references public.collections(id) on delete cascade,
  product_id uuid references public.products(id) on delete cascade,
  primary key (collection_id, product_id)
);

create table public.home_banners (
  id uuid primary key default gen_random_uuid(),
  title text,
  subtitle text,
  image_url text not null,
  product_id uuid references public.products(id) on delete set null,
  sort_order int not null default 0,
  is_active boolean not null default true
);

-- ===== User data =====
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  created_at timestamptz not null default now()
);

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  label text,
  city text not null,
  street text not null,
  building text,
  notes text,
  is_default boolean not null default false
);
create unique index one_default_address on public.addresses(user_id) where is_default;

create table public.favorites (
  user_id uuid default auth.uid() references auth.users(id) on delete cascade,
  product_id uuid references public.products(id) on delete cascade,
  primary key (user_id, product_id)
);

create table public.cart_items (
  user_id uuid default auth.uid() references auth.users(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete cascade,
  quantity int not null check (quantity > 0),
  primary key (user_id, variant_id)
);

-- ===== Orders and wallet (read-only from the app) =====
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id),
  status text not null default 'pending'
    check (status in ('pending','confirmed','delivering','delivered','cancelled')),
  delivery_address jsonb not null,
  total numeric(10,2) not null check (total >= 0),
  created_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  variant_id uuid references public.product_variants(id) on delete set null,
  product_name text not null,
  variant_label text not null,
  unit_price numeric(10,2) not null,
  quantity int not null check (quantity > 0)
);

create table public.wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance numeric(10,2) not null default 0 check (balance >= 0)
);

create table public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.wallets(user_id) on delete cascade,
  order_id uuid references public.orders(id),
  amount numeric(10,2) not null,
  created_at timestamptz not null default now()
);

-- Create profile and wallet on sign up
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data->>'full_name');
  insert into public.wallets (user_id) values (new.id);
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Users that already exist
insert into public.profiles (id) select id from auth.users on conflict do nothing;
insert into public.wallets (user_id) select id from auth.users on conflict do nothing;

-- ===== Indexes =====
create index on public.products(category_id);
create index on public.products(brand_id);
create index on public.product_variants(product_id);
create index on public.collection_products(product_id);
create index on public.home_banners(product_id);
create index on public.addresses(user_id);
create index on public.favorites(product_id);
create index on public.cart_items(variant_id);
create index on public.orders(user_id);
create index on public.order_items(order_id);
create index on public.order_items(variant_id);
create index on public.wallet_transactions(user_id);
create index on public.wallet_transactions(order_id);

-- ===== Security =====
do $$
declare t text;
begin
  foreach t in array array['categories','brands','products','product_variants',
    'collections','collection_products','home_banners','profiles','addresses',
    'favorites','cart_items','orders','order_items','wallets','wallet_transactions']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
  end loop;
end $$;

-- Catalog: everyone can read
grant select on public.categories, public.brands, public.products,
  public.product_variants, public.collections, public.collection_products,
  public.home_banners
  to anon, authenticated;

create policy read_active on public.categories for select to anon, authenticated using (is_active);
create policy read_active on public.brands for select to anon, authenticated using (is_active);
create policy read_active on public.products for select to anon, authenticated using (is_active);
create policy read_active on public.product_variants for select to anon, authenticated using (is_active);
create policy read_active on public.collections for select to anon, authenticated using (is_active);
create policy read_all on public.collection_products for select to anon, authenticated using (true);
create policy read_active on public.home_banners for select to anon, authenticated using (is_active);

-- Each user sees only their own data
grant select, update (full_name, phone) on public.profiles to authenticated;
create policy own_read on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy own_update on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

grant select, insert, update, delete on public.addresses, public.favorites,
  public.cart_items to authenticated;
create policy own_rows on public.addresses for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_rows on public.favorites for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy own_rows on public.cart_items for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select on public.orders, public.order_items, public.wallets,
  public.wallet_transactions to authenticated;
create policy own_read on public.orders for select to authenticated
  using (user_id = (select auth.uid()));
create policy own_read on public.order_items for select to authenticated
  using (exists (select 1 from public.orders o
                 where o.id = order_id and o.user_id = (select auth.uid())));
create policy own_read on public.wallets for select to authenticated
  using (user_id = (select auth.uid()));
create policy own_read on public.wallet_transactions for select to authenticated
  using (user_id = (select auth.uid()));
