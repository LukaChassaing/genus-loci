# Audio de Genus Loci : Seed Master

## Arborescence

- `musique/` : musiques de fond (MP3 en boucle, jouées par `scripts/audio/music.gd`, classe `Music`).
  - `menu.mp3` : musique de l'écran titre — **à générer** (voir plus bas).

Le lecteur `Music` joue sur le bus « Musique » s'il existe dans la disposition des bus, sinon sur
« Master », avec un fondu d'entrée (2,5 s, jusqu'à −8 dB). Il ne joue jamais dans les passes
automatiques (`Game.is_automation()`) ni en headless ; si le fichier manque, il se tait (simple avertissement).

## Musique du menu (`musique/menu.mp3`)

- Outil : Suno (https://suno.com/create), mode « Advanced », modèle v6-mini, paroles vides (instrumental).
- Compte : celui du propriétaire du projet (offre gratuite au 2026-12-07). **Licence selon l'offre
  du compte : à vérifier avant toute publication** (les offres gratuites de Suno n'accordent
  normalement pas d'usage commercial).
- Date de la demande : 2026-12-07.
- Titre demandé : « Clairseve, matin de printemps ».
- Style (prompt) :

  > instrumental cozy pastoral game title theme, warm and luminous, gentle and curious, sense of
  > wonder, spring morning over green hills and hanging gardens, felt piano lead melody, soft string
  > ensemble, flute and clarinet, light harp arpeggios, delicate marimba, 92 BPM, major key, airy and
  > bright, cinematic chamber orchestra, seamless loop, no vocals, no drums

- Durée : « Auto ».
- État : la demande a été bloquée par une vérification Cloudflare (« Vérifiez que vous êtes humain »)
  que l'agent ne peut pas valider ; aucune piste n'a encore été générée ni récupérée. Seconde tentative
  (même prompt), après que le propriétaire a résolu un premier puzzle : nouvelle vérification Cloudflare
  à l'envoi, demande de nouveau en attente.
- Variante retenue : —
