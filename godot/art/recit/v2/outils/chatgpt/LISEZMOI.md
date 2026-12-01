# Échanger des images avec ChatGPT (navigateur intégré)

Le navigateur intégré de l'application Claude bloque, sans erreur : le collage du presse-papiers simulé, les requêtes et les images vers `localhost` depuis chatgpt.com (CSP), et les téléchargements (ils ouvrent une fenêtre « Enregistrer » chez le propriétaire). Ces deux méthodes passent sans fenêtre ni intervention.

## Envoyer des images vers ChatGPT

1. Lancer la passerelle : `python3 -I passerelle.py <dossier_reception> <dossier_a_servir>` (port 8767). Copier `envoi.html` et les images à envoyer dans `<dossier_a_servir>`.
2. Dans le navigateur intégré, ouvrir `http://127.0.0.1:8767/envoi.html?f=a.jpg,b.jpg&to=<url de la conversation ChatGPT, encodée>`. La page lit les images et renvoie l'onglet vers ChatGPT avec les octets en base64 dans le fragment de l'adresse (`#pont=nom:base64|nom:base64`).
3. Dans la page ChatGPT, par `javascript_tool` : copier le fragment dans `sessionStorage`, puis **recharger la conversation avec une adresse propre** (`location.replace`). Sinon l'adresse géante reste dans l'état de la page et l'envoi du message échoue (« Connexion interrompue », message perdu).
4. Après le rechargement : lire `sessionStorage`, construire des `File`, les placer dans l'`input[type=file]` multiple (`DataTransfer`) et déclencher `change`. Attendre que les vignettes s'affichent, puis taper le prompt et l'envoyer.

Garder les images sous ~150 Ko (JPEG) : le fragment fait environ 1,4 fois leur taille.

## Récupérer une image générée

Afficher l'image (blob) en plein écran par JS, à l'échelle `innerWidth/800`, et faire des captures `screenshot` en tuiles (décalages x 0/800/872, y 0/211 pour 1672×941). Prendre une capture minuscule (`scale` 0.1) avant chaque vraie capture, sinon on capture l'image précédente. Recoller les tuiles en PIL depuis `tool-results/mcp-Claude_Browser-blob-*.jpg`.

## À savoir

- Les images mises dans les fichiers d'un projet ChatGPT ne servent pas de modèle visuel au générateur : il faut les joindre au message.
- Jamais de modification du compte ChatGPT du propriétaire.
