-- =============================================================================
-- Supabase Schema for Math Quiz (Flutter + Hive + Supabase)
-- Jalankan SQL ini di Supabase Dashboard -> SQL Editor
-- =============================================================================

-- 1. Tabel Leaderboard / High Score
create table if not exists public.leaderboard_scores (
    id uuid primary key default gen_random_uuid(),
    player_name text not null default 'Player',
    level integer not null check (level between 1 and 3),
    score integer not null check (score >= 0),
    correct_count integer not null default 0,
    total_questions integer not null default 15,
    duration_seconds integer not null default 0,
    device_id text,
    created_at timestamptz not null default now()
);

create index if not exists idx_leaderboard_level_score
    on public.leaderboard_scores (level, score desc, created_at asc);

create index if not exists idx_leaderboard_score
    on public.leaderboard_scores (score desc, created_at asc);

-- Aktifkan RLS (Row Level Security)
alter table public.leaderboard_scores enable row level security;

-- Policy publik untuk membaca & mengirim skor kuis
drop policy if exists "Allow public read leaderboard" on public.leaderboard_scores;
create policy "Allow public read leaderboard"
    on public.leaderboard_scores
    for select
    using (true);

drop policy if exists "Allow public insert leaderboard" on public.leaderboard_scores;
create policy "Allow public insert leaderboard"
    on public.leaderboard_scores
    for insert
    with check (char_length(trim(player_name)) > 0 and score >= 0);

-- 2. (Opsional) Tabel Bank Soal Dinamis
create table if not exists public.quiz_questions (
    id serial primary key,
    level integer not null check (level between 1 and 3),
    question_text text not null,
    options jsonb not null,
    correct_answer text not null,
    sort_order integer not null default 0,
    created_at timestamptz not null default now()
);

create unique index if not exists idx_quiz_questions_level
    on public.quiz_questions (level, sort_order);

alter table public.quiz_questions enable row level security;

drop policy if exists "Allow public read questions" on public.quiz_questions;
create policy "Allow public read questions"
    on public.quiz_questions
    for select
    using (true);

-- Seed 45 soal bawaan (15 Easy, 15 Medium, 15 Hard)
insert into public.quiz_questions (level, question_text, options, correct_answer, sort_order) values
-- Level 1 (Easy)
(1, '5 + 3 = ?', '["7", "8", "9", "10"]', '8', 1),
(1, '10 + 5 = ?', '["10", "15", "20", "25"]', '15', 2),
(1, '12 - 4 = ?', '["6", "8", "10", "16"]', '8', 3),
(1, '7 + 6 = ?', '["11", "12", "13", "14"]', '13', 4),
(1, '15 - 7 = ?', '["7", "8", "9", "10"]', '8', 5),
(1, '9 + 9 = ?', '["16", "17", "18", "19"]', '18', 6),
(1, '20 - 8 = ?', '["11", "12", "13", "14"]', '12', 7),
(1, '14 + 6 = ?', '["18", "19", "20", "22"]', '20', 8),
(1, '18 - 9 = ?', '["9", "10", "11", "12"]', '9', 9),
(1, '11 + 7 = ?', '["16", "17", "18", "19"]', '18', 10),
(1, '13 - 5 = ?', '["7", "8", "9", "10"]', '8', 11),
(1, '16 + 4 = ?', '["18", "19", "20", "22"]', '20', 12),
(1, '25 - 10 = ?', '["5", "10", "15", "20"]', '15', 13),
(1, '8 + 7 = ?', '["13", "14", "15", "16"]', '15', 14),
(1, '30 - 12 = ?', '["16", "18", "20", "22"]', '18', 15),
-- Level 2 (Medium)
(2, '4 × 3 = ?', '["10", "12", "14", "16"]', '12', 1),
(2, '15 ÷ 3 = ?', '["3", "4", "5", "6"]', '5', 2),
(2, '6 × 5 = ?', '["25", "30", "35", "40"]', '30', 3),
(2, '24 ÷ 4 = ?', '["4", "5", "6", "8"]', '6', 4),
(2, '7 × 4 = ?', '["24", "26", "28", "30"]', '28', 5),
(2, '36 ÷ 6 = ?', '["4", "5", "6", "7"]', '6', 6),
(2, '8 × 3 = ?', '["21", "24", "27", "30"]', '24', 7),
(2, '40 ÷ 5 = ?', '["6", "7", "8", "9"]', '8', 8),
(2, '9 × 4 = ?', '["32", "34", "36", "38"]', '36', 9),
(2, '48 ÷ 8 = ?', '["5", "6", "7", "8"]', '6', 10),
(2, '7 × 7 = ?', '["42", "47", "49", "56"]', '49', 11),
(2, '63 ÷ 9 = ?', '["7", "8", "9", "10"]', '7', 12),
(2, '8 × 6 = ?', '["42", "46", "48", "54"]', '48', 13),
(2, '56 ÷ 7 = ?', '["6", "7", "8", "9"]', '8', 14),
(2, '9 × 6 = ?', '["45", "54", "63", "72"]', '54', 15),
-- Level 3 (Hard)
(3, '12 × 4 = ?', '["44", "46", "48", "52"]', '48', 1),
(3, '75 ÷ 5 = ?', '["12", "15", "18", "20"]', '15', 2),
(3, '15 × 6 = ?', '["75", "80", "90", "100"]', '90', 3),
(3, '96 ÷ 8 = ?', '["11", "12", "13", "14"]', '12', 4),
(3, '14 × 5 = ?', '["60", "65", "70", "75"]', '70', 5),
(3, '108 ÷ 9 = ?', '["11", "12", "13", "14"]', '12', 6),
(3, '18 × 3 = ?', '["48", "52", "54", "56"]', '54', 7),
(3, '120 ÷ 6 = ?', '["15", "20", "25", "30"]', '20', 8),
(3, '25 × 4 = ?', '["75", "100", "125", "150"]', '100', 9),
(3, '144 ÷ 12 = ?', '["10", "11", "12", "14"]', '12', 10),
(3, '16 × 5 = ?', '["70", "75", "80", "85"]', '80', 11),
(3, '135 ÷ 9 = ?', '["13", "15", "17", "19"]', '15', 12),
(3, '22 × 3 = ?', '["62", "64", "66", "68"]', '66', 13),
(3, '150 ÷ 25 = ?', '["4", "5", "6", "7"]', '6', 14),
(3, '30 × 4 = ?', '["100", "110", "120", "130"]', '120', 15)
on conflict (level, sort_order) do nothing;
