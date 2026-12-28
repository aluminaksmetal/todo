-- Uzunluk sınırı baştaki ve sondaki boşlukları da saysın
alter table public.todos
  drop constraint todos_text_check,
  add constraint todos_text_check check (char_length(text) <= 200 and btrim(text) <> '');
