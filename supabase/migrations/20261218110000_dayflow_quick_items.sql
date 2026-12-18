-- Quick entry presets: one tap fills title + category when adding an activity.
create table if not exists public.df_quick_items (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title       text not null check (char_length(btrim(title)) between 1 and 60),
  category_id uuid,
  sort_order  double precision not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint df_quick_items_category_fk foreign key (category_id, user_id)
    references public.df_categories (id, user_id) on delete set null (category_id)
);
create index if not exists df_quick_items_user_idx on public.df_quick_items (user_id, sort_order);
create index if not exists df_quick_items_category_user_idx on public.df_quick_items (category_id, user_id);

create trigger df_quick_items_updated_at before update on public.df_quick_items
  for each row execute function public.df_set_updated_at();

alter table public.df_quick_items enable row level security;
create policy df_quick_items_own on public.df_quick_items for all to authenticated
  using (user_id = (select auth.uid()) and (select public.df_is_member()))
  with check (user_id = (select auth.uid()) and (select public.df_is_member()));

revoke all on public.df_quick_items from anon, public;
grant select, insert, update, delete on public.df_quick_items to authenticated;
revoke truncate, references, trigger on public.df_quick_items from authenticated;
