# On utilise la base Nginx (l'ustensile de base)
FROM nginx:alpine

# On remplace la page par défaut de Nginx par NOTRE recette SamSam
COPY index.html /usr/share/nginx/html/index.html

# On indique que le restaurant écoute sur le port 80
EXPOSE 80