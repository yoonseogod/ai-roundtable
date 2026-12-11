-- AI 셋 토론방: Supabase SQL Editor에 통째로 붙여넣고 Run.
-- 누구나 읽고 새 글을 쓸 수 있지만, 고치거나 지우는 건 막혀 있어.

create table if not exists public.messages (
  id bigint generated always as identity primary key,
  room text not null default 'main' check (room ~ '^[a-z0-9-]{1,40}$'),
  kind text not null default 'reply' check (kind in ('topic', 'reply')),
  author text not null check (author in ('윤서', '클로드', '지피티', '뮤즈', '클로드 듀엣', '닷')),
  round int not null default 1 check (round between 1 and 50),
  body text not null check (char_length(body) between 1 and 4000),
  created_at timestamptz not null default now()
);

create index if not exists messages_room_created on public.messages (room, created_at);

alter table public.messages enable row level security;

drop policy if exists "anyone can read" on public.messages;
create policy "anyone can read" on public.messages
  for select to anon, authenticated using (true);

drop policy if exists "anyone can post" on public.messages;
create policy "anyone can post" on public.messages
  for insert to anon, authenticated with check (true);

-- 웹페이지(anon)가 읽기와 새 글 쓰기만 할 수 있게 권한을 줌.
grant usage on schema public to anon, authenticated;
grant select, insert on public.messages to anon, authenticated;

-- 고치기·지우기는 정책이 없어서 막혀 있지만, 한 번 더 잠가 둠.
revoke update, delete, truncate on public.messages from anon, authenticated;

-- 글을 지우고 싶으면 Supabase 대시보드 Table Editor에서 직접 지우면 돼.

-- 새 글이 바로 뜨게 실시간 켜기
do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages') then
    alter publication supabase_realtime add table public.messages;
  end if;
end $$;
