# Dictées GLD

Application de dictées interactives pour une classe de 31 élèves (CM1).

- `index.html` : l'application (élèves et enseignant), publiée avec GitHub Pages.
- `supabase/schema.sql` : la base de données Supabase (tables privées, fonctions, règles d'accès).

Les élèves se connectent avec un identifiant `eleveGLD01` à `eleveGLD31` et le mot de passe donné par l'enseignant.
L'enseignant se connecte avec l'identifiant `enseignant`.

Aucune donnée personnelle n'est enregistrée : seulement des numéros d'élève, des niveaux et des résultats.
La clé Supabase présente dans `index.html` est la clé publique ("publishable") : elle ne donne accès qu'aux fonctions prévues, qui vérifient chacune la session.
