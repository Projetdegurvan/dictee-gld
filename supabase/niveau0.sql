-- Niveau 0 : un seul groupe nominal, mots très simples (68 dictées, mêmes thèmes)
begin;
do $$ declare c record; begin
  for c in select conrelid::regclass t, conname from pg_constraint where contype='c' and conrelid in ('app.accounts'::regclass,'app.dictations'::regclass) and pg_get_constraintdef(oid) like '%level%' loop
    execute format('alter table %s drop constraint %I', c.t, c.conname);
  end loop;
end $$;
alter table app.accounts add constraint accounts_level_check check (level between 0 and 6);
alter table app.dictations add constraint dictations_level_check check (level between 0 and 6);
insert into app.dictations(level,title,body,hints,created_at)
select 0, d.title, v.body, '{}', d.created_at from (values ('Histoire : les Gaulois','un petit village'),('Histoire : Alésia','un mur'),('Histoire : la Gaule romaine','une route'),('Histoire : Clovis','un roi'),('Histoire : Charlemagne','une école'),('Histoire : les châteaux forts','une tour'),('Histoire : les chevaliers','un cheval'),('Histoire : les cathédrales','une porte'),('Histoire : Jeanne d’Arc','un mouton'),('Histoire : la Renaissance','une robe'),('Géographie : les fleuves','un bateau'),('Géographie : les montagnes','la neige'),('Géographie : le littoral','la plage'),('Géographie : Paris','le métro'),('Géographie : la ville','une rue'),('Géographie : la campagne','une vache'),('Géographie : les transports','un train'),('Géographie : l’outre-mer','une île'),('Sciences : les états de l’eau','la glace'),('Sciences : le cycle de l’eau','la pluie'),('Sciences : le système solaire','une planète'),('Sciences : la Lune','la lune'),('Sciences : le corps humain','la tête'),('Sciences : l’alimentation','une pomme'),('Sciences : les plantes','une graine'),('Sciences : les chaînes alimentaires','un lapin'),('Sciences : la faune de la forêt','une biche'),('Sciences : les arbres','un arbre'),('Sciences : la classification des animaux','un animal'),('Sciences : la naissance des animaux','un poussin'),('Sciences : les abeilles et les fleurs','le miel'),('Sciences : la mare, un milieu de vie','la mare'),('Sciences : les animaux en hiver','un ours'),('Sciences : le cerveau','une idée'),('Sciences : les cinq sens','la main'),('Sciences : grandir','un bébé'),('Sciences : le sommeil','un lit'),('Sciences : les robots et la programmation','un robot'),('Peintres : Léonard de Vinci','un dessin'),('Peintres : Claude Monet','une fleur'),('Peintres : Vincent Van Gogh','un tournesol'),('Peintres : Pablo Picasso','une forme'),('Peintres : Henri Matisse','le papier'),('Arts : la grotte de Lascaux','une grotte'),('Peintres : Paul Cézanne','la montagne'),('Arts : le musée du Louvre','un musée'),('Compositeurs : Mozart','le piano'),('Compositeurs : Vivaldi','un violon'),('Compositeurs : Beethoven','la musique'),('Compositeurs : Bach','une note'),('Compositeurs : Saint-Saëns','un lion'),('Compositeurs : Prokofiev','un loup'),('Compositeurs : Debussy','la mer'),('Musique : l’orchestre','une flûte'),('Littérature : La Fontaine','une fable'),('Littérature : Charles Perrault','une fée'),('Littérature : Jules Verne','un voyage'),('Littérature : la bibliothèque','un livre'),('EMC : les symboles de la République','un drapeau'),('Sport : les Jeux olympiques','un sport'),('EMC : le recyclage','un carton'),('EMC : les droits de l’enfant','un enfant'),('EMC : la laïcité','la loi'),('EMC : l’égalité filles-garçons','une fille'),('EMC : le harcèlement','un ami'),('EMC : les élections','un vote'),('Sport : le handisport','une course'),('Sport : le Tour de France','un vélo')) v(title,body)
join app.dictations d on d.level=1 and d.title=v.title;
commit;

-- Changer le niveau d'un élève (0 à 6) remet à zéro son compteur de passage et arrête une seconde chance en cours
create or replace function public.set_level(tok uuid, uid text, lv int) returns void
language plpgsql security definer set search_path = app, pg_temp as $$
begin
  perform app.who(tok, 'enseignant');
  if lv not between 0 and 6 then raise exception 'valeurs_invalides'; end if;
  update app.accounts set level = lv, level_since = now(), second_since = null where id = uid and role = 'eleve' and level <> lv;
end $$;
