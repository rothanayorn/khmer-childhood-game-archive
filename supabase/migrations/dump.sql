-- Archive dump made 2026-12-03 08:32 UTC
-- Your schemas, tables, functions, policies, triggers, grants and rows, plus storage bucket settings and policies.
-- No user accounts, no keys, no photo files. Email columns are replaced with placeholders.
begin;
set local check_function_bodies = off;
set local search_path = public, extensions;

create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;

CREATE OR REPLACE FUNCTION public.is_reviewer()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from public.reviewers where user_id = (select auth.uid()));
$function$
;

CREATE OR REPLACE FUNCTION public.review_entry(entry_id uuid, decision text, note text DEFAULT NULL::text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_reviewer() then
    return false;
  end if;
  if decision not in ('published', 'returned') then
    return false;
  end if;
  update public.entries
    set status = decision,
        review_note = case when decision = 'returned' then note else null end
    where id = entry_id and status = 'pending';
  return found;
end;
$function$
;

create table public.entries (
  id uuid default gen_random_uuid() not null,
  title text not null,
  players text not null,
  materials text,
  contributor_name text not null,
  photo_url text not null,
  created_at timestamp with time zone default now() not null,
  owner uuid not null,
  slug text,
  name_khmer text,
  tagline text,
  description text,
  place text,
  steps text[],
  tagline_km text,
  description_km text,
  players_km text,
  materials_km text,
  steps_km text[],
  contributor_name_km text,
  place_km text,
  status text default 'pending'::text not null,
  review_note text,
  delete_requested boolean default false not null,
  status_before_delete text,
  constraint entries_pkey PRIMARY KEY (id)
);

create table public.reviewers (
  user_id uuid not null,
  constraint reviewers_pkey PRIMARY KEY (user_id)
);

create table public.review_comments (
  id uuid default gen_random_uuid() not null,
  entry_id uuid not null,
  author_id uuid default auth.uid() not null,
  comment text not null,
  created_at timestamp with time zone default now() not null,
  constraint review_comments_pkey PRIMARY KEY (id)
);

CREATE UNIQUE INDEX entries_slug_key ON public.entries USING btree (slug);
CREATE INDEX review_comments_entry_idx ON public.review_comments USING btree (entry_id);

insert into public.entries (id, title, players, materials, contributor_name, photo_url, created_at, owner, slug, name_khmer, tagline, description, place, steps, tagline_km, description_km, players_km, materials_km, steps_km, contributor_name_km, place_km, status, review_note, delete_requested, status_before_delete) overriding system value select id, title, players, materials, contributor_name, photo_url, created_at, owner, slug, name_khmer, tagline, description, place, steps, tagline_km, description_km, players_km, materials_km, steps_km, contributor_name_km, place_km, status, review_note, delete_requested, status_before_delete from json_populate_recordset(null::public.entries, E'[{"id":"c4871dbc-6245-404c-b23a-7286f6c3f8c3","title":"Bai Khom Game","players":"អ្នកលេង ២ នាក់","materials":"រន្ធ ១០ ដែលជីកលើដី ឬចានតូចៗ ឬក្តារបាយខុំ (រន្ធ ៥ ក្នុងមួយជួរ ២ ជួរ រាងពងក្រពើ) និងគ្រាប់ ៤២ គ្រាប់ ដូចជាគ្រាប់អំពិល គ្រាប់ពង្រ សំបកខ្ទង់ ឬគ្រួសតូចៗ។","contributor_name":"នីតា","photo_url":"https://hdyulqaxqxxuofohzrqf.supabase.co/storage/v1/object/public/entry-images/entries/d7c54b16-b181-4258-8242-266bdf1852c7.jpg","created_at":"2026-11-22T14:22:45.070837+00:00","owner":"da541453-279c-43c1-97c1-2618c4f16170","slug":"bai-khom-game","name_khmer":"ល្បែងបាយខុំ","tagline":"ល្បែងប្រជាប្រិយដែលអ្នកលេងពីរនាក់ជំនួសគ្នាចាប់គ្រាប់ពីរន្ធមួយ ដាក់ម្តងមួយគ្រាប់ៗចុះក្នុងរន្ធបន្តបន្ទាប់ ហើយព្យាយាម \\"ស៊ី\\" គ្រាប់ឱ្យបានច្រើនជាងគូប្រកួត។","description":"អ្នកលេងម្នាក់ៗមាន \\"មួយស្រុក\\" ៥ រន្ធ។ រន្ធធម្មតា ៤ នៅខាងមុខ និងមួយរន្ធធំហៅថា \\"ក្បាលជីមឿង\\" នៅចន្លោះជួរទាំងពីរខាងស្តាំ។ ល្បែងនេះពេញនិយមក្នុងចំណោមអ្នកស្រុកស្រែ នៅពេលទំនេរ ហើយជួយអភិវឌ្ឍជំនាញគណិតវិទ្យា និងការវិភាគ។","place":"ព្រៃវែង","steps":["រៀបគ្រាប់៖ ដាក់គ្រាប់ ៥ ក្នុងរន្ធក្បាលជីមឿង និង ៤ ក្នុងរន្ធធម្មតានីមួយៗ សរុប ៤២ គ្រាប់។","ជ្រើសអ្នកចាប់ផ្តើម៖ លេងអុំ-ទី-ធី (ក្រដាស់ កន្ត្រៃ ដុំថ្ម) អ្នកឈ្នះចាប់ផ្តើមមុន។","ចាប់គ្រាប់៖ ចាប់គ្រាប់ទាំងអស់ពីរន្ធណាមួយក្នុងស្រុករបស់ខ្លួន ហើយដាក់ម្តងមួយគ្រាប់ៗចុះក្នុងរន្ធបន្តបន្ទាប់ (ទិសណាក៏បាន)។","នៅពេលអស់គ្រាប់ មានលទ្ធផលបីយ៉ាង៖","បើរន្ធបន្ទាប់មានគ្រាប់ ត្រូវយកគ្រាប់ទាំងនោះបន្តដាក់ទៅទៀត រហូតដល់ \\"ស៊ី\\" ឬ \\"ឃ្វាង\\"។","បើរន្ធបន្ទាប់ទទេ តែរន្ធបន្ទាប់ទៀតមានគ្រាប់ ត្រូវយកគ្រាប់ក្នុងរន្ធនោះ ហៅថា \\"ស៊ី\\" រួចដល់វេនគូប្រកួត។","បើរន្ធទទេពីរជាប់គ្នា ហៅថា \\"ឃ្វាង\\" ត្រូវឈប់ ហើយដល់វេនគូប្រកួត។","ឃួងស៊ី៖ បើស៊ីរួចហើយ រន្ធបន្ទាប់ទទេ តែរន្ធបន្ទាប់ទៀតមានគ្រាប់ អាចស៊ីបន្តបានច្រើនដងតាមចិត្ត។ តាមប្រពៃណី ត្រូវយកដៃដាក់ក្នុងរន្ធទទេ ហើយនិយាយថា \\"ឃួង\\" មុននឹងយកគ្រាប់ ហើយនិយាយថា \\"ស៊ី\\"។","បើអស់គ្រាប់ក្នុងស្រុក៖ អាចធ្វើចលនាបានលុះត្រាតែមានគ្រាប់ក្នុងស្រុកខ្លួន។ បើគ្មាន គូប្រកួតលេងបន្តរហូតដល់អ្នកនោះមានគ្រាប់វិញ។","បញ្ចប់ល្បែង៖ នៅសល់គ្រាប់ ៤ ឬតិចជាងនេះ អ្នកលេងអាចព្រមព្រៀងបែងចែកគ្នា ឬបន្តស៊ីរហូតអស់។"],"tagline_km":null,"description_km":null,"players_km":null,"materials_km":null,"steps_km":null,"contributor_name_km":null,"place_km":null,"status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"d32dcfa3-1408-41d9-a46d-e929e174ceca","title":"Chab Kon Klaeng","players":"8–20 players plus one hawk","materials":"None — just open space to run","contributor_name":"Rithy Sok","photo_url":"/images/chab-kon-kaeb.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"chab-kon-klaeng","name_khmer":"ចាប់កូនខ្លែង","tagline":"A winding chain game where a ''mother hen'' shields her chicks from a hawk.","description":"Players form a chain behind a lead ''mother'' player, hands on the shoulders or waist of the person in front, while a ''hawk'' tries to tag the last person in line. The whole line snakes and turns to protect its tail.","place":"Prey Veng","steps":["Choose one player to be the hawk and one to be the mother; everyone else lines up behind the mother, holding the waist of the person in front.","The hawk stands facing the mother, who spreads her arms to block the hawk''s path.","On a signal, the hawk tries to dart around the mother to tag the last player in the chain.","The chain swings and turns together, following the mother''s lead to keep the last player out of reach.","If the hawk tags the last player, that player is out (or becomes the new hawk, depending on local rules).","Play continues until only a few chicks remain, or everyone collapses laughing."],"tagline_km":"ល្បែងប្រជាប្រិយដែលអ្នកលេងតម្រង់ជួរតាមក្រោយមេមាន់ ដើម្បីការពារកូនមាន់ពីសត្វស្ទាំងដែលព្យាយាមចាប់អ្នកលេងនៅចុងជួរ។","description_km":"អ្នកលេងតម្រង់ជាជួរតាមក្រោយអ្នកលេងម្នាក់ដែលដើរតួជាមេមាន់ ខណៈដែលអ្នកលេងម្នាក់ទៀតដើរតួជាសត្វស្ទាំង ហើយព្យាយាមចាប់អ្នកលេងនៅចុងក្រោយនៃជួរ។ អ្នកលេងទាំងអស់ត្រូវរេរា និងបត់បែនតាមចលនារបស់មេមាន់ ដើម្បីការពារអ្នកលេងនៅចុងជួរ។","players_km":"អ្នកលេងពី ៨ ទៅ ២០ នាក់ បូករួមទាំងសត្វស្ទាំងម្នាក់ទៀត។","materials_km":"មិនត្រូវការសម្ភារៈទេ គ្រាន់តែមានទីធ្លាទំនេរសម្រាប់រត់លេង។","steps_km":["ជ្រើសរើសអ្នកលេងម្នាក់ធ្វើជាសត្វស្ទាំង និងម្នាក់ទៀតធ្វើជាមេមាន់។ អ្នកលេងដែលនៅសល់ឈរតម្រង់ជួរនៅពីក្រោយមេមាន់ ដោយចាប់ចង្កេះអ្នកដែលឈរនៅខាងមុខខ្លួន។","សត្វស្ទាំងឈរប្រឈមមុខនឹងមេមាន់ ដែលលាតដៃទាំងសងខាងដើម្បីរារាំងផ្លូវសត្វស្ទាំង។","នៅពេលទទួលសញ្ញាចាប់ផ្តើម សត្វស្ទាំងព្យាយាមរត់គេចជុំវិញមេមាន់ ដើម្បីចាប់អ្នកលេងដែលឈរនៅចុងក្រោយនៃជួរ។","អ្នកលេងទាំងអស់ក្នុងជួរត្រូវរេរា និងបត់បែនទៅតាមចលនារបស់មេមាន់ ដើម្បីការពារអ្នកលេងនៅចុងជួរមិនឱ្យសត្វស្ទាំងចាប់បាន។","ប្រសិនបើសត្វស្ទាំងចាប់អ្នកលេងនៅចុងជួរបាន អ្នកលេងនោះត្រូវចេញពីការលេង ឬក្លាយជាសត្វស្ទាំងថ្មី អាស្រ័យលើក្បួនលេងតាមតំបន់នីមួយៗ។","ល្បែងបន្តរហូតដល់នៅសល់កូនមាន់តែប៉ុន្មាននាក់ ឬរហូតដល់អ្នកលេងទាំងអស់សើចសប្បាយ និងអស់កម្លាំង។"],"contributor_name_km":"រិទ្ធី សុខ","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"5ad96140-9392-4e31-843b-6a27c9f6c45d","title":"Chol Chhoung","players":"8–20 players, in two teams","materials":"A krama (scarf) rolled and knotted into a ball","contributor_name":"Sophea Ly","photo_url":"/images/chol-chhoung.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"chol-chhoung","name_khmer":"ចោលឈូង","tagline":"A rolled-cloth throwing game played in a circle at Khmer New Year.","description":"Players split into two lines facing each other and take turns throwing a tightly rolled cloth ball, the chhoung, across the circle while singing call-and-response verses. Whoever is tagged has to dance for the group before the game continues.","place":"Prey Veng","steps":["Split everyone into two even lines standing a few metres apart, facing each other.","One team rolls the krama tightly and knots it into a ball — this is the chhoung.","A player from one line sings a short verse, then throws the chhoung toward the other line.","Players on the receiving line try to catch it or dodge it; whoever it lands on (or fails to catch it) is ''tagged''.","The tagged player is called to the middle to dance while the group sings and claps along.","Play continues, alternating throws, until everyone is tired or the sun goes down."],"tagline_km":"ល្បែងប្រជាប្រិយខ្មែរដែលលេងដោយបោះឈូងធ្វើពីក្រម៉ាទៅវិញទៅមកជារង្វង់ ក្នុងឱកាសបុណ្យចូលឆ្នាំថ្មីប្រពៃណីខ្មែរ។","description_km":"អ្នកលេងត្រូវបែងចែកជាពីរជួរ ដោយឈរប្រឈមមុខគ្នា។ ក្រុមទាំងពីរប្តូរវេនគ្នាបោះឈូងដែលធ្វើពីក្រម៉ារមូរយ៉ាងតឹងពីក្រុមមួយទៅក្រុមមួយទៀត ព្រមទាំងច្រៀងឆ្លើយឆ្លងគ្នាតាមចង្វាក់បទចម្រៀងប្រពៃណី។ អ្នកដែលត្រូវឈូងប៉ះ ឬចាប់ឈូងមិនបាន ត្រូវចេញមករាំនៅកណ្តាលរង្វង់ ខណៈដែលអ្នកដទៃច្រៀង និងទះដៃអបអរ។ បន្ទាប់មក ល្បែងនឹងបន្តលេងទៀត។","players_km":"អ្នកលេងពី ៨ ទៅ ២០ នាក់ ចែកជា ២ ក្រុម។ ","materials_km":"ក្រម៉ាមួយដែលរមូរឱ្យតឹង រួចចងជាដុំមូលសម្រាប់ប្រើជាឈូង។","steps_km":["បែងចែកអ្នកលេងជាពីរក្រុមដែលមានចំនួនស្មើគ្នា។ ក្រុមនីមួយៗឈរជាជួរប្រឈមមុខគ្នា ដោយមានចម្ងាយពីគ្នាប៉ុន្មានម៉ែត្រ។","យកក្រម៉ាមករមូរឱ្យតឹង រួចចងវាឱ្យមានរាងមូល។ ដុំនេះហៅថា «ឈូង»។","អ្នកលេងម្នាក់ក្នុងជួរទីមួយច្រៀងឃ្លាខ្លីមួយ រួចបោះឈូងទៅកាន់អ្នកលេងក្នុងជួរម្ខាងទៀត។","អ្នកលេងក្នុងក្រុមម្ខាងទៀតព្យាយាមចាប់ឈូង ឬគេចពីឈូង។ អ្នកដែលត្រូវឈូងប៉ះ ឬចាប់ឈូងមិនបាន ត្រូវចាត់ទុកថាត្រូវឈូង។","អ្នកដែលត្រូវឈូងត្រូវចេញមករាំនៅកណ្តាលរង្វង់ ខណៈដែលអ្នកលេងផ្សេងទៀតច្រៀង និងទះដៃតាមចង្វាក់។","ក្រុមទាំងពីរបន្តប្តូរវេនគ្នាច្រៀង និងបោះឈូង រហូតដល់អ្នកលេងអស់កម្លាំង ឬដល់ពេលល្ងាច។"],"contributor_name_km":"សុភា លី","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"c4df0a96-bd50-4751-90ed-8370ed4b65eb","title":"Bos Angkunh","players":"4–12 players, in two teams","materials":"A handful of dried angkunh seeds","contributor_name":"Bunthoeun Prak","photo_url":"/images/bos-angkunh.webp","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"bos-angkunh","name_khmer":"បោះអង្គញ់","tagline":"A precision throwing game played with the hard seeds of the angkunh tree.","description":"Two teams take turns setting up rows of angkunh seeds on the ground and trying to knock them down using a single seed held between the toes and flicked by hand — part marksmanship, part balance.","place":"Prey Veng","steps":["One team lines up several angkunh seeds standing upright in a row on flat ground — this is the target row.","The other team stands back at an agreed distance, each with a throwing seed.","A thrower balances their seed between two toes, then flicks it forward by hand to knock over target seeds.","Knocked-over seeds are collected as points for the throwing team.","Once every thrower has had a turn, the teams switch roles.","The game continues for an agreed number of rounds; the team with the most collected seeds wins."],"tagline_km":"ល្បែងប្រជាប្រិយខ្មែរដែលប្រើគ្រាប់អង្គញ់រឹងៗដើម្បីបោះសំដៅផ្តួលគ្រាប់អង្គញ់របស់ក្រុមម្ខាងទៀត។","description_km":"ក្រុមទាំងពីរប្តូរវេនគ្នារៀបចំគ្រាប់អង្គញ់ជាជួរនៅលើដី ហើយព្យាយាមបោះគ្រាប់អង្គញ់របស់ខ្លួនដើម្បីផ្តួលគ្រាប់អង្គញ់របស់ក្រុមម្ខាងទៀត។ អ្នកលេងដាក់គ្រាប់អង្គញ់មួយគ្រាប់នៅចន្លោះម្រាមជើងពីរ រួចប្រើដៃជួយផ្លាតបោះទៅមុខ។ ល្បែងនេះទាមទារភាពត្រឹមត្រូវក្នុងការបោះ និងការរក្សាលំនឹង។","players_km":"អ្នកលេងពី ៤ ទៅ ១២ នាក់ ចែកជា ២ ក្រុម។","materials_km":"គ្រាប់អង្គញ់ស្ងួតមួយចំនួន។","steps_km":["ក្រុមទីមួយរៀបចំគ្រាប់អង្គញ់ជាច្រើនគ្រាប់ឱ្យឈរត្រង់ជាជួរនៅលើដីរាបស្មើ។ ជួរគ្រាប់អង្គញ់នេះគឺជាគោលដៅសម្រាប់បោះ។","ក្រុមម្ខាងទៀតឈរនៅចម្ងាយដែលបានព្រមព្រៀងគ្នា ដោយអ្នកលេងម្នាក់ៗមានគ្រាប់អង្គញ់មួយគ្រាប់សម្រាប់បោះ។","អ្នកលេងដាក់គ្រាប់អង្គញ់របស់ខ្លួននៅចន្លោះម្រាមជើងពីរ រួចប្រើដៃជួយផ្លាតគ្រាប់អង្គញ់ទៅមុខ ដើម្បីផ្តួលគ្រាប់អង្គញ់ដែលតម្រៀបជាគោលដៅ។","គ្រាប់អង្គញ់ដែលត្រូវបានបោះឱ្យដួល ត្រូវប្រមូលទុកជាពិន្ទុសម្រាប់ក្រុមដែលកំពុងបោះ។","នៅពេលអ្នកលេងទាំងអស់ក្នុងក្រុមបានបោះគ្រប់គ្នាហើយ ក្រុមទាំងពីរប្តូរតួនាទីគ្នា។","បន្តលេងតាមចំនួនជុំដែលបានព្រមព្រៀងគ្នា។ ក្រុមដែលប្រមូលបានគ្រាប់អង្គញ់ច្រើនជាងគេនៅពេលបញ្ចប់ការប្រកួត គឺជាក្រុមឈ្នះ។"],"contributor_name_km":"ប៊ុនធឿន ប្រាក់","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"aeedce7c-7cf5-4028-b5dc-0f29f336379f","title":"Leak Kanseng","players":"6–15 players, one at a time is ''it''","materials":"A rolled krama or any small scarf","contributor_name":"Vantha Chan","photo_url":"/images/leak-kanseng.png","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"leak-kanseng","name_khmer":"លាក់កន្សែង","tagline":"A hide-the-scarf chasing game, close cousin of duck-duck-goose.","description":"Children sit in a circle with their eyes closed and hands open behind their backs while one player quietly circles the outside with a rolled scarf, trying to drop it behind someone without being noticed before it''s too late.","place":"Prey Veng","steps":["Everyone sits cross-legged in a circle, facing inward with eyes closed and hands open behind their backs.","One player, holding the rolled scarf, walks quietly around the outside of the circle.","They drop the scarf behind any player without being seen, then keep walking as if empty-handed.","Players occasionally feel behind themselves to check if the scarf has landed there.","If a player finds the scarf behind them, they jump up and chase the dropper around the circle.","If caught before reaching the empty spot, the dropper repeats their turn; if not, the caught player becomes the new dropper."],"tagline_km":"ល្បែងប្រជាប្រិយខ្មែរដែលអ្នកលេងលាក់កន្សែងពីក្រោយអ្នកដទៃ ហើយរត់ដេញតាមគ្នាជុំវិញរង្វង់ ស្រដៀងនឹងល្បែង Duck-Duck-Goose។","description_km":"អ្នកលេងទាំងអស់អង្គុយជារង្វង់ ដោយបិទភ្នែក និងដាក់ដៃបើកនៅខាងក្រោយខ្នង។ អ្នកលេងម្នាក់កាន់កន្សែងដើរជុំវិញខាងក្រៅរង្វង់យ៉ាងស្ងាត់ ដោយព្យាយាមដាក់កន្សែងនៅពីក្រោយអ្នកណាម្នាក់ដោយមិនឱ្យគេដឹងខ្លួន។ ប្រសិនបើអ្នកលេងណាម្នាក់រកឃើញកន្សែង គេត្រូវក្រោកឡើងរត់ដេញតាមអ្នកដែលបានលាក់កន្សែង។","players_km":"អ្នកលេងពី ៦ ទៅ ១៥ នាក់ ដោយមានអ្នកលាក់កន្សែងម្នាក់ម្តងៗ។","materials_km":"ក្រម៉ាដែលរមូរជាដុំ ឬកន្សែងតូចមួយ។","steps_km":["អ្នកលេងទាំងអស់អង្គុយបត់ជើងជារង្វង់ ដោយបែរមុខចូលកណ្តាល បិទភ្នែក និងដាក់ដៃបើកនៅខាងក្រោយខ្នង។","អ្នកលេងម្នាក់កាន់កន្សែងដែលរមូរជាដុំ រួចដើរយ៉ាងស្ងាត់ជុំវិញខាងក្រៅរង្វង់។","អ្នកលេងដែលកាន់កន្សែងត្រូវដាក់កន្សែងនៅពីក្រោយអ្នកលេងណាម្នាក់ ដោយមិនឱ្យអ្នកនោះដឹងខ្លួន រួចបន្តដើរដូចជាមិនមានកន្សែងនៅក្នុងដៃ។","អ្នកលេងដែលកំពុងអង្គុយអាចស្ទាបមើលនៅខាងក្រោយខ្នងរបស់ខ្លួនម្តងម្កាល ដើម្បីពិនិត្យថាតើមានកន្សែងនៅពីក្រោយខ្លួនឬអត់។","ប្រសិនបើអ្នកលេងណាម្នាក់រកឃើញកន្សែងនៅពីក្រោយខ្លួន គេត្រូវក្រោកឡើងភ្លាមៗ ហើយរត់ដេញតាមអ្នកដែលបានលាក់កន្សែងជុំវិញរង្វង់។","ប្រសិនបើអ្នកលាក់កន្សែងត្រូវគេចាប់បានមុនពេលទៅដល់កន្លែងទំនេរ គេត្រូវបន្តលាក់កន្សែងម្តងទៀត។ ប៉ុន្តែប្រសិនបើគេរត់ដល់កន្លែងទំនេរមុនត្រូវចាប់បាន អ្នកដែលរត់ដេញតាមត្រូវក្លាយជាអ្នកលាក់កន្សែងថ្មី។"],"contributor_name_km":"វណ្ណា ចាន់","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"d8883f87-dac0-46bb-83e2-0c85b590bf5b","title":"Teanh Prot","players":"6 or more per side","materials":"A long, sturdy rope (or knotted cloth for younger kids)","contributor_name":"Chenda Meas","photo_url":"/images/teanh-prot.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"teanh-prot","name_khmer":"ទាញព្រ័ត្រ","tagline":"Tug-of-war, played at festivals with rope, cloth, or bare hands.","description":"Two teams of roughly equal size grip opposite ends of a long rope and pull, trying to drag the other side across a line drawn in the dirt. Loud, chant-heavy, and a fixture of Khmer New Year fairgrounds.","place":"Prey Veng","steps":["Draw a line in the dirt or lay down a marker to represent the centre point.","Split players into two teams of roughly equal strength and line them up on either side of the line.","Both teams grip the rope, with the centre of the rope over the line.","On a signal, both teams lean back and pull as hard as they can.","The first team to drag the other team''s front player across the centre line wins the round.","Best of three rounds is the usual way to settle it."],"tagline_km":"ល្បែងប្រជាប្រិយខ្មែរដែលអ្នកលេងពីរក្រុមប្រើកម្លាំងទាញខ្សែព្រ័ត្រប្រកួតគ្នា ដែលតែងតែលេងក្នុងពិធីបុណ្យ និងពិធីបុណ្យចូលឆ្នាំថ្មីប្រពៃណីខ្មែរ។","description_km":"អ្នកលេងពីរក្រុមដែលមានចំនួន និងកម្លាំងប្រហាក់ប្រហែលគ្នា ចាប់កាន់ចុងសងខាងនៃខ្សែព្រ័ត្រវែងមួយ ហើយទាញព្យាយាមធ្វើឱ្យក្រុមម្ខាងទៀតឆ្លងកាត់បន្ទាត់ដែលគូសលើដី។ ល្បែងនេះពោរពេញដោយសំឡេងស្រែកហ៊ោ និងការស្រែកចង្វាក់លើកទឹកចិត្តគ្នា ហើយជាល្បែងពេញនិយមនៅតាមទីលានកម្សាន្តក្នុងឱកាសបុណ្យចូលឆ្នាំខ្មែរ។","players_km":"អ្នកលេងចាប់ពី ៦ នាក់ឡើងទៅក្នុងមួយក្រុម។","materials_km":"ខ្សែព្រ័ត្រវែង និងរឹងមាំមួយ ឬក្រណាត់ចងភ្ជាប់គ្នាសម្រាប់កុមារតូចៗ។","steps_km":["គូសខ្សែបន្ទាត់មួយនៅលើដី ឬដាក់សញ្ញាសម្គាល់ដើម្បីកំណត់ចំណុចកណ្តាល។","បែងចែកអ្នកលេងជាពីរក្រុមដែលមានកម្លាំងប្រហាក់ប្រហែលគ្នា រួចឱ្យក្រុមនីមួយៗឈរជាជួរនៅសងខាងនៃបន្ទាត់កណ្តាល។","អ្នកលេងទាំងពីរក្រុមចាប់កាន់ចុងម្ខាងនៃខ្សែព្រ័ត្រ ដោយចំណុចកណ្តាលនៃខ្សែព្រ័ត្រស្ថិតនៅលើបន្ទាត់កណ្តាល។","នៅពេលទទួលសញ្ញាចាប់ផ្តើម ក្រុមទាំងពីរផ្អៀងខ្លួនទៅក្រោយ ហើយប្រើកម្លាំងទាញខ្សែព្រ័ត្រឱ្យអស់ពីសមត្ថភាព។","ក្រុមដែលអាចទាញអ្នកលេងជួរមុខរបស់ក្រុមម្ខាងទៀតឱ្យឆ្លងកាត់បន្ទាត់កណ្តាលបានមុន គឺជាក្រុមឈ្នះក្នុងជុំនោះ។","ជាទូទៅ គេប្រកួតចំនួន ៣ ជុំ ដើម្បីកំណត់ក្រុមឈ្នះ ដោយក្រុមដែលឈ្នះច្រើនជាងគេគឺជាអ្នកឈ្នះចុងក្រោយ។"],"contributor_name_km":"ចិន្តា មាស","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"04bad05d-c8ba-4efc-ae2c-32c2b84b04d5","title":"Muek Jumping Game","players":"2–4 players","materials":"Chalk, stick, or anything that can be used to draw on the ground","contributor_name":"Nita","photo_url":"/images/muek-jumping-game.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"muek-jumping-game","name_khmer":"ល្បែងលោតមឹក","tagline":"A traditional jumping game where children hop through a squid-shaped drawing on the ground.","description":"Players take turns jumping through the different sections of a squid-shaped figure drawn on the ground. The game is usually played outdoors in an open space, such as a yard or village area, and is enjoyed as a fun group activity among children.","place":"Prey Veng","steps":["Find an open, flat area where everyone can play safely.","Draw a squid-shaped figure on the ground, dividing it into different sections for players to jump through.","Players take turns standing at the starting point of the drawing.","Jump through the different sections of the squid shape while following the agreed rules.","Players continue taking turns and try to complete the course without stepping outside the drawn lines.","The game continues as players take turns jumping, with everyone enjoying the activity together."],"tagline_km":"ល្បែងប្រជាប្រិយដែលកុមារលោតឆ្លងកាត់ផ្នែកផ្សេងៗនៃរូបរាងមឹកដែលគូរនៅលើដី។","description_km":"អ្នកលេងប្តូរវេនគ្នាលោតឆ្លងកាត់ផ្នែកផ្សេងៗនៃរូបរាងមឹកដែលគូរនៅលើដី។ ល្បែងនេះជាទូទៅលេងនៅខាងក្រៅ ក្នុងទីធ្លាផ្ទះ ឬតំបន់ទំនេរនៅក្នុងភូមិដែលមានកន្លែងគ្រប់គ្រាន់សម្រាប់លេង។","players_km":"អ្នកលេងពី ២ ទៅ ៤ នាក់។","materials_km":"ដីស ឈើ ឬសម្ភារៈផ្សេងទៀតដែលអាចប្រើសម្រាប់គូររូបនៅលើដី។","steps_km":["រកកន្លែងទំនេរ និងមានដីរាបស្មើ ដើម្បីឱ្យអ្នកលេងទាំងអស់អាចលេងបានដោយសុវត្ថិភាព។","គូររូបរាងដូចមឹកនៅលើដី ហើយបែងចែករូបនោះជាផ្នែកៗ ដើម្បីឱ្យអ្នកលេងលោតឆ្លងកាត់។","អ្នកលេងប្តូរវេនគ្នាឈរនៅចំណុចចាប់ផ្តើមនៃរូបដែលបានគូរ។","លោតឆ្លងកាត់ផ្នែកផ្សេងៗនៃរូបរាងមឹក ដោយអនុវត្តតាមក្បួនដែលបានព្រមព្រៀងគ្នា។","អ្នកលេងបន្តប្តូរវេនគ្នា ហើយព្យាយាមលោតឱ្យចប់ផ្លូវដោយមិនជាន់ចេញក្រៅបន្ទាត់ដែលបានគូរ។","ល្បែងបន្តទៅតាមវេនរបស់អ្នកលេងម្នាក់ៗ ដោយអ្នកទាំងអស់គ្នាចូលរួមលោតលេង និងសប្បាយរីករាយជាមួយគ្នា។"],"contributor_name_km":"នីតា","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"9487b158-8706-4754-a691-b454612afd57","title":"Stech Chong","players":"8–20 players plus one king","materials":"None — just an open space for two groups to sit or stand","contributor_name":"Sok Karuna","photo_url":"/images/stech-chong.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"stech-chong","name_khmer":"ស្តេចចង់","tagline":"A guessing game where two teams secretly name players and try to guess each other''s choices.","description":"Players divide into two equal teams and face each other with a ''king'' sitting between them. One team secretly whispers the name of a player from the opposite team to the king. Members of the other team then take turns approaching the king and trying to guess the chosen player. If they guess correctly, the king calls out ''Stech Chong!'' and the chosen player is captured. If they guess incorrectly, that player secretly names someone from the opposite team, allowing the guessing to continue back and forth.","place":"Prey Veng","steps":["Divide the players into two equal teams, traditionally a boys'' team and a girls'' team.","Have the two teams sit or stand facing each other, with enough space between them.","Choose one person to be the ''king'' and have them sit in the middle between the two teams.","One player from the starting team approaches the king, covers the king''s ear, and secretly whispers the name of a player from the opposite team.","Players from the opposite team then take turns approaching the king to try to guess the name that was whispered.","If a player correctly guesses the chosen name, the king calls out ''Stech Chong!'' and the named player is captured by the opposing team.","If the guess is incorrect, the player gets a chance to whisper the name of a player from the opposite team to the king.","The teams continue guessing and naming players back and forth until one team has lost all or most of its players.","The losing team may receive a fun agreed-upon penalty, such as singing, dancing, imitating an animal, or carrying a member of the winning team."],"tagline_km":"ល្បែងទាយឈ្មោះដែលអ្នកលេងចែកជាពីរក្រុម ហើយព្យាយាមទាយឈ្មោះអ្នកលេងដែលក្រុមម្ខាងទៀតបានប្រាប់ស្តេចដោយសម្ងាត់។","description_km":"អ្នកលេងចែកជាពីរក្រុមដែលមានចំនួនស្មើគ្នា ហើយឈរឬអង្គុយប្រឈមមុខគ្នា ដោយមានស្តេចម្នាក់អង្គុយនៅចំកណ្តាល។ ក្រុមមួយខ្សឹបប្រាប់ឈ្មោះអ្នកលេងម្នាក់ពីក្រុមម្ខាងទៀតទៅកាន់ស្តេចដោយសម្ងាត់។ បន្ទាប់មក ក្រុមម្ខាងទៀតព្យាយាមទាយឈ្មោះនោះ ហើយក្រុមទាំងពីរបន្តប្តូរវេនគ្នាទាយ និងប្រាប់ឈ្មោះ។","players_km":"អ្នកលេងពី ៨ ទៅ ២០ នាក់ បូករួមទាំងស្តេចម្នាក់។","materials_km":"មិនត្រូវការសម្ភារៈទេ គ្រាន់តែមានទីធ្លាទំនេរសម្រាប់ក្រុមទាំងពីរអង្គុយ ឬឈរ។","steps_km":["បែងចែកអ្នកលេងជាពីរក្រុមដែលមានចំនួនស្មើគ្នា។ តាមទំនៀមទម្លាប់ ក្រុមមួយអាចជាក្រុមក្មេងប្រុស និងក្រុមមួយទៀតជាក្រុមក្មេងស្រី។","ឱ្យក្រុមទាំងពីរអង្គុយ ឬឈរប្រឈមមុខគ្នា ដោយមានចន្លោះគ្រប់គ្រាន់រវាងក្រុមទាំងពីរ។","ជ្រើសរើសមនុស្សម្នាក់ធ្វើជា «ស្តេច» ហើយឱ្យគាត់អង្គុយនៅចំកណ្តាលរវាងក្រុមទាំងពីរ។","អ្នកលេងម្នាក់ពីក្រុមចាប់ផ្តើមដើរទៅជិតស្តេច បិទត្រចៀកស្តេច រួចខ្សឹបប្រាប់ឈ្មោះអ្នកលេងម្នាក់ពីក្រុមម្ខាងទៀតដោយសម្ងាត់។","បន្ទាប់មក អ្នកលេងពីក្រុមម្ខាងទៀតប្តូរវេនគ្នាចូលទៅជិតស្តេច ដើម្បីទាយឈ្មោះដែលបានខ្សឹបប្រាប់។","ប្រសិនបើអ្នកលេងណាម្នាក់ទាយឈ្មោះបានត្រឹមត្រូវ ស្តេចនឹងស្រែកថា «ស្តេចចង់!» ហើយអ្នកដែលត្រូវបានគេនិយាយឈ្មោះនឹងត្រូវចាប់យកដោយក្រុមម្ខាងទៀត។","ប្រសិនបើការទាយមិនត្រឹមត្រូវ អ្នកលេងនោះមានឱកាសខ្សឹបប្រាប់ឈ្មោះអ្នកលេងម្នាក់ពីក្រុមម្ខាងទៀតទៅកាន់ស្តេចវិញ។","ក្រុមទាំងពីរបន្តប្តូរវេនគ្នាទាយឈ្មោះ និងជ្រើសរើសអ្នកលេងរហូតដល់ក្រុមមួយបាត់បង់អ្នកលេងទាំងអស់ ឬភាគច្រើន។","ក្រុមដែលចាញ់អាចទទួលការដាក់ទណ្ឌកម្មបែបកម្សាន្តដែលបានព្រមព្រៀងគ្នា ដូចជា ច្រៀង រាំ ធ្វើត្រាប់តាមសត្វ ឬសែងសមាជិកម្នាក់នៃក្រុមឈ្នះ។"],"contributor_name_km":"សុខ ករុណា","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}, 
 {"id":"a07d5839-392d-40e5-a597-cb4ff0db2998","title":"Rubber Band Jumping Game","players":"3-10 players","materials":"A long rubber band or several rubber bands tied together","contributor_name":"Chea Visal","photo_url":"/images/lot-kausu.jpg","created_at":"2026-09-25T07:33:13.427394+00:00","owner":"b3650944-0853-4541-8ce7-8971d9c2449a","slug":"rubber-band-jumping-game","name_khmer":"លេងលោតកៅស៊ូ","tagline":"A traditional jumping game where children jump over a stretched rubber band at different heights.","description":"Players take turns jumping over a long rubber band held between two players. The rubber band starts at a low height and is gradually raised as the game continues. Players must jump over it without touching or stepping on the rubber band, making the game a fun test of balance, flexibility, and jumping ability.","place":"Prey Veng","steps":["Find an open, flat area where everyone can play safely.","Choose two players to stand facing each other and hold the rubber band between them.","Start by holding the rubber band at a low height, usually around the ankles.","The other players take turns jumping over the rubber band without touching it.","After everyone has had a turn, raise the rubber band to a higher level and continue jumping.","Players who touch or step on the rubber band may be out or repeat the turn, depending on the local rules.","Continue raising the rubber band until only one or a few players can successfully jump over it."],"tagline_km":"ល្បែងប្រជាប្រិយដែលកុមារលោតរំលងខ្សែកៅស៊ូដែលទាញឱ្យតឹង ដោយបង្កើនកម្ពស់ខ្សែកៅស៊ូបន្តិចម្តងៗ។","description_km":"អ្នកលេងប្តូរវេនគ្នាលោតរំលងខ្សែកៅស៊ូវែងមួយដែលចង ឬកាន់ដោយអ្នកលេងពីរនាក់។ ដំបូង ខ្សែកៅស៊ូត្រូវបានដាក់នៅកម្ពស់ទាប ហើយត្រូវលើកឱ្យខ្ពស់ឡើងបន្តិចម្តងៗនៅពេលល្បែងបន្ត។","players_km":"អ្នកលេងពី ៣ ទៅ ១០ នាក់។","materials_km":"ខ្សែកៅស៊ូវែងមួយ ឬខ្សែកៅស៊ូច្រើនដែលចងភ្ជាប់គ្នា។","steps_km":["រកកន្លែងទំនេរ និងមានដីរាបស្មើ ដើម្បីឱ្យអ្នកលេងទាំងអស់អាចលេងបានដោយសុវត្ថិភាព។","ជ្រើសរើសអ្នកលេងពីរនាក់ឱ្យឈរប្រឈមមុខគ្នា ហើយចាប់កាន់ចុងម្ខាងនៃខ្សែកៅស៊ូម្នាក់មួយចុង ដើម្បីទាញឱ្យតឹង។","ចាប់ផ្តើមដោយដាក់ខ្សែកៅស៊ូនៅកម្ពស់ទាប ជាធម្មតានៅត្រឹមកជើង។","អ្នកលេងផ្សេងទៀតប្តូរវេនគ្នាលោតរំលងខ្សែកៅស៊ូ ដោយមិនឱ្យប៉ះខ្សែកៅស៊ូ។","បន្ទាប់ពីអ្នកលេងទាំងអស់បានលោតរួចហើយ ត្រូវលើកខ្សែកៅស៊ូឱ្យខ្ពស់ជាងមុន ហើយបន្តលោតទៀត។","អ្នកលេងដែលប៉ះ ឬជាន់លើខ្សែកៅស៊ូ អាចត្រូវចាត់ទុកថាចាញ់ ឬត្រូវលោតម្តងទៀត អាស្រ័យលើក្បួនលេងតាមតំបន់នីមួយៗ។","បន្តលើកខ្សែកៅស៊ូឱ្យកាន់តែខ្ពស់ រហូតដល់នៅសល់អ្នកលេងតែម្នាក់ ឬប៉ុន្មាននាក់ប៉ុណ្ណោះដែលអាចលោតរំលងបានដោយជោគជ័យ។"],"contributor_name_km":"ជា វិសាល","place_km":"ព្រៃវែង","status":"published","review_note":null,"delete_requested":false,"status_before_delete":null}]');

insert into public.reviewers (user_id) overriding system value select user_id from json_populate_recordset(null::public.reviewers, '[{"user_id":"7c1b29cd-a517-40d3-8d1a-ca41c2f7696c"}]');

insert into public.review_comments (id, entry_id, author_id, comment, created_at) overriding system value select id, entry_id, author_id, comment, created_at from json_populate_recordset(null::public.review_comments, '[{"id":"b3f0ba58-b28f-4b66-966a-3dcdc5ab2056","entry_id":"c4871dbc-6245-404c-b23a-7286f6c3f8c3","author_id":"7c1b29cd-a517-40d3-8d1a-ca41c2f7696c","comment":"I didnt this or that","created_at":"2026-11-22T14:37:16.286499+00:00"}]');

alter table public.entries add constraint entries_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'published'::text, 'returned'::text]))) NOT VALID;
alter table public.entries add constraint entries_owner_fkey FOREIGN KEY (owner) REFERENCES auth.users(id) NOT VALID;
alter table public.reviewers add constraint reviewers_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) NOT VALID;
alter table public.review_comments add constraint review_comments_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES entries(id) ON DELETE CASCADE NOT VALID;
alter table public.review_comments add constraint review_comments_author_id_fkey FOREIGN KEY (author_id) REFERENCES auth.users(id) NOT VALID;

alter table public.entries enable row level security;
alter table public.reviewers enable row level security;
alter table public.review_comments enable row level security;

drop policy if exists "anyone can read published entries" on public.entries;
create policy "anyone can read published entries" on public.entries as PERMISSIVE for SELECT to public
  using (((status = 'published'::text) OR (( SELECT auth.uid() AS uid) = owner) OR ( SELECT is_reviewer() AS is_reviewer)));

drop policy if exists "owners add their own entries" on public.entries;
create policy "owners add their own entries" on public.entries as PERMISSIVE for INSERT to authenticated
  with check (((( SELECT auth.uid() AS uid) = owner) AND (status = 'pending'::text)));

drop policy if exists "owners edit their own entries" on public.entries;
create policy "owners edit their own entries" on public.entries as PERMISSIVE for UPDATE to authenticated
  using ((( SELECT auth.uid() AS uid) = owner))
  with check (((( SELECT auth.uid() AS uid) = owner) AND ((status = 'pending'::text) OR ( SELECT is_reviewer() AS is_reviewer))));

drop policy if exists "reviewers delete any entry" on public.entries;
create policy "reviewers delete any entry" on public.entries as PERMISSIVE for DELETE to public
  using (is_reviewer());

drop policy if exists "reviewers update any entry" on public.entries;
create policy "reviewers update any entry" on public.entries as PERMISSIVE for UPDATE to public
  using (is_reviewer());

drop policy if exists "entry owner or author reads comments" on public.review_comments;
create policy "entry owner or author reads comments" on public.review_comments as PERMISSIVE for SELECT to public
  using (((author_id = auth.uid()) OR (EXISTS ( SELECT 1
   FROM entries e
  WHERE ((e.id = review_comments.entry_id) AND (e.owner = auth.uid()))))));

drop policy if exists "users add comments" on public.review_comments;
create policy "users add comments" on public.review_comments as PERMISSIVE for INSERT to public
  with check ((author_id = auth.uid()));

drop policy if exists "users read own reviewer row" on public.reviewers;
create policy "users read own reviewer row" on public.reviewers as PERMISSIVE for SELECT to public
  using ((user_id = auth.uid()));

drop policy if exists "authenticated users upload their own images" on storage.objects;
create policy "authenticated users upload their own images" on storage.objects as PERMISSIVE for INSERT to public
  with check (((bucket_id = 'entry-images'::text) AND (owner = auth.uid())));

drop policy if exists "owners delete their own images" on storage.objects;
create policy "owners delete their own images" on storage.objects as PERMISSIVE for DELETE to public
  using (((bucket_id = 'entry-images'::text) AND (owner = auth.uid())));

drop policy if exists "owners update their own images" on storage.objects;
create policy "owners update their own images" on storage.objects as PERMISSIVE for UPDATE to public
  using (((bucket_id = 'entry-images'::text) AND (owner = auth.uid())));

drop policy if exists "public read entry images" on storage.objects;
create policy "public read entry images" on storage.objects as PERMISSIVE for SELECT to public
  using ((bucket_id = 'entry-images'::text));

revoke all on table public.entries from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.entries to authenticated;
revoke all on table public.reviewers from anon, authenticated;
grant select on table public.reviewers to authenticated;
revoke all on table public.review_comments from anon, authenticated;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.review_comments to anon;
grant delete, insert, maintain, references, select, trigger, truncate, update on table public.review_comments to authenticated;

revoke all on function is_reviewer() from public, anon, authenticated;
grant execute on function is_reviewer() to public;
grant execute on function is_reviewer() to anon;
grant execute on function is_reviewer() to authenticated;
revoke all on function review_entry(uuid,text,text) from public, anon, authenticated;
grant execute on function review_entry(uuid,text,text) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('entry-images', 'entry-images', 't', '5242880', '{image/png,image/jpeg,image/webp,image/gif,image/bmp,image/tiff}') on conflict (id) do nothing;

commit;