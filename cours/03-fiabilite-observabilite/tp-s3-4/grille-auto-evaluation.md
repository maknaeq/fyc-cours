# Grille d'auto-évaluation

Cochez après la correction. Une case vide indique ce qu'il reste à reprendre.

- [ ] Toutes les lignes d'une requête portent le même `request_id`.
- [ ] Un appel raté laisse une ligne, pas seulement les appels réussis.
- [ ] Chaque ligne d'appel dit le modèle demandé, le modèle servi et la version du prompt.
- [ ] Aucun prompt, argument d'outil ni texte de note n'apparaît dans le journal.
- [ ] Le nombre d'essais est borné, et il n'y a qu'un niveau de retry.
- [ ] Avec l'IA en ligne coupée, l'agent répond par le modèle local.
- [ ] Avec les deux coupés, l'agent affiche les notes trouvées, sans synthèse.
- [ ] Après le seuil d'échecs, le fournisseur en panne n'est plus appelé.
- [ ] Rejouer une demande ne crée pas de seconde proposition de tâche.
- [ ] Deux cas de référence tirés des traces sont ajoutés à `cas-de-reference.md`.
