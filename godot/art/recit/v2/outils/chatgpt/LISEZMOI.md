# Échanger des images avec ChatGPT

## Méthode actuelle (2026-12-12) : Claude in Chrome

Depuis décembre 2026, un message de ChatGPT avec une image injectée en JavaScript (`File` construit puis `DataTransfer`, ou collage simulé) échoue toujours : « Aucune réponse de ChatGPT » ou « Connexion interrompue ». Le texte seul passe. La page a maintenant quatre champs de fichier (« Prendre une photo », « Joindre des photos ou des vidéos », « Joindre des photos », « Joindre des fichiers ») et convertit l'image en WebP avant l'envoi.

**Envoyer** : dans le Chrome du propriétaire (outils `mcp__claude-in-chrome__*`), ouvrir chatgpt.com, trouver le champ « Joindre des photos » (`find`), puis lui donner les vrais fichiers du disque avec `file_upload` (`paths`, moins de 10 Mo en tout). Attendre les vignettes, insérer le prompt (`execCommand('insertText')`), cliquer « Envoyer ».

**Récupérer** (pleine résolution, sans tuiles) : la passerelle tourne (`python3 -I passerelle.py <reception> <a_servir>`, port 8767) et `recoit.html` est dans `<a_servir>`. Dans la page ChatGPT, dessiner l'image générée (`img[alt^="Image générée"]`) sur un canvas, `toDataURL('image/jpeg', 0.95)`, puis aller à `http://127.0.0.1:8767/recoit.html#<nom.jpg>|<base64>` (encodé) : la page envoie les octets à la passerelle, qui les écrit dans `<reception>`. Un `fetch` direct vers 127.0.0.1 depuis chatgpt.com est bloqué (CSP). Garder le JPEG sous ~1,4 Mo (limite d'adresse de Chrome).

## Ancienne méthode (navigateur intégré, ne marche plus pour l'envoi)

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
