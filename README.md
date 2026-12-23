# Ahome, versions publiées

Ahome réunit l’argent, les repas, les projets et les documents d’un foyer, et les partage entre ses membres. Ce dépôt
contient ce qu’il faut pour l’installer : la page de téléchargement, la page d’invitation et les versions publiées
(onglet **Releases**). Le code de l’appli n’est pas ici.

## Installer

Page de téléchargement : <https://princeraph.github.io/ahome-releases/>

- Windows 10 ou 11, 64 bits.
- L’installateur n’est pas signé. Si Windows affiche « Windows a protégé votre ordinateur », cliquez sur
  **Informations complémentaires**, puis **Exécuter quand même**.
- Une fois installée, Ahome se met à jour seule. Elle télécharge la nouvelle version en arrière-plan, la vérifie,
  puis vous propose de redémarrer.

## Rejoindre un foyer

On vous a envoyé un lien qui commence par `https://princeraph.github.io/ahome-releases/rejoindre.html#…`. Ouvrez-le.
La page vous aide à installer Ahome, puis à ouvrir l’invitation dans l’appli.

La partie du lien après `#` est l’invitation. Votre navigateur ne l’envoie jamais au serveur, et la page ne charge
aucune police, aucun script tiers et aucune mesure d’audience.

## Contenu

| Fichier | Rôle |
|---|---|
| `index.html` | Page de téléchargement |
| `rejoindre.html`, `rejoindre.js` | Page d’invitation |
| `regle.js` | La règle qui reconnaît un lien d’invitation complet (la même que dans l’appli) |
| `style.css` | Thème d’Ahome |
| `tests/` | Vérifie la règle et les pages : `node --test tests/regle.test.mjs` |
| `.github/workflows/publier.yml` | Publication d’une version (lancée à la main) |
